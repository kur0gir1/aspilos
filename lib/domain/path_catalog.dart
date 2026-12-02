import 'path_id.dart';

/// Static specification metadata for one of the 6 launch Paths (`specs.md §5.5`).
class PathSpec {
  const PathSpec({
    required this.pathId,
    required this.statName,
    required this.basicAttackName,
    required this.ultimateName,
    required this.ultimateDescription,
    required this.brushDescription,
  });

  final PathId pathId;
  final String statName;
  final String basicAttackName;
  final String ultimateName;
  final String ultimateDescription;
  final String brushDescription;
}

/// Authoritative catalog of all 6 launch Paths (`specs.md §5.5`).
const Map<PathId, PathSpec> kPathCatalog = <PathId, PathSpec>{
  PathId.warrior: PathSpec(
    pathId: PathId.warrior,
    statName: 'Flat Physical Strike',
    basicAttackName: 'Heavy Cleave',
    ultimateName: "Executioner's Weight",
    ultimateDescription: 'Instantly slays any enemy or boss below 18% max HP.',
    brushDescription: 'Broad jagged greatsword across back',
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
  ),
  PathId.scribe: PathSpec(
    pathId: PathId.scribe,
    statName: 'Boss Armor Shred',
    basicAttackName: 'Carved Runes',
    ultimateName: 'Palimpsest Scrape',
    ultimateDescription:
        'Reduces boss maximum HP by a flat 25% at encounter start.',
    brushDescription: 'Long calligraphy brush with ink drips',
  ),
  PathId.cook: PathSpec(
    pathId: PathId.cook,
    statName: 'Attack Cadence Ramp',
    basicAttackName: 'Rhythm Strikes',
    ultimateName: 'Rush Hour Surge',
    ultimateDescription:
        'Grants +75% attack speed for the first 12.0s of every boss encounter.',
    brushDescription: 'Cross-hatched apron & notched cleaver',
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
  ),
};
