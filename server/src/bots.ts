// Computergegner im Kampf: dasselbe Modell wie im Spiel (game/scripts/mp_match.gd, gemessen aus echten Testläufen).
// Mit echten Spielern rechnet der Server sie und schickt ihre Punkte mit der Live-Rangliste. Keine Kennzeichnung als
// Computergegner (Entscheidung 16.11.2026): Name, Spielerbild und Kennung sehen aus wie bei echten Spielern.
import { botPid } from "./app.ts";
import { leagueIndex, waveAt } from "./league.ts";
import type { NameRules } from "./names.ts";
import { clamp, Rng } from "./rng.ts";
import {
  BOSS_WAVE, BOT_BOSS_CHANCE, BOT_BOSS_DELAY, BOT_BOSS_POW, BOT_HAZARD, BOT_HAZARD_POW, BOT_RATE, BOT_RATE_POW,
  BOT_SKILL, BOT_SKILL_SPREAD, BOT_STEP, BOT_WAVE_NOISE, HERO_IDS, MATCH_TIME, POWER_PULL, POWER_PULL_WEAK, POWER_RANGE,
  TROPHY_RANGE, WAVE_TIME, WAVES,
} from "./rules.ts";

export interface Bot {
  pid: string;
  name: string;
  hero: string;
  skill: number;
  trophies: number;
  kills: number;
  bosses: number;
  secs: number;
  out: boolean;
  k: number;
  noise: number[];
  bossAt: number;
  rng: Rng;
}

export interface BotOptions {
  /** mittlere Pokale der echten Spieler (Liga bestimmt die Stärke, Pokale der Computergegner liegen nahe dran) */
  trophies: number;
  /** mittlere Kampfkraft der echten Spieler im Verhältnis zum typischen Spieler ihrer Station */
  powerRel: number;
  seed: number;
  takenHeroes: string[];
  avoidNames: string[];
}

export class BotGroup {
  readonly bots: Bot[] = [];
  private t = 0;

  constructor(names: NameRules, count: number, o: BotOptions) {
    const rng = new Rng(o.seed);
    const used = [...o.avoidNames];
    const heroes = HERO_IDS.filter((h) => !o.takenHeroes.includes(h));
    const mu = BOT_SKILL[leagueIndex(o.trophies)];
    for (let i = 0; i < count; i++) {
      const name = names.botName(rng, used);
      used.push(name);
      const hero = heroes.length > 0 ? heroes.splice(rng.int(0, heroes.length - 1), 1)[0] : rng.pick(HERO_IDS);
      // Kampfkraft höchstens ±10 % um die der Spieler; dazu, wie gut er spielt (Liga, Streuung)
      const kk = o.powerRel * rng.range(1 - POWER_RANGE, 1 + POWER_RANGE);
      const pull = kk >= 1 ? POWER_PULL : POWER_PULL_WEAK;
      const skill = clamp((mu + rng.normal(0, BOT_SKILL_SPREAD)) * Math.pow(kk, pull), 0.3, 2.0);
      const bRng = new Rng(rng.u32());
      const noise: number[] = [];
      for (let w = 0; w < WAVES; w++) noise.push(clamp(1 + bRng.normal(0, BOT_WAVE_NOISE), 0.6, 1.4));
      let bossAt = -1;
      if (bRng.next() < clamp(BOT_BOSS_CHANCE * Math.pow(skill, BOT_BOSS_POW), 0, 0.97)) {
        bossAt = (BOSS_WAVE - 1) * WAVE_TIME + bRng.range(BOT_BOSS_DELAY[0], BOT_BOSS_DELAY[1]) / skill;
      }
      this.bots.push({
        pid: botPid(rng), name, hero, skill,
        trophies: Math.max(0, Math.trunc(o.trophies) + rng.int(-TROPHY_RANGE, TROPHY_RANGE)),
        kills: 0, bosses: 0, secs: 0, out: false, k: 0, noise, bossAt, rng: bRng,
      });
    }
  }

  /** Rechnet die Computergegner bis zur Kampfzeit t weiter */
  step(t: number): void {
    t = Math.min(t, MATCH_TIME);
    while (this.t + BOT_STEP <= t + 0.0001) {
      this.t += BOT_STEP;
      const w = waveAt(this.t - 0.001) - 1;
      for (const b of this.bots) {
        if (b.out) continue;
        const s = b.skill;
        b.k += BOT_RATE[w] * Math.pow(s, BOT_RATE_POW) * b.noise[w] * BOT_STEP;
        b.kills = Math.trunc(b.k) + b.bosses;
        if (b.bossAt > 0 && this.t >= b.bossAt && b.bosses === 0) {
          b.bosses = 1;
          b.kills += 1;
        }
        b.secs = this.t;
        const hz = BOT_HAZARD[w] * Math.pow(s, -BOT_HAZARD_POW);
        if (b.rng.next() < hz * BOT_STEP) b.out = true;
      }
    }
  }
}
