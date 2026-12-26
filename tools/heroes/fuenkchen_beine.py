#!/usr/bin/env python3
"""Fünkchen bekommt Beingelenke (Rückmeldung vom 26.12.2026: „Die Pfoten bewegen sich nicht, nur der ganze Körper hüpft“).

Das Modell hatte nur Körper, Kopf, Flügel und Schwanz als Knochen; die Pfoten hingen am Boden-Knochen „Root“. Dieses Skript
ergänzt direkt in der GLB-Datei je Bein zwei Knochen und teilt die vorhandenen Gewichte auf:
  Paw.*   (Kind von Root)  übernimmt, was am Bein bisher an Root hing (Pfote und Unterschenkel)
  Thigh.* (Kind von Body)  übernimmt, was am Bein bisher an Body hing (Oberschenkel), nach oben und innen weich auslaufend
In Ruhe liegen beide genau wie ihre Eltern: Der normale Kampf (Idle, Shoot, Victory) sieht unverändert aus. Geometrie,
Texturen und Bewegungen bleiben unberührt. Bewegt werden die Knochen von game/scripts/arena/space_runner.gd.

Aufruf: python3 tools/heroes/fuenkchen_beine.py game/models/heroes_v2/fuenkchen.glb   (zweiter Lauf ändert nichts)
"""
import json
import struct
import sys

import numpy as np

# Knöchel und Hüfte je Bein (x, y, z im Modell; L = +x)
LEGS = {"F": ((0.265, 0.10, 0.27), (0.24, 0.50, 0.25)), "H": ((0.265, 0.10, -0.28), (0.24, 0.50, -0.30))}
TYPES = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
COUNT = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def smooth(a, b, x):
    k = np.clip((x - a) / (b - a), 0, 1)
    return k * k * (3 - 2 * k)


def main(path):
    raw = open(path, "rb").read()
    n = struct.unpack("<I", raw[12:16])[0]
    j = json.loads(raw[20:20 + n])
    data = bytearray(raw[20 + n + 8:])
    nodes, skin = j["nodes"], j["skins"][0]
    index = {x.get("name"): i for i, x in enumerate(nodes)}
    if "Paw.FL" in index:
        print("hat schon Beingelenke")
        return

    def view(i):
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        assert "byteStride" not in v
        at = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        return np.frombuffer(data, TYPES[a["componentType"]], a["count"] * COUNT[a["type"]], at).reshape(a["count"], -1).copy()

    ibm = view(skin["inverseBindMatrices"]).copy()
    joints = skin["joints"]
    root, body = joints.index(index["Root"]), joints.index(index["Body"])

    def bind(k):   # Lage des Knochens in der Bindehaltung
        return np.linalg.inv(ibm[k].reshape(4, 4).T.astype(np.float64))

    def quat(m):
        w = np.sqrt(max(0.0, 1 + m[0, 0] + m[1, 1] + m[2, 2])) / 2
        return [float(v) for v in ((m[2, 1] - m[1, 2]) / (4 * w), (m[0, 2] - m[2, 0]) / (4 * w), (m[1, 0] - m[0, 1]) / (4 * w), w)]

    new = {}
    for leg, (ankle, hip) in LEGS.items():
        for side, sx in (("L", 1), ("R", -1)):
            for kind, at, parent in (("Paw", ankle, root), ("Thigh", hip, body)):
                world = np.eye(4)
                world[:3, 3] = (at[0] * sx, at[1], at[2])
                local = np.linalg.inv(bind(parent)) @ world
                name = "%s.%s%s" % (kind, leg, side)
                nodes.append({"name": name, "translation": [float(v) for v in local[:3, 3]], "rotation": quat(local[:3, :3])})
                nodes[joints[parent]].setdefault("children", []).append(len(nodes) - 1)
                joints.append(len(nodes) - 1)
                new[name] = len(joints) - 1
                ibm = np.vstack([ibm, np.linalg.inv(world).T.reshape(1, 16).astype(np.float32)])

    moved = 0
    for p in j["meshes"][0]["primitives"]:
        a = p["attributes"]
        pos, jo, we = view(a["POSITION"]), view(a["JOINTS_0"]).copy(), view(a["WEIGHTS_0"]).copy()
        for i, (x, y, z) in enumerate(pos):
            if y > 0.62 or abs(x) < 0.02:
                continue
            w = {}
            for k, v in zip(jo[i], we[i]):
                if v > 0:
                    w[int(k)] = w.get(int(k), 0.0) + float(v)
            leg = ("F" if z > -0.01 else "H") + ("L" if x > 0 else "R")
            # nach vorn/hinten endet das Bein; dazwischen und zum Bauch hin bleibt es beim Rumpf
            near = 1 - smooth(0.22, 0.36, abs(z - LEGS[leg[0]][0][2]))
            thigh = (1 - smooth(0.34, 0.60, y)) * smooth(0.05, 0.16, abs(x)) * near
            if w.get(root, 0) > 0:
                share = w.pop(root)
                w[new["Paw." + leg]] = share
                moved += 1
            if w.get(body, 0) > 0 and thigh > 0.01:
                share = w[body] * thigh
                w[body] -= share
                w[new["Thigh." + leg]] = share
            best = sorted(((v, k) for k, v in w.items() if v > 1e-4), reverse=True)[:4]
            total = sum(v for v, _ in best)
            jo[i], we[i] = 0, 0
            for c, (v, k) in enumerate(best):
                jo[i, c], we[i, c] = k, v / total
        for key, arr in (("JOINTS_0", jo), ("WEIGHTS_0", we)):
            acc = j["accessors"][a[key]]
            at = j["bufferViews"][acc["bufferView"]].get("byteOffset", 0) + acc.get("byteOffset", 0)
            raw_new = arr.tobytes()
            data[at:at + len(raw_new)] = raw_new

    while len(data) % 4:
        data.append(0)
    j["bufferViews"].append({"buffer": 0, "byteOffset": len(data), "byteLength": ibm.nbytes})
    data += ibm.astype(np.float32).tobytes()
    acc = j["accessors"][skin["inverseBindMatrices"]]
    acc.update({"bufferView": len(j["bufferViews"]) - 1, "count": len(ibm)})
    acc.pop("byteOffset", None)
    j["buffers"][0]["byteLength"] = len(data)
    head = json.dumps(j, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    out = struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(data))
    out += struct.pack("<I4s", len(head), b"JSON") + head + struct.pack("<I4s", len(data), b"BIN\0") + bytes(data)
    open(path, "wb").write(out)
    print("Beingelenke ergänzt:", ", ".join(new), "·", moved, "Punkte an den Pfoten")


main(sys.argv[1])
