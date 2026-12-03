// Gegnersuche in Stufen (docs/WETTBEWERB.md 1.): Je länger jemand wartet, desto weiter darf die Gruppe bei Pokalen
// und Kampfkraft auseinanderliegen; nach BOT_FILL_AFTER Sekunden füllen Computergegner die freien Plätze. Wer am
// längsten wartet, wird zuerst bedient. Die Gegner des letzten Kampfes kommen in den ersten beiden Stufen nicht
// noch einmal (danach doch, damit bei wenigen Spielern niemand ewig wartet).
import type { SearchStage } from "./config.ts";

export interface Seeker {
  playerId: number;
  pid: string;
  name: string;
  hero: string;
  trophies: number;
  /** Kampfkraft (Save.power) */
  power: number;
  /** im Verhältnis zum typischen Spieler der eigenen Station */
  powerRel: number;
  station: number;
  /** öffentliche Kennungen der Gegner im letzten Kampf */
  lastOpp: string[];
  /** Beginn der Suche (ms) */
  since: number;
}

export interface MatchPlan {
  players: Seeker[];
  bots: number;
}

export const GROUP_SIZE = 4;

export class Matchmaker {
  private queue: Seeker[] = [];
  private readonly stages: SearchStage[];
  private readonly botFillAfter: number;

  constructor(stages: SearchStage[], botFillAfter: number) {
    this.stages = stages;
    this.botFillAfter = botFillAfter;
  }

  get waiting(): number {
    return this.queue.length;
  }

  has(playerId: number): boolean {
    return this.queue.some((s) => s.playerId === playerId);
  }

  add(s: Seeker): void {
    this.remove(s.playerId);
    this.queue.push(s);
    this.queue.sort((a, b) => a.since - b.since);
  }

  remove(playerId: number): boolean {
    const n = this.queue.length;
    this.queue = this.queue.filter((s) => s.playerId !== playerId);
    return this.queue.length !== n;
  }

  /** Stufe der Suche nach so vielen Sekunden Wartezeit (Index in stages; danach die letzte) */
  stageIndex(waited: number): number {
    const i = this.stages.findIndex((s) => waited < s.until);
    return i < 0 ? this.stages.length - 1 : i;
  }

  /** Gruppen bilden, die jetzt starten können */
  tick(nowMs: number): MatchPlan[] {
    const plans: MatchPlan[] = [];
    const taken = new Set<number>();
    for (const anchor of this.queue) {
      if (taken.has(anchor.playerId)) continue;
      const waited = (nowMs - anchor.since) / 1000;
      const stage = this.stageIndex(waited);
      const win = this.stages[stage];
      const fits = (a: Seeker, b: Seeker): boolean =>
        Math.abs(a.trophies - b.trophies) <= win.trophies &&
        Math.max(a.power, b.power) / Math.max(1, Math.min(a.power, b.power)) - 1 <= win.power + 1e-9 &&
        (stage >= 2 || (!a.lastOpp.includes(b.pid) && !b.lastOpp.includes(a.pid)));
      const candidates = this.queue
        .filter((c) => c !== anchor && !taken.has(c.playerId) && fits(anchor, c))
        .sort((a, b) => distance(anchor, a, win) - distance(anchor, b, win));
      const group = [anchor];
      for (const c of candidates) {
        if (group.length >= GROUP_SIZE) break;
        if (group.every((g) => fits(g, c))) group.push(c);
      }
      if (group.length === GROUP_SIZE || waited >= this.botFillAfter) {
        for (const g of group) taken.add(g.playerId);
        plans.push({ players: group, bots: GROUP_SIZE - group.length });
      }
    }
    if (taken.size > 0) this.queue = this.queue.filter((s) => !taken.has(s.playerId));
    return plans;
  }

  /** Wartezeit und Stufe für die Anzeige „Suche …“ */
  status(playerId: number, nowMs: number): { waited: number; stage: number } | null {
    const s = this.queue.find((x) => x.playerId === playerId);
    if (!s) return null;
    const waited = (nowMs - s.since) / 1000;
    return { waited, stage: waited >= this.botFillAfter ? this.stages.length : this.stageIndex(waited) };
  }
}

function distance(a: Seeker, b: Seeker, win: SearchStage): number {
  return Math.abs(a.trophies - b.trophies) / Math.max(1, win.trophies) +
    Math.abs(Math.log(Math.max(1, a.power) / Math.max(1, b.power))) / Math.max(0.01, win.power);
}
