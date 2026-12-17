#!/bin/bash
# kette.sh <id> <dreiecke> [optionen für build_zweibeiner]
set -e
id=$1; n=$2; shift 2
R=$(git rev-parse --show-toplevel)
cd "${ARBEIT:-.}"   # Ordner mit <id>_walking.glb und <id>_running.glb aus dem Meshy-Rigging
blender -b -P $R/Vorlage_Raw/Monster_Roh/Modelltests_v9/werkzeug/rig_zusammen.py -- ${id}_walking.glb ${id}_running.glb ${id}_rig_roh.glb >/dev/null 2>&1
blender -b -P $R/tools/monsters/meshy_api_knochen.py -- ${id}_rig_roh.glb ${id}_mx.glb >/dev/null 2>&1
blender -b --python-expr "import runpy,sys; sys.argv=['x','${id}_mx.glb','${id}_bau.glb','$n'] + sys.argv[sys.argv.index('--')+1:]; runpy.run_path('$R/tools/monsters/build_zweibeiner.py',run_name='__main__')" -- "$@" 2>&1 | grep -E "BEWEGUNGEN|Error|Dreiecke|DREI|tris" || true
blender -b -P $R/Vorlage_Raw/Monster_Roh/Modelltests_v8/werkzeug/skelett_masstab.py -- ${id}_bau.glb ${id}.glb 2>&1 | grep -E "Skala|Error" || true
ls -la ${id}.glb
