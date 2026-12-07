import 'bignum.dart';

/// Passive doctrine granted by the Scribe's inscribed vermilion Hanko seal.
class HankoDoctrine {
  const HankoDoctrine({
    required this.radical,
    required this.name,
    required this.summary,
    this.apsBonus = 0.0,
    this.strikePercentBonus = 0.0,
    this.critChanceBonus = 0.0,
    this.critMultBonus = 0.0,
    this.bossDamageBonus = 0.0,
    this.materialDropBonus = 0.0,
    this.goldBonus = 0.0,
    this.salvageBonus = 0.0,
    this.artifactDropBonus = 0.0,
    this.armorShredBonus = 0.0,
    this.trialDamageBonus = 0.0,
  });

  final String radical;
  final String name;
  final String summary;
  final double apsBonus;
  final double strikePercentBonus;
  final double critChanceBonus;
  final double critMultBonus;
  final double bossDamageBonus;
  final double materialDropBonus;
  final double goldBonus;
  final double salvageBonus;
  final double artifactDropBonus;
  final double armorShredBonus;
  final double trialDamageBonus;
}

/// Curated sumi-e radicals available as presets in the Scribe Profile.
const List<HankoDoctrine> kPresetHankoDoctrines = <HankoDoctrine>[
  HankoDoctrine(
    radical: '一',
    name: 'Unity (Ichi)',
    summary: '+6% Salvage Ink Dust · +8% Grand Trial Damage',
    salvageBonus: 0.06,
    trialDamageBonus: 0.08,
  ),
  HankoDoctrine(
    radical: '刃',
    name: 'Blade (Ha)',
    summary: '+12% Strike Damage · +6% Boss Damage',
    strikePercentBonus: 0.12,
    bossDamageBonus: 0.06,
  ),
  HankoDoctrine(
    radical: '墨',
    name: 'Sumi Ink (Sumi)',
    summary: '+18% Salvage Ink Dust · +10% Material Drop',
    salvageBonus: 0.18,
    materialDropBonus: 0.10,
  ),
  HankoDoctrine(
    radical: '火',
    name: 'Ember (Hi)',
    summary: '+15% Crit Multiplier · +4% Crit Chance',
    critMultBonus: 0.15,
    critChanceBonus: 0.04,
  ),
  HankoDoctrine(
    radical: '風',
    name: 'Gale (Kaze)',
    summary: '+9% Attack Cadence (APS)',
    apsBonus: 0.09,
  ),
  HankoDoctrine(
    radical: '金',
    name: 'Forge Gold (Kin)',
    summary: '+20% Gold Gain · +10% Salvage Yield',
    goldBonus: 0.20,
    salvageBonus: 0.10,
  ),
  HankoDoctrine(
    radical: '印',
    name: 'Grand Seal (In)',
    summary: '+25% Grand Trial Damage',
    trialDamageBonus: 0.25,
  ),
  HankoDoctrine(
    radical: '無',
    name: 'Void (Mu)',
    summary: '+10% Armor Shred · +8% Boss Damage',
    armorShredBonus: 0.10,
    bossDamageBonus: 0.08,
  ),
  HankoDoctrine(
    radical: '龍',
    name: 'Dragon (Ryū)',
    summary: '+8% Crit Chance · +10% Strike Damage',
    critChanceBonus: 0.08,
    strikePercentBonus: 0.10,
  ),
  HankoDoctrine(
    radical: '天',
    name: 'Heaven (Ten)',
    summary: '+12% Artifact Drop Chance · +10% Material Drop',
    artifactDropBonus: 0.12,
    materialDropBonus: 0.10,
  ),
];

/// Resolves the doctrine for any [radical] (preset or player-inscribed custom character).
HankoDoctrine hankoDoctrineFor(String radical) {
  final trimmed = radical.trim();
  for (final preset in kPresetHankoDoctrines) {
    if (preset.radical == trimmed) return preset;
  }
  final rune = trimmed.isEmpty
      ? '一'
      : trimmed.runes.take(1).map(String.fromCharCode).join();
  return HankoDoctrine(
    radical: rune,
    name: 'Personal Seal',
    summary: '+4% Tick Cadence · +10% Salvage Yield · +6% Material Drop',
    apsBonus: 0.04,
    salvageBonus: 0.10,
    materialDropBonus: 0.06,
  );
}

/// Sanitizes a player-entered Hanko radical to a single visible character.
String sanitizeHankoRadical(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '一';
  final first = trimmed.runes.first;
  return String.fromCharCode(first);
}

/// Sanitizes a player-entered Scribe username to 1..24 characters.
String sanitizeScribeUsername(String raw) {
  final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (collapsed.isEmpty) return 'Scribe';
  if (collapsed.length > 24) return collapsed.substring(0, 24).trim();
  return collapsed;
}

