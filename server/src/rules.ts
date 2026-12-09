// Spielregeln, die der Server kennen muss. Übertragen aus dem Spiel (game/scripts/mp_data.gd, mp_match.gd,
// survival_data.gd, game_data.gd). test/rules.test.ts liest die GDScript-Dateien und schlägt Alarm, sobald dort ein
// Wert anders ist als hier: Spiel und Server müssen dieselben Regeln haben.

export const HERO_IDS = ["dusty", "iska", "brocken", "volta", "kalle", "margot", "lynx", "fritzi",
  "fuenkchen", "pip", "rollo", "nova", "lilli", "nerd", "biker", "jaspa", "agent", "bello"];
export const LEVEL_COUNT = 160;

// --- Mehrspieler-Kampf (MpData) ---
export const MATCH_TIME = 300.0;
export const WAVES = 7;
export const WAVE_TIME = MATCH_TIME / WAVES;
export const BOSS_WAVE = 5;
export const POINTS_KILL = 10;
export const POINTS_BOSS = 100;
export const POINTS_SEC = 2;

export interface League { id: string; name: string; from: number; tiers: number[] }

export const LEAGUES: League[] = [
  { id: "bronze", name: "Bronze-Liga", from: 0, tiers: [0, 130, 260] },
  { id: "silber", name: "Silber-Liga", from: 400, tiers: [400, 600, 800] },
  { id: "gold", name: "Gold-Liga", from: 1000, tiers: [1000, 1270, 1540] },
  { id: "diamant", name: "Diamant-Liga", from: 1800, tiers: [1800, 2130, 2460] },
  { id: "kristall", name: "Kristall-Liga", from: 2800, tiers: [2800, 3200, 3600] },
  { id: "galaxie", name: "Galaxie-Liga", from: 4000, tiers: [4000, 4500, 5000] },
  { id: "legende", name: "Legende", from: 5500, tiers: [5500] },
];
export const TIER_NAMES = ["III", "II", "I"];
export const LEAGUE_GUARD = 50;
export const TROPHIES = [[30, 15, 5, -5], [30, 12, 0, -10], [30, 10, -5, -15], [30, 8, -10, -20], [25, 5, -10, -25]];
export const BOT_SKILL = [1.0, 1.04, 1.08, 1.12, 1.16, 1.2, 1.24];
export const SEASON_KEEP_FROM = 1000;
export const SEASON_CUT = 0.25;
export const BOT_SKILL_SPREAD = 0.1;
export const SEASON_DAYS = 14;

export const NAMES = ["Nebula-Nia", "Kosmo-K", "Orion-X", "Sternfuchs", "Sternenwolf", "Luna 98", "Raketen-Rudi",
  "Komet", "Galaxa", "Astro-Ali", "Mondkind", "Quasar-Q", "Polaris", "Vega-V", "Nova77", "Pulsar",
  "Saturnine", "Meteor-Mo", "Andromeda", "Kassiopeia", "Zenit", "Lyra-L", "Plasma-Pia", "Ion-Ivo",
  "Sirius-S", "Comet-Cleo", "Asteroid-Axel", "Nebelparder", "Sonnenwind", "Gamma-Gil", "Titan-T",
  "Rigel", "Juno-J", "Kepler-K", "Halo-Hanna", "Photon-Phil", "Stella-S", "Draco-D", "Ceres-C", "Eris",
  "Mia Sternklar", "Ben Blitz", "Lotta-Luna", "Finn 2015", "Emil Rakete", "Zoe Zackig", "Noah Nebel",
  "Ida Orbit", "Paul Pulsar", "Ella Eule", "Tom Turbo", "Lina Lichtjahr", "Jona 77", "Matti Mond",
  "Sternenkind", "Weltraumheld", "Kometenjäger", "Planetenpilot", "Ufo-Fan", "Kapitän Keks"];

// --- Kampfkraft (verdeckt) ---
export const POWER_TYPICAL: Record<number, number> = {
  1: 100, 2: 100, 3: 103, 4: 122, 5: 126, 7: 143, 10: 167, 15: 228, 20: 320, 25: 407, 30: 520, 35: 619, 40: 773,
  45: 891, 50: 1111, 60: 1572, 70: 2173, 80: 2883, 90: 3860, 100: 5197, 110: 6869, 120: 9107, 130: 12513, 140: 16402, 150: 21918, 160: 22379,
};
export const POWER_RANGE = 0.10;
export const POWER_PULL = 0.5;
export const POWER_PULL_WEAK = 0.65;
export const TROPHY_RANGE = 100;

// --- Computergegner (MpMatch, gemessen mit scripts/mp-lab.py) ---
export const BOT_RATE = [0.70, 0.97, 1.01, 1.01, 1.19, 1.13, 0.95];
export const BOT_HAZARD = [0.0, 0.0, 0.0005, 0.001, 0.002, 0.0117, 0.0217];
export const BOT_BOSS_CHANCE = 0.63;
export const BOT_BOSS_DELAY = [12.0, 45.0];
export const BOT_RATE_POW = 0.36;
export const BOT_HAZARD_POW = 4.5;
export const BOT_BOSS_POW = 1.2;
export const BOT_WAVE_NOISE = 0.12;
export const BOT_STEP = 0.5;

// --- Überleben (SurvivalData) ---
export const SURVIVAL_GROUP = 50;
// [bis Platz, Edelsteine, Heldenkarten, Sternensplitter]
export const SURVIVAL_WEEK_REWARDS = [[1, 60, 15, 500], [3, 40, 10, 350], [10, 25, 6, 200], [25, 10, 3, 100], [50, 0, 0, 50]];
export const SURVIVAL_BEST_LIST = 100;
export const SURVIVAL_BOSS_TIMES = [360.0, 540.0, 545.0];
export const SURVIVAL_END_FROM = 720.0;
