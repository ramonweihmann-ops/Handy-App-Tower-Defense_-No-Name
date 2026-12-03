// Zufallszahlen mit Startwert (sfc32): gleiche Startwerte ergeben dieselben Folgen, damit Ranglisten mit
// Computergegnern über den Tag gleich bleiben und Kämpfe nachprüfbar sind. Nicht für Geheimnisse (dafür node:crypto).

export class Rng {
  private a: number;
  private b: number;
  private c: number;
  private d: number;

  constructor(seed: number) {
    this.a = 0x9e3779b9;
    this.b = 0x243f6a88;
    this.c = 0xb7e15162;
    this.d = (seed | 0) ^ 0x5bd1e995;
    // Startwert über beide Hälften verteilen (auch große Startwerte über 2^32)
    this.c ^= Math.floor(seed / 4294967296) | 0;
    for (let i = 0; i < 15; i++) this.u32();
  }

  u32(): number {
    const t = (((this.a + this.b) | 0) + this.d) | 0;
    this.d = (this.d + 1) | 0;
    this.a = this.b ^ (this.b >>> 9);
    this.b = (this.c + (this.c << 3)) | 0;
    this.c = (this.c << 21) | (this.c >>> 11);
    this.c = (this.c + t) | 0;
    return t >>> 0;
  }

  /** Gleichverteilt in [0, 1) */
  next(): number {
    return this.u32() / 4294967296;
  }

  /** Ganze Zahl von a bis b (beide eingeschlossen) */
  int(a: number, b: number): number {
    return a + Math.floor(this.next() * (b - a + 1));
  }

  /** Kommazahl von a bis b */
  range(a: number, b: number): number {
    return a + this.next() * (b - a);
  }

  /** Normalverteilt (Box-Muller) */
  normal(mean: number, sd: number): number {
    let u = this.next();
    while (u <= 1e-12) u = this.next();
    const v = this.next();
    return mean + sd * Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v);
  }

  pick<T>(list: readonly T[]): T {
    return list[this.int(0, list.length - 1)];
  }
}

export function clamp(v: number, lo: number, hi: number): number {
  return Math.min(hi, Math.max(lo, v));
}