/// Catalog entry for an offline Scribe milestone title.
class ScribeTitleSpec {
  const ScribeTitleSpec({
    required this.titleKey,
    required this.displayTitle,
    required this.unlockRequirement,
    this.unlockedByDefault = false,
  });

  final String titleKey;
  final String displayTitle;
  final String unlockRequirement;
  final bool unlockedByDefault;
}

const List<ScribeTitleSpec> kScribeTitleCatalog = <ScribeTitleSpec>[
  ScribeTitleSpec(
    titleKey: 'title_spotless',
    displayTitle: 'The Spotless',
    unlockRequirement: 'Granted to every newly inscribed Scribe.',
    unlockedByDefault: true,
  ),
  ScribeTitleSpec(
    titleKey: 'title_floor_50',
    displayTitle: 'Ink Initiate',
    unlockRequirement: 'Reach Floor 50.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_floor_80',
    displayTitle: 'Threshold Breaker',
    unlockRequirement: 'Reach Floor 80.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_floor_100',
    displayTitle: 'Centurion of Parchment',
    unlockRequirement: 'Reach Floor 100.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_floor_200',
    displayTitle: 'Endless Scroll',
    unlockRequirement: 'Reach Floor 200.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_master_1',
    displayTitle: 'First Seal',
    unlockRequirement: 'Master your first Path (Lv. 100).',
  ),
  ScribeTitleSpec(
    titleKey: 'title_master_6',
    displayTitle: 'Sixfold Scribe',
    unlockRequirement: 'Master 6 Paths.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_master_12',
    displayTitle: 'Grand Calligrapher',
    unlockRequirement: 'Master 12 Paths.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_mythic',
    displayTitle: 'Mythic Inkweaver',
    unlockRequirement: 'Unlock any Mythic Path.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_c6',
    displayTitle: 'Imprint Sovereign',
    unlockRequirement: 'Reach Imprint I6 on any Path.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_trial_ash',
    displayTitle: 'Ashen Scholar',
    unlockRequirement: 'Clear Tier I+ in Slate of Ash Grand Trial.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_trial_golem',
    displayTitle: 'Monolith Breaker',
    unlockRequirement: 'Clear Tier I+ in Carved Golem Grand Trial.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_trial_page',
    displayTitle: 'Page Turner',
    unlockRequirement: 'Clear Tier I+ in Fluttering Page Grand Trial.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_trial_vortex',
    displayTitle: 'Vortex Weaver',
    unlockRequirement: 'Clear Tier I+ in Inkwell Vortex Grand Trial.',
  ),
  ScribeTitleSpec(
    titleKey: 'title_trial_master',
    displayTitle: 'Unbound Archivist',
    unlockRequirement: 'Reach Tier V+ in all Grand Trials.',
  ),
];

/// Persisted state of a single milestone title.
class ScribeTitleState {
  const ScribeTitleState({
    required this.titleKey,
    required this.displayTitle,
    required this.isUnlocked,
    this.unlockedAt,
  });

  final String titleKey;
  final String displayTitle;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  ScribeTitleState copyWith({bool? isUnlocked, DateTime? unlockedAt}) {
    return ScribeTitleState(
      titleKey: titleKey,
      displayTitle: displayTitle,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}

/// Immutable offline-first Scribe identity state.
class ScribeProfileState {
  const ScribeProfileState({
    this.username = 'Scribe',
    this.activeTitle = 'The Spotless',
    this.hankoRadical = '一',
    this.peakDps = BigNum.zero,
    this.titles = const <String, ScribeTitleState>{},
  });

  factory ScribeProfileState.initial() {
    return ScribeProfileState(
      titles: <String, ScribeTitleState>{
        for (final spec in kScribeTitleCatalog)
          spec.titleKey: ScribeTitleState(
            titleKey: spec.titleKey,
            displayTitle: spec.displayTitle,
            isUnlocked: spec.unlockedByDefault,
          ),
      },
    );
  }

  final String username;
  final String activeTitle;
  final String hankoRadical;
  final BigNum peakDps;
  final Map<String, ScribeTitleState> titles;

  HankoDoctrine get doctrine => hankoDoctrineFor(hankoRadical);

  bool get hasCustomUsername =>
      username.trim().isNotEmpty && username.trim() != 'Scribe';

  String get characterLevelLabel =>
      hasCustomUsername ? username.trim() : 'CHAR';

  int get unlockedTitleCount => titles.values.where((t) => t.isUnlocked).length;

  ScribeProfileState copyWith({
    String? username,
    String? activeTitle,
    String? hankoRadical,
    BigNum? peakDps,
    Map<String, ScribeTitleState>? titles,
  }) {
    return ScribeProfileState(
      username: username ?? this.username,
      activeTitle: activeTitle ?? this.activeTitle,
      hankoRadical: hankoRadical ?? this.hankoRadical,
      peakDps: peakDps ?? this.peakDps,
      titles: titles ?? this.titles,
    );
  }
}
