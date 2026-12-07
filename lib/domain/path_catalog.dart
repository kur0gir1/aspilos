import 'path_id.dart';

/// Mastery levels at which each class unlocks one of its 5 class-bound Skills.
const List<int> kSkillUnlockLevels = <int>[20, 40, 60, 80, 100];

/// Static metadata for a single class-bound Mastery Skill (Lv. 20/40/60/80/100).
class PathSkillSpec {
  const PathSkillSpec({
    required this.unlockLevel,
    required this.name,
    required this.description,
  });

  final int unlockLevel;
  final String name;
  final String description;
}

/// Static specification metadata for one of the 12 Paths (`specs.md §5.5`).
class PathSpec {
  const PathSpec({
    required this.pathId,
    required this.statName,
    required this.basicAttackName,
    required this.ultimateName,
    required this.ultimateDescription,
    required this.brushDescription,
    required this.skills,
  });

  final PathId pathId;
  final String statName;
  final String basicAttackName;
  final String ultimateName;
  final String ultimateDescription;
  final String brushDescription;
  final List<PathSkillSpec> skills;

  /// Number of class skills unlocked at [masteryLevel] (`0..5`).
  int unlockedSkillCount(int masteryLevel) {
    var count = 0;
    for (final s in skills) {
      if (masteryLevel >= s.unlockLevel) count++;
    }
    return count;
  }
}

