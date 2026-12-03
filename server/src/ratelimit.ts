// Mengenbegrenzung (Eimer mit Marken): je Schlüssel höchstens „capacity“ auf einmal, danach „perSecond“ nach.
// Die Schlüssel (z. B. die Adresse des Geräts) liegen nur im Arbeitsspeicher und werden nie gespeichert.

export class RateLimiter {
  private readonly buckets = new Map<string, { tokens: number; time: number }>();
  private readonly capacity: number;
  private readonly perSecond: number;

  constructor(capacity: number, perSecond: number) {
    this.capacity = capacity;
    this.perSecond = perSecond;
  }

  /** true = erlaubt */
  take(key: string, nowMs: number, cost = 1): boolean {
    let b = this.buckets.get(key);
    if (!b) {
      b = { tokens: this.capacity, time: nowMs };
      this.buckets.set(key, b);
    }
    b.tokens = Math.min(this.capacity, b.tokens + ((nowMs - b.time) / 1000) * this.perSecond);
    b.time = nowMs;
    if (b.tokens < cost) return false;
    b.tokens -= cost;
    return true;
  }

  /** Volle Eimer vergessen (regelmäßig aufrufen, damit der Speicher nicht wächst) */
  sweep(nowMs: number): void {
    for (const [k, b] of this.buckets) {
      if (b.tokens + ((nowMs - b.time) / 1000) * this.perSecond >= this.capacity) this.buckets.delete(k);
    }
  }
}
