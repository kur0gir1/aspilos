# Progression and build guide

## Compare builds

In Equipment, open **Saved Builds**. Each Path has Climb, Farm and Trial slots. They remember equipped item IDs and Ultimate order. Enhancements stay on the item. Lock important items before salvaging. Equipping a preset leaves the current build untouched if gear is missing, the bag would overflow, or an Ultimate is unavailable.

In Trials, open **Training Dummy**. Choose 10, 30 or 60 seconds of simulated combat. Each run starts with fresh cooldowns against an unarmored regular target. The latest two results stay available while switching panels in this session. The dummy excludes boss defenses, execute thresholds, trial modifiers and rewards. It measures damage by source including Ink Burst.

## Earn rewards

- Daily Scroll goals pay 10 Oracle Ink each. Active play counts defeats, simulation ticks with at least one critical hit, and distinct Paths that earned a kill. Progress resets at midnight UTC.
- Weekly Trials rotate through the four existing Monoliths on Mondays at 00:00 UTC. Finish the featured 60-second run at Tier 1 or above for 25 extra Relic Shards once per week. Abandoning still pays standard trial rewards.
- The eighth regular opponent on every third floor is an elite. It has 1.75× normal health and drops 3× gold. Every 21st floor replaces that elite with a gilded opponent worth 8× gold. Boss floors take priority.
- Stats tracks victories since this feature was installed. Ten active elite victories add five percentage points to the gold bonus. Ten active boss victories add five percentage points to the material bonus. These bonuses also feed the offline projection. Offline kills do not advance the live encounter counters or daily goals.
- The Living Scroll reveals a landscape every 100 floors, stamps completed chapters with the current Hanko and lists mastered Paths. Five unique landscapes are available.
- Settings offers a platform sound on boss victories. Haptic feedback uses the existing preference.

The journal travels with JSON exports and local recovery snapshots. Older saves lacking the journal start with empty records and presets. Save backups are stored locally alongside game data and cannot protect against uninstalling the app.

## Reproduce the balance run

Run `dart tool/balance.dart 30 > build/balance.csv` from the project root after dependency setup. The argument selects 1–1440 simulated minutes per Path.

Each scenario uses a fresh account with the tested Path unlocked and a fixed start time. The simulation runs at 20 Hz. Every five seconds it equips the highest-scoring equipment, buys maximum specialty levels, buys up to ten affordable damage upgrades by DPS gain per gold, and retries a boss if the forecast fits the timer. It omits pulls, shrine purchases and Path switching. At the end it runs a 30-second dummy comparison and projects twelve hours away with the final build and current auto-advance setting.

| 30-minute scenario | Mean highest floor | Range |
|---|---:|---:|
| Before Codex bonuses and gilded gold | 198.54 | 190–218 |
| With both changes | 198.71 | 190–218 |

All 35 Paths reached Path level 100 under this policy. Cook reached floor 218. The offline projection left 20 Paths at their existing highest floor. A locked farmer may still earn resources while away. These are deterministic simulations under one spending policy. They do not establish typical player pacing or isolate the strength of each Path at equal gear.
