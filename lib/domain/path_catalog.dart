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
};