/// Authoritative catalog of all 12 Paths (`specs.md §5.5`).
const Map<PathId, PathSpec> kPathCatalog = <PathId, PathSpec>{
  PathId.warrior: PathSpec(
    pathId: PathId.warrior,
    statName: 'Flat Physical Strike',
    basicAttackName: 'Heavy Cleave',
    ultimateName: "Executioner's Weight",
    ultimateDescription: 'Instantly slays any enemy or boss below 18% max HP.',
    brushDescription: 'Broad jagged greatsword across back',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Cleaving Arc',
        description: 'Every 4th hit cleaves for 2.5x Strike damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Iron Discipline',
        description: '+1% total Strike per 5 levels of Warrior Specialty.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Bloodline Rend',
        description: 'Every 8s, slams for 6.0x Strike ignoring 50% boss armor.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Relentless Edge',
        description: 'Critical hits reduce Bloodline Rend cooldown by 1.0s.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Unbroken Stance',
        description: 'Attacks deal +35% bonus damage to enemies below 50% HP.',
      ),
    ],
  ),
  PathId.mage: PathSpec(
    pathId: PathId.mage,
    statName: 'DoT Tick Frequency',
    basicAttackName: 'Ink Burn',
    ultimateName: 'Cataclysmic Resonance',
    ultimateDescription:
        'Amplifies all active DoT damage by +2.5x per second of unbroken '
        'combat (linear ramp 1 + 2.5t, resets on floor change). Grants a '
        '10% base Ink Burn on hit if active Path is non-Mage.',
    brushDescription: 'Three orbital black ink orbs above head',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Soot Ember',
        description: 'Attacks amplify Ink Burn damage by +25%.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Kindle Draft',
        description: '+15% DoT damage per second of combat (up to +75%).',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Ink Vortex',
        description:
            'Every 9s, deals 3.0x Strike and triggers 2 extra DoT ticks.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Lingering Stain',
        description: 'DoT ticks gain +25% bonus crit-scaled damage.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Lampblack Surge',
        description: 'DoT ticks accelerate 50% faster during boss encounters.',
      ),
    ],
  ),
  PathId.rogue: PathSpec(
    pathId: PathId.rogue,
    statName: 'Critical Multiplier',
    basicAttackName: 'Twin Incisions',
    ultimateName: 'Serrated Flurry',
    ultimateDescription:
        'Every 5th hit is a guaranteed critical strike dealing 4.0x normal '
        'crit damage.',
    brushDescription: 'Flowing ragged ink scarf',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Twin Cut',
        description: 'Every 3rd hit strikes twice at 60% Strike each.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Razor Edge',
        description: '+5% Crit Chance against enemies above 70% HP.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Shadow Step',
        description:
            'Every 7s, delivers a guaranteed crit dash for 3.5x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Bleed the Margin',
        description: 'Critical hits grant +20% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Phantom Tempo',
        description: 'Every 10th hit triggers an immediate extra basic attack.',
      ),
    ],
  ),
  PathId.scribe: PathSpec(
    pathId: PathId.scribe,
    statName: 'Boss Armor Shred',
    basicAttackName: 'Carved Runes',
    ultimateName: 'Palimpsest Scrape',
    ultimateDescription:
        'Reduces boss maximum HP by a flat 25% at encounter start.',
    brushDescription: 'Long calligraphy brush with ink drips',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Marginalia Mark',
        description: 'Branded enemies take +10% increased damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Redaction',
        description: 'Ignores an extra 10% boss armor on all attacks.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Sealed Verdict',
        description: 'Every 10s, stamps for 5.0x Strike (double vs. bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Cross-Reference',
        description: '+12% total DPS per equipped Discipline Ultimate.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Final Draft',
        description:
            'Bosses take +25% damage during the final 10s of the timer.',
      ),
    ],
  ),
  PathId.cook: PathSpec(
    pathId: PathId.cook,
    statName: 'Attack Cadence Ramp',
    basicAttackName: 'Rhythm Strikes',
    ultimateName: 'Rush Hour Surge',
    ultimateDescription:
        'Grants +75% attack speed for the first 12.0s of every boss encounter.',
    brushDescription: 'Cross-hatched apron & notched cleaver',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Brine Seasoning',
        description: 'Up to +30% Strike scaling with active cadence stacks.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Rolling Boil',
        description: 'Starts each floor with 25% ramp stacks pre-heated.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Cleaver Chop',
        description: 'Every 6s, performs 4 rapid chops at 1.2x Strike each.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'High Flame',
        description: 'Above +100% APS ramp, every hit deals +20% bonus damage.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: "Master's Tempo",
        description: 'Raises Attack Cadence Ramp cap from +200% to +300%.',
      ),
    ],
  ),
  PathId.blacksmith: PathSpec(
    pathId: PathId.blacksmith,
    statName: 'Material Extraction',
    basicAttackName: 'Concussive Strike',
    ultimateName: 'Masterwork Alloy',
    ultimateDescription:
        'Reduces all material upgrade costs across all Paths by 20% and '
        'grants +35% global material drops.',
    brushDescription: 'Heavy horned iron pauldrons',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Anvil Ring',
        description: 'Every 5th hit deals 2.2x Strike damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Tempered Gear',
        description: '+10% Strike damage while wearing at least 2 artifacts.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Molten Quench',
        description: 'Every 10s, erupts slag for 4.5x Strike damage.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Slag Recycle',
        description: 'Salvaging or auto-salvaging grants +20% extra Ink Dust.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Forge Heart',
        description:
            '+1% Strike per equipped artifact enhance level (cap +100%).',
      ),
    ],
  ),
  PathId.archer: PathSpec(
    pathId: PathId.archer,
    statName: 'Crit Precision',
    basicAttackName: 'Bamboo Shaft',
    ultimateName: 'Deadeye Zenith',
    ultimateDescription:
        'Grants +15% global Crit Chance; Crit Chance above 100% triggers '
        'Super-Crits dealing 2.0x Crit Multiplier.',
    brushDescription: 'Longbow & quiver across shoulder',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Split Shaft',
        description: 'Every 4th shot fires 2 arrows at 1.4x Strike each.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Drawn Bow',
        description:
            'Crit Chance above 100% converts 1:1 into Super-Crit chance.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Rain of Quills',
        description: 'Every 8s, volleys 5 arrows for 1.5x Strike each.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Pinpoint',
        description: '+50% Crit Multiplier against bosses.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Featherweight',
        description: '+20% base Attack Speed and caps enemy armor at 30%.',
      ),
    ],
  ),
  PathId.monk: PathSpec(
    pathId: PathId.monk,
    statName: 'Echo Strike',
    basicAttackName: 'Palm Strike',
    ultimateName: 'Thousand Palms',
    ultimateDescription: 'Every 10th hit unleashes 3 instant Echo Strikes.',
    brushDescription: 'Floating ink prayer beads',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Palm Echo',
        description: 'Echo Strikes deal full on-hit crit & burn procs.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Centering Breath',
        description: 'Every 6th hit reduces active skill cooldowns by 1.0s.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Cinnabar Bell',
        description: 'Every 9s, rings an ink shockwave for 4.5x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Flowing Chain',
        description: '+10% bonus Echo Strike chance on critical hits.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Still Mind',
        description: '+15% flat Echo Strike chance and +15% Echo damage.',
      ),
    ],
  ),
  PathId.alchemist: PathSpec(
    pathId: PathId.alchemist,
    statName: 'Corrosion Potency',
    basicAttackName: 'Acid Splash',
    ultimateName: 'Volatile Catalyst',
    ultimateDescription:
        'Every 10s, detonates active corrosion and DoTs for 8.0x Strike.',
    brushDescription: 'Ink gourd & rising vapor',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Acid Splash',
        description: 'Hits apply Corrosion, amplifying enemy damage taken.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Caustic Mix',
        description: 'Applies a continuous 15% Strike/s Acid DoT.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Flask Shatter',
        description: 'Every 8s, hurls a volatile flask for 3.5x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Reaction Chain',
        description: '+20% damage against enemies afflicted by Acid or Burn.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: "Philosopher's Ink",
        description: 'Bosses take +25% amplified Corrosion damage.',
      ),
    ],
  ),
  PathId.puppeteer: PathSpec(
    pathId: PathId.puppeteer,
    statName: 'Construct Cadence',
    basicAttackName: 'Thread Lash',
    ultimateName: 'Origami Flock',
    ultimateDescription:
        'Summons 2 permanent ink cranes attacking autonomously at 40% Strike.',
    brushDescription: 'Orbiting origami paper cranes',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Paper Crane',
        description:
            'Maintains 1 ink crane attacking autonomously at 35% Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Silk Tension',
        description: 'Summon attacks scale with your Crit EV.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Origami Swarm',
        description:
            'Every 10s, deploys 3 dive-bombing cranes (2.0x Strike each).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Puppet Strings',
        description: '+20% player Strike damage while cranes are active.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Grand Theater',
        description: 'Adds +1 permanent ink crane and +25% summon damage.',
      ),
    ],
  ),
  PathId.merchant: PathSpec(
    pathId: PathId.merchant,
    statName: 'Appraisal',
    basicAttackName: 'Coin Flick',
    ultimateName: 'Compound Ledger',
    ultimateDescription: 'Grants +15% global DPS per order of magnitude (log10) of stockpiled Gold.',
    brushDescription: 'Abacus & gilded ink cloak',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Coin Toss',
        description: 'Every 5th hit deals 2.5x Strike and +25% Gold gain.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Liquid Assets',
        description: '+2% Strike per 10 total Gold Base Stat upgrade levels.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Abacus Strike',
        description: 'Every 9s, strikes for 4.0x Strike damage.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Rare Appraisal',
        description: '+5% Artifact Drop chance while playing Merchant.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Golden Ratio',
        description: '+50% Gold gain and +25% Boss Damage.',
      ),
    ],
  ),
  PathId.astronomer: PathSpec(
    pathId: PathId.astronomer,
    statName: 'Temporal Drift',
    basicAttackName: 'Astral Ray',
    ultimateName: 'Eclipse Dial',
    ultimateDescription:
        'Slows the 30s boss timer by 20% (37.5s effective) and boosts Skill '
        'proc damage by +25%.',
    brushDescription: 'Spinning celestial ink ring',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Starlight Pulse',
        description: 'Every 5s, drops a star beam for 3.0x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Orbital Sync',
        description: '+20% total Strike from synchronized astral cadence.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Comet Fall',
        description:
            'Every 12s, calls a guaranteed-crit comet for 8.0x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Time Slip',
        description: 'Further reduces class Skill cooldowns by 15%.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Celestial Alignment',
        description: 'Boosts all Skill burst damage by +40%.',
      ),
    ],
  ),
  PathId.musashi: PathSpec(
    pathId: PathId.musashi,
    statName: 'Niten Dual-Cleave',
    basicAttackName: 'Twin Ink Cut',
    ultimateName: 'Book of Five Rings',
    ultimateDescription:
        'Every 5th strike unleashes a 5-slash ink chain dealing 5.0x Strike '
        'that ignores Boss Armor.',
    brushDescription: 'Crossed katana & wakizashi ink strokes',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Void Stance',
        description: '+20% Attack Speed and +15% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Water Cut',
        description: 'Every 4th hit cleaves twice for 2.5x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Fire Timing',
        description: '+35% Crit Multiplier on twin strikes.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Earth Grounding',
        description: '+30% Boss Damage and +15% Armor Penetration.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Undefeated Duelist',
        description: '+40% total Strike and +20% dual-strike chance.',
      ),
    ],
  ),
  PathId.arthur: PathSpec(
    pathId: PathId.arthur,
    statName: 'Sovereign Edge',
    basicAttackName: 'Radiant Cleave',
    ultimateName: 'Excalibur Dawn',
    ultimateDescription:
        'Every 12s fires a golden-ink beam for 12.0x Strike and boosts all '
        'Ultimates by +25% vs Bosses.',
    brushDescription: 'Radiant ink crown & upright greatsword halo',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Knights Oath',
        description: '+25% total Strike against all foes.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Avalon Edge',
        description: '+30% Boss Damage during 30s trials.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Pendragon Surge',
        description: 'Every 8s unleashes a radiant wave for 5.0x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Crown Authority',
        description: '+25% Crit Multiplier and +15% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Once & Future',
        description: '+45% Boss Damage and +25% Global Resonance power.',
      ),
    ],
  ),
  PathId.sunWukong: PathSpec(
    pathId: PathId.sunWukong,
    statName: '72 Clones',
    basicAttackName: 'Ruyi Vault',
    ultimateName: 'Ruyi Jingu Bang',
    ultimateDescription:
        'Every 15s sweeps the arena with the extending ink staff, granting '
        '3.0x Attack Speed for 6.0s.',
    brushDescription: 'Twin pheasant plumes, golden headband & staff',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Somersault Cloud',
        description: '+25% Attack Speed and +10% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Hair Clones',
        description: 'Summons an autonomous ink clone striking at 45% Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Golden Gaze',
        description: '+30% Crit Multiplier and +20% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Havoc in Heaven',
        description: 'Every 6s slams the staff for 6.0x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Great Sage',
        description: '+35% total Strike and +1 extra autonomous clone.',
      ),
    ],
  ),
  PathId.joan: PathSpec(
    pathId: PathId.joan,
    statName: 'Unbroken Standard',
    basicAttackName: 'Standard Thrust',
    ultimateName: 'Orléans Rally',
    ultimateDescription:
        'Plants an ink war-banner at encounter start granting +40% Global DPS '
        'and +20% Crit Chance.',
    brushDescription: 'Flowing ink war-standard & haloed lance',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Steadfast Vow',
        description: '+15% Crit Chance and +20% Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Banner March',
        description: '+20% Attack Speed while banner aura is active.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Sacred Charge',
        description: 'Every 7s pierces the enemy for 5.5x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Maid of Orléans',
        description: '+35% Crit Multiplier and +25% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Undying Flame',
        description: '+40% Global DPS multiplier while active.',
      ),
    ],
  ),
  PathId.nezha: PathSpec(
    pathId: PathId.nezha,
    statName: 'Lotus Flame Cadence',
    basicAttackName: 'Fire-Tipped Spear',
    ultimateName: 'Wind-Fire Wheels',
    ultimateDescription:
        'Blazing Wind-Fire Wheels ignite underfoot, granting +45% Attack Speed '
        'and +35% Global Strike Damage.',
    brushDescription:
        'Twin Wind-Fire Wheels, Fire-Tipped Spear & Red Armillary Sash',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Red Armillary Sash',
        description: '+25% Attack Speed and +15% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Universe Ring',
        description: '+35% Strike Damage and +25% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Samadhi Lotus Spear',
        description: 'Every 6s thrusts the Fire-Tipped Spear for 8.0x Strike ignoring 50% armor.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Three Heads, Six Arms',
        description: '+30% Echo Strike Chance and +40% Crit Multiplier.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Lotus Rebirth',
        description: '+50% Global Strike and +30% Boss Damage while active.',
      ),
    ],
  ),
  PathId.gilgamesh: PathSpec(
    pathId: PathId.gilgamesh,
    statName: 'Treasury Hoard',
    basicAttackName: 'Golden Volley',
    ultimateName: 'Gate of Babylon',
    ultimateDescription:
        'Opens golden ripples behind you, granting +50% Global Strike and '
        '+40% Gold Gain.',
    brushDescription: 'Golden portal halo bristling with ink swords',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Golden Rule',
        description: '+50% Gold Gain and +25% Strike Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Chains of Enkidu',
        description: '+40% Boss Damage against divine & floor bosses.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Enuma Elish',
        description: 'Every 9s unleashes Ea for 9.5x Strike (2x vs Bosses, ignores 50% armor).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'King of Heroes',
        description: '+45% Crit Multiplier and +20% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Treasury of Uruk',
        description: '+55% Global Strike and +25% Echo Strike Chance.',
      ),
    ],
  ),
  PathId.susanoo: PathSpec(
    pathId: PathId.susanoo,
    statName: 'Stormblade Fury',
    basicAttackName: 'Tempest Cleave',
    ultimateName: 'Ame-no-Murakumo',
    ultimateDescription:
        'Calls down an ink thunderstorm granting +45% Global Strike and '
        '+35% Crit Multiplier.',
    brushDescription: 'Crackling stormblade & swirling thunderclouds',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Gale of Izumo',
        description: '+25% Attack Speed and +25% Strike Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Serpent Slayer',
        description: '+40% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Eight-Fold Tempest',
        description: 'Every 7s cleaves for 8.5x guaranteed Crit Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Sea of Storms',
        description: '+45% Crit Multiplier and +20% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Lord of the Squall',
        description: '+50% Global Strike and +20% Attack Speed.',
      ),
    ],
  ),
  PathId.anubis: PathSpec(
    pathId: PathId.anubis,
    statName: 'Underworld Weight',
    basicAttackName: 'Jackal Verdict',
    ultimateName: 'Weighing of the Heart',
    ultimateDescription:
        'Judges every foe with Duat curses, granting +45% Corrosion DoT '
        'amplification and +35% Boss Damage.',
    brushDescription: 'Golden balance scales & obsidian jackal staff',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Feather of Ma’at',
        description: '+20% Crit Chance and +25% Strike Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Sands of Duat',
        description: '+40% Boss Damage and +30% Crit Multiplier.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Verdict of the Scales',
        description:
            'Every 8s deals 8.0x Strike ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Embalmer’s Seal',
        description: '+40% Strike Damage and +15% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Sovereign of the Dead',
        description: '+50% Boss Damage and +40% Crit Multiplier.',
      ),
    ],
  ),
  PathId.athena: PathSpec(
    pathId: PathId.athena,
    statName: 'Tactical Aegis',
    basicAttackName: 'Aegis Thrust',
    ultimateName: 'Wisdom of the Owl',
    ultimateDescription:
        'Exposes every weakness, granting +25% Crit Chance, +30% Boss Damage, '
        'and +20% Global Strike.',
    brushDescription: 'Owl-crested spear & radiant ink Aegis',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Keen Strategy',
        description: '+20% Crit Chance and +20% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Aegis Counter',
        description: '+35% Strike Damage and +30% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Nike’s Lance',
        description:
            'Every 7s pierces for 7.5x guaranteed Crit ignoring 50% armor.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Parthenon Discipline',
        description: '+40% Crit Multiplier and +20% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Goddess of Victory',
        description: '+45% Global Strike and +35% Boss Damage.',
      ),
    ],
  ),
  PathId.cuChulainn: PathSpec(
    pathId: PathId.cuChulainn,
    statName: 'Barbed Pierce',
    basicAttackName: 'Crimson Spear',
    ultimateName: 'Gáe Bulg',
    ultimateDescription:
        'A strike that reverses cause and effect, granting +50% Boss Damage '
        'and +40% Crit Multiplier.',
    brushDescription: 'Barbed crimson spear & Celtic knotwork aura',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Hound of Ulster',
        description: '+25% Attack Speed and +15% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Battle Continuation',
        description: '+35% Strike Damage and +30% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Soaring Spear of Barbed Death',
        description: 'Every 7s deals 9.0x guaranteed Crit ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Warp Spasm',
        description: '+50% Crit Multiplier and +25% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Child of Light',
        description: '+45% Global Strike and +25% Echo Strike Chance.',
      ),
    ],
  ),
  PathId.tesla: PathSpec(
    pathId: PathId.tesla,
    statName: 'Alternating Current',
    basicAttackName: 'Arc Discharge',
    ultimateName: 'Wardenclyffe Resonance',
    ultimateDescription:
        'Overcharges every attack with high-voltage arcs, granting +35% Attack Speed '
        'and +40% Global Strike.',
    brushDescription: 'Twin copper Tesla coils arcing with ink lightning',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Polyphase Flow',
        description: '+30% Attack Speed and +15% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Resonant Frequency',
        description: '+35% Strike Damage and +20% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Death Ray Discharge',
        description:
            'Every 7s fires an 8.0x guaranteed Crit beam ignoring 50% armor.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'High-Voltage Surge',
        description: '+45% Crit Multiplier and +25% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Master of Lightning',
        description: '+50% Global Strike and +25% Attack Speed.',
      ),
    ],
  ),
  PathId.daVinci: PathSpec(
    pathId: PathId.daVinci,
    statName: 'Polymath Genius',
    basicAttackName: 'Vitruvian Stroke',
    ultimateName: 'Codex Automaton',
    ultimateDescription:
        'Deploys clockwork ink contraptions granting +35% Global Strike, '
        '+35% Gold Gain, and +30% Material Drop.',
    brushDescription: 'Vitruvian ink circle & mechanical glider wings',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Golden Ratio',
        description: '+20% Crit Chance and +30% Gold Gain.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Anatomical Precision',
        description: '+35% Strike Damage and +30% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Ornithopter Barrage',
        description:
            'Every 8s unleashes mechanical ink volleys for 7.5x Strike.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Renaissance Polymath',
        description: '+40% Crit Multiplier and +30% Material Drop.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Universal Blueprint',
        description: '+50% Global Strike and +25% Attack Speed.',
      ),
    ],
  ),
  PathId.simoHayha: PathSpec(
    pathId: PathId.simoHayha,
    statName: 'White Death Precision',
    basicAttackName: 'Iron-Sight Shot',
    ultimateName: 'Winter Marksman',
    ultimateDescription:
        'Unerring frost-ink sniping granting +30% Crit Chance and '
        '+60% Crit Multiplier.',
    brushDescription: 'Snow-white ink cloak & iron-sight rifle silhouette',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Snow in the Mouth',
        description: '+25% Crit Chance and +25% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Iron Sights Only',
        description: '+50% Crit Multiplier and +25% Strike Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: '505th Round',
        description: 'Every 8s fires a 10.0x guaranteed Crit headshot ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Sub-Zero Calm',
        description: '+45% Boss Damage and +20% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'The White Death',
        description: '+65% Crit Multiplier and +45% Strike Damage.',
      ),
    ],
  ),
  PathId.bruceLee: PathSpec(
    pathId: PathId.bruceLee,
    statName: 'Water-Flow Speed',
    basicAttackName: 'One-Inch Punch',
    ultimateName: 'Be Water, My Friend',
    ultimateDescription:
        'Formless martial mastery granting +55% Attack Speed and '
        '+25% Echo Strike Chance.',
    brushDescription: 'Flowing water-ink aura & twin nunchaku arcs',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Intercepting Fist',
        description: '+35% Attack Speed and +15% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'No-Telegraph Strike',
        description: '+30% Echo Strike Chance and +25% Strike Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'One-Inch Shockwave',
        description: 'Every 5.5s delivers a 7.0x guaranteed Crit shockwave ignoring 50% armor.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Enter the Dragon',
        description: '+45% Crit Multiplier and +30% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Way of the Dragon',
        description: '+45% Global Strike and +25% Echo Strike Chance.',
      ),
    ],
  ),
  PathId.huaMulan: PathSpec(
    pathId: PathId.huaMulan,
    statName: 'Vanguard Discipline',
    basicAttackName: 'Magnolia Jian',
    ultimateName: 'Northern Frontier Charge',
    ultimateDescription:
        'Leads the charge with unyielding resolve, granting +40% Global Strike, '
        '+25% Attack Speed, and +25% Boss Damage.',
    brushDescription: 'Tasseled crimson jian & fluttering magnolia petals',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Swift Jian',
        description: '+25% Attack Speed and +25% Strike Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Twelve Years at War',
        description: '+35% Boss Damage and +15% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Magnolia Crescent',
        description:
            'Every 6.5s slashes for 7.5x guaranteed Crit (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'General’s Poise',
        description: '+40% Crit Multiplier and +25% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Ballad of Mulan',
        description: '+50% Global Strike and +30% Boss Damage.',
      ),
    ],
  ),
  PathId.genghisKhan: PathSpec(
    pathId: PathId.genghisKhan,
    statName: 'Steppe Conquest',
    basicAttackName: 'Composite Volley',
    ultimateName: 'Eternal Blue Sky',
    ultimateDescription:
        'Commands the unstoppable horde, granting +45% Global Strike, '
        '+35% Boss Damage, and +30% Gold Gain.',
    brushDescription: 'Nine-yak-tail tug banner & composite steppe bow',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Parthian Shot',
        description: '+25% Attack Speed and +20% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Tumen Formation',
        description: '+35% Strike Damage and +35% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Sky-Darkening Volley',
        description: 'Every 7s rains arrows for 8.5x Strike (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Conqueror’s Tribute',
        description: '+45% Gold Gain and +40% Crit Multiplier.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Great Khan',
        description: '+55% Global Strike and +25% Attack Speed.',
      ),
    ],
  ),
  PathId.mahoraga: PathSpec(
    pathId: PathId.mahoraga,
    statName: 'Eight-Handled Adaptation',
    basicAttackName: 'Sword of Extermination',
    ultimateName: 'Wheel of Adaptation',
    ultimateDescription:
        'Each turn of the Eight-Handled Wheel adapts to all defenses, granting '
        '+55% Global Strike, +40% Boss Damage, and heavy armor penetration.',
    brushDescription:
        'Floating golden Eight-Handled Dharma Wheel & Sword of Extermination',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'First Turn of the Wheel',
        description: '+30% Strike Damage and +25% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Positive Energy Blade',
        description: '+45% Boss Damage and +20% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Adapted Dismantle',
        description: 'Every 6.5s adapts and strikes for 9.5x Strike ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Any and All Phenomena',
        description: '+50% Crit Multiplier and +30% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Divine General',
        description: '+65% Global Strike and +45% Boss Damage.',
      ),
    ],
  ),
  PathId.sukuna: PathSpec(
    pathId: PathId.sukuna,
    statName: 'King of Curses',
    basicAttackName: 'Dismantle',
    ultimateName: 'Malevolent Shrine',
    ultimateDescription:
        'Unleashes an open-barrier domain of relentless Cleave & Dismantle, '
        'granting +60% Global Strike and +55% Crit Multiplier.',
    brushDescription: 'Crimson cursed shrine Torii & crisscrossing slash arcs',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Cleave & Dismantle',
        description: '+35% Strike Damage and +30% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Divine Flame: Fuga',
        description: '+45% Boss Damage and +25% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'World-Cutting Slash',
        description: 'Every 7s bisects space for 11.0x guaranteed Crit ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Four Arms, Two Mouths',
        description: '+35% Echo Strike Chance and +55% Crit Multiplier.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Disgraced One',
        description: '+70% Global Strike and +45% Boss Damage.',
      ),
    ],
  ),
  PathId.gojo: PathSpec(
    pathId: PathId.gojo,
    statName: 'Six Eyes Limitless',
    basicAttackName: 'Lapse: Blue',
    ultimateName: 'Unlimited Void',
    ultimateDescription:
        'Overwhelms foes with infinite information, granting +30% Crit Chance, '
        '+60% Crit Multiplier, and +50% Global Strike.',
    brushDescription:
        'Orbiting Blue & Red singularities converging into Hollow Purple',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Six Eyes Clarity',
        description: '+25% Crit Chance and +25% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Cursed Technique Reversal: Red',
        description: '+40% Strike Damage and +40% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Hollow Technique: Purple',
        description: 'Every 8s erases the target for 12.0x guaranteed Crit ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'The Honored One',
        description: '+60% Crit Multiplier and +25% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Throughout Heaven and Earth',
        description: '+65% Global Strike and +35% Boss Damage.',
      ),
    ],
  ),
  PathId.nanami: PathSpec(
    pathId: PathId.nanami,
    statName: 'Ratio Technique 7:3',
    basicAttackName: 'Blunt Cleaver',
    ultimateName: 'Overtime Binding Vow',
    ultimateDescription:
        'Clocking into Overtime unleashes restricted power, granting +35% Crit Chance, '
        '+55% Crit Multiplier, and +40% Boss Damage.',
    brushDescription: 'Bandaged blunt cleaver & glowing 7:3 ratio divider line',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: '7:3 Weak Point',
        description: '+30% Crit Chance and +30% Crit Multiplier.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Collapse',
        description: '+35% Strike Damage and +35% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Ratio: Black Flash',
        description:
            'Every 6.5s lands a 9.0x guaranteed Crit ignoring 50% armor.',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Overtime Surge',
        description: '+55% Crit Multiplier and +25% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Grade 1 Sorcerer',
        description: '+50% Global Strike and +40% Boss Damage.',
      ),
    ],
  ),
  PathId.frieren: PathSpec(
    pathId: PathId.frieren,
    statName: 'Millennium Mana',
    basicAttackName: 'Zoltraak',
    ultimateName: 'The Height of Magic',
    ultimateDescription:
        'Releases a millennium of suppressed mana, granting +60% Global Strike '
        'and +50% Boss Damage.',
    brushDescription: 'Crimson-gemmed mage staff & concentric Zoltraak sigils',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Ordinary Offensive Magic',
        description: '+30% Strike Damage and +25% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Mana Suppression',
        description: '+25% Crit Chance and +45% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Zoltraak Barrage',
        description: 'Every 7s fires soul-tracking beams for 10.0x Strike ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Spell to Make Flowers Bloom',
        description: '+50% Crit Multiplier and +30% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Frieren the Slayer',
        description: '+65% Global Strike and +45% Boss Damage.',
      ),
    ],
  ),
  PathId.stark: PathSpec(
    pathId: PathId.stark,
    statName: 'Eisen’s Strength',
    basicAttackName: 'Heavy Greataxe',
    ultimateName: 'Lightning Strike',
    ultimateDescription:
        'Brings down an earth-cleaving greataxe blow granting +60% Global Strike '
        'and +45% Boss Damage.',
    brushDescription: 'Scarlet-edged greataxe & jagged cleave shockwave',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Dragon-Slayer Swing',
        description: '+35% Strike Damage and +35% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'Vanguard Grit',
        description: '+20% Crit Chance and +35% Crit Multiplier.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Lightning Strike Cleave',
        description: 'Every 7s slams the greataxe for 10.5x Strike ignoring 50% armor (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Cliff-Carving Practice',
        description: '+45% Strike Damage and +20% Attack Speed.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'True Vanguard',
        description: '+60% Global Strike and +45% Boss Damage.',
      ),
    ],
  ),
  PathId.himmel: PathSpec(
    pathId: PathId.himmel,
    statName: 'Hero’s Inspiration',
    basicAttackName: 'Hero’s Slash',
    ultimateName: 'Replica of the Hero’s Sword',
    ultimateDescription:
        'A true hero needs no chosen blade — grants +45% Attack Speed, '
        '+45% Global Strike, and +35% Boss Damage.',
    brushDescription:
        'Gleaming hero’s longsword & drifting blue moonweed petals',
    skills: <PathSkillSpec>[
      PathSkillSpec(
        unlockLevel: 20,
        name: 'Blinding Hero’s Step',
        description: '+35% Attack Speed and +20% Crit Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 40,
        name: 'What Himmel Would Do',
        description: '+35% Strike Damage and +35% Boss Damage.',
      ),
      PathSkillSpec(
        unlockLevel: 60,
        name: 'Ten-Year Journey Slash',
        description:
            'Every 6s unleashes a 9.0x guaranteed Crit flurry (2x vs Bosses).',
      ),
      PathSkillSpec(
        unlockLevel: 80,
        name: 'Hero’s Party Bond',
        description: '+45% Crit Multiplier and +30% Echo Strike Chance.',
      ),
      PathSkillSpec(
        unlockLevel: 100,
        name: 'Hero Himmel',
        description: '+55% Global Strike and +40% Boss Damage.',
      ),
    ],
  ),
};
