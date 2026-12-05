// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayerProfilesTable extends PlayerProfiles
    with TableInfo<$PlayerProfilesTable, PlayerProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _currentFloorMeta = const VerificationMeta(
    'currentFloor',
  );
  @override
  late final GeneratedColumn<int> currentFloor = GeneratedColumn<int>(
    'current_floor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _highestFloorMeta = const VerificationMeta(
    'highestFloor',
  );
  @override
  late final GeneratedColumn<int> highestFloor = GeneratedColumn<int>(
    'highest_floor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _floorKillsMeta = const VerificationMeta(
    'floorKills',
  );
  @override
  late final GeneratedColumn<int> floorKills = GeneratedColumn<int>(
    'floor_kills',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _autoAdvanceMeta = const VerificationMeta(
    'autoAdvance',
  );
  @override
  late final GeneratedColumn<bool> autoAdvance = GeneratedColumn<bool>(
    'auto_advance',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_advance" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _activePathIdMeta = const VerificationMeta(
    'activePathId',
  );
  @override
  late final GeneratedColumn<String> activePathId = GeneratedColumn<String>(
    'active_path_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('warrior'),
  );
  static const VerificationMeta _lastEpochMsMeta = const VerificationMeta(
    'lastEpochMs',
  );
  @override
  late final GeneratedColumn<int> lastEpochMs = GeneratedColumn<int>(
    'last_epoch_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dpsCachedMantissaMeta = const VerificationMeta(
    'dpsCachedMantissa',
  );
  @override
  late final GeneratedColumn<double> dpsCachedMantissa =
      GeneratedColumn<double>(
        'dps_cached_mantissa',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _dpsCachedExponentMeta = const VerificationMeta(
    'dpsCachedExponent',
  );
  @override
  late final GeneratedColumn<int> dpsCachedExponent = GeneratedColumn<int>(
    'dps_cached_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expPerSecMantissaMeta = const VerificationMeta(
    'expPerSecMantissa',
  );
  @override
  late final GeneratedColumn<double> expPerSecMantissa =
      GeneratedColumn<double>(
        'exp_per_sec_mantissa',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _expPerSecExponentMeta = const VerificationMeta(
    'expPerSecExponent',
  );
  @override
  late final GeneratedColumn<int> expPerSecExponent = GeneratedColumn<int>(
    'exp_per_sec_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgKillSecondsMeta = const VerificationMeta(
    'avgKillSeconds',
  );
  @override
  late final GeneratedColumn<double> avgKillSeconds = GeneratedColumn<double>(
    'avg_kill_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.0),
  );
  static const VerificationMeta _reduceFlashMeta = const VerificationMeta(
    'reduceFlash',
  );
  @override
  late final GeneratedColumn<bool> reduceFlash = GeneratedColumn<bool>(
    'reduce_flash',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reduce_flash" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hapticsEnabledMeta = const VerificationMeta(
    'hapticsEnabled',
  );
  @override
  late final GeneratedColumn<bool> hapticsEnabled = GeneratedColumn<bool>(
    'haptics_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("haptics_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('light'),
  );
  static const VerificationMeta _goldMantissaMeta = const VerificationMeta(
    'goldMantissa',
  );
  @override
  late final GeneratedColumn<double> goldMantissa = GeneratedColumn<double>(
    'gold_mantissa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _goldExponentMeta = const VerificationMeta(
    'goldExponent',
  );
  @override
  late final GeneratedColumn<int> goldExponent = GeneratedColumn<int>(
    'gold_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _inkDustMantissaMeta = const VerificationMeta(
    'inkDustMantissa',
  );
  @override
  late final GeneratedColumn<double> inkDustMantissa = GeneratedColumn<double>(
    'ink_dust_mantissa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _inkDustExponentMeta = const VerificationMeta(
    'inkDustExponent',
  );
  @override
  late final GeneratedColumn<int> inkDustExponent = GeneratedColumn<int>(
    'ink_dust_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bossSealsMeta = const VerificationMeta(
    'bossSeals',
  );
  @override
  late final GeneratedColumn<int> bossSeals = GeneratedColumn<int>(
    'boss_seals',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reforgeStonesMeta = const VerificationMeta(
    'reforgeStones',
  );
  @override
  late final GeneratedColumn<int> reforgeStones = GeneratedColumn<int>(
    'reforge_stones',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _autoSalvageRarityMeta = const VerificationMeta(
    'autoSalvageRarity',
  );
  @override
  late final GeneratedColumn<int> autoSalvageRarity = GeneratedColumn<int>(
    'auto_salvage_rarity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  static const VerificationMeta _tutorialCompletedMeta = const VerificationMeta(
    'tutorialCompleted',
  );
  @override
  late final GeneratedColumn<bool> tutorialCompleted = GeneratedColumn<bool>(
    'tutorial_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tutorial_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _specialtyBuyModeMeta = const VerificationMeta(
    'specialtyBuyMode',
  );
  @override
  late final GeneratedColumn<String> specialtyBuyMode = GeneratedColumn<String>(
    'specialty_buy_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('x1'),
  );
  static const VerificationMeta _autoUpgradeArtifactsMeta =
      const VerificationMeta('autoUpgradeArtifacts');
  @override
  late final GeneratedColumn<bool> autoUpgradeArtifacts = GeneratedColumn<bool>(
    'auto_upgrade_artifacts',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_upgrade_artifacts" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _characterLevelMeta = const VerificationMeta(
    'characterLevel',
  );
  @override
  late final GeneratedColumn<int> characterLevel = GeneratedColumn<int>(
    'character_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _characterExpMantissaMeta =
      const VerificationMeta('characterExpMantissa');
  @override
  late final GeneratedColumn<double> characterExpMantissa =
      GeneratedColumn<double>(
        'character_exp_mantissa',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _characterExpExponentMeta =
      const VerificationMeta('characterExpExponent');
  @override
  late final GeneratedColumn<int> characterExpExponent = GeneratedColumn<int>(
    'character_exp_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _oracleInkMeta = const VerificationMeta(
    'oracleInk',
  );
  @override
  late final GeneratedColumn<int> oracleInk = GeneratedColumn<int>(
    'oracle_ink',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _relicShardsMeta = const VerificationMeta(
    'relicShards',
  );
  @override
  late final GeneratedColumn<int> relicShards = GeneratedColumn<int>(
    'relic_shards',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _claimedPullMilestonesMaskMeta =
      const VerificationMeta('claimedPullMilestonesMask');
  @override
  late final GeneratedColumn<int> claimedPullMilestonesMask =
      GeneratedColumn<int>(
        'claimed_pull_milestones_mask',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentFloor,
    highestFloor,
    floorKills,
    autoAdvance,
    activePathId,
    lastEpochMs,
    dpsCachedMantissa,
    dpsCachedExponent,
    expPerSecMantissa,
    expPerSecExponent,
    avgKillSeconds,
    reduceFlash,
    hapticsEnabled,
    themeMode,
    goldMantissa,
    goldExponent,
    inkDustMantissa,
    inkDustExponent,
    bossSeals,
    reforgeStones,
    autoSalvageRarity,
    tutorialCompleted,
    specialtyBuyMode,
    autoUpgradeArtifacts,
    characterLevel,
    characterExpMantissa,
    characterExpExponent,
    oracleInk,
    relicShards,
    claimedPullMilestonesMask,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_floor')) {
      context.handle(
        _currentFloorMeta,
        currentFloor.isAcceptableOrUnknown(
          data['current_floor']!,
          _currentFloorMeta,
        ),
      );
    }
    if (data.containsKey('highest_floor')) {
      context.handle(
        _highestFloorMeta,
        highestFloor.isAcceptableOrUnknown(
          data['highest_floor']!,
          _highestFloorMeta,
        ),
      );
    }
    if (data.containsKey('floor_kills')) {
      context.handle(
        _floorKillsMeta,
        floorKills.isAcceptableOrUnknown(data['floor_kills']!, _floorKillsMeta),
      );
    }
    if (data.containsKey('auto_advance')) {
      context.handle(
        _autoAdvanceMeta,
        autoAdvance.isAcceptableOrUnknown(
          data['auto_advance']!,
          _autoAdvanceMeta,
        ),
      );
    }
    if (data.containsKey('active_path_id')) {
      context.handle(
        _activePathIdMeta,
        activePathId.isAcceptableOrUnknown(
          data['active_path_id']!,
          _activePathIdMeta,
        ),
      );
    }
    if (data.containsKey('last_epoch_ms')) {
      context.handle(
        _lastEpochMsMeta,
        lastEpochMs.isAcceptableOrUnknown(
          data['last_epoch_ms']!,
          _lastEpochMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastEpochMsMeta);
    }
    if (data.containsKey('dps_cached_mantissa')) {
      context.handle(
        _dpsCachedMantissaMeta,
        dpsCachedMantissa.isAcceptableOrUnknown(
          data['dps_cached_mantissa']!,
          _dpsCachedMantissaMeta,
        ),
      );
    }
    if (data.containsKey('dps_cached_exponent')) {
      context.handle(
        _dpsCachedExponentMeta,
        dpsCachedExponent.isAcceptableOrUnknown(
          data['dps_cached_exponent']!,
          _dpsCachedExponentMeta,
        ),
      );
    }
    if (data.containsKey('exp_per_sec_mantissa')) {
      context.handle(
        _expPerSecMantissaMeta,
        expPerSecMantissa.isAcceptableOrUnknown(
          data['exp_per_sec_mantissa']!,
          _expPerSecMantissaMeta,
        ),
      );
    }
    if (data.containsKey('exp_per_sec_exponent')) {
      context.handle(
        _expPerSecExponentMeta,
        expPerSecExponent.isAcceptableOrUnknown(
          data['exp_per_sec_exponent']!,
          _expPerSecExponentMeta,
        ),
      );
    }
    if (data.containsKey('avg_kill_seconds')) {
      context.handle(
        _avgKillSecondsMeta,
        avgKillSeconds.isAcceptableOrUnknown(
          data['avg_kill_seconds']!,
          _avgKillSecondsMeta,
        ),
      );
    }
    if (data.containsKey('reduce_flash')) {
      context.handle(
        _reduceFlashMeta,
        reduceFlash.isAcceptableOrUnknown(
          data['reduce_flash']!,
          _reduceFlashMeta,
        ),
      );
    }
    if (data.containsKey('haptics_enabled')) {
      context.handle(
        _hapticsEnabledMeta,
        hapticsEnabled.isAcceptableOrUnknown(
          data['haptics_enabled']!,
          _hapticsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('gold_mantissa')) {
      context.handle(
        _goldMantissaMeta,
        goldMantissa.isAcceptableOrUnknown(
          data['gold_mantissa']!,
          _goldMantissaMeta,
        ),
      );
    }
    if (data.containsKey('gold_exponent')) {
      context.handle(
        _goldExponentMeta,
        goldExponent.isAcceptableOrUnknown(
          data['gold_exponent']!,
          _goldExponentMeta,
        ),
      );
    }
    if (data.containsKey('ink_dust_mantissa')) {
      context.handle(
        _inkDustMantissaMeta,
        inkDustMantissa.isAcceptableOrUnknown(
          data['ink_dust_mantissa']!,
          _inkDustMantissaMeta,
        ),
      );
    }
    if (data.containsKey('ink_dust_exponent')) {
      context.handle(
        _inkDustExponentMeta,
        inkDustExponent.isAcceptableOrUnknown(
          data['ink_dust_exponent']!,
          _inkDustExponentMeta,
        ),
      );
    }
    if (data.containsKey('boss_seals')) {
      context.handle(
        _bossSealsMeta,
        bossSeals.isAcceptableOrUnknown(data['boss_seals']!, _bossSealsMeta),
      );
    }
    if (data.containsKey('reforge_stones')) {
      context.handle(
        _reforgeStonesMeta,
        reforgeStones.isAcceptableOrUnknown(
          data['reforge_stones']!,
          _reforgeStonesMeta,
        ),
      );
    }
    if (data.containsKey('auto_salvage_rarity')) {
      context.handle(
        _autoSalvageRarityMeta,
        autoSalvageRarity.isAcceptableOrUnknown(
          data['auto_salvage_rarity']!,
          _autoSalvageRarityMeta,
        ),
      );
    }
    if (data.containsKey('tutorial_completed')) {
      context.handle(
        _tutorialCompletedMeta,
        tutorialCompleted.isAcceptableOrUnknown(
          data['tutorial_completed']!,
          _tutorialCompletedMeta,
        ),
      );
    }
    if (data.containsKey('specialty_buy_mode')) {
      context.handle(
        _specialtyBuyModeMeta,
        specialtyBuyMode.isAcceptableOrUnknown(
          data['specialty_buy_mode']!,
          _specialtyBuyModeMeta,
        ),
      );
    }
    if (data.containsKey('auto_upgrade_artifacts')) {
      context.handle(
        _autoUpgradeArtifactsMeta,
        autoUpgradeArtifacts.isAcceptableOrUnknown(
          data['auto_upgrade_artifacts']!,
          _autoUpgradeArtifactsMeta,
        ),
      );
    }
    if (data.containsKey('character_level')) {
      context.handle(
        _characterLevelMeta,
        characterLevel.isAcceptableOrUnknown(
          data['character_level']!,
          _characterLevelMeta,
        ),
      );
    }
    if (data.containsKey('character_exp_mantissa')) {
      context.handle(
        _characterExpMantissaMeta,
        characterExpMantissa.isAcceptableOrUnknown(
          data['character_exp_mantissa']!,
          _characterExpMantissaMeta,
        ),
      );
    }
    if (data.containsKey('character_exp_exponent')) {
      context.handle(
        _characterExpExponentMeta,
        characterExpExponent.isAcceptableOrUnknown(
          data['character_exp_exponent']!,
          _characterExpExponentMeta,
        ),
      );
    }
    if (data.containsKey('oracle_ink')) {
      context.handle(
        _oracleInkMeta,
        oracleInk.isAcceptableOrUnknown(data['oracle_ink']!, _oracleInkMeta),
      );
    }
    if (data.containsKey('relic_shards')) {
      context.handle(
        _relicShardsMeta,
        relicShards.isAcceptableOrUnknown(
          data['relic_shards']!,
          _relicShardsMeta,
        ),
      );
    }
    if (data.containsKey('claimed_pull_milestones_mask')) {
      context.handle(
        _claimedPullMilestonesMaskMeta,
        claimedPullMilestonesMask.isAcceptableOrUnknown(
          data['claimed_pull_milestones_mask']!,
          _claimedPullMilestonesMaskMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentFloor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_floor'],
      )!,
      highestFloor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highest_floor'],
      )!,
      floorKills: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}floor_kills'],
      )!,
      autoAdvance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_advance'],
      )!,
      activePathId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_path_id'],
      )!,
      lastEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_epoch_ms'],
      )!,
      dpsCachedMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dps_cached_mantissa'],
      )!,
      dpsCachedExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dps_cached_exponent'],
      )!,
      expPerSecMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exp_per_sec_mantissa'],
      )!,
      expPerSecExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exp_per_sec_exponent'],
      )!,
      avgKillSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_kill_seconds'],
      )!,
      reduceFlash: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduce_flash'],
      )!,
      hapticsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}haptics_enabled'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      goldMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gold_mantissa'],
      )!,
      goldExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gold_exponent'],
      )!,
      inkDustMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ink_dust_mantissa'],
      )!,
      inkDustExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ink_dust_exponent'],
      )!,
      bossSeals: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}boss_seals'],
      )!,
      reforgeStones: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reforge_stones'],
      )!,
      autoSalvageRarity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_salvage_rarity'],
      )!,
      tutorialCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tutorial_completed'],
      )!,
      specialtyBuyMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}specialty_buy_mode'],
      )!,
      autoUpgradeArtifacts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_upgrade_artifacts'],
      )!,
      characterLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}character_level'],
      )!,
      characterExpMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}character_exp_mantissa'],
      )!,
      characterExpExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}character_exp_exponent'],
      )!,
      oracleInk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}oracle_ink'],
      )!,
      relicShards: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relic_shards'],
      )!,
      claimedPullMilestonesMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_pull_milestones_mask'],
      )!,
    );
  }

  @override
  $PlayerProfilesTable createAlias(String alias) {
    return $PlayerProfilesTable(attachedDatabase, alias);
  }
}

class PlayerProfile extends DataClass implements Insertable<PlayerProfile> {
  final int id;
  final int currentFloor;
  final int highestFloor;
  final int floorKills;
  final bool autoAdvance;
  final String activePathId;
  final int lastEpochMs;
  final double dpsCachedMantissa;
  final int dpsCachedExponent;
  final double expPerSecMantissa;
  final int expPerSecExponent;
  final double avgKillSeconds;
  final bool reduceFlash;
  final bool hapticsEnabled;
  final String themeMode;
  final double goldMantissa;
  final int goldExponent;
  final double inkDustMantissa;
  final int inkDustExponent;
  final int bossSeals;
  final int reforgeStones;
  final int autoSalvageRarity;
  final bool tutorialCompleted;
  final String specialtyBuyMode;
  final bool autoUpgradeArtifacts;
  final int characterLevel;
  final double characterExpMantissa;
  final int characterExpExponent;
  final int oracleInk;
  final int relicShards;
  final int claimedPullMilestonesMask;
  const PlayerProfile({
    required this.id,
    required this.currentFloor,
    required this.highestFloor,
    required this.floorKills,
    required this.autoAdvance,
    required this.activePathId,
    required this.lastEpochMs,
    required this.dpsCachedMantissa,
    required this.dpsCachedExponent,
    required this.expPerSecMantissa,
    required this.expPerSecExponent,
    required this.avgKillSeconds,
    required this.reduceFlash,
    required this.hapticsEnabled,
    required this.themeMode,
    required this.goldMantissa,
    required this.goldExponent,
    required this.inkDustMantissa,
    required this.inkDustExponent,
    required this.bossSeals,
    required this.reforgeStones,
    required this.autoSalvageRarity,
    required this.tutorialCompleted,
    required this.specialtyBuyMode,
    required this.autoUpgradeArtifacts,
    required this.characterLevel,
    required this.characterExpMantissa,
    required this.characterExpExponent,
    required this.oracleInk,
    required this.relicShards,
    required this.claimedPullMilestonesMask,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_floor'] = Variable<int>(currentFloor);
    map['highest_floor'] = Variable<int>(highestFloor);
    map['floor_kills'] = Variable<int>(floorKills);
    map['auto_advance'] = Variable<bool>(autoAdvance);
    map['active_path_id'] = Variable<String>(activePathId);
    map['last_epoch_ms'] = Variable<int>(lastEpochMs);
    map['dps_cached_mantissa'] = Variable<double>(dpsCachedMantissa);
    map['dps_cached_exponent'] = Variable<int>(dpsCachedExponent);
    map['exp_per_sec_mantissa'] = Variable<double>(expPerSecMantissa);
    map['exp_per_sec_exponent'] = Variable<int>(expPerSecExponent);
    map['avg_kill_seconds'] = Variable<double>(avgKillSeconds);
    map['reduce_flash'] = Variable<bool>(reduceFlash);
    map['haptics_enabled'] = Variable<bool>(hapticsEnabled);
    map['theme_mode'] = Variable<String>(themeMode);
    map['gold_mantissa'] = Variable<double>(goldMantissa);
    map['gold_exponent'] = Variable<int>(goldExponent);
    map['ink_dust_mantissa'] = Variable<double>(inkDustMantissa);
    map['ink_dust_exponent'] = Variable<int>(inkDustExponent);
    map['boss_seals'] = Variable<int>(bossSeals);
    map['reforge_stones'] = Variable<int>(reforgeStones);
    map['auto_salvage_rarity'] = Variable<int>(autoSalvageRarity);
    map['tutorial_completed'] = Variable<bool>(tutorialCompleted);
    map['specialty_buy_mode'] = Variable<String>(specialtyBuyMode);
    map['auto_upgrade_artifacts'] = Variable<bool>(autoUpgradeArtifacts);
    map['character_level'] = Variable<int>(characterLevel);
    map['character_exp_mantissa'] = Variable<double>(characterExpMantissa);
    map['character_exp_exponent'] = Variable<int>(characterExpExponent);
    map['oracle_ink'] = Variable<int>(oracleInk);
    map['relic_shards'] = Variable<int>(relicShards);
    map['claimed_pull_milestones_mask'] = Variable<int>(
      claimedPullMilestonesMask,
    );
    return map;
  }

  PlayerProfilesCompanion toCompanion(bool nullToAbsent) {
    return PlayerProfilesCompanion(
      id: Value(id),
      currentFloor: Value(currentFloor),
      highestFloor: Value(highestFloor),
      floorKills: Value(floorKills),
      autoAdvance: Value(autoAdvance),
      activePathId: Value(activePathId),
      lastEpochMs: Value(lastEpochMs),
      dpsCachedMantissa: Value(dpsCachedMantissa),
      dpsCachedExponent: Value(dpsCachedExponent),
      expPerSecMantissa: Value(expPerSecMantissa),
      expPerSecExponent: Value(expPerSecExponent),
      avgKillSeconds: Value(avgKillSeconds),
      reduceFlash: Value(reduceFlash),
      hapticsEnabled: Value(hapticsEnabled),
      themeMode: Value(themeMode),
      goldMantissa: Value(goldMantissa),
      goldExponent: Value(goldExponent),
      inkDustMantissa: Value(inkDustMantissa),
      inkDustExponent: Value(inkDustExponent),
      bossSeals: Value(bossSeals),
      reforgeStones: Value(reforgeStones),
      autoSalvageRarity: Value(autoSalvageRarity),
      tutorialCompleted: Value(tutorialCompleted),
      specialtyBuyMode: Value(specialtyBuyMode),
      autoUpgradeArtifacts: Value(autoUpgradeArtifacts),
      characterLevel: Value(characterLevel),
      characterExpMantissa: Value(characterExpMantissa),
      characterExpExponent: Value(characterExpExponent),
      oracleInk: Value(oracleInk),
      relicShards: Value(relicShards),
      claimedPullMilestonesMask: Value(claimedPullMilestonesMask),
    );
  }

  factory PlayerProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerProfile(
      id: serializer.fromJson<int>(json['id']),
      currentFloor: serializer.fromJson<int>(json['currentFloor']),
      highestFloor: serializer.fromJson<int>(json['highestFloor']),
      floorKills: serializer.fromJson<int>(json['floorKills']),
      autoAdvance: serializer.fromJson<bool>(json['autoAdvance']),
      activePathId: serializer.fromJson<String>(json['activePathId']),
      lastEpochMs: serializer.fromJson<int>(json['lastEpochMs']),
      dpsCachedMantissa: serializer.fromJson<double>(json['dpsCachedMantissa']),
      dpsCachedExponent: serializer.fromJson<int>(json['dpsCachedExponent']),
      expPerSecMantissa: serializer.fromJson<double>(json['expPerSecMantissa']),
      expPerSecExponent: serializer.fromJson<int>(json['expPerSecExponent']),
      avgKillSeconds: serializer.fromJson<double>(json['avgKillSeconds']),
      reduceFlash: serializer.fromJson<bool>(json['reduceFlash']),
      hapticsEnabled: serializer.fromJson<bool>(json['hapticsEnabled']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      goldMantissa: serializer.fromJson<double>(json['goldMantissa']),
      goldExponent: serializer.fromJson<int>(json['goldExponent']),
      inkDustMantissa: serializer.fromJson<double>(json['inkDustMantissa']),
      inkDustExponent: serializer.fromJson<int>(json['inkDustExponent']),
      bossSeals: serializer.fromJson<int>(json['bossSeals']),
      reforgeStones: serializer.fromJson<int>(json['reforgeStones']),
      autoSalvageRarity: serializer.fromJson<int>(json['autoSalvageRarity']),
      tutorialCompleted: serializer.fromJson<bool>(json['tutorialCompleted']),
      specialtyBuyMode: serializer.fromJson<String>(json['specialtyBuyMode']),
      autoUpgradeArtifacts: serializer.fromJson<bool>(
        json['autoUpgradeArtifacts'],
      ),
      characterLevel: serializer.fromJson<int>(json['characterLevel']),
      characterExpMantissa: serializer.fromJson<double>(
        json['characterExpMantissa'],
      ),
      characterExpExponent: serializer.fromJson<int>(
        json['characterExpExponent'],
      ),
      oracleInk: serializer.fromJson<int>(json['oracleInk']),
      relicShards: serializer.fromJson<int>(json['relicShards']),
      claimedPullMilestonesMask: serializer.fromJson<int>(
        json['claimedPullMilestonesMask'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentFloor': serializer.toJson<int>(currentFloor),
      'highestFloor': serializer.toJson<int>(highestFloor),
      'floorKills': serializer.toJson<int>(floorKills),
      'autoAdvance': serializer.toJson<bool>(autoAdvance),
      'activePathId': serializer.toJson<String>(activePathId),
      'lastEpochMs': serializer.toJson<int>(lastEpochMs),
      'dpsCachedMantissa': serializer.toJson<double>(dpsCachedMantissa),
      'dpsCachedExponent': serializer.toJson<int>(dpsCachedExponent),
      'expPerSecMantissa': serializer.toJson<double>(expPerSecMantissa),
      'expPerSecExponent': serializer.toJson<int>(expPerSecExponent),
      'avgKillSeconds': serializer.toJson<double>(avgKillSeconds),
      'reduceFlash': serializer.toJson<bool>(reduceFlash),
      'hapticsEnabled': serializer.toJson<bool>(hapticsEnabled),
      'themeMode': serializer.toJson<String>(themeMode),
      'goldMantissa': serializer.toJson<double>(goldMantissa),
      'goldExponent': serializer.toJson<int>(goldExponent),
      'inkDustMantissa': serializer.toJson<double>(inkDustMantissa),
      'inkDustExponent': serializer.toJson<int>(inkDustExponent),
      'bossSeals': serializer.toJson<int>(bossSeals),
      'reforgeStones': serializer.toJson<int>(reforgeStones),
      'autoSalvageRarity': serializer.toJson<int>(autoSalvageRarity),
      'tutorialCompleted': serializer.toJson<bool>(tutorialCompleted),
      'specialtyBuyMode': serializer.toJson<String>(specialtyBuyMode),
      'autoUpgradeArtifacts': serializer.toJson<bool>(autoUpgradeArtifacts),
      'characterLevel': serializer.toJson<int>(characterLevel),
      'characterExpMantissa': serializer.toJson<double>(characterExpMantissa),
      'characterExpExponent': serializer.toJson<int>(characterExpExponent),
      'oracleInk': serializer.toJson<int>(oracleInk),
      'relicShards': serializer.toJson<int>(relicShards),
      'claimedPullMilestonesMask': serializer.toJson<int>(
        claimedPullMilestonesMask,
      ),
    };
  }

  PlayerProfile copyWith({
    int? id,
    int? currentFloor,
    int? highestFloor,
    int? floorKills,
    bool? autoAdvance,
    String? activePathId,
    int? lastEpochMs,
    double? dpsCachedMantissa,
    int? dpsCachedExponent,
    double? expPerSecMantissa,
    int? expPerSecExponent,
    double? avgKillSeconds,
    bool? reduceFlash,
    bool? hapticsEnabled,
    String? themeMode,
    double? goldMantissa,
    int? goldExponent,
    double? inkDustMantissa,
    int? inkDustExponent,
    int? bossSeals,
    int? reforgeStones,
    int? autoSalvageRarity,
    bool? tutorialCompleted,
    String? specialtyBuyMode,
    bool? autoUpgradeArtifacts,
    int? characterLevel,
    double? characterExpMantissa,
    int? characterExpExponent,
    int? oracleInk,
    int? relicShards,
    int? claimedPullMilestonesMask,
  }) => PlayerProfile(
    id: id ?? this.id,
    currentFloor: currentFloor ?? this.currentFloor,
    highestFloor: highestFloor ?? this.highestFloor,
    floorKills: floorKills ?? this.floorKills,
    autoAdvance: autoAdvance ?? this.autoAdvance,
    activePathId: activePathId ?? this.activePathId,
    lastEpochMs: lastEpochMs ?? this.lastEpochMs,
    dpsCachedMantissa: dpsCachedMantissa ?? this.dpsCachedMantissa,
    dpsCachedExponent: dpsCachedExponent ?? this.dpsCachedExponent,
    expPerSecMantissa: expPerSecMantissa ?? this.expPerSecMantissa,
    expPerSecExponent: expPerSecExponent ?? this.expPerSecExponent,
    avgKillSeconds: avgKillSeconds ?? this.avgKillSeconds,
    reduceFlash: reduceFlash ?? this.reduceFlash,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    themeMode: themeMode ?? this.themeMode,
    goldMantissa: goldMantissa ?? this.goldMantissa,
    goldExponent: goldExponent ?? this.goldExponent,
    inkDustMantissa: inkDustMantissa ?? this.inkDustMantissa,
    inkDustExponent: inkDustExponent ?? this.inkDustExponent,
    bossSeals: bossSeals ?? this.bossSeals,
    reforgeStones: reforgeStones ?? this.reforgeStones,
    autoSalvageRarity: autoSalvageRarity ?? this.autoSalvageRarity,
    tutorialCompleted: tutorialCompleted ?? this.tutorialCompleted,
    specialtyBuyMode: specialtyBuyMode ?? this.specialtyBuyMode,
    autoUpgradeArtifacts: autoUpgradeArtifacts ?? this.autoUpgradeArtifacts,
    characterLevel: characterLevel ?? this.characterLevel,
    characterExpMantissa: characterExpMantissa ?? this.characterExpMantissa,
    characterExpExponent: characterExpExponent ?? this.characterExpExponent,
    oracleInk: oracleInk ?? this.oracleInk,
    relicShards: relicShards ?? this.relicShards,
    claimedPullMilestonesMask:
        claimedPullMilestonesMask ?? this.claimedPullMilestonesMask,
  );
  PlayerProfile copyWithCompanion(PlayerProfilesCompanion data) {
    return PlayerProfile(
      id: data.id.present ? data.id.value : this.id,
      currentFloor: data.currentFloor.present
          ? data.currentFloor.value
          : this.currentFloor,
      highestFloor: data.highestFloor.present
          ? data.highestFloor.value
          : this.highestFloor,
      floorKills: data.floorKills.present
          ? data.floorKills.value
          : this.floorKills,
      autoAdvance: data.autoAdvance.present
          ? data.autoAdvance.value
          : this.autoAdvance,
      activePathId: data.activePathId.present
          ? data.activePathId.value
          : this.activePathId,
      lastEpochMs: data.lastEpochMs.present
          ? data.lastEpochMs.value
          : this.lastEpochMs,
      dpsCachedMantissa: data.dpsCachedMantissa.present
          ? data.dpsCachedMantissa.value
          : this.dpsCachedMantissa,
      dpsCachedExponent: data.dpsCachedExponent.present
          ? data.dpsCachedExponent.value
          : this.dpsCachedExponent,
      expPerSecMantissa: data.expPerSecMantissa.present
          ? data.expPerSecMantissa.value
          : this.expPerSecMantissa,
      expPerSecExponent: data.expPerSecExponent.present
          ? data.expPerSecExponent.value
          : this.expPerSecExponent,
      avgKillSeconds: data.avgKillSeconds.present
          ? data.avgKillSeconds.value
          : this.avgKillSeconds,
      reduceFlash: data.reduceFlash.present
          ? data.reduceFlash.value
          : this.reduceFlash,
      hapticsEnabled: data.hapticsEnabled.present
          ? data.hapticsEnabled.value
          : this.hapticsEnabled,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      goldMantissa: data.goldMantissa.present
          ? data.goldMantissa.value
          : this.goldMantissa,
      goldExponent: data.goldExponent.present
          ? data.goldExponent.value
          : this.goldExponent,
      inkDustMantissa: data.inkDustMantissa.present
          ? data.inkDustMantissa.value
          : this.inkDustMantissa,
      inkDustExponent: data.inkDustExponent.present
          ? data.inkDustExponent.value
          : this.inkDustExponent,
      bossSeals: data.bossSeals.present ? data.bossSeals.value : this.bossSeals,
      reforgeStones: data.reforgeStones.present
          ? data.reforgeStones.value
          : this.reforgeStones,
      autoSalvageRarity: data.autoSalvageRarity.present
          ? data.autoSalvageRarity.value
          : this.autoSalvageRarity,
      tutorialCompleted: data.tutorialCompleted.present
          ? data.tutorialCompleted.value
          : this.tutorialCompleted,
      specialtyBuyMode: data.specialtyBuyMode.present
          ? data.specialtyBuyMode.value
          : this.specialtyBuyMode,
      autoUpgradeArtifacts: data.autoUpgradeArtifacts.present
          ? data.autoUpgradeArtifacts.value
          : this.autoUpgradeArtifacts,
      characterLevel: data.characterLevel.present
          ? data.characterLevel.value
          : this.characterLevel,
      characterExpMantissa: data.characterExpMantissa.present
          ? data.characterExpMantissa.value
          : this.characterExpMantissa,
      characterExpExponent: data.characterExpExponent.present
          ? data.characterExpExponent.value
          : this.characterExpExponent,
      oracleInk: data.oracleInk.present ? data.oracleInk.value : this.oracleInk,
      relicShards: data.relicShards.present
          ? data.relicShards.value
          : this.relicShards,
      claimedPullMilestonesMask: data.claimedPullMilestonesMask.present
          ? data.claimedPullMilestonesMask.value
          : this.claimedPullMilestonesMask,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerProfile(')
          ..write('id: $id, ')
          ..write('currentFloor: $currentFloor, ')
          ..write('highestFloor: $highestFloor, ')
          ..write('floorKills: $floorKills, ')
          ..write('autoAdvance: $autoAdvance, ')
          ..write('activePathId: $activePathId, ')
          ..write('lastEpochMs: $lastEpochMs, ')
          ..write('dpsCachedMantissa: $dpsCachedMantissa, ')
          ..write('dpsCachedExponent: $dpsCachedExponent, ')
          ..write('expPerSecMantissa: $expPerSecMantissa, ')
          ..write('expPerSecExponent: $expPerSecExponent, ')
          ..write('avgKillSeconds: $avgKillSeconds, ')
          ..write('reduceFlash: $reduceFlash, ')
          ..write('hapticsEnabled: $hapticsEnabled, ')
          ..write('themeMode: $themeMode, ')
          ..write('goldMantissa: $goldMantissa, ')
          ..write('goldExponent: $goldExponent, ')
          ..write('inkDustMantissa: $inkDustMantissa, ')
          ..write('inkDustExponent: $inkDustExponent, ')
          ..write('bossSeals: $bossSeals, ')
          ..write('reforgeStones: $reforgeStones, ')
          ..write('autoSalvageRarity: $autoSalvageRarity, ')
          ..write('tutorialCompleted: $tutorialCompleted, ')
          ..write('specialtyBuyMode: $specialtyBuyMode, ')
          ..write('autoUpgradeArtifacts: $autoUpgradeArtifacts, ')
          ..write('characterLevel: $characterLevel, ')
          ..write('characterExpMantissa: $characterExpMantissa, ')
          ..write('characterExpExponent: $characterExpExponent, ')
          ..write('oracleInk: $oracleInk, ')
          ..write('relicShards: $relicShards, ')
          ..write('claimedPullMilestonesMask: $claimedPullMilestonesMask')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    currentFloor,
    highestFloor,
    floorKills,
    autoAdvance,
    activePathId,
    lastEpochMs,
    dpsCachedMantissa,
    dpsCachedExponent,
    expPerSecMantissa,
    expPerSecExponent,
    avgKillSeconds,
    reduceFlash,
    hapticsEnabled,
    themeMode,
    goldMantissa,
    goldExponent,
    inkDustMantissa,
    inkDustExponent,
    bossSeals,
    reforgeStones,
    autoSalvageRarity,
    tutorialCompleted,
    specialtyBuyMode,
    autoUpgradeArtifacts,
    characterLevel,
    characterExpMantissa,
    characterExpExponent,
    oracleInk,
    relicShards,
    claimedPullMilestonesMask,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerProfile &&
          other.id == this.id &&
          other.currentFloor == this.currentFloor &&
          other.highestFloor == this.highestFloor &&
          other.floorKills == this.floorKills &&
          other.autoAdvance == this.autoAdvance &&
          other.activePathId == this.activePathId &&
          other.lastEpochMs == this.lastEpochMs &&
          other.dpsCachedMantissa == this.dpsCachedMantissa &&
          other.dpsCachedExponent == this.dpsCachedExponent &&
          other.expPerSecMantissa == this.expPerSecMantissa &&
          other.expPerSecExponent == this.expPerSecExponent &&
          other.avgKillSeconds == this.avgKillSeconds &&
          other.reduceFlash == this.reduceFlash &&
          other.hapticsEnabled == this.hapticsEnabled &&
          other.themeMode == this.themeMode &&
          other.goldMantissa == this.goldMantissa &&
          other.goldExponent == this.goldExponent &&
          other.inkDustMantissa == this.inkDustMantissa &&
          other.inkDustExponent == this.inkDustExponent &&
          other.bossSeals == this.bossSeals &&
          other.reforgeStones == this.reforgeStones &&
          other.autoSalvageRarity == this.autoSalvageRarity &&
          other.tutorialCompleted == this.tutorialCompleted &&
          other.specialtyBuyMode == this.specialtyBuyMode &&
          other.autoUpgradeArtifacts == this.autoUpgradeArtifacts &&
          other.characterLevel == this.characterLevel &&
          other.characterExpMantissa == this.characterExpMantissa &&
          other.characterExpExponent == this.characterExpExponent &&
          other.oracleInk == this.oracleInk &&
          other.relicShards == this.relicShards &&
          other.claimedPullMilestonesMask == this.claimedPullMilestonesMask);
}

class PlayerProfilesCompanion extends UpdateCompanion<PlayerProfile> {
  final Value<int> id;
  final Value<int> currentFloor;
  final Value<int> highestFloor;
  final Value<int> floorKills;
  final Value<bool> autoAdvance;
  final Value<String> activePathId;
  final Value<int> lastEpochMs;
  final Value<double> dpsCachedMantissa;
  final Value<int> dpsCachedExponent;
  final Value<double> expPerSecMantissa;
  final Value<int> expPerSecExponent;
  final Value<double> avgKillSeconds;
  final Value<bool> reduceFlash;
  final Value<bool> hapticsEnabled;
  final Value<String> themeMode;
  final Value<double> goldMantissa;
  final Value<int> goldExponent;
  final Value<double> inkDustMantissa;
  final Value<int> inkDustExponent;
  final Value<int> bossSeals;
  final Value<int> reforgeStones;
  final Value<int> autoSalvageRarity;
  final Value<bool> tutorialCompleted;
  final Value<String> specialtyBuyMode;
  final Value<bool> autoUpgradeArtifacts;
  final Value<int> characterLevel;
  final Value<double> characterExpMantissa;
  final Value<int> characterExpExponent;
  final Value<int> oracleInk;
  final Value<int> relicShards;
  final Value<int> claimedPullMilestonesMask;
  const PlayerProfilesCompanion({
    this.id = const Value.absent(),
    this.currentFloor = const Value.absent(),
    this.highestFloor = const Value.absent(),
    this.floorKills = const Value.absent(),
    this.autoAdvance = const Value.absent(),
    this.activePathId = const Value.absent(),
    this.lastEpochMs = const Value.absent(),
    this.dpsCachedMantissa = const Value.absent(),
    this.dpsCachedExponent = const Value.absent(),
    this.expPerSecMantissa = const Value.absent(),
    this.expPerSecExponent = const Value.absent(),
    this.avgKillSeconds = const Value.absent(),
    this.reduceFlash = const Value.absent(),
    this.hapticsEnabled = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.goldMantissa = const Value.absent(),
    this.goldExponent = const Value.absent(),
    this.inkDustMantissa = const Value.absent(),
    this.inkDustExponent = const Value.absent(),
    this.bossSeals = const Value.absent(),
    this.reforgeStones = const Value.absent(),
    this.autoSalvageRarity = const Value.absent(),
    this.tutorialCompleted = const Value.absent(),
    this.specialtyBuyMode = const Value.absent(),
    this.autoUpgradeArtifacts = const Value.absent(),
    this.characterLevel = const Value.absent(),
    this.characterExpMantissa = const Value.absent(),
    this.characterExpExponent = const Value.absent(),
    this.oracleInk = const Value.absent(),
    this.relicShards = const Value.absent(),
    this.claimedPullMilestonesMask = const Value.absent(),
  });
  PlayerProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.currentFloor = const Value.absent(),
    this.highestFloor = const Value.absent(),
    this.floorKills = const Value.absent(),
    this.autoAdvance = const Value.absent(),
    this.activePathId = const Value.absent(),
    required int lastEpochMs,
    this.dpsCachedMantissa = const Value.absent(),
    this.dpsCachedExponent = const Value.absent(),
    this.expPerSecMantissa = const Value.absent(),
    this.expPerSecExponent = const Value.absent(),
    this.avgKillSeconds = const Value.absent(),
    this.reduceFlash = const Value.absent(),
    this.hapticsEnabled = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.goldMantissa = const Value.absent(),
    this.goldExponent = const Value.absent(),
    this.inkDustMantissa = const Value.absent(),
    this.inkDustExponent = const Value.absent(),
    this.bossSeals = const Value.absent(),
    this.reforgeStones = const Value.absent(),
    this.autoSalvageRarity = const Value.absent(),
    this.tutorialCompleted = const Value.absent(),
    this.specialtyBuyMode = const Value.absent(),
    this.autoUpgradeArtifacts = const Value.absent(),
    this.characterLevel = const Value.absent(),
    this.characterExpMantissa = const Value.absent(),
    this.characterExpExponent = const Value.absent(),
    this.oracleInk = const Value.absent(),
    this.relicShards = const Value.absent(),
    this.claimedPullMilestonesMask = const Value.absent(),
  }) : lastEpochMs = Value(lastEpochMs);
  static Insertable<PlayerProfile> custom({
    Expression<int>? id,
    Expression<int>? currentFloor,
    Expression<int>? highestFloor,
    Expression<int>? floorKills,
    Expression<bool>? autoAdvance,
    Expression<String>? activePathId,
    Expression<int>? lastEpochMs,
    Expression<double>? dpsCachedMantissa,
    Expression<int>? dpsCachedExponent,
    Expression<double>? expPerSecMantissa,
    Expression<int>? expPerSecExponent,
    Expression<double>? avgKillSeconds,
    Expression<bool>? reduceFlash,
    Expression<bool>? hapticsEnabled,
    Expression<String>? themeMode,
    Expression<double>? goldMantissa,
    Expression<int>? goldExponent,
    Expression<double>? inkDustMantissa,
    Expression<int>? inkDustExponent,
    Expression<int>? bossSeals,
    Expression<int>? reforgeStones,
    Expression<int>? autoSalvageRarity,
    Expression<bool>? tutorialCompleted,
    Expression<String>? specialtyBuyMode,
    Expression<bool>? autoUpgradeArtifacts,
    Expression<int>? characterLevel,
    Expression<double>? characterExpMantissa,
    Expression<int>? characterExpExponent,
    Expression<int>? oracleInk,
    Expression<int>? relicShards,
    Expression<int>? claimedPullMilestonesMask,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentFloor != null) 'current_floor': currentFloor,
      if (highestFloor != null) 'highest_floor': highestFloor,
      if (floorKills != null) 'floor_kills': floorKills,
      if (autoAdvance != null) 'auto_advance': autoAdvance,
      if (activePathId != null) 'active_path_id': activePathId,
      if (lastEpochMs != null) 'last_epoch_ms': lastEpochMs,
      if (dpsCachedMantissa != null) 'dps_cached_mantissa': dpsCachedMantissa,
      if (dpsCachedExponent != null) 'dps_cached_exponent': dpsCachedExponent,
      if (expPerSecMantissa != null) 'exp_per_sec_mantissa': expPerSecMantissa,
      if (expPerSecExponent != null) 'exp_per_sec_exponent': expPerSecExponent,
      if (avgKillSeconds != null) 'avg_kill_seconds': avgKillSeconds,
      if (reduceFlash != null) 'reduce_flash': reduceFlash,
      if (hapticsEnabled != null) 'haptics_enabled': hapticsEnabled,
      if (themeMode != null) 'theme_mode': themeMode,
      if (goldMantissa != null) 'gold_mantissa': goldMantissa,
      if (goldExponent != null) 'gold_exponent': goldExponent,
      if (inkDustMantissa != null) 'ink_dust_mantissa': inkDustMantissa,
      if (inkDustExponent != null) 'ink_dust_exponent': inkDustExponent,
      if (bossSeals != null) 'boss_seals': bossSeals,
      if (reforgeStones != null) 'reforge_stones': reforgeStones,
      if (autoSalvageRarity != null) 'auto_salvage_rarity': autoSalvageRarity,
      if (tutorialCompleted != null) 'tutorial_completed': tutorialCompleted,
      if (specialtyBuyMode != null) 'specialty_buy_mode': specialtyBuyMode,
      if (autoUpgradeArtifacts != null)
        'auto_upgrade_artifacts': autoUpgradeArtifacts,
      if (characterLevel != null) 'character_level': characterLevel,
      if (characterExpMantissa != null)
        'character_exp_mantissa': characterExpMantissa,
      if (characterExpExponent != null)
        'character_exp_exponent': characterExpExponent,
      if (oracleInk != null) 'oracle_ink': oracleInk,
      if (relicShards != null) 'relic_shards': relicShards,
      if (claimedPullMilestonesMask != null)
        'claimed_pull_milestones_mask': claimedPullMilestonesMask,
    });
  }

  PlayerProfilesCompanion copyWith({
    Value<int>? id,
    Value<int>? currentFloor,
    Value<int>? highestFloor,
    Value<int>? floorKills,
    Value<bool>? autoAdvance,
    Value<String>? activePathId,
    Value<int>? lastEpochMs,
    Value<double>? dpsCachedMantissa,
    Value<int>? dpsCachedExponent,
    Value<double>? expPerSecMantissa,
    Value<int>? expPerSecExponent,
    Value<double>? avgKillSeconds,
    Value<bool>? reduceFlash,
    Value<bool>? hapticsEnabled,
    Value<String>? themeMode,
    Value<double>? goldMantissa,
    Value<int>? goldExponent,
    Value<double>? inkDustMantissa,
    Value<int>? inkDustExponent,
    Value<int>? bossSeals,
    Value<int>? reforgeStones,
    Value<int>? autoSalvageRarity,
    Value<bool>? tutorialCompleted,
    Value<String>? specialtyBuyMode,
    Value<bool>? autoUpgradeArtifacts,
    Value<int>? characterLevel,
    Value<double>? characterExpMantissa,
    Value<int>? characterExpExponent,
    Value<int>? oracleInk,
    Value<int>? relicShards,
    Value<int>? claimedPullMilestonesMask,
  }) {
    return PlayerProfilesCompanion(
      id: id ?? this.id,
      currentFloor: currentFloor ?? this.currentFloor,
      highestFloor: highestFloor ?? this.highestFloor,
      floorKills: floorKills ?? this.floorKills,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      activePathId: activePathId ?? this.activePathId,
      lastEpochMs: lastEpochMs ?? this.lastEpochMs,
      dpsCachedMantissa: dpsCachedMantissa ?? this.dpsCachedMantissa,
      dpsCachedExponent: dpsCachedExponent ?? this.dpsCachedExponent,
      expPerSecMantissa: expPerSecMantissa ?? this.expPerSecMantissa,
      expPerSecExponent: expPerSecExponent ?? this.expPerSecExponent,
      avgKillSeconds: avgKillSeconds ?? this.avgKillSeconds,
      reduceFlash: reduceFlash ?? this.reduceFlash,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      themeMode: themeMode ?? this.themeMode,
      goldMantissa: goldMantissa ?? this.goldMantissa,
      goldExponent: goldExponent ?? this.goldExponent,
      inkDustMantissa: inkDustMantissa ?? this.inkDustMantissa,
      inkDustExponent: inkDustExponent ?? this.inkDustExponent,
      bossSeals: bossSeals ?? this.bossSeals,
      reforgeStones: reforgeStones ?? this.reforgeStones,
      autoSalvageRarity: autoSalvageRarity ?? this.autoSalvageRarity,
      tutorialCompleted: tutorialCompleted ?? this.tutorialCompleted,
      specialtyBuyMode: specialtyBuyMode ?? this.specialtyBuyMode,
      autoUpgradeArtifacts: autoUpgradeArtifacts ?? this.autoUpgradeArtifacts,
      characterLevel: characterLevel ?? this.characterLevel,
      characterExpMantissa: characterExpMantissa ?? this.characterExpMantissa,
      characterExpExponent: characterExpExponent ?? this.characterExpExponent,
      oracleInk: oracleInk ?? this.oracleInk,
      relicShards: relicShards ?? this.relicShards,
      claimedPullMilestonesMask:
          claimedPullMilestonesMask ?? this.claimedPullMilestonesMask,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentFloor.present) {
      map['current_floor'] = Variable<int>(currentFloor.value);
    }
    if (highestFloor.present) {
      map['highest_floor'] = Variable<int>(highestFloor.value);
    }
    if (floorKills.present) {
      map['floor_kills'] = Variable<int>(floorKills.value);
    }
    if (autoAdvance.present) {
      map['auto_advance'] = Variable<bool>(autoAdvance.value);
    }
    if (activePathId.present) {
      map['active_path_id'] = Variable<String>(activePathId.value);
    }
    if (lastEpochMs.present) {
      map['last_epoch_ms'] = Variable<int>(lastEpochMs.value);
    }
    if (dpsCachedMantissa.present) {
      map['dps_cached_mantissa'] = Variable<double>(dpsCachedMantissa.value);
    }
    if (dpsCachedExponent.present) {
      map['dps_cached_exponent'] = Variable<int>(dpsCachedExponent.value);
    }
    if (expPerSecMantissa.present) {
      map['exp_per_sec_mantissa'] = Variable<double>(expPerSecMantissa.value);
    }
    if (expPerSecExponent.present) {
      map['exp_per_sec_exponent'] = Variable<int>(expPerSecExponent.value);
    }
    if (avgKillSeconds.present) {
      map['avg_kill_seconds'] = Variable<double>(avgKillSeconds.value);
    }
    if (reduceFlash.present) {
      map['reduce_flash'] = Variable<bool>(reduceFlash.value);
    }
    if (hapticsEnabled.present) {
      map['haptics_enabled'] = Variable<bool>(hapticsEnabled.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (goldMantissa.present) {
      map['gold_mantissa'] = Variable<double>(goldMantissa.value);
    }
    if (goldExponent.present) {
      map['gold_exponent'] = Variable<int>(goldExponent.value);
    }
    if (inkDustMantissa.present) {
      map['ink_dust_mantissa'] = Variable<double>(inkDustMantissa.value);
    }
    if (inkDustExponent.present) {
      map['ink_dust_exponent'] = Variable<int>(inkDustExponent.value);
    }
    if (bossSeals.present) {
      map['boss_seals'] = Variable<int>(bossSeals.value);
    }
    if (reforgeStones.present) {
      map['reforge_stones'] = Variable<int>(reforgeStones.value);
    }
    if (autoSalvageRarity.present) {
      map['auto_salvage_rarity'] = Variable<int>(autoSalvageRarity.value);
    }
    if (tutorialCompleted.present) {
      map['tutorial_completed'] = Variable<bool>(tutorialCompleted.value);
    }
    if (specialtyBuyMode.present) {
      map['specialty_buy_mode'] = Variable<String>(specialtyBuyMode.value);
    }
    if (autoUpgradeArtifacts.present) {
      map['auto_upgrade_artifacts'] = Variable<bool>(
        autoUpgradeArtifacts.value,
      );
    }
    if (characterLevel.present) {
      map['character_level'] = Variable<int>(characterLevel.value);
    }
    if (characterExpMantissa.present) {
      map['character_exp_mantissa'] = Variable<double>(
        characterExpMantissa.value,
      );
    }
    if (characterExpExponent.present) {
      map['character_exp_exponent'] = Variable<int>(characterExpExponent.value);
    }
    if (oracleInk.present) {
      map['oracle_ink'] = Variable<int>(oracleInk.value);
    }
    if (relicShards.present) {
      map['relic_shards'] = Variable<int>(relicShards.value);
    }
    if (claimedPullMilestonesMask.present) {
      map['claimed_pull_milestones_mask'] = Variable<int>(
        claimedPullMilestonesMask.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerProfilesCompanion(')
          ..write('id: $id, ')
          ..write('currentFloor: $currentFloor, ')
          ..write('highestFloor: $highestFloor, ')
          ..write('floorKills: $floorKills, ')
          ..write('autoAdvance: $autoAdvance, ')
          ..write('activePathId: $activePathId, ')
          ..write('lastEpochMs: $lastEpochMs, ')
          ..write('dpsCachedMantissa: $dpsCachedMantissa, ')
          ..write('dpsCachedExponent: $dpsCachedExponent, ')
          ..write('expPerSecMantissa: $expPerSecMantissa, ')
          ..write('expPerSecExponent: $expPerSecExponent, ')
          ..write('avgKillSeconds: $avgKillSeconds, ')
          ..write('reduceFlash: $reduceFlash, ')
          ..write('hapticsEnabled: $hapticsEnabled, ')
          ..write('themeMode: $themeMode, ')
          ..write('goldMantissa: $goldMantissa, ')
          ..write('goldExponent: $goldExponent, ')
          ..write('inkDustMantissa: $inkDustMantissa, ')
          ..write('inkDustExponent: $inkDustExponent, ')
          ..write('bossSeals: $bossSeals, ')
          ..write('reforgeStones: $reforgeStones, ')
          ..write('autoSalvageRarity: $autoSalvageRarity, ')
          ..write('tutorialCompleted: $tutorialCompleted, ')
          ..write('specialtyBuyMode: $specialtyBuyMode, ')
          ..write('autoUpgradeArtifacts: $autoUpgradeArtifacts, ')
          ..write('characterLevel: $characterLevel, ')
          ..write('characterExpMantissa: $characterExpMantissa, ')
          ..write('characterExpExponent: $characterExpExponent, ')
          ..write('oracleInk: $oracleInk, ')
          ..write('relicShards: $relicShards, ')
          ..write('claimedPullMilestonesMask: $claimedPullMilestonesMask')
          ..write(')'))
        .toString();
  }
}

class $PathMasteriesTable extends PathMasteries
    with TableInfo<$PathMasteriesTable, PathMastery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PathMasteriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pathIdMeta = const VerificationMeta('pathId');
  @override
  late final GeneratedColumn<String> pathId = GeneratedColumn<String>(
    'path_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentLevelMeta = const VerificationMeta(
    'currentLevel',
  );
  @override
  late final GeneratedColumn<int> currentLevel = GeneratedColumn<int>(
    'current_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _expMantissaMeta = const VerificationMeta(
    'expMantissa',
  );
  @override
  late final GeneratedColumn<double> expMantissa = GeneratedColumn<double>(
    'exp_mantissa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _expExponentMeta = const VerificationMeta(
    'expExponent',
  );
  @override
  late final GeneratedColumn<int> expExponent = GeneratedColumn<int>(
    'exp_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statLevelMeta = const VerificationMeta(
    'statLevel',
  );
  @override
  late final GeneratedColumn<int> statLevel = GeneratedColumn<int>(
    'stat_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isMasteredMeta = const VerificationMeta(
    'isMastered',
  );
  @override
  late final GeneratedColumn<bool> isMastered = GeneratedColumn<bool>(
    'is_mastered',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mastered" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _masteredAtEpochMsMeta = const VerificationMeta(
    'masteredAtEpochMs',
  );
  @override
  late final GeneratedColumn<int> masteredAtEpochMs = GeneratedColumn<int>(
    'mastered_at_epoch_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isUnlockedMeta = const VerificationMeta(
    'isUnlocked',
  );
  @override
  late final GeneratedColumn<bool> isUnlocked = GeneratedColumn<bool>(
    'is_unlocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unlocked" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _constellationLevelMeta =
      const VerificationMeta('constellationLevel');
  @override
  late final GeneratedColumn<int> constellationLevel = GeneratedColumn<int>(
    'constellation_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    pathId,
    currentLevel,
    expMantissa,
    expExponent,
    statLevel,
    isMastered,
    masteredAtEpochMs,
    isUnlocked,
    constellationLevel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'path_masteries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PathMastery> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('path_id')) {
      context.handle(
        _pathIdMeta,
        pathId.isAcceptableOrUnknown(data['path_id']!, _pathIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pathIdMeta);
    }
    if (data.containsKey('current_level')) {
      context.handle(
        _currentLevelMeta,
        currentLevel.isAcceptableOrUnknown(
          data['current_level']!,
          _currentLevelMeta,
        ),
      );
    }
    if (data.containsKey('exp_mantissa')) {
      context.handle(
        _expMantissaMeta,
        expMantissa.isAcceptableOrUnknown(
          data['exp_mantissa']!,
          _expMantissaMeta,
        ),
      );
    }
    if (data.containsKey('exp_exponent')) {
      context.handle(
        _expExponentMeta,
        expExponent.isAcceptableOrUnknown(
          data['exp_exponent']!,
          _expExponentMeta,
        ),
      );
    }
    if (data.containsKey('stat_level')) {
      context.handle(
        _statLevelMeta,
        statLevel.isAcceptableOrUnknown(data['stat_level']!, _statLevelMeta),
      );
    }
    if (data.containsKey('is_mastered')) {
      context.handle(
        _isMasteredMeta,
        isMastered.isAcceptableOrUnknown(data['is_mastered']!, _isMasteredMeta),
      );
    }
    if (data.containsKey('mastered_at_epoch_ms')) {
      context.handle(
        _masteredAtEpochMsMeta,
        masteredAtEpochMs.isAcceptableOrUnknown(
          data['mastered_at_epoch_ms']!,
          _masteredAtEpochMsMeta,
        ),
      );
    }
    if (data.containsKey('is_unlocked')) {
      context.handle(
        _isUnlockedMeta,
        isUnlocked.isAcceptableOrUnknown(data['is_unlocked']!, _isUnlockedMeta),
      );
    }
    if (data.containsKey('constellation_level')) {
      context.handle(
        _constellationLevelMeta,
        constellationLevel.isAcceptableOrUnknown(
          data['constellation_level']!,
          _constellationLevelMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pathId};
  @override
  PathMastery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PathMastery(
      pathId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path_id'],
      )!,
      currentLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_level'],
      )!,
      expMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exp_mantissa'],
      )!,
      expExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exp_exponent'],
      )!,
      statLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stat_level'],
      )!,
      isMastered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mastered'],
      )!,
      masteredAtEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mastered_at_epoch_ms'],
      ),
      isUnlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unlocked'],
      )!,
      constellationLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}constellation_level'],
      )!,
    );
  }

  @override
  $PathMasteriesTable createAlias(String alias) {
    return $PathMasteriesTable(attachedDatabase, alias);
  }
}

class PathMastery extends DataClass implements Insertable<PathMastery> {
  final String pathId;
  final int currentLevel;
  final double expMantissa;
  final int expExponent;
  final int statLevel;
  final bool isMastered;
  final int? masteredAtEpochMs;
  final bool isUnlocked;
  final int constellationLevel;
  const PathMastery({
    required this.pathId,
    required this.currentLevel,
    required this.expMantissa,
    required this.expExponent,
    required this.statLevel,
    required this.isMastered,
    this.masteredAtEpochMs,
    required this.isUnlocked,
    required this.constellationLevel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['path_id'] = Variable<String>(pathId);
    map['current_level'] = Variable<int>(currentLevel);
    map['exp_mantissa'] = Variable<double>(expMantissa);
    map['exp_exponent'] = Variable<int>(expExponent);
    map['stat_level'] = Variable<int>(statLevel);
    map['is_mastered'] = Variable<bool>(isMastered);
    if (!nullToAbsent || masteredAtEpochMs != null) {
      map['mastered_at_epoch_ms'] = Variable<int>(masteredAtEpochMs);
    }
    map['is_unlocked'] = Variable<bool>(isUnlocked);
    map['constellation_level'] = Variable<int>(constellationLevel);
    return map;
  }

  PathMasteriesCompanion toCompanion(bool nullToAbsent) {
    return PathMasteriesCompanion(
      pathId: Value(pathId),
      currentLevel: Value(currentLevel),
      expMantissa: Value(expMantissa),
      expExponent: Value(expExponent),
      statLevel: Value(statLevel),
      isMastered: Value(isMastered),
      masteredAtEpochMs: masteredAtEpochMs == null && nullToAbsent
          ? const Value.absent()
          : Value(masteredAtEpochMs),
      isUnlocked: Value(isUnlocked),
      constellationLevel: Value(constellationLevel),
    );
  }

  factory PathMastery.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PathMastery(
      pathId: serializer.fromJson<String>(json['pathId']),
      currentLevel: serializer.fromJson<int>(json['currentLevel']),
      expMantissa: serializer.fromJson<double>(json['expMantissa']),
      expExponent: serializer.fromJson<int>(json['expExponent']),
      statLevel: serializer.fromJson<int>(json['statLevel']),
      isMastered: serializer.fromJson<bool>(json['isMastered']),
      masteredAtEpochMs: serializer.fromJson<int?>(json['masteredAtEpochMs']),
      isUnlocked: serializer.fromJson<bool>(json['isUnlocked']),
      constellationLevel: serializer.fromJson<int>(json['constellationLevel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pathId': serializer.toJson<String>(pathId),
      'currentLevel': serializer.toJson<int>(currentLevel),
      'expMantissa': serializer.toJson<double>(expMantissa),
      'expExponent': serializer.toJson<int>(expExponent),
      'statLevel': serializer.toJson<int>(statLevel),
      'isMastered': serializer.toJson<bool>(isMastered),
      'masteredAtEpochMs': serializer.toJson<int?>(masteredAtEpochMs),
      'isUnlocked': serializer.toJson<bool>(isUnlocked),
      'constellationLevel': serializer.toJson<int>(constellationLevel),
    };
  }

  PathMastery copyWith({
    String? pathId,
    int? currentLevel,
    double? expMantissa,
    int? expExponent,
    int? statLevel,
    bool? isMastered,
    Value<int?> masteredAtEpochMs = const Value.absent(),
    bool? isUnlocked,
    int? constellationLevel,
  }) => PathMastery(
    pathId: pathId ?? this.pathId,
    currentLevel: currentLevel ?? this.currentLevel,
    expMantissa: expMantissa ?? this.expMantissa,
    expExponent: expExponent ?? this.expExponent,
    statLevel: statLevel ?? this.statLevel,
    isMastered: isMastered ?? this.isMastered,
    masteredAtEpochMs: masteredAtEpochMs.present
        ? masteredAtEpochMs.value
        : this.masteredAtEpochMs,
    isUnlocked: isUnlocked ?? this.isUnlocked,
    constellationLevel: constellationLevel ?? this.constellationLevel,
  );
  PathMastery copyWithCompanion(PathMasteriesCompanion data) {
    return PathMastery(
      pathId: data.pathId.present ? data.pathId.value : this.pathId,
      currentLevel: data.currentLevel.present
          ? data.currentLevel.value
          : this.currentLevel,
      expMantissa: data.expMantissa.present
          ? data.expMantissa.value
          : this.expMantissa,
      expExponent: data.expExponent.present
          ? data.expExponent.value
          : this.expExponent,
      statLevel: data.statLevel.present ? data.statLevel.value : this.statLevel,
      isMastered: data.isMastered.present
          ? data.isMastered.value
          : this.isMastered,
      masteredAtEpochMs: data.masteredAtEpochMs.present
          ? data.masteredAtEpochMs.value
          : this.masteredAtEpochMs,
      isUnlocked: data.isUnlocked.present
          ? data.isUnlocked.value
          : this.isUnlocked,
      constellationLevel: data.constellationLevel.present
          ? data.constellationLevel.value
          : this.constellationLevel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PathMastery(')
          ..write('pathId: $pathId, ')
          ..write('currentLevel: $currentLevel, ')
          ..write('expMantissa: $expMantissa, ')
          ..write('expExponent: $expExponent, ')
          ..write('statLevel: $statLevel, ')
          ..write('isMastered: $isMastered, ')
          ..write('masteredAtEpochMs: $masteredAtEpochMs, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('constellationLevel: $constellationLevel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    pathId,
    currentLevel,
    expMantissa,
    expExponent,
    statLevel,
    isMastered,
    masteredAtEpochMs,
    isUnlocked,
    constellationLevel,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PathMastery &&
          other.pathId == this.pathId &&
          other.currentLevel == this.currentLevel &&
          other.expMantissa == this.expMantissa &&
          other.expExponent == this.expExponent &&
          other.statLevel == this.statLevel &&
          other.isMastered == this.isMastered &&
          other.masteredAtEpochMs == this.masteredAtEpochMs &&
          other.isUnlocked == this.isUnlocked &&
          other.constellationLevel == this.constellationLevel);
}

class PathMasteriesCompanion extends UpdateCompanion<PathMastery> {
  final Value<String> pathId;
  final Value<int> currentLevel;
  final Value<double> expMantissa;
  final Value<int> expExponent;
  final Value<int> statLevel;
  final Value<bool> isMastered;
  final Value<int?> masteredAtEpochMs;
  final Value<bool> isUnlocked;
  final Value<int> constellationLevel;
  final Value<int> rowid;
  const PathMasteriesCompanion({
    this.pathId = const Value.absent(),
    this.currentLevel = const Value.absent(),
    this.expMantissa = const Value.absent(),
    this.expExponent = const Value.absent(),
    this.statLevel = const Value.absent(),
    this.isMastered = const Value.absent(),
    this.masteredAtEpochMs = const Value.absent(),
    this.isUnlocked = const Value.absent(),
    this.constellationLevel = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PathMasteriesCompanion.insert({
    required String pathId,
    this.currentLevel = const Value.absent(),
    this.expMantissa = const Value.absent(),
    this.expExponent = const Value.absent(),
    this.statLevel = const Value.absent(),
    this.isMastered = const Value.absent(),
    this.masteredAtEpochMs = const Value.absent(),
    this.isUnlocked = const Value.absent(),
    this.constellationLevel = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : pathId = Value(pathId);
  static Insertable<PathMastery> custom({
    Expression<String>? pathId,
    Expression<int>? currentLevel,
    Expression<double>? expMantissa,
    Expression<int>? expExponent,
    Expression<int>? statLevel,
    Expression<bool>? isMastered,
    Expression<int>? masteredAtEpochMs,
    Expression<bool>? isUnlocked,
    Expression<int>? constellationLevel,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pathId != null) 'path_id': pathId,
      if (currentLevel != null) 'current_level': currentLevel,
      if (expMantissa != null) 'exp_mantissa': expMantissa,
      if (expExponent != null) 'exp_exponent': expExponent,
      if (statLevel != null) 'stat_level': statLevel,
      if (isMastered != null) 'is_mastered': isMastered,
      if (masteredAtEpochMs != null) 'mastered_at_epoch_ms': masteredAtEpochMs,
      if (isUnlocked != null) 'is_unlocked': isUnlocked,
      if (constellationLevel != null) 'constellation_level': constellationLevel,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PathMasteriesCompanion copyWith({
    Value<String>? pathId,
    Value<int>? currentLevel,
    Value<double>? expMantissa,
    Value<int>? expExponent,
    Value<int>? statLevel,
    Value<bool>? isMastered,
    Value<int?>? masteredAtEpochMs,
    Value<bool>? isUnlocked,
    Value<int>? constellationLevel,
    Value<int>? rowid,
  }) {
    return PathMasteriesCompanion(
      pathId: pathId ?? this.pathId,
      currentLevel: currentLevel ?? this.currentLevel,
      expMantissa: expMantissa ?? this.expMantissa,
      expExponent: expExponent ?? this.expExponent,
      statLevel: statLevel ?? this.statLevel,
      isMastered: isMastered ?? this.isMastered,
      masteredAtEpochMs: masteredAtEpochMs ?? this.masteredAtEpochMs,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      constellationLevel: constellationLevel ?? this.constellationLevel,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pathId.present) {
      map['path_id'] = Variable<String>(pathId.value);
    }
    if (currentLevel.present) {
      map['current_level'] = Variable<int>(currentLevel.value);
    }
    if (expMantissa.present) {
      map['exp_mantissa'] = Variable<double>(expMantissa.value);
    }
    if (expExponent.present) {
      map['exp_exponent'] = Variable<int>(expExponent.value);
    }
    if (statLevel.present) {
      map['stat_level'] = Variable<int>(statLevel.value);
    }
    if (isMastered.present) {
      map['is_mastered'] = Variable<bool>(isMastered.value);
    }
    if (masteredAtEpochMs.present) {
      map['mastered_at_epoch_ms'] = Variable<int>(masteredAtEpochMs.value);
    }
    if (isUnlocked.present) {
      map['is_unlocked'] = Variable<bool>(isUnlocked.value);
    }
    if (constellationLevel.present) {
      map['constellation_level'] = Variable<int>(constellationLevel.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PathMasteriesCompanion(')
          ..write('pathId: $pathId, ')
          ..write('currentLevel: $currentLevel, ')
          ..write('expMantissa: $expMantissa, ')
          ..write('expExponent: $expExponent, ')
          ..write('statLevel: $statLevel, ')
          ..write('isMastered: $isMastered, ')
          ..write('masteredAtEpochMs: $masteredAtEpochMs, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('constellationLevel: $constellationLevel, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryMaterialsTable extends InventoryMaterials
    with TableInfo<$InventoryMaterialsTable, InventoryMaterial> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryMaterialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMantissaMeta = const VerificationMeta(
    'amountMantissa',
  );
  @override
  late final GeneratedColumn<double> amountMantissa = GeneratedColumn<double>(
    'amount_mantissa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _amountExponentMeta = const VerificationMeta(
    'amountExponent',
  );
  @override
  late final GeneratedColumn<int> amountExponent = GeneratedColumn<int>(
    'amount_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    materialId,
    amountMantissa,
    amountExponent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_materials';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryMaterial> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('amount_mantissa')) {
      context.handle(
        _amountMantissaMeta,
        amountMantissa.isAcceptableOrUnknown(
          data['amount_mantissa']!,
          _amountMantissaMeta,
        ),
      );
    }
    if (data.containsKey('amount_exponent')) {
      context.handle(
        _amountExponentMeta,
        amountExponent.isAcceptableOrUnknown(
          data['amount_exponent']!,
          _amountExponentMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {materialId};
  @override
  InventoryMaterial map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryMaterial(
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      amountMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount_mantissa'],
      )!,
      amountExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_exponent'],
      )!,
    );
  }

  @override
  $InventoryMaterialsTable createAlias(String alias) {
    return $InventoryMaterialsTable(attachedDatabase, alias);
  }
}

class InventoryMaterial extends DataClass
    implements Insertable<InventoryMaterial> {
  final String materialId;
  final double amountMantissa;
  final int amountExponent;
  const InventoryMaterial({
    required this.materialId,
    required this.amountMantissa,
    required this.amountExponent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['material_id'] = Variable<String>(materialId);
    map['amount_mantissa'] = Variable<double>(amountMantissa);
    map['amount_exponent'] = Variable<int>(amountExponent);
    return map;
  }

  InventoryMaterialsCompanion toCompanion(bool nullToAbsent) {
    return InventoryMaterialsCompanion(
      materialId: Value(materialId),
      amountMantissa: Value(amountMantissa),
      amountExponent: Value(amountExponent),
    );
  }

  factory InventoryMaterial.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryMaterial(
      materialId: serializer.fromJson<String>(json['materialId']),
      amountMantissa: serializer.fromJson<double>(json['amountMantissa']),
      amountExponent: serializer.fromJson<int>(json['amountExponent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'materialId': serializer.toJson<String>(materialId),
      'amountMantissa': serializer.toJson<double>(amountMantissa),
      'amountExponent': serializer.toJson<int>(amountExponent),
    };
  }

  InventoryMaterial copyWith({
    String? materialId,
    double? amountMantissa,
    int? amountExponent,
  }) => InventoryMaterial(
    materialId: materialId ?? this.materialId,
    amountMantissa: amountMantissa ?? this.amountMantissa,
    amountExponent: amountExponent ?? this.amountExponent,
  );
  InventoryMaterial copyWithCompanion(InventoryMaterialsCompanion data) {
    return InventoryMaterial(
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      amountMantissa: data.amountMantissa.present
          ? data.amountMantissa.value
          : this.amountMantissa,
      amountExponent: data.amountExponent.present
          ? data.amountExponent.value
          : this.amountExponent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMaterial(')
          ..write('materialId: $materialId, ')
          ..write('amountMantissa: $amountMantissa, ')
          ..write('amountExponent: $amountExponent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(materialId, amountMantissa, amountExponent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryMaterial &&
          other.materialId == this.materialId &&
          other.amountMantissa == this.amountMantissa &&
          other.amountExponent == this.amountExponent);
}

class InventoryMaterialsCompanion extends UpdateCompanion<InventoryMaterial> {
  final Value<String> materialId;
  final Value<double> amountMantissa;
  final Value<int> amountExponent;
  final Value<int> rowid;
  const InventoryMaterialsCompanion({
    this.materialId = const Value.absent(),
    this.amountMantissa = const Value.absent(),
    this.amountExponent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryMaterialsCompanion.insert({
    required String materialId,
    this.amountMantissa = const Value.absent(),
    this.amountExponent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : materialId = Value(materialId);
  static Insertable<InventoryMaterial> custom({
    Expression<String>? materialId,
    Expression<double>? amountMantissa,
    Expression<int>? amountExponent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (materialId != null) 'material_id': materialId,
      if (amountMantissa != null) 'amount_mantissa': amountMantissa,
      if (amountExponent != null) 'amount_exponent': amountExponent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryMaterialsCompanion copyWith({
    Value<String>? materialId,
    Value<double>? amountMantissa,
    Value<int>? amountExponent,
    Value<int>? rowid,
  }) {
    return InventoryMaterialsCompanion(
      materialId: materialId ?? this.materialId,
      amountMantissa: amountMantissa ?? this.amountMantissa,
      amountExponent: amountExponent ?? this.amountExponent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (amountMantissa.present) {
      map['amount_mantissa'] = Variable<double>(amountMantissa.value);
    }
    if (amountExponent.present) {
      map['amount_exponent'] = Variable<int>(amountExponent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMaterialsCompanion(')
          ..write('materialId: $materialId, ')
          ..write('amountMantissa: $amountMantissa, ')
          ..write('amountExponent: $amountExponent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DisciplineSocketsTable extends DisciplineSockets
    with TableInfo<$DisciplineSocketsTable, DisciplineSocket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DisciplineSocketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _socketIndexMeta = const VerificationMeta(
    'socketIndex',
  );
  @override
  late final GeneratedColumn<int> socketIndex = GeneratedColumn<int>(
    'socket_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _equippedPathUltimateMeta =
      const VerificationMeta('equippedPathUltimate');
  @override
  late final GeneratedColumn<String> equippedPathUltimate =
      GeneratedColumn<String>(
        'equipped_path_ultimate',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [socketIndex, equippedPathUltimate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'discipline_sockets';
  @override
  VerificationContext validateIntegrity(
    Insertable<DisciplineSocket> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('socket_index')) {
      context.handle(
        _socketIndexMeta,
        socketIndex.isAcceptableOrUnknown(
          data['socket_index']!,
          _socketIndexMeta,
        ),
      );
    }
    if (data.containsKey('equipped_path_ultimate')) {
      context.handle(
        _equippedPathUltimateMeta,
        equippedPathUltimate.isAcceptableOrUnknown(
          data['equipped_path_ultimate']!,
          _equippedPathUltimateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {socketIndex};
  @override
  DisciplineSocket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DisciplineSocket(
      socketIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}socket_index'],
      )!,
      equippedPathUltimate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipped_path_ultimate'],
      ),
    );
  }

  @override
  $DisciplineSocketsTable createAlias(String alias) {
    return $DisciplineSocketsTable(attachedDatabase, alias);
  }
}

class DisciplineSocket extends DataClass
    implements Insertable<DisciplineSocket> {
  final int socketIndex;
  final String? equippedPathUltimate;
  const DisciplineSocket({
    required this.socketIndex,
    this.equippedPathUltimate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['socket_index'] = Variable<int>(socketIndex);
    if (!nullToAbsent || equippedPathUltimate != null) {
      map['equipped_path_ultimate'] = Variable<String>(equippedPathUltimate);
    }
    return map;
  }

  DisciplineSocketsCompanion toCompanion(bool nullToAbsent) {
    return DisciplineSocketsCompanion(
      socketIndex: Value(socketIndex),
      equippedPathUltimate: equippedPathUltimate == null && nullToAbsent
          ? const Value.absent()
          : Value(equippedPathUltimate),
    );
  }

  factory DisciplineSocket.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DisciplineSocket(
      socketIndex: serializer.fromJson<int>(json['socketIndex']),
      equippedPathUltimate: serializer.fromJson<String?>(
        json['equippedPathUltimate'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'socketIndex': serializer.toJson<int>(socketIndex),
      'equippedPathUltimate': serializer.toJson<String?>(equippedPathUltimate),
    };
  }

  DisciplineSocket copyWith({
    int? socketIndex,
    Value<String?> equippedPathUltimate = const Value.absent(),
  }) => DisciplineSocket(
    socketIndex: socketIndex ?? this.socketIndex,
    equippedPathUltimate: equippedPathUltimate.present
        ? equippedPathUltimate.value
        : this.equippedPathUltimate,
  );
  DisciplineSocket copyWithCompanion(DisciplineSocketsCompanion data) {
    return DisciplineSocket(
      socketIndex: data.socketIndex.present
          ? data.socketIndex.value
          : this.socketIndex,
      equippedPathUltimate: data.equippedPathUltimate.present
          ? data.equippedPathUltimate.value
          : this.equippedPathUltimate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DisciplineSocket(')
          ..write('socketIndex: $socketIndex, ')
          ..write('equippedPathUltimate: $equippedPathUltimate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(socketIndex, equippedPathUltimate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DisciplineSocket &&
          other.socketIndex == this.socketIndex &&
          other.equippedPathUltimate == this.equippedPathUltimate);
}

class DisciplineSocketsCompanion extends UpdateCompanion<DisciplineSocket> {
  final Value<int> socketIndex;
  final Value<String?> equippedPathUltimate;
  const DisciplineSocketsCompanion({
    this.socketIndex = const Value.absent(),
    this.equippedPathUltimate = const Value.absent(),
  });
  DisciplineSocketsCompanion.insert({
    this.socketIndex = const Value.absent(),
    this.equippedPathUltimate = const Value.absent(),
  });
  static Insertable<DisciplineSocket> custom({
    Expression<int>? socketIndex,
    Expression<String>? equippedPathUltimate,
  }) {
    return RawValuesInsertable({
      if (socketIndex != null) 'socket_index': socketIndex,
      if (equippedPathUltimate != null)
        'equipped_path_ultimate': equippedPathUltimate,
    });
  }

  DisciplineSocketsCompanion copyWith({
    Value<int>? socketIndex,
    Value<String?>? equippedPathUltimate,
  }) {
    return DisciplineSocketsCompanion(
      socketIndex: socketIndex ?? this.socketIndex,
      equippedPathUltimate: equippedPathUltimate ?? this.equippedPathUltimate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (socketIndex.present) {
      map['socket_index'] = Variable<int>(socketIndex.value);
    }
    if (equippedPathUltimate.present) {
      map['equipped_path_ultimate'] = Variable<String>(
        equippedPathUltimate.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DisciplineSocketsCompanion(')
          ..write('socketIndex: $socketIndex, ')
          ..write('equippedPathUltimate: $equippedPathUltimate')
          ..write(')'))
        .toString();
  }
}

class $EquippedStrokesTable extends EquippedStrokes
    with TableInfo<$EquippedStrokesTable, EquippedStroke> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EquippedStrokesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _strokeIdMeta = const VerificationMeta(
    'strokeId',
  );
  @override
  late final GeneratedColumn<String> strokeId = GeneratedColumn<String>(
    'stroke_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourcePathIdMeta = const VerificationMeta(
    'sourcePathId',
  );
  @override
  late final GeneratedColumn<String> sourcePathId = GeneratedColumn<String>(
    'source_path_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drawOrderMeta = const VerificationMeta(
    'drawOrder',
  );
  @override
  late final GeneratedColumn<int> drawOrder = GeneratedColumn<int>(
    'draw_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isVisibleMeta = const VerificationMeta(
    'isVisible',
  );
  @override
  late final GeneratedColumn<bool> isVisible = GeneratedColumn<bool>(
    'is_visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    strokeId,
    sourcePathId,
    drawOrder,
    isVisible,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equipped_strokes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EquippedStroke> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stroke_id')) {
      context.handle(
        _strokeIdMeta,
        strokeId.isAcceptableOrUnknown(data['stroke_id']!, _strokeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_strokeIdMeta);
    }
    if (data.containsKey('source_path_id')) {
      context.handle(
        _sourcePathIdMeta,
        sourcePathId.isAcceptableOrUnknown(
          data['source_path_id']!,
          _sourcePathIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourcePathIdMeta);
    }
    if (data.containsKey('draw_order')) {
      context.handle(
        _drawOrderMeta,
        drawOrder.isAcceptableOrUnknown(data['draw_order']!, _drawOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_drawOrderMeta);
    }
    if (data.containsKey('is_visible')) {
      context.handle(
        _isVisibleMeta,
        isVisible.isAcceptableOrUnknown(data['is_visible']!, _isVisibleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {strokeId};
  @override
  EquippedStroke map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EquippedStroke(
      strokeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stroke_id'],
      )!,
      sourcePathId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_path_id'],
      )!,
      drawOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}draw_order'],
      )!,
      isVisible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_visible'],
      )!,
    );
  }

  @override
  $EquippedStrokesTable createAlias(String alias) {
    return $EquippedStrokesTable(attachedDatabase, alias);
  }
}

class EquippedStroke extends DataClass implements Insertable<EquippedStroke> {
  final String strokeId;
  final String sourcePathId;
  final int drawOrder;
  final bool isVisible;
  const EquippedStroke({
    required this.strokeId,
    required this.sourcePathId,
    required this.drawOrder,
    required this.isVisible,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stroke_id'] = Variable<String>(strokeId);
    map['source_path_id'] = Variable<String>(sourcePathId);
    map['draw_order'] = Variable<int>(drawOrder);
    map['is_visible'] = Variable<bool>(isVisible);
    return map;
  }

  EquippedStrokesCompanion toCompanion(bool nullToAbsent) {
    return EquippedStrokesCompanion(
      strokeId: Value(strokeId),
      sourcePathId: Value(sourcePathId),
      drawOrder: Value(drawOrder),
      isVisible: Value(isVisible),
    );
  }

  factory EquippedStroke.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EquippedStroke(
      strokeId: serializer.fromJson<String>(json['strokeId']),
      sourcePathId: serializer.fromJson<String>(json['sourcePathId']),
      drawOrder: serializer.fromJson<int>(json['drawOrder']),
      isVisible: serializer.fromJson<bool>(json['isVisible']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'strokeId': serializer.toJson<String>(strokeId),
      'sourcePathId': serializer.toJson<String>(sourcePathId),
      'drawOrder': serializer.toJson<int>(drawOrder),
      'isVisible': serializer.toJson<bool>(isVisible),
    };
  }

  EquippedStroke copyWith({
    String? strokeId,
    String? sourcePathId,
    int? drawOrder,
    bool? isVisible,
  }) => EquippedStroke(
    strokeId: strokeId ?? this.strokeId,
    sourcePathId: sourcePathId ?? this.sourcePathId,
    drawOrder: drawOrder ?? this.drawOrder,
    isVisible: isVisible ?? this.isVisible,
  );
  EquippedStroke copyWithCompanion(EquippedStrokesCompanion data) {
    return EquippedStroke(
      strokeId: data.strokeId.present ? data.strokeId.value : this.strokeId,
      sourcePathId: data.sourcePathId.present
          ? data.sourcePathId.value
          : this.sourcePathId,
      drawOrder: data.drawOrder.present ? data.drawOrder.value : this.drawOrder,
      isVisible: data.isVisible.present ? data.isVisible.value : this.isVisible,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EquippedStroke(')
          ..write('strokeId: $strokeId, ')
          ..write('sourcePathId: $sourcePathId, ')
          ..write('drawOrder: $drawOrder, ')
          ..write('isVisible: $isVisible')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(strokeId, sourcePathId, drawOrder, isVisible);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EquippedStroke &&
          other.strokeId == this.strokeId &&
          other.sourcePathId == this.sourcePathId &&
          other.drawOrder == this.drawOrder &&
          other.isVisible == this.isVisible);
}

class EquippedStrokesCompanion extends UpdateCompanion<EquippedStroke> {
  final Value<String> strokeId;
  final Value<String> sourcePathId;
  final Value<int> drawOrder;
  final Value<bool> isVisible;
  final Value<int> rowid;
  const EquippedStrokesCompanion({
    this.strokeId = const Value.absent(),
    this.sourcePathId = const Value.absent(),
    this.drawOrder = const Value.absent(),
    this.isVisible = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EquippedStrokesCompanion.insert({
    required String strokeId,
    required String sourcePathId,
    required int drawOrder,
    this.isVisible = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : strokeId = Value(strokeId),
       sourcePathId = Value(sourcePathId),
       drawOrder = Value(drawOrder);
  static Insertable<EquippedStroke> custom({
    Expression<String>? strokeId,
    Expression<String>? sourcePathId,
    Expression<int>? drawOrder,
    Expression<bool>? isVisible,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (strokeId != null) 'stroke_id': strokeId,
      if (sourcePathId != null) 'source_path_id': sourcePathId,
      if (drawOrder != null) 'draw_order': drawOrder,
      if (isVisible != null) 'is_visible': isVisible,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EquippedStrokesCompanion copyWith({
    Value<String>? strokeId,
    Value<String>? sourcePathId,
    Value<int>? drawOrder,
    Value<bool>? isVisible,
    Value<int>? rowid,
  }) {
    return EquippedStrokesCompanion(
      strokeId: strokeId ?? this.strokeId,
      sourcePathId: sourcePathId ?? this.sourcePathId,
      drawOrder: drawOrder ?? this.drawOrder,
      isVisible: isVisible ?? this.isVisible,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (strokeId.present) {
      map['stroke_id'] = Variable<String>(strokeId.value);
    }
    if (sourcePathId.present) {
      map['source_path_id'] = Variable<String>(sourcePathId.value);
    }
    if (drawOrder.present) {
      map['draw_order'] = Variable<int>(drawOrder.value);
    }
    if (isVisible.present) {
      map['is_visible'] = Variable<bool>(isVisible.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EquippedStrokesCompanion(')
          ..write('strokeId: $strokeId, ')
          ..write('sourcePathId: $sourcePathId, ')
          ..write('drawOrder: $drawOrder, ')
          ..write('isVisible: $isVisible, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtifactItemsTable extends ArtifactItems
    with TableInfo<$ArtifactItemsTable, ArtifactRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtifactItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setPathIdMeta = const VerificationMeta(
    'setPathId',
  );
  @override
  late final GeneratedColumn<String> setPathId = GeneratedColumn<String>(
    'set_path_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rarityIdMeta = const VerificationMeta(
    'rarityId',
  );
  @override
  late final GeneratedColumn<String> rarityId = GeneratedColumn<String>(
    'rarity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemFloorMeta = const VerificationMeta(
    'itemFloor',
  );
  @override
  late final GeneratedColumn<int> itemFloor = GeneratedColumn<int>(
    'item_floor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enhanceLevelMeta = const VerificationMeta(
    'enhanceLevel',
  );
  @override
  late final GeneratedColumn<int> enhanceLevel = GeneratedColumn<int>(
    'enhance_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _equippedSlotIdMeta = const VerificationMeta(
    'equippedSlotId',
  );
  @override
  late final GeneratedColumn<String> equippedSlotId = GeneratedColumn<String>(
    'equipped_slot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mainStatTypeMeta = const VerificationMeta(
    'mainStatType',
  );
  @override
  late final GeneratedColumn<String> mainStatType = GeneratedColumn<String>(
    'main_stat_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mainStatValueMeta = const VerificationMeta(
    'mainStatValue',
  );
  @override
  late final GeneratedColumn<double> mainStatValue = GeneratedColumn<double>(
    'main_stat_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _substatsJsonMeta = const VerificationMeta(
    'substatsJson',
  );
  @override
  late final GeneratedColumn<String> substatsJson = GeneratedColumn<String>(
    'substats_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uniqueEffectIdMeta = const VerificationMeta(
    'uniqueEffectId',
  );
  @override
  late final GeneratedColumn<String> uniqueEffectId = GeneratedColumn<String>(
    'unique_effect_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    setPathId,
    slotId,
    rarityId,
    itemFloor,
    enhanceLevel,
    isLocked,
    equippedSlotId,
    mainStatType,
    mainStatValue,
    substatsJson,
    uniqueEffectId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artifact_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtifactRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('set_path_id')) {
      context.handle(
        _setPathIdMeta,
        setPathId.isAcceptableOrUnknown(data['set_path_id']!, _setPathIdMeta),
      );
    } else if (isInserting) {
      context.missing(_setPathIdMeta);
    }
    if (data.containsKey('slot_id')) {
      context.handle(
        _slotIdMeta,
        slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIdMeta);
    }
    if (data.containsKey('rarity_id')) {
      context.handle(
        _rarityIdMeta,
        rarityId.isAcceptableOrUnknown(data['rarity_id']!, _rarityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rarityIdMeta);
    }
    if (data.containsKey('item_floor')) {
      context.handle(
        _itemFloorMeta,
        itemFloor.isAcceptableOrUnknown(data['item_floor']!, _itemFloorMeta),
      );
    } else if (isInserting) {
      context.missing(_itemFloorMeta);
    }
    if (data.containsKey('enhance_level')) {
      context.handle(
        _enhanceLevelMeta,
        enhanceLevel.isAcceptableOrUnknown(
          data['enhance_level']!,
          _enhanceLevelMeta,
        ),
      );
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    if (data.containsKey('equipped_slot_id')) {
      context.handle(
        _equippedSlotIdMeta,
        equippedSlotId.isAcceptableOrUnknown(
          data['equipped_slot_id']!,
          _equippedSlotIdMeta,
        ),
      );
    }
    if (data.containsKey('main_stat_type')) {
      context.handle(
        _mainStatTypeMeta,
        mainStatType.isAcceptableOrUnknown(
          data['main_stat_type']!,
          _mainStatTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainStatTypeMeta);
    }
    if (data.containsKey('main_stat_value')) {
      context.handle(
        _mainStatValueMeta,
        mainStatValue.isAcceptableOrUnknown(
          data['main_stat_value']!,
          _mainStatValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainStatValueMeta);
    }
    if (data.containsKey('substats_json')) {
      context.handle(
        _substatsJsonMeta,
        substatsJson.isAcceptableOrUnknown(
          data['substats_json']!,
          _substatsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_substatsJsonMeta);
    }
    if (data.containsKey('unique_effect_id')) {
      context.handle(
        _uniqueEffectIdMeta,
        uniqueEffectId.isAcceptableOrUnknown(
          data['unique_effect_id']!,
          _uniqueEffectIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArtifactRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtifactRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      setPathId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_path_id'],
      )!,
      slotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_id'],
      )!,
      rarityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rarity_id'],
      )!,
      itemFloor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_floor'],
      )!,
      enhanceLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enhance_level'],
      )!,
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
      equippedSlotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipped_slot_id'],
      ),
      mainStatType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}main_stat_type'],
      )!,
      mainStatValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}main_stat_value'],
      )!,
      substatsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}substats_json'],
      )!,
      uniqueEffectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unique_effect_id'],
      ),
    );
  }

  @override
  $ArtifactItemsTable createAlias(String alias) {
    return $ArtifactItemsTable(attachedDatabase, alias);
  }
}

class ArtifactRecord extends DataClass implements Insertable<ArtifactRecord> {
  final String id;
  final String setPathId;
  final String slotId;
  final String rarityId;
  final int itemFloor;
  final int enhanceLevel;
  final bool isLocked;
  final String? equippedSlotId;
  final String mainStatType;
  final double mainStatValue;
  final String substatsJson;
  final String? uniqueEffectId;
  const ArtifactRecord({
    required this.id,
    required this.setPathId,
    required this.slotId,
    required this.rarityId,
    required this.itemFloor,
    required this.enhanceLevel,
    required this.isLocked,
    this.equippedSlotId,
    required this.mainStatType,
    required this.mainStatValue,
    required this.substatsJson,
    this.uniqueEffectId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['set_path_id'] = Variable<String>(setPathId);
    map['slot_id'] = Variable<String>(slotId);
    map['rarity_id'] = Variable<String>(rarityId);
    map['item_floor'] = Variable<int>(itemFloor);
    map['enhance_level'] = Variable<int>(enhanceLevel);
    map['is_locked'] = Variable<bool>(isLocked);
    if (!nullToAbsent || equippedSlotId != null) {
      map['equipped_slot_id'] = Variable<String>(equippedSlotId);
    }
    map['main_stat_type'] = Variable<String>(mainStatType);
    map['main_stat_value'] = Variable<double>(mainStatValue);
    map['substats_json'] = Variable<String>(substatsJson);
    if (!nullToAbsent || uniqueEffectId != null) {
      map['unique_effect_id'] = Variable<String>(uniqueEffectId);
    }
    return map;
  }

  ArtifactItemsCompanion toCompanion(bool nullToAbsent) {
    return ArtifactItemsCompanion(
      id: Value(id),
      setPathId: Value(setPathId),
      slotId: Value(slotId),
      rarityId: Value(rarityId),
      itemFloor: Value(itemFloor),
      enhanceLevel: Value(enhanceLevel),
      isLocked: Value(isLocked),
      equippedSlotId: equippedSlotId == null && nullToAbsent
          ? const Value.absent()
          : Value(equippedSlotId),
      mainStatType: Value(mainStatType),
      mainStatValue: Value(mainStatValue),
      substatsJson: Value(substatsJson),
      uniqueEffectId: uniqueEffectId == null && nullToAbsent
          ? const Value.absent()
          : Value(uniqueEffectId),
    );
  }

  factory ArtifactRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtifactRecord(
      id: serializer.fromJson<String>(json['id']),
      setPathId: serializer.fromJson<String>(json['setPathId']),
      slotId: serializer.fromJson<String>(json['slotId']),
      rarityId: serializer.fromJson<String>(json['rarityId']),
      itemFloor: serializer.fromJson<int>(json['itemFloor']),
      enhanceLevel: serializer.fromJson<int>(json['enhanceLevel']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
      equippedSlotId: serializer.fromJson<String?>(json['equippedSlotId']),
      mainStatType: serializer.fromJson<String>(json['mainStatType']),
      mainStatValue: serializer.fromJson<double>(json['mainStatValue']),
      substatsJson: serializer.fromJson<String>(json['substatsJson']),
      uniqueEffectId: serializer.fromJson<String?>(json['uniqueEffectId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'setPathId': serializer.toJson<String>(setPathId),
      'slotId': serializer.toJson<String>(slotId),
      'rarityId': serializer.toJson<String>(rarityId),
      'itemFloor': serializer.toJson<int>(itemFloor),
      'enhanceLevel': serializer.toJson<int>(enhanceLevel),
      'isLocked': serializer.toJson<bool>(isLocked),
      'equippedSlotId': serializer.toJson<String?>(equippedSlotId),
      'mainStatType': serializer.toJson<String>(mainStatType),
      'mainStatValue': serializer.toJson<double>(mainStatValue),
      'substatsJson': serializer.toJson<String>(substatsJson),
      'uniqueEffectId': serializer.toJson<String?>(uniqueEffectId),
    };
  }

  ArtifactRecord copyWith({
    String? id,
    String? setPathId,
    String? slotId,
    String? rarityId,
    int? itemFloor,
    int? enhanceLevel,
    bool? isLocked,
    Value<String?> equippedSlotId = const Value.absent(),
    String? mainStatType,
    double? mainStatValue,
    String? substatsJson,
    Value<String?> uniqueEffectId = const Value.absent(),
  }) => ArtifactRecord(
    id: id ?? this.id,
    setPathId: setPathId ?? this.setPathId,
    slotId: slotId ?? this.slotId,
    rarityId: rarityId ?? this.rarityId,
    itemFloor: itemFloor ?? this.itemFloor,
    enhanceLevel: enhanceLevel ?? this.enhanceLevel,
    isLocked: isLocked ?? this.isLocked,
    equippedSlotId: equippedSlotId.present
        ? equippedSlotId.value
        : this.equippedSlotId,
    mainStatType: mainStatType ?? this.mainStatType,
    mainStatValue: mainStatValue ?? this.mainStatValue,
    substatsJson: substatsJson ?? this.substatsJson,
    uniqueEffectId: uniqueEffectId.present
        ? uniqueEffectId.value
        : this.uniqueEffectId,
  );
  ArtifactRecord copyWithCompanion(ArtifactItemsCompanion data) {
    return ArtifactRecord(
      id: data.id.present ? data.id.value : this.id,
      setPathId: data.setPathId.present ? data.setPathId.value : this.setPathId,
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      rarityId: data.rarityId.present ? data.rarityId.value : this.rarityId,
      itemFloor: data.itemFloor.present ? data.itemFloor.value : this.itemFloor,
      enhanceLevel: data.enhanceLevel.present
          ? data.enhanceLevel.value
          : this.enhanceLevel,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
      equippedSlotId: data.equippedSlotId.present
          ? data.equippedSlotId.value
          : this.equippedSlotId,
      mainStatType: data.mainStatType.present
          ? data.mainStatType.value
          : this.mainStatType,
      mainStatValue: data.mainStatValue.present
          ? data.mainStatValue.value
          : this.mainStatValue,
      substatsJson: data.substatsJson.present
          ? data.substatsJson.value
          : this.substatsJson,
      uniqueEffectId: data.uniqueEffectId.present
          ? data.uniqueEffectId.value
          : this.uniqueEffectId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtifactRecord(')
          ..write('id: $id, ')
          ..write('setPathId: $setPathId, ')
          ..write('slotId: $slotId, ')
          ..write('rarityId: $rarityId, ')
          ..write('itemFloor: $itemFloor, ')
          ..write('enhanceLevel: $enhanceLevel, ')
          ..write('isLocked: $isLocked, ')
          ..write('equippedSlotId: $equippedSlotId, ')
          ..write('mainStatType: $mainStatType, ')
          ..write('mainStatValue: $mainStatValue, ')
          ..write('substatsJson: $substatsJson, ')
          ..write('uniqueEffectId: $uniqueEffectId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    setPathId,
    slotId,
    rarityId,
    itemFloor,
    enhanceLevel,
    isLocked,
    equippedSlotId,
    mainStatType,
    mainStatValue,
    substatsJson,
    uniqueEffectId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtifactRecord &&
          other.id == this.id &&
          other.setPathId == this.setPathId &&
          other.slotId == this.slotId &&
          other.rarityId == this.rarityId &&
          other.itemFloor == this.itemFloor &&
          other.enhanceLevel == this.enhanceLevel &&
          other.isLocked == this.isLocked &&
          other.equippedSlotId == this.equippedSlotId &&
          other.mainStatType == this.mainStatType &&
          other.mainStatValue == this.mainStatValue &&
          other.substatsJson == this.substatsJson &&
          other.uniqueEffectId == this.uniqueEffectId);
}

class ArtifactItemsCompanion extends UpdateCompanion<ArtifactRecord> {
  final Value<String> id;
  final Value<String> setPathId;
  final Value<String> slotId;
  final Value<String> rarityId;
  final Value<int> itemFloor;
  final Value<int> enhanceLevel;
  final Value<bool> isLocked;
  final Value<String?> equippedSlotId;
  final Value<String> mainStatType;
  final Value<double> mainStatValue;
  final Value<String> substatsJson;
  final Value<String?> uniqueEffectId;
  final Value<int> rowid;
  const ArtifactItemsCompanion({
    this.id = const Value.absent(),
    this.setPathId = const Value.absent(),
    this.slotId = const Value.absent(),
    this.rarityId = const Value.absent(),
    this.itemFloor = const Value.absent(),
    this.enhanceLevel = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.equippedSlotId = const Value.absent(),
    this.mainStatType = const Value.absent(),
    this.mainStatValue = const Value.absent(),
    this.substatsJson = const Value.absent(),
    this.uniqueEffectId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtifactItemsCompanion.insert({
    required String id,
    required String setPathId,
    required String slotId,
    required String rarityId,
    required int itemFloor,
    this.enhanceLevel = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.equippedSlotId = const Value.absent(),
    required String mainStatType,
    required double mainStatValue,
    required String substatsJson,
    this.uniqueEffectId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       setPathId = Value(setPathId),
       slotId = Value(slotId),
       rarityId = Value(rarityId),
       itemFloor = Value(itemFloor),
       mainStatType = Value(mainStatType),
       mainStatValue = Value(mainStatValue),
       substatsJson = Value(substatsJson);
  static Insertable<ArtifactRecord> custom({
    Expression<String>? id,
    Expression<String>? setPathId,
    Expression<String>? slotId,
    Expression<String>? rarityId,
    Expression<int>? itemFloor,
    Expression<int>? enhanceLevel,
    Expression<bool>? isLocked,
    Expression<String>? equippedSlotId,
    Expression<String>? mainStatType,
    Expression<double>? mainStatValue,
    Expression<String>? substatsJson,
    Expression<String>? uniqueEffectId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (setPathId != null) 'set_path_id': setPathId,
      if (slotId != null) 'slot_id': slotId,
      if (rarityId != null) 'rarity_id': rarityId,
      if (itemFloor != null) 'item_floor': itemFloor,
      if (enhanceLevel != null) 'enhance_level': enhanceLevel,
      if (isLocked != null) 'is_locked': isLocked,
      if (equippedSlotId != null) 'equipped_slot_id': equippedSlotId,
      if (mainStatType != null) 'main_stat_type': mainStatType,
      if (mainStatValue != null) 'main_stat_value': mainStatValue,
      if (substatsJson != null) 'substats_json': substatsJson,
      if (uniqueEffectId != null) 'unique_effect_id': uniqueEffectId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtifactItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? setPathId,
    Value<String>? slotId,
    Value<String>? rarityId,
    Value<int>? itemFloor,
    Value<int>? enhanceLevel,
    Value<bool>? isLocked,
    Value<String?>? equippedSlotId,
    Value<String>? mainStatType,
    Value<double>? mainStatValue,
    Value<String>? substatsJson,
    Value<String?>? uniqueEffectId,
    Value<int>? rowid,
  }) {
    return ArtifactItemsCompanion(
      id: id ?? this.id,
      setPathId: setPathId ?? this.setPathId,
      slotId: slotId ?? this.slotId,
      rarityId: rarityId ?? this.rarityId,
      itemFloor: itemFloor ?? this.itemFloor,
      enhanceLevel: enhanceLevel ?? this.enhanceLevel,
      isLocked: isLocked ?? this.isLocked,
      equippedSlotId: equippedSlotId ?? this.equippedSlotId,
      mainStatType: mainStatType ?? this.mainStatType,
      mainStatValue: mainStatValue ?? this.mainStatValue,
      substatsJson: substatsJson ?? this.substatsJson,
      uniqueEffectId: uniqueEffectId ?? this.uniqueEffectId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (setPathId.present) {
      map['set_path_id'] = Variable<String>(setPathId.value);
    }
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (rarityId.present) {
      map['rarity_id'] = Variable<String>(rarityId.value);
    }
    if (itemFloor.present) {
      map['item_floor'] = Variable<int>(itemFloor.value);
    }
    if (enhanceLevel.present) {
      map['enhance_level'] = Variable<int>(enhanceLevel.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (equippedSlotId.present) {
      map['equipped_slot_id'] = Variable<String>(equippedSlotId.value);
    }
    if (mainStatType.present) {
      map['main_stat_type'] = Variable<String>(mainStatType.value);
    }
    if (mainStatValue.present) {
      map['main_stat_value'] = Variable<double>(mainStatValue.value);
    }
    if (substatsJson.present) {
      map['substats_json'] = Variable<String>(substatsJson.value);
    }
    if (uniqueEffectId.present) {
      map['unique_effect_id'] = Variable<String>(uniqueEffectId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtifactItemsCompanion(')
          ..write('id: $id, ')
          ..write('setPathId: $setPathId, ')
          ..write('slotId: $slotId, ')
          ..write('rarityId: $rarityId, ')
          ..write('itemFloor: $itemFloor, ')
          ..write('enhanceLevel: $enhanceLevel, ')
          ..write('isLocked: $isLocked, ')
          ..write('equippedSlotId: $equippedSlotId, ')
          ..write('mainStatType: $mainStatType, ')
          ..write('mainStatValue: $mainStatValue, ')
          ..write('substatsJson: $substatsJson, ')
          ..write('uniqueEffectId: $uniqueEffectId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BaseStatUpgradesTable extends BaseStatUpgrades
    with TableInfo<$BaseStatUpgradesTable, BaseStatUpgrade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BaseStatUpgradesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _statIdMeta = const VerificationMeta('statId');
  @override
  late final GeneratedColumn<String> statId = GeneratedColumn<String>(
    'stat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [statId, level];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'base_stat_upgrades';
  @override
  VerificationContext validateIntegrity(
    Insertable<BaseStatUpgrade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stat_id')) {
      context.handle(
        _statIdMeta,
        statId.isAcceptableOrUnknown(data['stat_id']!, _statIdMeta),
      );
    } else if (isInserting) {
      context.missing(_statIdMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {statId};
  @override
  BaseStatUpgrade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BaseStatUpgrade(
      statId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stat_id'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
    );
  }

  @override
  $BaseStatUpgradesTable createAlias(String alias) {
    return $BaseStatUpgradesTable(attachedDatabase, alias);
  }
}

class BaseStatUpgrade extends DataClass implements Insertable<BaseStatUpgrade> {
  final String statId;
  final int level;
  const BaseStatUpgrade({required this.statId, required this.level});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stat_id'] = Variable<String>(statId);
    map['level'] = Variable<int>(level);
    return map;
  }

  BaseStatUpgradesCompanion toCompanion(bool nullToAbsent) {
    return BaseStatUpgradesCompanion(
      statId: Value(statId),
      level: Value(level),
    );
  }

  factory BaseStatUpgrade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BaseStatUpgrade(
      statId: serializer.fromJson<String>(json['statId']),
      level: serializer.fromJson<int>(json['level']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'statId': serializer.toJson<String>(statId),
      'level': serializer.toJson<int>(level),
    };
  }

  BaseStatUpgrade copyWith({String? statId, int? level}) => BaseStatUpgrade(
    statId: statId ?? this.statId,
    level: level ?? this.level,
  );
  BaseStatUpgrade copyWithCompanion(BaseStatUpgradesCompanion data) {
    return BaseStatUpgrade(
      statId: data.statId.present ? data.statId.value : this.statId,
      level: data.level.present ? data.level.value : this.level,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BaseStatUpgrade(')
          ..write('statId: $statId, ')
          ..write('level: $level')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(statId, level);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BaseStatUpgrade &&
          other.statId == this.statId &&
          other.level == this.level);
}

class BaseStatUpgradesCompanion extends UpdateCompanion<BaseStatUpgrade> {
  final Value<String> statId;
  final Value<int> level;
  final Value<int> rowid;
  const BaseStatUpgradesCompanion({
    this.statId = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BaseStatUpgradesCompanion.insert({
    required String statId,
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : statId = Value(statId);
  static Insertable<BaseStatUpgrade> custom({
    Expression<String>? statId,
    Expression<int>? level,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (statId != null) 'stat_id': statId,
      if (level != null) 'level': level,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BaseStatUpgradesCompanion copyWith({
    Value<String>? statId,
    Value<int>? level,
    Value<int>? rowid,
  }) {
    return BaseStatUpgradesCompanion(
      statId: statId ?? this.statId,
      level: level ?? this.level,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (statId.present) {
      map['stat_id'] = Variable<String>(statId.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BaseStatUpgradesCompanion(')
          ..write('statId: $statId, ')
          ..write('level: $level, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BossShrineUpgradesTable extends BossShrineUpgrades
    with TableInfo<$BossShrineUpgradesTable, BossShrineUpgrade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BossShrineUpgradesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shrineIdMeta = const VerificationMeta(
    'shrineId',
  );
  @override
  late final GeneratedColumn<String> shrineId = GeneratedColumn<String>(
    'shrine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [shrineId, level];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'boss_shrine_upgrades';
  @override
  VerificationContext validateIntegrity(
    Insertable<BossShrineUpgrade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shrine_id')) {
      context.handle(
        _shrineIdMeta,
        shrineId.isAcceptableOrUnknown(data['shrine_id']!, _shrineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shrineIdMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shrineId};
  @override
  BossShrineUpgrade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BossShrineUpgrade(
      shrineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shrine_id'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
    );
  }

  @override
  $BossShrineUpgradesTable createAlias(String alias) {
    return $BossShrineUpgradesTable(attachedDatabase, alias);
  }
}

class BossShrineUpgrade extends DataClass
    implements Insertable<BossShrineUpgrade> {
  final String shrineId;
  final int level;
  const BossShrineUpgrade({required this.shrineId, required this.level});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shrine_id'] = Variable<String>(shrineId);
    map['level'] = Variable<int>(level);
    return map;
  }

  BossShrineUpgradesCompanion toCompanion(bool nullToAbsent) {
    return BossShrineUpgradesCompanion(
      shrineId: Value(shrineId),
      level: Value(level),
    );
  }

  factory BossShrineUpgrade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BossShrineUpgrade(
      shrineId: serializer.fromJson<String>(json['shrineId']),
      level: serializer.fromJson<int>(json['level']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shrineId': serializer.toJson<String>(shrineId),
      'level': serializer.toJson<int>(level),
    };
  }

  BossShrineUpgrade copyWith({String? shrineId, int? level}) =>
      BossShrineUpgrade(
        shrineId: shrineId ?? this.shrineId,
        level: level ?? this.level,
      );
  BossShrineUpgrade copyWithCompanion(BossShrineUpgradesCompanion data) {
    return BossShrineUpgrade(
      shrineId: data.shrineId.present ? data.shrineId.value : this.shrineId,
      level: data.level.present ? data.level.value : this.level,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BossShrineUpgrade(')
          ..write('shrineId: $shrineId, ')
          ..write('level: $level')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(shrineId, level);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BossShrineUpgrade &&
          other.shrineId == this.shrineId &&
          other.level == this.level);
}

class BossShrineUpgradesCompanion extends UpdateCompanion<BossShrineUpgrade> {
  final Value<String> shrineId;
  final Value<int> level;
  final Value<int> rowid;
  const BossShrineUpgradesCompanion({
    this.shrineId = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BossShrineUpgradesCompanion.insert({
    required String shrineId,
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : shrineId = Value(shrineId);
  static Insertable<BossShrineUpgrade> custom({
    Expression<String>? shrineId,
    Expression<int>? level,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shrineId != null) 'shrine_id': shrineId,
      if (level != null) 'level': level,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BossShrineUpgradesCompanion copyWith({
    Value<String>? shrineId,
    Value<int>? level,
    Value<int>? rowid,
  }) {
    return BossShrineUpgradesCompanion(
      shrineId: shrineId ?? this.shrineId,
      level: level ?? this.level,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shrineId.present) {
      map['shrine_id'] = Variable<String>(shrineId.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BossShrineUpgradesCompanion(')
          ..write('shrineId: $shrineId, ')
          ..write('level: $level, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GachaBannerStatesTable extends GachaBannerStates
    with TableInfo<$GachaBannerStatesTable, GachaBannerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GachaBannerStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bannerIdMeta = const VerificationMeta(
    'bannerId',
  );
  @override
  late final GeneratedColumn<String> bannerId = GeneratedColumn<String>(
    'banner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pityCountMeta = const VerificationMeta(
    'pityCount',
  );
  @override
  late final GeneratedColumn<int> pityCount = GeneratedColumn<int>(
    'pity_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPullsMeta = const VerificationMeta(
    'totalPulls',
  );
  @override
  late final GeneratedColumn<int> totalPulls = GeneratedColumn<int>(
    'total_pulls',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _guaranteedFeaturedMeta =
      const VerificationMeta('guaranteedFeatured');
  @override
  late final GeneratedColumn<bool> guaranteedFeatured = GeneratedColumn<bool>(
    'guaranteed_featured',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("guaranteed_featured" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bannerId,
    pityCount,
    totalPulls,
    guaranteedFeatured,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gacha_banner_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<GachaBannerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('banner_id')) {
      context.handle(
        _bannerIdMeta,
        bannerId.isAcceptableOrUnknown(data['banner_id']!, _bannerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bannerIdMeta);
    }
    if (data.containsKey('pity_count')) {
      context.handle(
        _pityCountMeta,
        pityCount.isAcceptableOrUnknown(data['pity_count']!, _pityCountMeta),
      );
    }
    if (data.containsKey('total_pulls')) {
      context.handle(
        _totalPullsMeta,
        totalPulls.isAcceptableOrUnknown(data['total_pulls']!, _totalPullsMeta),
      );
    }
    if (data.containsKey('guaranteed_featured')) {
      context.handle(
        _guaranteedFeaturedMeta,
        guaranteedFeatured.isAcceptableOrUnknown(
          data['guaranteed_featured']!,
          _guaranteedFeaturedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bannerId};
  @override
  GachaBannerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GachaBannerRecord(
      bannerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_id'],
      )!,
      pityCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pity_count'],
      )!,
      totalPulls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pulls'],
      )!,
      guaranteedFeatured: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}guaranteed_featured'],
      )!,
    );
  }

  @override
  $GachaBannerStatesTable createAlias(String alias) {
    return $GachaBannerStatesTable(attachedDatabase, alias);
  }
}

class GachaBannerRecord extends DataClass
    implements Insertable<GachaBannerRecord> {
  final String bannerId;
  final int pityCount;
  final int totalPulls;
  final bool guaranteedFeatured;
  const GachaBannerRecord({
    required this.bannerId,
    required this.pityCount,
    required this.totalPulls,
    required this.guaranteedFeatured,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['banner_id'] = Variable<String>(bannerId);
    map['pity_count'] = Variable<int>(pityCount);
    map['total_pulls'] = Variable<int>(totalPulls);
    map['guaranteed_featured'] = Variable<bool>(guaranteedFeatured);
    return map;
  }

  GachaBannerStatesCompanion toCompanion(bool nullToAbsent) {
    return GachaBannerStatesCompanion(
      bannerId: Value(bannerId),
      pityCount: Value(pityCount),
      totalPulls: Value(totalPulls),
      guaranteedFeatured: Value(guaranteedFeatured),
    );
  }

  factory GachaBannerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GachaBannerRecord(
      bannerId: serializer.fromJson<String>(json['bannerId']),
      pityCount: serializer.fromJson<int>(json['pityCount']),
      totalPulls: serializer.fromJson<int>(json['totalPulls']),
      guaranteedFeatured: serializer.fromJson<bool>(json['guaranteedFeatured']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bannerId': serializer.toJson<String>(bannerId),
      'pityCount': serializer.toJson<int>(pityCount),
      'totalPulls': serializer.toJson<int>(totalPulls),
      'guaranteedFeatured': serializer.toJson<bool>(guaranteedFeatured),
    };
  }

  GachaBannerRecord copyWith({
    String? bannerId,
    int? pityCount,
    int? totalPulls,
    bool? guaranteedFeatured,
  }) => GachaBannerRecord(
    bannerId: bannerId ?? this.bannerId,
    pityCount: pityCount ?? this.pityCount,
    totalPulls: totalPulls ?? this.totalPulls,
    guaranteedFeatured: guaranteedFeatured ?? this.guaranteedFeatured,
  );
  GachaBannerRecord copyWithCompanion(GachaBannerStatesCompanion data) {
    return GachaBannerRecord(
      bannerId: data.bannerId.present ? data.bannerId.value : this.bannerId,
      pityCount: data.pityCount.present ? data.pityCount.value : this.pityCount,
      totalPulls: data.totalPulls.present
          ? data.totalPulls.value
          : this.totalPulls,
      guaranteedFeatured: data.guaranteedFeatured.present
          ? data.guaranteedFeatured.value
          : this.guaranteedFeatured,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GachaBannerRecord(')
          ..write('bannerId: $bannerId, ')
          ..write('pityCount: $pityCount, ')
          ..write('totalPulls: $totalPulls, ')
          ..write('guaranteedFeatured: $guaranteedFeatured')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bannerId, pityCount, totalPulls, guaranteedFeatured);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GachaBannerRecord &&
          other.bannerId == this.bannerId &&
          other.pityCount == this.pityCount &&
          other.totalPulls == this.totalPulls &&
          other.guaranteedFeatured == this.guaranteedFeatured);
}

class GachaBannerStatesCompanion extends UpdateCompanion<GachaBannerRecord> {
  final Value<String> bannerId;
  final Value<int> pityCount;
  final Value<int> totalPulls;
  final Value<bool> guaranteedFeatured;
  final Value<int> rowid;
  const GachaBannerStatesCompanion({
    this.bannerId = const Value.absent(),
    this.pityCount = const Value.absent(),
    this.totalPulls = const Value.absent(),
    this.guaranteedFeatured = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GachaBannerStatesCompanion.insert({
    required String bannerId,
    this.pityCount = const Value.absent(),
    this.totalPulls = const Value.absent(),
    this.guaranteedFeatured = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bannerId = Value(bannerId);
  static Insertable<GachaBannerRecord> custom({
    Expression<String>? bannerId,
    Expression<int>? pityCount,
    Expression<int>? totalPulls,
    Expression<bool>? guaranteedFeatured,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bannerId != null) 'banner_id': bannerId,
      if (pityCount != null) 'pity_count': pityCount,
      if (totalPulls != null) 'total_pulls': totalPulls,
      if (guaranteedFeatured != null) 'guaranteed_featured': guaranteedFeatured,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GachaBannerStatesCompanion copyWith({
    Value<String>? bannerId,
    Value<int>? pityCount,
    Value<int>? totalPulls,
    Value<bool>? guaranteedFeatured,
    Value<int>? rowid,
  }) {
    return GachaBannerStatesCompanion(
      bannerId: bannerId ?? this.bannerId,
      pityCount: pityCount ?? this.pityCount,
      totalPulls: totalPulls ?? this.totalPulls,
      guaranteedFeatured: guaranteedFeatured ?? this.guaranteedFeatured,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bannerId.present) {
      map['banner_id'] = Variable<String>(bannerId.value);
    }
    if (pityCount.present) {
      map['pity_count'] = Variable<int>(pityCount.value);
    }
    if (totalPulls.present) {
      map['total_pulls'] = Variable<int>(totalPulls.value);
    }
    if (guaranteedFeatured.present) {
      map['guaranteed_featured'] = Variable<bool>(guaranteedFeatured.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GachaBannerStatesCompanion(')
          ..write('bannerId: $bannerId, ')
          ..write('pityCount: $pityCount, ')
          ..write('totalPulls: $totalPulls, ')
          ..write('guaranteedFeatured: $guaranteedFeatured, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrandTrialsTable extends GrandTrials
    with TableInfo<$GrandTrialsTable, GrandTrialRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrandTrialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trialIdMeta = const VerificationMeta(
    'trialId',
  );
  @override
  late final GeneratedColumn<String> trialId = GeneratedColumn<String>(
    'trial_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _highestTierClearedMeta =
      const VerificationMeta('highestTierCleared');
  @override
  late final GeneratedColumn<int> highestTierCleared = GeneratedColumn<int>(
    'highest_tier_cleared',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bestDamageMantissaMeta =
      const VerificationMeta('bestDamageMantissa');
  @override
  late final GeneratedColumn<double> bestDamageMantissa =
      GeneratedColumn<double>(
        'best_damage_mantissa',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _bestDamageExponentMeta =
      const VerificationMeta('bestDamageExponent');
  @override
  late final GeneratedColumn<int> bestDamageExponent = GeneratedColumn<int>(
    'best_damage_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fastestClearSecondsMeta =
      const VerificationMeta('fastestClearSeconds');
  @override
  late final GeneratedColumn<double> fastestClearSeconds =
      GeneratedColumn<double>(
        'fastest_clear_seconds',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _firstClearedAtMeta = const VerificationMeta(
    'firstClearedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstClearedAt =
      GeneratedColumn<DateTime>(
        'first_cleared_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    trialId,
    displayName,
    highestTierCleared,
    bestDamageMantissa,
    bestDamageExponent,
    fastestClearSeconds,
    firstClearedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grand_trials';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrandTrialRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('trial_id')) {
      context.handle(
        _trialIdMeta,
        trialId.isAcceptableOrUnknown(data['trial_id']!, _trialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trialIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('highest_tier_cleared')) {
      context.handle(
        _highestTierClearedMeta,
        highestTierCleared.isAcceptableOrUnknown(
          data['highest_tier_cleared']!,
          _highestTierClearedMeta,
        ),
      );
    }
    if (data.containsKey('best_damage_mantissa')) {
      context.handle(
        _bestDamageMantissaMeta,
        bestDamageMantissa.isAcceptableOrUnknown(
          data['best_damage_mantissa']!,
          _bestDamageMantissaMeta,
        ),
      );
    }
    if (data.containsKey('best_damage_exponent')) {
      context.handle(
        _bestDamageExponentMeta,
        bestDamageExponent.isAcceptableOrUnknown(
          data['best_damage_exponent']!,
          _bestDamageExponentMeta,
        ),
      );
    }
    if (data.containsKey('fastest_clear_seconds')) {
      context.handle(
        _fastestClearSecondsMeta,
        fastestClearSeconds.isAcceptableOrUnknown(
          data['fastest_clear_seconds']!,
          _fastestClearSecondsMeta,
        ),
      );
    }
    if (data.containsKey('first_cleared_at')) {
      context.handle(
        _firstClearedAtMeta,
        firstClearedAt.isAcceptableOrUnknown(
          data['first_cleared_at']!,
          _firstClearedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trialId};
  @override
  GrandTrialRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrandTrialRow(
      trialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trial_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      highestTierCleared: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highest_tier_cleared'],
      )!,
      bestDamageMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}best_damage_mantissa'],
      )!,
      bestDamageExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_damage_exponent'],
      )!,
      fastestClearSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fastest_clear_seconds'],
      ),
      firstClearedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_cleared_at'],
      ),
    );
  }

  @override
  $GrandTrialsTable createAlias(String alias) {
    return $GrandTrialsTable(attachedDatabase, alias);
  }
}

class GrandTrialRow extends DataClass implements Insertable<GrandTrialRow> {
  final String trialId;
  final String displayName;
  final int highestTierCleared;
  final double bestDamageMantissa;
  final int bestDamageExponent;
  final double? fastestClearSeconds;
  final DateTime? firstClearedAt;
  const GrandTrialRow({
    required this.trialId,
    required this.displayName,
    required this.highestTierCleared,
    required this.bestDamageMantissa,
    required this.bestDamageExponent,
    this.fastestClearSeconds,
    this.firstClearedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['trial_id'] = Variable<String>(trialId);
    map['display_name'] = Variable<String>(displayName);
    map['highest_tier_cleared'] = Variable<int>(highestTierCleared);
    map['best_damage_mantissa'] = Variable<double>(bestDamageMantissa);
    map['best_damage_exponent'] = Variable<int>(bestDamageExponent);
    if (!nullToAbsent || fastestClearSeconds != null) {
      map['fastest_clear_seconds'] = Variable<double>(fastestClearSeconds);
    }
    if (!nullToAbsent || firstClearedAt != null) {
      map['first_cleared_at'] = Variable<DateTime>(firstClearedAt);
    }
    return map;
  }

  GrandTrialsCompanion toCompanion(bool nullToAbsent) {
    return GrandTrialsCompanion(
      trialId: Value(trialId),
      displayName: Value(displayName),
      highestTierCleared: Value(highestTierCleared),
      bestDamageMantissa: Value(bestDamageMantissa),
      bestDamageExponent: Value(bestDamageExponent),
      fastestClearSeconds: fastestClearSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(fastestClearSeconds),
      firstClearedAt: firstClearedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstClearedAt),
    );
  }

  factory GrandTrialRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrandTrialRow(
      trialId: serializer.fromJson<String>(json['trialId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      highestTierCleared: serializer.fromJson<int>(json['highestTierCleared']),
      bestDamageMantissa: serializer.fromJson<double>(
        json['bestDamageMantissa'],
      ),
      bestDamageExponent: serializer.fromJson<int>(json['bestDamageExponent']),
      fastestClearSeconds: serializer.fromJson<double?>(
        json['fastestClearSeconds'],
      ),
      firstClearedAt: serializer.fromJson<DateTime?>(json['firstClearedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'trialId': serializer.toJson<String>(trialId),
      'displayName': serializer.toJson<String>(displayName),
      'highestTierCleared': serializer.toJson<int>(highestTierCleared),
      'bestDamageMantissa': serializer.toJson<double>(bestDamageMantissa),
      'bestDamageExponent': serializer.toJson<int>(bestDamageExponent),
      'fastestClearSeconds': serializer.toJson<double?>(fastestClearSeconds),
      'firstClearedAt': serializer.toJson<DateTime?>(firstClearedAt),
    };
  }

  GrandTrialRow copyWith({
    String? trialId,
    String? displayName,
    int? highestTierCleared,
    double? bestDamageMantissa,
    int? bestDamageExponent,
    Value<double?> fastestClearSeconds = const Value.absent(),
    Value<DateTime?> firstClearedAt = const Value.absent(),
  }) => GrandTrialRow(
    trialId: trialId ?? this.trialId,
    displayName: displayName ?? this.displayName,
    highestTierCleared: highestTierCleared ?? this.highestTierCleared,
    bestDamageMantissa: bestDamageMantissa ?? this.bestDamageMantissa,
    bestDamageExponent: bestDamageExponent ?? this.bestDamageExponent,
    fastestClearSeconds: fastestClearSeconds.present
        ? fastestClearSeconds.value
        : this.fastestClearSeconds,
    firstClearedAt: firstClearedAt.present
        ? firstClearedAt.value
        : this.firstClearedAt,
  );
  GrandTrialRow copyWithCompanion(GrandTrialsCompanion data) {
    return GrandTrialRow(
      trialId: data.trialId.present ? data.trialId.value : this.trialId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      highestTierCleared: data.highestTierCleared.present
          ? data.highestTierCleared.value
          : this.highestTierCleared,
      bestDamageMantissa: data.bestDamageMantissa.present
          ? data.bestDamageMantissa.value
          : this.bestDamageMantissa,
      bestDamageExponent: data.bestDamageExponent.present
          ? data.bestDamageExponent.value
          : this.bestDamageExponent,
      fastestClearSeconds: data.fastestClearSeconds.present
          ? data.fastestClearSeconds.value
          : this.fastestClearSeconds,
      firstClearedAt: data.firstClearedAt.present
          ? data.firstClearedAt.value
          : this.firstClearedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrandTrialRow(')
          ..write('trialId: $trialId, ')
          ..write('displayName: $displayName, ')
          ..write('highestTierCleared: $highestTierCleared, ')
          ..write('bestDamageMantissa: $bestDamageMantissa, ')
          ..write('bestDamageExponent: $bestDamageExponent, ')
          ..write('fastestClearSeconds: $fastestClearSeconds, ')
          ..write('firstClearedAt: $firstClearedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    trialId,
    displayName,
    highestTierCleared,
    bestDamageMantissa,
    bestDamageExponent,
    fastestClearSeconds,
    firstClearedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrandTrialRow &&
          other.trialId == this.trialId &&
          other.displayName == this.displayName &&
          other.highestTierCleared == this.highestTierCleared &&
          other.bestDamageMantissa == this.bestDamageMantissa &&
          other.bestDamageExponent == this.bestDamageExponent &&
          other.fastestClearSeconds == this.fastestClearSeconds &&
          other.firstClearedAt == this.firstClearedAt);
}

class GrandTrialsCompanion extends UpdateCompanion<GrandTrialRow> {
  final Value<String> trialId;
  final Value<String> displayName;
  final Value<int> highestTierCleared;
  final Value<double> bestDamageMantissa;
  final Value<int> bestDamageExponent;
  final Value<double?> fastestClearSeconds;
  final Value<DateTime?> firstClearedAt;
  final Value<int> rowid;
  const GrandTrialsCompanion({
    this.trialId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.highestTierCleared = const Value.absent(),
    this.bestDamageMantissa = const Value.absent(),
    this.bestDamageExponent = const Value.absent(),
    this.fastestClearSeconds = const Value.absent(),
    this.firstClearedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrandTrialsCompanion.insert({
    required String trialId,
    required String displayName,
    this.highestTierCleared = const Value.absent(),
    this.bestDamageMantissa = const Value.absent(),
    this.bestDamageExponent = const Value.absent(),
    this.fastestClearSeconds = const Value.absent(),
    this.firstClearedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trialId = Value(trialId),
       displayName = Value(displayName);
  static Insertable<GrandTrialRow> custom({
    Expression<String>? trialId,
    Expression<String>? displayName,
    Expression<int>? highestTierCleared,
    Expression<double>? bestDamageMantissa,
    Expression<int>? bestDamageExponent,
    Expression<double>? fastestClearSeconds,
    Expression<DateTime>? firstClearedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trialId != null) 'trial_id': trialId,
      if (displayName != null) 'display_name': displayName,
      if (highestTierCleared != null)
        'highest_tier_cleared': highestTierCleared,
      if (bestDamageMantissa != null)
        'best_damage_mantissa': bestDamageMantissa,
      if (bestDamageExponent != null)
        'best_damage_exponent': bestDamageExponent,
      if (fastestClearSeconds != null)
        'fastest_clear_seconds': fastestClearSeconds,
      if (firstClearedAt != null) 'first_cleared_at': firstClearedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrandTrialsCompanion copyWith({
    Value<String>? trialId,
    Value<String>? displayName,
    Value<int>? highestTierCleared,
    Value<double>? bestDamageMantissa,
    Value<int>? bestDamageExponent,
    Value<double?>? fastestClearSeconds,
    Value<DateTime?>? firstClearedAt,
    Value<int>? rowid,
  }) {
    return GrandTrialsCompanion(
      trialId: trialId ?? this.trialId,
      displayName: displayName ?? this.displayName,
      highestTierCleared: highestTierCleared ?? this.highestTierCleared,
      bestDamageMantissa: bestDamageMantissa ?? this.bestDamageMantissa,
      bestDamageExponent: bestDamageExponent ?? this.bestDamageExponent,
      fastestClearSeconds: fastestClearSeconds ?? this.fastestClearSeconds,
      firstClearedAt: firstClearedAt ?? this.firstClearedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trialId.present) {
      map['trial_id'] = Variable<String>(trialId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (highestTierCleared.present) {
      map['highest_tier_cleared'] = Variable<int>(highestTierCleared.value);
    }
    if (bestDamageMantissa.present) {
      map['best_damage_mantissa'] = Variable<double>(bestDamageMantissa.value);
    }
    if (bestDamageExponent.present) {
      map['best_damage_exponent'] = Variable<int>(bestDamageExponent.value);
    }
    if (fastestClearSeconds.present) {
      map['fastest_clear_seconds'] = Variable<double>(
        fastestClearSeconds.value,
      );
    }
    if (firstClearedAt.present) {
      map['first_cleared_at'] = Variable<DateTime>(firstClearedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrandTrialsCompanion(')
          ..write('trialId: $trialId, ')
          ..write('displayName: $displayName, ')
          ..write('highestTierCleared: $highestTierCleared, ')
          ..write('bestDamageMantissa: $bestDamageMantissa, ')
          ..write('bestDamageExponent: $bestDamageExponent, ')
          ..write('fastestClearSeconds: $fastestClearSeconds, ')
          ..write('firstClearedAt: $firstClearedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScribeProfilesTable extends ScribeProfiles
    with TableInfo<$ScribeProfilesTable, ScribeProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScribeProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Scribe'),
  );
  static const VerificationMeta _activeTitleMeta = const VerificationMeta(
    'activeTitle',
  );
  @override
  late final GeneratedColumn<String> activeTitle = GeneratedColumn<String>(
    'active_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('The Spotless'),
  );
  static const VerificationMeta _hankoRadicalMeta = const VerificationMeta(
    'hankoRadical',
  );
  @override
  late final GeneratedColumn<String> hankoRadical = GeneratedColumn<String>(
    'hanko_radical',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('一'),
  );
  static const VerificationMeta _peakDpsExponentMeta = const VerificationMeta(
    'peakDpsExponent',
  );
  @override
  late final GeneratedColumn<int> peakDpsExponent = GeneratedColumn<int>(
    'peak_dps_exponent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _peakDpsMantissaMeta = const VerificationMeta(
    'peakDpsMantissa',
  );
  @override
  late final GeneratedColumn<double> peakDpsMantissa = GeneratedColumn<double>(
    'peak_dps_mantissa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    username,
    activeTitle,
    hankoRadical,
    peakDpsExponent,
    peakDpsMantissa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scribe_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScribeProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('active_title')) {
      context.handle(
        _activeTitleMeta,
        activeTitle.isAcceptableOrUnknown(
          data['active_title']!,
          _activeTitleMeta,
        ),
      );
    }
    if (data.containsKey('hanko_radical')) {
      context.handle(
        _hankoRadicalMeta,
        hankoRadical.isAcceptableOrUnknown(
          data['hanko_radical']!,
          _hankoRadicalMeta,
        ),
      );
    }
    if (data.containsKey('peak_dps_exponent')) {
      context.handle(
        _peakDpsExponentMeta,
        peakDpsExponent.isAcceptableOrUnknown(
          data['peak_dps_exponent']!,
          _peakDpsExponentMeta,
        ),
      );
    }
    if (data.containsKey('peak_dps_mantissa')) {
      context.handle(
        _peakDpsMantissaMeta,
        peakDpsMantissa.isAcceptableOrUnknown(
          data['peak_dps_mantissa']!,
          _peakDpsMantissaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScribeProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScribeProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      activeTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_title'],
      )!,
      hankoRadical: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hanko_radical'],
      )!,
      peakDpsExponent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}peak_dps_exponent'],
      )!,
      peakDpsMantissa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peak_dps_mantissa'],
      )!,
    );
  }

  @override
  $ScribeProfilesTable createAlias(String alias) {
    return $ScribeProfilesTable(attachedDatabase, alias);
  }
}

class ScribeProfileRow extends DataClass
    implements Insertable<ScribeProfileRow> {
  final int id;
  final String username;
  final String activeTitle;
  final String hankoRadical;
  final int peakDpsExponent;
  final double peakDpsMantissa;
  const ScribeProfileRow({
    required this.id,
    required this.username,
    required this.activeTitle,
    required this.hankoRadical,
    required this.peakDpsExponent,
    required this.peakDpsMantissa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['username'] = Variable<String>(username);
    map['active_title'] = Variable<String>(activeTitle);
    map['hanko_radical'] = Variable<String>(hankoRadical);
    map['peak_dps_exponent'] = Variable<int>(peakDpsExponent);
    map['peak_dps_mantissa'] = Variable<double>(peakDpsMantissa);
    return map;
  }

  ScribeProfilesCompanion toCompanion(bool nullToAbsent) {
    return ScribeProfilesCompanion(
      id: Value(id),
      username: Value(username),
      activeTitle: Value(activeTitle),
      hankoRadical: Value(hankoRadical),
      peakDpsExponent: Value(peakDpsExponent),
      peakDpsMantissa: Value(peakDpsMantissa),
    );
  }

  factory ScribeProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScribeProfileRow(
      id: serializer.fromJson<int>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      activeTitle: serializer.fromJson<String>(json['activeTitle']),
      hankoRadical: serializer.fromJson<String>(json['hankoRadical']),
      peakDpsExponent: serializer.fromJson<int>(json['peakDpsExponent']),
      peakDpsMantissa: serializer.fromJson<double>(json['peakDpsMantissa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'username': serializer.toJson<String>(username),
      'activeTitle': serializer.toJson<String>(activeTitle),
      'hankoRadical': serializer.toJson<String>(hankoRadical),
      'peakDpsExponent': serializer.toJson<int>(peakDpsExponent),
      'peakDpsMantissa': serializer.toJson<double>(peakDpsMantissa),
    };
  }

  ScribeProfileRow copyWith({
    int? id,
    String? username,
    String? activeTitle,
    String? hankoRadical,
    int? peakDpsExponent,
    double? peakDpsMantissa,
  }) => ScribeProfileRow(
    id: id ?? this.id,
    username: username ?? this.username,
    activeTitle: activeTitle ?? this.activeTitle,
    hankoRadical: hankoRadical ?? this.hankoRadical,
    peakDpsExponent: peakDpsExponent ?? this.peakDpsExponent,
    peakDpsMantissa: peakDpsMantissa ?? this.peakDpsMantissa,
  );
  ScribeProfileRow copyWithCompanion(ScribeProfilesCompanion data) {
    return ScribeProfileRow(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      activeTitle: data.activeTitle.present
          ? data.activeTitle.value
          : this.activeTitle,
      hankoRadical: data.hankoRadical.present
          ? data.hankoRadical.value
          : this.hankoRadical,
      peakDpsExponent: data.peakDpsExponent.present
          ? data.peakDpsExponent.value
          : this.peakDpsExponent,
      peakDpsMantissa: data.peakDpsMantissa.present
          ? data.peakDpsMantissa.value
          : this.peakDpsMantissa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScribeProfileRow(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('activeTitle: $activeTitle, ')
          ..write('hankoRadical: $hankoRadical, ')
          ..write('peakDpsExponent: $peakDpsExponent, ')
          ..write('peakDpsMantissa: $peakDpsMantissa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    username,
    activeTitle,
    hankoRadical,
    peakDpsExponent,
    peakDpsMantissa,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScribeProfileRow &&
          other.id == this.id &&
          other.username == this.username &&
          other.activeTitle == this.activeTitle &&
          other.hankoRadical == this.hankoRadical &&
          other.peakDpsExponent == this.peakDpsExponent &&
          other.peakDpsMantissa == this.peakDpsMantissa);
}

class ScribeProfilesCompanion extends UpdateCompanion<ScribeProfileRow> {
  final Value<int> id;
  final Value<String> username;
  final Value<String> activeTitle;
  final Value<String> hankoRadical;
  final Value<int> peakDpsExponent;
  final Value<double> peakDpsMantissa;
  const ScribeProfilesCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.activeTitle = const Value.absent(),
    this.hankoRadical = const Value.absent(),
    this.peakDpsExponent = const Value.absent(),
    this.peakDpsMantissa = const Value.absent(),
  });
  ScribeProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.activeTitle = const Value.absent(),
    this.hankoRadical = const Value.absent(),
    this.peakDpsExponent = const Value.absent(),
    this.peakDpsMantissa = const Value.absent(),
  });
  static Insertable<ScribeProfileRow> custom({
    Expression<int>? id,
    Expression<String>? username,
    Expression<String>? activeTitle,
    Expression<String>? hankoRadical,
    Expression<int>? peakDpsExponent,
    Expression<double>? peakDpsMantissa,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (activeTitle != null) 'active_title': activeTitle,
      if (hankoRadical != null) 'hanko_radical': hankoRadical,
      if (peakDpsExponent != null) 'peak_dps_exponent': peakDpsExponent,
      if (peakDpsMantissa != null) 'peak_dps_mantissa': peakDpsMantissa,
    });
  }

  ScribeProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? username,
    Value<String>? activeTitle,
    Value<String>? hankoRadical,
    Value<int>? peakDpsExponent,
    Value<double>? peakDpsMantissa,
  }) {
    return ScribeProfilesCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      activeTitle: activeTitle ?? this.activeTitle,
      hankoRadical: hankoRadical ?? this.hankoRadical,
      peakDpsExponent: peakDpsExponent ?? this.peakDpsExponent,
      peakDpsMantissa: peakDpsMantissa ?? this.peakDpsMantissa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (activeTitle.present) {
      map['active_title'] = Variable<String>(activeTitle.value);
    }
    if (hankoRadical.present) {
      map['hanko_radical'] = Variable<String>(hankoRadical.value);
    }
    if (peakDpsExponent.present) {
      map['peak_dps_exponent'] = Variable<int>(peakDpsExponent.value);
    }
    if (peakDpsMantissa.present) {
      map['peak_dps_mantissa'] = Variable<double>(peakDpsMantissa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScribeProfilesCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('activeTitle: $activeTitle, ')
          ..write('hankoRadical: $hankoRadical, ')
          ..write('peakDpsExponent: $peakDpsExponent, ')
          ..write('peakDpsMantissa: $peakDpsMantissa')
          ..write(')'))
        .toString();
  }
}

class $ScribeMilestoneTitlesTable extends ScribeMilestoneTitles
    with TableInfo<$ScribeMilestoneTitlesTable, ScribeMilestoneTitleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScribeMilestoneTitlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleKeyMeta = const VerificationMeta(
    'titleKey',
  );
  @override
  late final GeneratedColumn<String> titleKey = GeneratedColumn<String>(
    'title_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayTitleMeta = const VerificationMeta(
    'displayTitle',
  );
  @override
  late final GeneratedColumn<String> displayTitle = GeneratedColumn<String>(
    'display_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isUnlockedMeta = const VerificationMeta(
    'isUnlocked',
  );
  @override
  late final GeneratedColumn<bool> isUnlocked = GeneratedColumn<bool>(
    'is_unlocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unlocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    titleKey,
    displayTitle,
    isUnlocked,
    unlockedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scribe_milestone_titles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScribeMilestoneTitleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title_key')) {
      context.handle(
        _titleKeyMeta,
        titleKey.isAcceptableOrUnknown(data['title_key']!, _titleKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_titleKeyMeta);
    }
    if (data.containsKey('display_title')) {
      context.handle(
        _displayTitleMeta,
        displayTitle.isAcceptableOrUnknown(
          data['display_title']!,
          _displayTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayTitleMeta);
    }
    if (data.containsKey('is_unlocked')) {
      context.handle(
        _isUnlockedMeta,
        isUnlocked.isAcceptableOrUnknown(data['is_unlocked']!, _isUnlockedMeta),
      );
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {titleKey};
  @override
  ScribeMilestoneTitleRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScribeMilestoneTitleRow(
      titleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_key'],
      )!,
      displayTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_title'],
      )!,
      isUnlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unlocked'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      ),
    );
  }

  @override
  $ScribeMilestoneTitlesTable createAlias(String alias) {
    return $ScribeMilestoneTitlesTable(attachedDatabase, alias);
  }
}

class ScribeMilestoneTitleRow extends DataClass
    implements Insertable<ScribeMilestoneTitleRow> {
  final String titleKey;
  final String displayTitle;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  const ScribeMilestoneTitleRow({
    required this.titleKey,
    required this.displayTitle,
    required this.isUnlocked,
    this.unlockedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title_key'] = Variable<String>(titleKey);
    map['display_title'] = Variable<String>(displayTitle);
    map['is_unlocked'] = Variable<bool>(isUnlocked);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    }
    return map;
  }

  ScribeMilestoneTitlesCompanion toCompanion(bool nullToAbsent) {
    return ScribeMilestoneTitlesCompanion(
      titleKey: Value(titleKey),
      displayTitle: Value(displayTitle),
      isUnlocked: Value(isUnlocked),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
    );
  }

  factory ScribeMilestoneTitleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScribeMilestoneTitleRow(
      titleKey: serializer.fromJson<String>(json['titleKey']),
      displayTitle: serializer.fromJson<String>(json['displayTitle']),
      isUnlocked: serializer.fromJson<bool>(json['isUnlocked']),
      unlockedAt: serializer.fromJson<DateTime?>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'titleKey': serializer.toJson<String>(titleKey),
      'displayTitle': serializer.toJson<String>(displayTitle),
      'isUnlocked': serializer.toJson<bool>(isUnlocked),
      'unlockedAt': serializer.toJson<DateTime?>(unlockedAt),
    };
  }

  ScribeMilestoneTitleRow copyWith({
    String? titleKey,
    String? displayTitle,
    bool? isUnlocked,
    Value<DateTime?> unlockedAt = const Value.absent(),
  }) => ScribeMilestoneTitleRow(
    titleKey: titleKey ?? this.titleKey,
    displayTitle: displayTitle ?? this.displayTitle,
    isUnlocked: isUnlocked ?? this.isUnlocked,
    unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
  );
  ScribeMilestoneTitleRow copyWithCompanion(
    ScribeMilestoneTitlesCompanion data,
  ) {
    return ScribeMilestoneTitleRow(
      titleKey: data.titleKey.present ? data.titleKey.value : this.titleKey,
      displayTitle: data.displayTitle.present
          ? data.displayTitle.value
          : this.displayTitle,
      isUnlocked: data.isUnlocked.present
          ? data.isUnlocked.value
          : this.isUnlocked,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScribeMilestoneTitleRow(')
          ..write('titleKey: $titleKey, ')
          ..write('displayTitle: $displayTitle, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(titleKey, displayTitle, isUnlocked, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScribeMilestoneTitleRow &&
          other.titleKey == this.titleKey &&
          other.displayTitle == this.displayTitle &&
          other.isUnlocked == this.isUnlocked &&
          other.unlockedAt == this.unlockedAt);
}

class ScribeMilestoneTitlesCompanion
    extends UpdateCompanion<ScribeMilestoneTitleRow> {
  final Value<String> titleKey;
  final Value<String> displayTitle;
  final Value<bool> isUnlocked;
  final Value<DateTime?> unlockedAt;
  final Value<int> rowid;
  const ScribeMilestoneTitlesCompanion({
    this.titleKey = const Value.absent(),
    this.displayTitle = const Value.absent(),
    this.isUnlocked = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScribeMilestoneTitlesCompanion.insert({
    required String titleKey,
    required String displayTitle,
    this.isUnlocked = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : titleKey = Value(titleKey),
       displayTitle = Value(displayTitle);
  static Insertable<ScribeMilestoneTitleRow> custom({
    Expression<String>? titleKey,
    Expression<String>? displayTitle,
    Expression<bool>? isUnlocked,
    Expression<DateTime>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (titleKey != null) 'title_key': titleKey,
      if (displayTitle != null) 'display_title': displayTitle,
      if (isUnlocked != null) 'is_unlocked': isUnlocked,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScribeMilestoneTitlesCompanion copyWith({
    Value<String>? titleKey,
    Value<String>? displayTitle,
    Value<bool>? isUnlocked,
    Value<DateTime?>? unlockedAt,
    Value<int>? rowid,
  }) {
    return ScribeMilestoneTitlesCompanion(
      titleKey: titleKey ?? this.titleKey,
      displayTitle: displayTitle ?? this.displayTitle,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (titleKey.present) {
      map['title_key'] = Variable<String>(titleKey.value);
    }
    if (displayTitle.present) {
      map['display_title'] = Variable<String>(displayTitle.value);
    }
    if (isUnlocked.present) {
      map['is_unlocked'] = Variable<bool>(isUnlocked.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScribeMilestoneTitlesCompanion(')
          ..write('titleKey: $titleKey, ')
          ..write('displayTitle: $displayTitle, ')
          ..write('isUnlocked: $isUnlocked, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayerProfilesTable playerProfiles = $PlayerProfilesTable(this);
  late final $PathMasteriesTable pathMasteries = $PathMasteriesTable(this);
  late final $InventoryMaterialsTable inventoryMaterials =
      $InventoryMaterialsTable(this);
  late final $DisciplineSocketsTable disciplineSockets =
      $DisciplineSocketsTable(this);
  late final $EquippedStrokesTable equippedStrokes = $EquippedStrokesTable(
    this,
  );
  late final $ArtifactItemsTable artifactItems = $ArtifactItemsTable(this);
  late final $BaseStatUpgradesTable baseStatUpgrades = $BaseStatUpgradesTable(
    this,
  );
  late final $BossShrineUpgradesTable bossShrineUpgrades =
      $BossShrineUpgradesTable(this);
  late final $GachaBannerStatesTable gachaBannerStates =
      $GachaBannerStatesTable(this);
  late final $GrandTrialsTable grandTrials = $GrandTrialsTable(this);
  late final $ScribeProfilesTable scribeProfiles = $ScribeProfilesTable(this);
  late final $ScribeMilestoneTitlesTable scribeMilestoneTitles =
      $ScribeMilestoneTitlesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    playerProfiles,
    pathMasteries,
    inventoryMaterials,
    disciplineSockets,
    equippedStrokes,
    artifactItems,
    baseStatUpgrades,
    bossShrineUpgrades,
    gachaBannerStates,
    grandTrials,
    scribeProfiles,
    scribeMilestoneTitles,
  ];
}

typedef $$PlayerProfilesTableCreateCompanionBuilder =
    PlayerProfilesCompanion Function({
      Value<int> id,
      Value<int> currentFloor,
      Value<int> highestFloor,
      Value<int> floorKills,
      Value<bool> autoAdvance,
      Value<String> activePathId,
      required int lastEpochMs,
      Value<double> dpsCachedMantissa,
      Value<int> dpsCachedExponent,
      Value<double> expPerSecMantissa,
      Value<int> expPerSecExponent,
      Value<double> avgKillSeconds,
      Value<bool> reduceFlash,
      Value<bool> hapticsEnabled,
      Value<String> themeMode,
      Value<double> goldMantissa,
      Value<int> goldExponent,
      Value<double> inkDustMantissa,
      Value<int> inkDustExponent,
      Value<int> bossSeals,
      Value<int> reforgeStones,
      Value<int> autoSalvageRarity,
      Value<bool> tutorialCompleted,
      Value<String> specialtyBuyMode,
      Value<bool> autoUpgradeArtifacts,
      Value<int> characterLevel,
      Value<double> characterExpMantissa,
      Value<int> characterExpExponent,
      Value<int> oracleInk,
      Value<int> relicShards,
      Value<int> claimedPullMilestonesMask,
    });
typedef $$PlayerProfilesTableUpdateCompanionBuilder =
    PlayerProfilesCompanion Function({
      Value<int> id,
      Value<int> currentFloor,
      Value<int> highestFloor,
      Value<int> floorKills,
      Value<bool> autoAdvance,
      Value<String> activePathId,
      Value<int> lastEpochMs,
      Value<double> dpsCachedMantissa,
      Value<int> dpsCachedExponent,
      Value<double> expPerSecMantissa,
      Value<int> expPerSecExponent,
      Value<double> avgKillSeconds,
      Value<bool> reduceFlash,
      Value<bool> hapticsEnabled,
      Value<String> themeMode,
      Value<double> goldMantissa,
      Value<int> goldExponent,
      Value<double> inkDustMantissa,
      Value<int> inkDustExponent,
      Value<int> bossSeals,
      Value<int> reforgeStones,
      Value<int> autoSalvageRarity,
      Value<bool> tutorialCompleted,
      Value<String> specialtyBuyMode,
      Value<bool> autoUpgradeArtifacts,
      Value<int> characterLevel,
      Value<double> characterExpMantissa,
      Value<int> characterExpExponent,
      Value<int> oracleInk,
      Value<int> relicShards,
      Value<int> claimedPullMilestonesMask,
    });

class $$PlayerProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerProfilesTable> {
  $$PlayerProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentFloor => $composableBuilder(
    column: $table.currentFloor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highestFloor => $composableBuilder(
    column: $table.highestFloor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get floorKills => $composableBuilder(
    column: $table.floorKills,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoAdvance => $composableBuilder(
    column: $table.autoAdvance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activePathId => $composableBuilder(
    column: $table.activePathId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastEpochMs => $composableBuilder(
    column: $table.lastEpochMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dpsCachedMantissa => $composableBuilder(
    column: $table.dpsCachedMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dpsCachedExponent => $composableBuilder(
    column: $table.dpsCachedExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get expPerSecMantissa => $composableBuilder(
    column: $table.expPerSecMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expPerSecExponent => $composableBuilder(
    column: $table.expPerSecExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgKillSeconds => $composableBuilder(
    column: $table.avgKillSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reduceFlash => $composableBuilder(
    column: $table.reduceFlash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hapticsEnabled => $composableBuilder(
    column: $table.hapticsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get goldMantissa => $composableBuilder(
    column: $table.goldMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goldExponent => $composableBuilder(
    column: $table.goldExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get inkDustMantissa => $composableBuilder(
    column: $table.inkDustMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inkDustExponent => $composableBuilder(
    column: $table.inkDustExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bossSeals => $composableBuilder(
    column: $table.bossSeals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reforgeStones => $composableBuilder(
    column: $table.reforgeStones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoSalvageRarity => $composableBuilder(
    column: $table.autoSalvageRarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tutorialCompleted => $composableBuilder(
    column: $table.tutorialCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specialtyBuyMode => $composableBuilder(
    column: $table.specialtyBuyMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoUpgradeArtifacts => $composableBuilder(
    column: $table.autoUpgradeArtifacts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get characterLevel => $composableBuilder(
    column: $table.characterLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get characterExpMantissa => $composableBuilder(
    column: $table.characterExpMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get characterExpExponent => $composableBuilder(
    column: $table.characterExpExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oracleInk => $composableBuilder(
    column: $table.oracleInk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get relicShards => $composableBuilder(
    column: $table.relicShards,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimedPullMilestonesMask => $composableBuilder(
    column: $table.claimedPullMilestonesMask,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerProfilesTable> {
  $$PlayerProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentFloor => $composableBuilder(
    column: $table.currentFloor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highestFloor => $composableBuilder(
    column: $table.highestFloor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get floorKills => $composableBuilder(
    column: $table.floorKills,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoAdvance => $composableBuilder(
    column: $table.autoAdvance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activePathId => $composableBuilder(
    column: $table.activePathId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastEpochMs => $composableBuilder(
    column: $table.lastEpochMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dpsCachedMantissa => $composableBuilder(
    column: $table.dpsCachedMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dpsCachedExponent => $composableBuilder(
    column: $table.dpsCachedExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get expPerSecMantissa => $composableBuilder(
    column: $table.expPerSecMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expPerSecExponent => $composableBuilder(
    column: $table.expPerSecExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgKillSeconds => $composableBuilder(
    column: $table.avgKillSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reduceFlash => $composableBuilder(
    column: $table.reduceFlash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hapticsEnabled => $composableBuilder(
    column: $table.hapticsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get goldMantissa => $composableBuilder(
    column: $table.goldMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goldExponent => $composableBuilder(
    column: $table.goldExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get inkDustMantissa => $composableBuilder(
    column: $table.inkDustMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inkDustExponent => $composableBuilder(
    column: $table.inkDustExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bossSeals => $composableBuilder(
    column: $table.bossSeals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reforgeStones => $composableBuilder(
    column: $table.reforgeStones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoSalvageRarity => $composableBuilder(
    column: $table.autoSalvageRarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tutorialCompleted => $composableBuilder(
    column: $table.tutorialCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specialtyBuyMode => $composableBuilder(
    column: $table.specialtyBuyMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoUpgradeArtifacts => $composableBuilder(
    column: $table.autoUpgradeArtifacts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get characterLevel => $composableBuilder(
    column: $table.characterLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get characterExpMantissa => $composableBuilder(
    column: $table.characterExpMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get characterExpExponent => $composableBuilder(
    column: $table.characterExpExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oracleInk => $composableBuilder(
    column: $table.oracleInk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get relicShards => $composableBuilder(
    column: $table.relicShards,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimedPullMilestonesMask => $composableBuilder(
    column: $table.claimedPullMilestonesMask,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerProfilesTable> {
  $$PlayerProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentFloor => $composableBuilder(
    column: $table.currentFloor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get highestFloor => $composableBuilder(
    column: $table.highestFloor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get floorKills => $composableBuilder(
    column: $table.floorKills,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoAdvance => $composableBuilder(
    column: $table.autoAdvance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activePathId => $composableBuilder(
    column: $table.activePathId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastEpochMs => $composableBuilder(
    column: $table.lastEpochMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dpsCachedMantissa => $composableBuilder(
    column: $table.dpsCachedMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dpsCachedExponent => $composableBuilder(
    column: $table.dpsCachedExponent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get expPerSecMantissa => $composableBuilder(
    column: $table.expPerSecMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expPerSecExponent => $composableBuilder(
    column: $table.expPerSecExponent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgKillSeconds => $composableBuilder(
    column: $table.avgKillSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reduceFlash => $composableBuilder(
    column: $table.reduceFlash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hapticsEnabled => $composableBuilder(
    column: $table.hapticsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<double> get goldMantissa => $composableBuilder(
    column: $table.goldMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get goldExponent => $composableBuilder(
    column: $table.goldExponent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get inkDustMantissa => $composableBuilder(
    column: $table.inkDustMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get inkDustExponent => $composableBuilder(
    column: $table.inkDustExponent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bossSeals =>
      $composableBuilder(column: $table.bossSeals, builder: (column) => column);

  GeneratedColumn<int> get reforgeStones => $composableBuilder(
    column: $table.reforgeStones,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoSalvageRarity => $composableBuilder(
    column: $table.autoSalvageRarity,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get tutorialCompleted => $composableBuilder(
    column: $table.tutorialCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get specialtyBuyMode => $composableBuilder(
    column: $table.specialtyBuyMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoUpgradeArtifacts => $composableBuilder(
    column: $table.autoUpgradeArtifacts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get characterLevel => $composableBuilder(
    column: $table.characterLevel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get characterExpMantissa => $composableBuilder(
    column: $table.characterExpMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get characterExpExponent => $composableBuilder(
    column: $table.characterExpExponent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get oracleInk =>
      $composableBuilder(column: $table.oracleInk, builder: (column) => column);

  GeneratedColumn<int> get relicShards => $composableBuilder(
    column: $table.relicShards,
    builder: (column) => column,
  );

  GeneratedColumn<int> get claimedPullMilestonesMask => $composableBuilder(
    column: $table.claimedPullMilestonesMask,
    builder: (column) => column,
  );
}

class $$PlayerProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerProfilesTable,
          PlayerProfile,
          $$PlayerProfilesTableFilterComposer,
          $$PlayerProfilesTableOrderingComposer,
          $$PlayerProfilesTableAnnotationComposer,
          $$PlayerProfilesTableCreateCompanionBuilder,
          $$PlayerProfilesTableUpdateCompanionBuilder,
          (
            PlayerProfile,
            BaseReferences<_$AppDatabase, $PlayerProfilesTable, PlayerProfile>,
          ),
          PlayerProfile,
          PrefetchHooks Function()
        > {
  $$PlayerProfilesTableTableManager(
    _$AppDatabase db,
    $PlayerProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentFloor = const Value.absent(),
                Value<int> highestFloor = const Value.absent(),
                Value<int> floorKills = const Value.absent(),
                Value<bool> autoAdvance = const Value.absent(),
                Value<String> activePathId = const Value.absent(),
                Value<int> lastEpochMs = const Value.absent(),
                Value<double> dpsCachedMantissa = const Value.absent(),
                Value<int> dpsCachedExponent = const Value.absent(),
                Value<double> expPerSecMantissa = const Value.absent(),
                Value<int> expPerSecExponent = const Value.absent(),
                Value<double> avgKillSeconds = const Value.absent(),
                Value<bool> reduceFlash = const Value.absent(),
                Value<bool> hapticsEnabled = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<double> goldMantissa = const Value.absent(),
                Value<int> goldExponent = const Value.absent(),
                Value<double> inkDustMantissa = const Value.absent(),
                Value<int> inkDustExponent = const Value.absent(),
                Value<int> bossSeals = const Value.absent(),
                Value<int> reforgeStones = const Value.absent(),
                Value<int> autoSalvageRarity = const Value.absent(),
                Value<bool> tutorialCompleted = const Value.absent(),
                Value<String> specialtyBuyMode = const Value.absent(),
                Value<bool> autoUpgradeArtifacts = const Value.absent(),
                Value<int> characterLevel = const Value.absent(),
                Value<double> characterExpMantissa = const Value.absent(),
                Value<int> characterExpExponent = const Value.absent(),
                Value<int> oracleInk = const Value.absent(),
                Value<int> relicShards = const Value.absent(),
                Value<int> claimedPullMilestonesMask = const Value.absent(),
              }) => PlayerProfilesCompanion(
                id: id,
                currentFloor: currentFloor,
                highestFloor: highestFloor,
                floorKills: floorKills,
                autoAdvance: autoAdvance,
                activePathId: activePathId,
                lastEpochMs: lastEpochMs,
                dpsCachedMantissa: dpsCachedMantissa,
                dpsCachedExponent: dpsCachedExponent,
                expPerSecMantissa: expPerSecMantissa,
                expPerSecExponent: expPerSecExponent,
                avgKillSeconds: avgKillSeconds,
                reduceFlash: reduceFlash,
                hapticsEnabled: hapticsEnabled,
                themeMode: themeMode,
                goldMantissa: goldMantissa,
                goldExponent: goldExponent,
                inkDustMantissa: inkDustMantissa,
                inkDustExponent: inkDustExponent,
                bossSeals: bossSeals,
                reforgeStones: reforgeStones,
                autoSalvageRarity: autoSalvageRarity,
                tutorialCompleted: tutorialCompleted,
                specialtyBuyMode: specialtyBuyMode,
                autoUpgradeArtifacts: autoUpgradeArtifacts,
                characterLevel: characterLevel,
                characterExpMantissa: characterExpMantissa,
                characterExpExponent: characterExpExponent,
                oracleInk: oracleInk,
                relicShards: relicShards,
                claimedPullMilestonesMask: claimedPullMilestonesMask,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentFloor = const Value.absent(),
                Value<int> highestFloor = const Value.absent(),
                Value<int> floorKills = const Value.absent(),
                Value<bool> autoAdvance = const Value.absent(),
                Value<String> activePathId = const Value.absent(),
                required int lastEpochMs,
                Value<double> dpsCachedMantissa = const Value.absent(),
                Value<int> dpsCachedExponent = const Value.absent(),
                Value<double> expPerSecMantissa = const Value.absent(),
                Value<int> expPerSecExponent = const Value.absent(),
                Value<double> avgKillSeconds = const Value.absent(),
                Value<bool> reduceFlash = const Value.absent(),
                Value<bool> hapticsEnabled = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<double> goldMantissa = const Value.absent(),
                Value<int> goldExponent = const Value.absent(),
                Value<double> inkDustMantissa = const Value.absent(),
                Value<int> inkDustExponent = const Value.absent(),
                Value<int> bossSeals = const Value.absent(),
                Value<int> reforgeStones = const Value.absent(),
                Value<int> autoSalvageRarity = const Value.absent(),
                Value<bool> tutorialCompleted = const Value.absent(),
                Value<String> specialtyBuyMode = const Value.absent(),
                Value<bool> autoUpgradeArtifacts = const Value.absent(),
                Value<int> characterLevel = const Value.absent(),
                Value<double> characterExpMantissa = const Value.absent(),
                Value<int> characterExpExponent = const Value.absent(),
                Value<int> oracleInk = const Value.absent(),
                Value<int> relicShards = const Value.absent(),
                Value<int> claimedPullMilestonesMask = const Value.absent(),
              }) => PlayerProfilesCompanion.insert(
                id: id,
                currentFloor: currentFloor,
                highestFloor: highestFloor,
                floorKills: floorKills,
                autoAdvance: autoAdvance,
                activePathId: activePathId,
                lastEpochMs: lastEpochMs,
                dpsCachedMantissa: dpsCachedMantissa,
                dpsCachedExponent: dpsCachedExponent,
                expPerSecMantissa: expPerSecMantissa,
                expPerSecExponent: expPerSecExponent,
                avgKillSeconds: avgKillSeconds,
                reduceFlash: reduceFlash,
                hapticsEnabled: hapticsEnabled,
                themeMode: themeMode,
                goldMantissa: goldMantissa,
                goldExponent: goldExponent,
                inkDustMantissa: inkDustMantissa,
                inkDustExponent: inkDustExponent,
                bossSeals: bossSeals,
                reforgeStones: reforgeStones,
                autoSalvageRarity: autoSalvageRarity,
                tutorialCompleted: tutorialCompleted,
                specialtyBuyMode: specialtyBuyMode,
                autoUpgradeArtifacts: autoUpgradeArtifacts,
                characterLevel: characterLevel,
                characterExpMantissa: characterExpMantissa,
                characterExpExponent: characterExpExponent,
                oracleInk: oracleInk,
                relicShards: relicShards,
                claimedPullMilestonesMask: claimedPullMilestonesMask,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerProfilesTable, PlayerProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlayerProfilesTable,
                    PlayerProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerProfilesTable,
      PlayerProfile,
      $$PlayerProfilesTableFilterComposer,
      $$PlayerProfilesTableOrderingComposer,
      $$PlayerProfilesTableAnnotationComposer,
      $$PlayerProfilesTableCreateCompanionBuilder,
      $$PlayerProfilesTableUpdateCompanionBuilder,
      (
        PlayerProfile,
        BaseReferences<_$AppDatabase, $PlayerProfilesTable, PlayerProfile>,
      ),
      PlayerProfile,
      PrefetchHooks Function()
    >;
typedef $$PathMasteriesTableCreateCompanionBuilder =
    PathMasteriesCompanion Function({
      required String pathId,
      Value<int> currentLevel,
      Value<double> expMantissa,
      Value<int> expExponent,
      Value<int> statLevel,
      Value<bool> isMastered,
      Value<int?> masteredAtEpochMs,
      Value<bool> isUnlocked,
      Value<int> constellationLevel,
      Value<int> rowid,
    });
typedef $$PathMasteriesTableUpdateCompanionBuilder =
    PathMasteriesCompanion Function({
      Value<String> pathId,
      Value<int> currentLevel,
      Value<double> expMantissa,
      Value<int> expExponent,
      Value<int> statLevel,
      Value<bool> isMastered,
      Value<int?> masteredAtEpochMs,
      Value<bool> isUnlocked,
      Value<int> constellationLevel,
      Value<int> rowid,
    });

class $$PathMasteriesTableFilterComposer
    extends Composer<_$AppDatabase, $PathMasteriesTable> {
  $$PathMasteriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pathId => $composableBuilder(
    column: $table.pathId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentLevel => $composableBuilder(
    column: $table.currentLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get expMantissa => $composableBuilder(
    column: $table.expMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expExponent => $composableBuilder(
    column: $table.expExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statLevel => $composableBuilder(
    column: $table.statLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMastered => $composableBuilder(
    column: $table.isMastered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get masteredAtEpochMs => $composableBuilder(
    column: $table.masteredAtEpochMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get constellationLevel => $composableBuilder(
    column: $table.constellationLevel,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PathMasteriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PathMasteriesTable> {
  $$PathMasteriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pathId => $composableBuilder(
    column: $table.pathId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentLevel => $composableBuilder(
    column: $table.currentLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get expMantissa => $composableBuilder(
    column: $table.expMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expExponent => $composableBuilder(
    column: $table.expExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statLevel => $composableBuilder(
    column: $table.statLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMastered => $composableBuilder(
    column: $table.isMastered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get masteredAtEpochMs => $composableBuilder(
    column: $table.masteredAtEpochMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get constellationLevel => $composableBuilder(
    column: $table.constellationLevel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PathMasteriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PathMasteriesTable> {
  $$PathMasteriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pathId =>
      $composableBuilder(column: $table.pathId, builder: (column) => column);

  GeneratedColumn<int> get currentLevel => $composableBuilder(
    column: $table.currentLevel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get expMantissa => $composableBuilder(
    column: $table.expMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expExponent => $composableBuilder(
    column: $table.expExponent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statLevel =>
      $composableBuilder(column: $table.statLevel, builder: (column) => column);

  GeneratedColumn<bool> get isMastered => $composableBuilder(
    column: $table.isMastered,
    builder: (column) => column,
  );

  GeneratedColumn<int> get masteredAtEpochMs => $composableBuilder(
    column: $table.masteredAtEpochMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => column,
  );

  GeneratedColumn<int> get constellationLevel => $composableBuilder(
    column: $table.constellationLevel,
    builder: (column) => column,
  );
}

class $$PathMasteriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PathMasteriesTable,
          PathMastery,
          $$PathMasteriesTableFilterComposer,
          $$PathMasteriesTableOrderingComposer,
          $$PathMasteriesTableAnnotationComposer,
          $$PathMasteriesTableCreateCompanionBuilder,
          $$PathMasteriesTableUpdateCompanionBuilder,
          (
            PathMastery,
            BaseReferences<_$AppDatabase, $PathMasteriesTable, PathMastery>,
          ),
          PathMastery,
          PrefetchHooks Function()
        > {
  $$PathMasteriesTableTableManager(_$AppDatabase db, $PathMasteriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PathMasteriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PathMasteriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PathMasteriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> pathId = const Value.absent(),
                Value<int> currentLevel = const Value.absent(),
                Value<double> expMantissa = const Value.absent(),
                Value<int> expExponent = const Value.absent(),
                Value<int> statLevel = const Value.absent(),
                Value<bool> isMastered = const Value.absent(),
                Value<int?> masteredAtEpochMs = const Value.absent(),
                Value<bool> isUnlocked = const Value.absent(),
                Value<int> constellationLevel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PathMasteriesCompanion(
                pathId: pathId,
                currentLevel: currentLevel,
                expMantissa: expMantissa,
                expExponent: expExponent,
                statLevel: statLevel,
                isMastered: isMastered,
                masteredAtEpochMs: masteredAtEpochMs,
                isUnlocked: isUnlocked,
                constellationLevel: constellationLevel,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String pathId,
                Value<int> currentLevel = const Value.absent(),
                Value<double> expMantissa = const Value.absent(),
                Value<int> expExponent = const Value.absent(),
                Value<int> statLevel = const Value.absent(),
                Value<bool> isMastered = const Value.absent(),
                Value<int?> masteredAtEpochMs = const Value.absent(),
                Value<bool> isUnlocked = const Value.absent(),
                Value<int> constellationLevel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PathMasteriesCompanion.insert(
                pathId: pathId,
                currentLevel: currentLevel,
                expMantissa: expMantissa,
                expExponent: expExponent,
                statLevel: statLevel,
                isMastered: isMastered,
                masteredAtEpochMs: masteredAtEpochMs,
                isUnlocked: isUnlocked,
                constellationLevel: constellationLevel,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PathMasteriesTable, PathMastery>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PathMasteriesTable,
                    PathMastery
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PathMasteriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PathMasteriesTable,
      PathMastery,
      $$PathMasteriesTableFilterComposer,
      $$PathMasteriesTableOrderingComposer,
      $$PathMasteriesTableAnnotationComposer,
      $$PathMasteriesTableCreateCompanionBuilder,
      $$PathMasteriesTableUpdateCompanionBuilder,
      (
        PathMastery,
        BaseReferences<_$AppDatabase, $PathMasteriesTable, PathMastery>,
      ),
      PathMastery,
      PrefetchHooks Function()
    >;
typedef $$InventoryMaterialsTableCreateCompanionBuilder =
    InventoryMaterialsCompanion Function({
      required String materialId,
      Value<double> amountMantissa,
      Value<int> amountExponent,
      Value<int> rowid,
    });
typedef $$InventoryMaterialsTableUpdateCompanionBuilder =
    InventoryMaterialsCompanion Function({
      Value<String> materialId,
      Value<double> amountMantissa,
      Value<int> amountExponent,
      Value<int> rowid,
    });

class $$InventoryMaterialsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryMaterialsTable> {
  $$InventoryMaterialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amountMantissa => $composableBuilder(
    column: $table.amountMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountExponent => $composableBuilder(
    column: $table.amountExponent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InventoryMaterialsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryMaterialsTable> {
  $$InventoryMaterialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amountMantissa => $composableBuilder(
    column: $table.amountMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountExponent => $composableBuilder(
    column: $table.amountExponent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InventoryMaterialsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryMaterialsTable> {
  $$InventoryMaterialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amountMantissa => $composableBuilder(
    column: $table.amountMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountExponent => $composableBuilder(
    column: $table.amountExponent,
    builder: (column) => column,
  );
}

class $$InventoryMaterialsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryMaterialsTable,
          InventoryMaterial,
          $$InventoryMaterialsTableFilterComposer,
          $$InventoryMaterialsTableOrderingComposer,
          $$InventoryMaterialsTableAnnotationComposer,
          $$InventoryMaterialsTableCreateCompanionBuilder,
          $$InventoryMaterialsTableUpdateCompanionBuilder,
          (
            InventoryMaterial,
            BaseReferences<
              _$AppDatabase,
              $InventoryMaterialsTable,
              InventoryMaterial
            >,
          ),
          InventoryMaterial,
          PrefetchHooks Function()
        > {
  $$InventoryMaterialsTableTableManager(
    _$AppDatabase db,
    $InventoryMaterialsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryMaterialsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryMaterialsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryMaterialsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> materialId = const Value.absent(),
                Value<double> amountMantissa = const Value.absent(),
                Value<int> amountExponent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryMaterialsCompanion(
                materialId: materialId,
                amountMantissa: amountMantissa,
                amountExponent: amountExponent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String materialId,
                Value<double> amountMantissa = const Value.absent(),
                Value<int> amountExponent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryMaterialsCompanion.insert(
                materialId: materialId,
                amountMantissa: amountMantissa,
                amountExponent: amountExponent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryMaterialsTable, InventoryMaterial>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $InventoryMaterialsTable,
                    InventoryMaterial
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InventoryMaterialsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryMaterialsTable,
      InventoryMaterial,
      $$InventoryMaterialsTableFilterComposer,
      $$InventoryMaterialsTableOrderingComposer,
      $$InventoryMaterialsTableAnnotationComposer,
      $$InventoryMaterialsTableCreateCompanionBuilder,
      $$InventoryMaterialsTableUpdateCompanionBuilder,
      (
        InventoryMaterial,
        BaseReferences<
          _$AppDatabase,
          $InventoryMaterialsTable,
          InventoryMaterial
        >,
      ),
      InventoryMaterial,
      PrefetchHooks Function()
    >;
typedef $$DisciplineSocketsTableCreateCompanionBuilder =
    DisciplineSocketsCompanion Function({
      Value<int> socketIndex,
      Value<String?> equippedPathUltimate,
    });
typedef $$DisciplineSocketsTableUpdateCompanionBuilder =
    DisciplineSocketsCompanion Function({
      Value<int> socketIndex,
      Value<String?> equippedPathUltimate,
    });

class $$DisciplineSocketsTableFilterComposer
    extends Composer<_$AppDatabase, $DisciplineSocketsTable> {
  $$DisciplineSocketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get socketIndex => $composableBuilder(
    column: $table.socketIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equippedPathUltimate => $composableBuilder(
    column: $table.equippedPathUltimate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DisciplineSocketsTableOrderingComposer
    extends Composer<_$AppDatabase, $DisciplineSocketsTable> {
  $$DisciplineSocketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get socketIndex => $composableBuilder(
    column: $table.socketIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equippedPathUltimate => $composableBuilder(
    column: $table.equippedPathUltimate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DisciplineSocketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DisciplineSocketsTable> {
  $$DisciplineSocketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get socketIndex => $composableBuilder(
    column: $table.socketIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equippedPathUltimate => $composableBuilder(
    column: $table.equippedPathUltimate,
    builder: (column) => column,
  );
}

class $$DisciplineSocketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DisciplineSocketsTable,
          DisciplineSocket,
          $$DisciplineSocketsTableFilterComposer,
          $$DisciplineSocketsTableOrderingComposer,
          $$DisciplineSocketsTableAnnotationComposer,
          $$DisciplineSocketsTableCreateCompanionBuilder,
          $$DisciplineSocketsTableUpdateCompanionBuilder,
          (
            DisciplineSocket,
            BaseReferences<
              _$AppDatabase,
              $DisciplineSocketsTable,
              DisciplineSocket
            >,
          ),
          DisciplineSocket,
          PrefetchHooks Function()
        > {
  $$DisciplineSocketsTableTableManager(
    _$AppDatabase db,
    $DisciplineSocketsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DisciplineSocketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DisciplineSocketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DisciplineSocketsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> socketIndex = const Value.absent(),
                Value<String?> equippedPathUltimate = const Value.absent(),
              }) => DisciplineSocketsCompanion(
                socketIndex: socketIndex,
                equippedPathUltimate: equippedPathUltimate,
              ),
          createCompanionCallback:
              ({
                Value<int> socketIndex = const Value.absent(),
                Value<String?> equippedPathUltimate = const Value.absent(),
              }) => DisciplineSocketsCompanion.insert(
                socketIndex: socketIndex,
                equippedPathUltimate: equippedPathUltimate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DisciplineSocketsTable, DisciplineSocket>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DisciplineSocketsTable,
                    DisciplineSocket
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DisciplineSocketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DisciplineSocketsTable,
      DisciplineSocket,
      $$DisciplineSocketsTableFilterComposer,
      $$DisciplineSocketsTableOrderingComposer,
      $$DisciplineSocketsTableAnnotationComposer,
      $$DisciplineSocketsTableCreateCompanionBuilder,
      $$DisciplineSocketsTableUpdateCompanionBuilder,
      (
        DisciplineSocket,
        BaseReferences<
          _$AppDatabase,
          $DisciplineSocketsTable,
          DisciplineSocket
        >,
      ),
      DisciplineSocket,
      PrefetchHooks Function()
    >;
typedef $$EquippedStrokesTableCreateCompanionBuilder =
    EquippedStrokesCompanion Function({
      required String strokeId,
      required String sourcePathId,
      required int drawOrder,
      Value<bool> isVisible,
      Value<int> rowid,
    });
typedef $$EquippedStrokesTableUpdateCompanionBuilder =
    EquippedStrokesCompanion Function({
      Value<String> strokeId,
      Value<String> sourcePathId,
      Value<int> drawOrder,
      Value<bool> isVisible,
      Value<int> rowid,
    });

class $$EquippedStrokesTableFilterComposer
    extends Composer<_$AppDatabase, $EquippedStrokesTable> {
  $$EquippedStrokesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get strokeId => $composableBuilder(
    column: $table.strokeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePathId => $composableBuilder(
    column: $table.sourcePathId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get drawOrder => $composableBuilder(
    column: $table.drawOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EquippedStrokesTableOrderingComposer
    extends Composer<_$AppDatabase, $EquippedStrokesTable> {
  $$EquippedStrokesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get strokeId => $composableBuilder(
    column: $table.strokeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePathId => $composableBuilder(
    column: $table.sourcePathId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get drawOrder => $composableBuilder(
    column: $table.drawOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EquippedStrokesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EquippedStrokesTable> {
  $$EquippedStrokesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get strokeId =>
      $composableBuilder(column: $table.strokeId, builder: (column) => column);

  GeneratedColumn<String> get sourcePathId => $composableBuilder(
    column: $table.sourcePathId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get drawOrder =>
      $composableBuilder(column: $table.drawOrder, builder: (column) => column);

  GeneratedColumn<bool> get isVisible =>
      $composableBuilder(column: $table.isVisible, builder: (column) => column);
}

class $$EquippedStrokesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EquippedStrokesTable,
          EquippedStroke,
          $$EquippedStrokesTableFilterComposer,
          $$EquippedStrokesTableOrderingComposer,
          $$EquippedStrokesTableAnnotationComposer,
          $$EquippedStrokesTableCreateCompanionBuilder,
          $$EquippedStrokesTableUpdateCompanionBuilder,
          (
            EquippedStroke,
            BaseReferences<
              _$AppDatabase,
              $EquippedStrokesTable,
              EquippedStroke
            >,
          ),
          EquippedStroke,
          PrefetchHooks Function()
        > {
  $$EquippedStrokesTableTableManager(
    _$AppDatabase db,
    $EquippedStrokesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EquippedStrokesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EquippedStrokesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EquippedStrokesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> strokeId = const Value.absent(),
                Value<String> sourcePathId = const Value.absent(),
                Value<int> drawOrder = const Value.absent(),
                Value<bool> isVisible = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EquippedStrokesCompanion(
                strokeId: strokeId,
                sourcePathId: sourcePathId,
                drawOrder: drawOrder,
                isVisible: isVisible,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String strokeId,
                required String sourcePathId,
                required int drawOrder,
                Value<bool> isVisible = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EquippedStrokesCompanion.insert(
                strokeId: strokeId,
                sourcePathId: sourcePathId,
                drawOrder: drawOrder,
                isVisible: isVisible,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EquippedStrokesTable, EquippedStroke>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EquippedStrokesTable,
                    EquippedStroke
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EquippedStrokesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EquippedStrokesTable,
      EquippedStroke,
      $$EquippedStrokesTableFilterComposer,
      $$EquippedStrokesTableOrderingComposer,
      $$EquippedStrokesTableAnnotationComposer,
      $$EquippedStrokesTableCreateCompanionBuilder,
      $$EquippedStrokesTableUpdateCompanionBuilder,
      (
        EquippedStroke,
        BaseReferences<_$AppDatabase, $EquippedStrokesTable, EquippedStroke>,
      ),
      EquippedStroke,
      PrefetchHooks Function()
    >;
typedef $$ArtifactItemsTableCreateCompanionBuilder =
    ArtifactItemsCompanion Function({
      required String id,
      required String setPathId,
      required String slotId,
      required String rarityId,
      required int itemFloor,
      Value<int> enhanceLevel,
      Value<bool> isLocked,
      Value<String?> equippedSlotId,
      required String mainStatType,
      required double mainStatValue,
      required String substatsJson,
      Value<String?> uniqueEffectId,
      Value<int> rowid,
    });
typedef $$ArtifactItemsTableUpdateCompanionBuilder =
    ArtifactItemsCompanion Function({
      Value<String> id,
      Value<String> setPathId,
      Value<String> slotId,
      Value<String> rarityId,
      Value<int> itemFloor,
      Value<int> enhanceLevel,
      Value<bool> isLocked,
      Value<String?> equippedSlotId,
      Value<String> mainStatType,
      Value<double> mainStatValue,
      Value<String> substatsJson,
      Value<String?> uniqueEffectId,
      Value<int> rowid,
    });

class $$ArtifactItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ArtifactItemsTable> {
  $$ArtifactItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setPathId => $composableBuilder(
    column: $table.setPathId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rarityId => $composableBuilder(
    column: $table.rarityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemFloor => $composableBuilder(
    column: $table.itemFloor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enhanceLevel => $composableBuilder(
    column: $table.enhanceLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equippedSlotId => $composableBuilder(
    column: $table.equippedSlotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mainStatType => $composableBuilder(
    column: $table.mainStatType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mainStatValue => $composableBuilder(
    column: $table.mainStatValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get substatsJson => $composableBuilder(
    column: $table.substatsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uniqueEffectId => $composableBuilder(
    column: $table.uniqueEffectId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArtifactItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtifactItemsTable> {
  $$ArtifactItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setPathId => $composableBuilder(
    column: $table.setPathId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rarityId => $composableBuilder(
    column: $table.rarityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemFloor => $composableBuilder(
    column: $table.itemFloor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enhanceLevel => $composableBuilder(
    column: $table.enhanceLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equippedSlotId => $composableBuilder(
    column: $table.equippedSlotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mainStatType => $composableBuilder(
    column: $table.mainStatType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mainStatValue => $composableBuilder(
    column: $table.mainStatValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get substatsJson => $composableBuilder(
    column: $table.substatsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uniqueEffectId => $composableBuilder(
    column: $table.uniqueEffectId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtifactItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtifactItemsTable> {
  $$ArtifactItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get setPathId =>
      $composableBuilder(column: $table.setPathId, builder: (column) => column);

  GeneratedColumn<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumn<String> get rarityId =>
      $composableBuilder(column: $table.rarityId, builder: (column) => column);

  GeneratedColumn<int> get itemFloor =>
      $composableBuilder(column: $table.itemFloor, builder: (column) => column);

  GeneratedColumn<int> get enhanceLevel => $composableBuilder(
    column: $table.enhanceLevel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  GeneratedColumn<String> get equippedSlotId => $composableBuilder(
    column: $table.equippedSlotId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mainStatType => $composableBuilder(
    column: $table.mainStatType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mainStatValue => $composableBuilder(
    column: $table.mainStatValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get substatsJson => $composableBuilder(
    column: $table.substatsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uniqueEffectId => $composableBuilder(
    column: $table.uniqueEffectId,
    builder: (column) => column,
  );
}

class $$ArtifactItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtifactItemsTable,
          ArtifactRecord,
          $$ArtifactItemsTableFilterComposer,
          $$ArtifactItemsTableOrderingComposer,
          $$ArtifactItemsTableAnnotationComposer,
          $$ArtifactItemsTableCreateCompanionBuilder,
          $$ArtifactItemsTableUpdateCompanionBuilder,
          (
            ArtifactRecord,
            BaseReferences<_$AppDatabase, $ArtifactItemsTable, ArtifactRecord>,
          ),
          ArtifactRecord,
          PrefetchHooks Function()
        > {
  $$ArtifactItemsTableTableManager(_$AppDatabase db, $ArtifactItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtifactItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtifactItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtifactItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> setPathId = const Value.absent(),
                Value<String> slotId = const Value.absent(),
                Value<String> rarityId = const Value.absent(),
                Value<int> itemFloor = const Value.absent(),
                Value<int> enhanceLevel = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<String?> equippedSlotId = const Value.absent(),
                Value<String> mainStatType = const Value.absent(),
                Value<double> mainStatValue = const Value.absent(),
                Value<String> substatsJson = const Value.absent(),
                Value<String?> uniqueEffectId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtifactItemsCompanion(
                id: id,
                setPathId: setPathId,
                slotId: slotId,
                rarityId: rarityId,
                itemFloor: itemFloor,
                enhanceLevel: enhanceLevel,
                isLocked: isLocked,
                equippedSlotId: equippedSlotId,
                mainStatType: mainStatType,
                mainStatValue: mainStatValue,
                substatsJson: substatsJson,
                uniqueEffectId: uniqueEffectId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String setPathId,
                required String slotId,
                required String rarityId,
                required int itemFloor,
                Value<int> enhanceLevel = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<String?> equippedSlotId = const Value.absent(),
                required String mainStatType,
                required double mainStatValue,
                required String substatsJson,
                Value<String?> uniqueEffectId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtifactItemsCompanion.insert(
                id: id,
                setPathId: setPathId,
                slotId: slotId,
                rarityId: rarityId,
                itemFloor: itemFloor,
                enhanceLevel: enhanceLevel,
                isLocked: isLocked,
                equippedSlotId: equippedSlotId,
                mainStatType: mainStatType,
                mainStatValue: mainStatValue,
                substatsJson: substatsJson,
                uniqueEffectId: uniqueEffectId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArtifactItemsTable, ArtifactRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ArtifactItemsTable,
                    ArtifactRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtifactItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtifactItemsTable,
      ArtifactRecord,
      $$ArtifactItemsTableFilterComposer,
      $$ArtifactItemsTableOrderingComposer,
      $$ArtifactItemsTableAnnotationComposer,
      $$ArtifactItemsTableCreateCompanionBuilder,
      $$ArtifactItemsTableUpdateCompanionBuilder,
      (
        ArtifactRecord,
        BaseReferences<_$AppDatabase, $ArtifactItemsTable, ArtifactRecord>,
      ),
      ArtifactRecord,
      PrefetchHooks Function()
    >;
typedef $$BaseStatUpgradesTableCreateCompanionBuilder =
    BaseStatUpgradesCompanion Function({
      required String statId,
      Value<int> level,
      Value<int> rowid,
    });
typedef $$BaseStatUpgradesTableUpdateCompanionBuilder =
    BaseStatUpgradesCompanion Function({
      Value<String> statId,
      Value<int> level,
      Value<int> rowid,
    });

class $$BaseStatUpgradesTableFilterComposer
    extends Composer<_$AppDatabase, $BaseStatUpgradesTable> {
  $$BaseStatUpgradesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get statId => $composableBuilder(
    column: $table.statId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BaseStatUpgradesTableOrderingComposer
    extends Composer<_$AppDatabase, $BaseStatUpgradesTable> {
  $$BaseStatUpgradesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get statId => $composableBuilder(
    column: $table.statId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BaseStatUpgradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BaseStatUpgradesTable> {
  $$BaseStatUpgradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get statId =>
      $composableBuilder(column: $table.statId, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);
}

class $$BaseStatUpgradesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BaseStatUpgradesTable,
          BaseStatUpgrade,
          $$BaseStatUpgradesTableFilterComposer,
          $$BaseStatUpgradesTableOrderingComposer,
          $$BaseStatUpgradesTableAnnotationComposer,
          $$BaseStatUpgradesTableCreateCompanionBuilder,
          $$BaseStatUpgradesTableUpdateCompanionBuilder,
          (
            BaseStatUpgrade,
            BaseReferences<
              _$AppDatabase,
              $BaseStatUpgradesTable,
              BaseStatUpgrade
            >,
          ),
          BaseStatUpgrade,
          PrefetchHooks Function()
        > {
  $$BaseStatUpgradesTableTableManager(
    _$AppDatabase db,
    $BaseStatUpgradesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BaseStatUpgradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BaseStatUpgradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BaseStatUpgradesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> statId = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BaseStatUpgradesCompanion(
                statId: statId,
                level: level,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String statId,
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BaseStatUpgradesCompanion.insert(
                statId: statId,
                level: level,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BaseStatUpgradesTable, BaseStatUpgrade>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BaseStatUpgradesTable,
                    BaseStatUpgrade
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BaseStatUpgradesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BaseStatUpgradesTable,
      BaseStatUpgrade,
      $$BaseStatUpgradesTableFilterComposer,
      $$BaseStatUpgradesTableOrderingComposer,
      $$BaseStatUpgradesTableAnnotationComposer,
      $$BaseStatUpgradesTableCreateCompanionBuilder,
      $$BaseStatUpgradesTableUpdateCompanionBuilder,
      (
        BaseStatUpgrade,
        BaseReferences<_$AppDatabase, $BaseStatUpgradesTable, BaseStatUpgrade>,
      ),
      BaseStatUpgrade,
      PrefetchHooks Function()
    >;
typedef $$BossShrineUpgradesTableCreateCompanionBuilder =
    BossShrineUpgradesCompanion Function({
      required String shrineId,
      Value<int> level,
      Value<int> rowid,
    });
typedef $$BossShrineUpgradesTableUpdateCompanionBuilder =
    BossShrineUpgradesCompanion Function({
      Value<String> shrineId,
      Value<int> level,
      Value<int> rowid,
    });

class $$BossShrineUpgradesTableFilterComposer
    extends Composer<_$AppDatabase, $BossShrineUpgradesTable> {
  $$BossShrineUpgradesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shrineId => $composableBuilder(
    column: $table.shrineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BossShrineUpgradesTableOrderingComposer
    extends Composer<_$AppDatabase, $BossShrineUpgradesTable> {
  $$BossShrineUpgradesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shrineId => $composableBuilder(
    column: $table.shrineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BossShrineUpgradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BossShrineUpgradesTable> {
  $$BossShrineUpgradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shrineId =>
      $composableBuilder(column: $table.shrineId, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);
}

class $$BossShrineUpgradesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BossShrineUpgradesTable,
          BossShrineUpgrade,
          $$BossShrineUpgradesTableFilterComposer,
          $$BossShrineUpgradesTableOrderingComposer,
          $$BossShrineUpgradesTableAnnotationComposer,
          $$BossShrineUpgradesTableCreateCompanionBuilder,
          $$BossShrineUpgradesTableUpdateCompanionBuilder,
          (
            BossShrineUpgrade,
            BaseReferences<
              _$AppDatabase,
              $BossShrineUpgradesTable,
              BossShrineUpgrade
            >,
          ),
          BossShrineUpgrade,
          PrefetchHooks Function()
        > {
  $$BossShrineUpgradesTableTableManager(
    _$AppDatabase db,
    $BossShrineUpgradesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BossShrineUpgradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BossShrineUpgradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BossShrineUpgradesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> shrineId = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BossShrineUpgradesCompanion(
                shrineId: shrineId,
                level: level,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shrineId,
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BossShrineUpgradesCompanion.insert(
                shrineId: shrineId,
                level: level,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BossShrineUpgradesTable, BossShrineUpgrade>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BossShrineUpgradesTable,
                    BossShrineUpgrade
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BossShrineUpgradesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BossShrineUpgradesTable,
      BossShrineUpgrade,
      $$BossShrineUpgradesTableFilterComposer,
      $$BossShrineUpgradesTableOrderingComposer,
      $$BossShrineUpgradesTableAnnotationComposer,
      $$BossShrineUpgradesTableCreateCompanionBuilder,
      $$BossShrineUpgradesTableUpdateCompanionBuilder,
      (
        BossShrineUpgrade,
        BaseReferences<
          _$AppDatabase,
          $BossShrineUpgradesTable,
          BossShrineUpgrade
        >,
      ),
      BossShrineUpgrade,
      PrefetchHooks Function()
    >;
typedef $$GachaBannerStatesTableCreateCompanionBuilder =
    GachaBannerStatesCompanion Function({
      required String bannerId,
      Value<int> pityCount,
      Value<int> totalPulls,
      Value<bool> guaranteedFeatured,
      Value<int> rowid,
    });
typedef $$GachaBannerStatesTableUpdateCompanionBuilder =
    GachaBannerStatesCompanion Function({
      Value<String> bannerId,
      Value<int> pityCount,
      Value<int> totalPulls,
      Value<bool> guaranteedFeatured,
      Value<int> rowid,
    });

class $$GachaBannerStatesTableFilterComposer
    extends Composer<_$AppDatabase, $GachaBannerStatesTable> {
  $$GachaBannerStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bannerId => $composableBuilder(
    column: $table.bannerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pityCount => $composableBuilder(
    column: $table.pityCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPulls => $composableBuilder(
    column: $table.totalPulls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get guaranteedFeatured => $composableBuilder(
    column: $table.guaranteedFeatured,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GachaBannerStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $GachaBannerStatesTable> {
  $$GachaBannerStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bannerId => $composableBuilder(
    column: $table.bannerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pityCount => $composableBuilder(
    column: $table.pityCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPulls => $composableBuilder(
    column: $table.totalPulls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get guaranteedFeatured => $composableBuilder(
    column: $table.guaranteedFeatured,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GachaBannerStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GachaBannerStatesTable> {
  $$GachaBannerStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bannerId =>
      $composableBuilder(column: $table.bannerId, builder: (column) => column);

  GeneratedColumn<int> get pityCount =>
      $composableBuilder(column: $table.pityCount, builder: (column) => column);

  GeneratedColumn<int> get totalPulls => $composableBuilder(
    column: $table.totalPulls,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get guaranteedFeatured => $composableBuilder(
    column: $table.guaranteedFeatured,
    builder: (column) => column,
  );
}

class $$GachaBannerStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GachaBannerStatesTable,
          GachaBannerRecord,
          $$GachaBannerStatesTableFilterComposer,
          $$GachaBannerStatesTableOrderingComposer,
          $$GachaBannerStatesTableAnnotationComposer,
          $$GachaBannerStatesTableCreateCompanionBuilder,
          $$GachaBannerStatesTableUpdateCompanionBuilder,
          (
            GachaBannerRecord,
            BaseReferences<
              _$AppDatabase,
              $GachaBannerStatesTable,
              GachaBannerRecord
            >,
          ),
          GachaBannerRecord,
          PrefetchHooks Function()
        > {
  $$GachaBannerStatesTableTableManager(
    _$AppDatabase db,
    $GachaBannerStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GachaBannerStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GachaBannerStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GachaBannerStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bannerId = const Value.absent(),
                Value<int> pityCount = const Value.absent(),
                Value<int> totalPulls = const Value.absent(),
                Value<bool> guaranteedFeatured = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GachaBannerStatesCompanion(
                bannerId: bannerId,
                pityCount: pityCount,
                totalPulls: totalPulls,
                guaranteedFeatured: guaranteedFeatured,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bannerId,
                Value<int> pityCount = const Value.absent(),
                Value<int> totalPulls = const Value.absent(),
                Value<bool> guaranteedFeatured = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GachaBannerStatesCompanion.insert(
                bannerId: bannerId,
                pityCount: pityCount,
                totalPulls: totalPulls,
                guaranteedFeatured: guaranteedFeatured,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GachaBannerStatesTable, GachaBannerRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $GachaBannerStatesTable,
                    GachaBannerRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GachaBannerStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GachaBannerStatesTable,
      GachaBannerRecord,
      $$GachaBannerStatesTableFilterComposer,
      $$GachaBannerStatesTableOrderingComposer,
      $$GachaBannerStatesTableAnnotationComposer,
      $$GachaBannerStatesTableCreateCompanionBuilder,
      $$GachaBannerStatesTableUpdateCompanionBuilder,
      (
        GachaBannerRecord,
        BaseReferences<
          _$AppDatabase,
          $GachaBannerStatesTable,
          GachaBannerRecord
        >,
      ),
      GachaBannerRecord,
      PrefetchHooks Function()
    >;
typedef $$GrandTrialsTableCreateCompanionBuilder =
    GrandTrialsCompanion Function({
      required String trialId,
      required String displayName,
      Value<int> highestTierCleared,
      Value<double> bestDamageMantissa,
      Value<int> bestDamageExponent,
      Value<double?> fastestClearSeconds,
      Value<DateTime?> firstClearedAt,
      Value<int> rowid,
    });
typedef $$GrandTrialsTableUpdateCompanionBuilder =
    GrandTrialsCompanion Function({
      Value<String> trialId,
      Value<String> displayName,
      Value<int> highestTierCleared,
      Value<double> bestDamageMantissa,
      Value<int> bestDamageExponent,
      Value<double?> fastestClearSeconds,
      Value<DateTime?> firstClearedAt,
      Value<int> rowid,
    });

class $$GrandTrialsTableFilterComposer
    extends Composer<_$AppDatabase, $GrandTrialsTable> {
  $$GrandTrialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trialId => $composableBuilder(
    column: $table.trialId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highestTierCleared => $composableBuilder(
    column: $table.highestTierCleared,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bestDamageMantissa => $composableBuilder(
    column: $table.bestDamageMantissa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestDamageExponent => $composableBuilder(
    column: $table.bestDamageExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fastestClearSeconds => $composableBuilder(
    column: $table.fastestClearSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstClearedAt => $composableBuilder(
    column: $table.firstClearedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GrandTrialsTableOrderingComposer
    extends Composer<_$AppDatabase, $GrandTrialsTable> {
  $$GrandTrialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trialId => $composableBuilder(
    column: $table.trialId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highestTierCleared => $composableBuilder(
    column: $table.highestTierCleared,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bestDamageMantissa => $composableBuilder(
    column: $table.bestDamageMantissa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestDamageExponent => $composableBuilder(
    column: $table.bestDamageExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fastestClearSeconds => $composableBuilder(
    column: $table.fastestClearSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstClearedAt => $composableBuilder(
    column: $table.firstClearedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GrandTrialsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrandTrialsTable> {
  $$GrandTrialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trialId =>
      $composableBuilder(column: $table.trialId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get highestTierCleared => $composableBuilder(
    column: $table.highestTierCleared,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bestDamageMantissa => $composableBuilder(
    column: $table.bestDamageMantissa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestDamageExponent => $composableBuilder(
    column: $table.bestDamageExponent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fastestClearSeconds => $composableBuilder(
    column: $table.fastestClearSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstClearedAt => $composableBuilder(
    column: $table.firstClearedAt,
    builder: (column) => column,
  );
}

class $$GrandTrialsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrandTrialsTable,
          GrandTrialRow,
          $$GrandTrialsTableFilterComposer,
          $$GrandTrialsTableOrderingComposer,
          $$GrandTrialsTableAnnotationComposer,
          $$GrandTrialsTableCreateCompanionBuilder,
          $$GrandTrialsTableUpdateCompanionBuilder,
          (
            GrandTrialRow,
            BaseReferences<_$AppDatabase, $GrandTrialsTable, GrandTrialRow>,
          ),
          GrandTrialRow,
          PrefetchHooks Function()
        > {
  $$GrandTrialsTableTableManager(_$AppDatabase db, $GrandTrialsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrandTrialsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrandTrialsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrandTrialsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trialId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> highestTierCleared = const Value.absent(),
                Value<double> bestDamageMantissa = const Value.absent(),
                Value<int> bestDamageExponent = const Value.absent(),
                Value<double?> fastestClearSeconds = const Value.absent(),
                Value<DateTime?> firstClearedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrandTrialsCompanion(
                trialId: trialId,
                displayName: displayName,
                highestTierCleared: highestTierCleared,
                bestDamageMantissa: bestDamageMantissa,
                bestDamageExponent: bestDamageExponent,
                fastestClearSeconds: fastestClearSeconds,
                firstClearedAt: firstClearedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trialId,
                required String displayName,
                Value<int> highestTierCleared = const Value.absent(),
                Value<double> bestDamageMantissa = const Value.absent(),
                Value<int> bestDamageExponent = const Value.absent(),
                Value<double?> fastestClearSeconds = const Value.absent(),
                Value<DateTime?> firstClearedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrandTrialsCompanion.insert(
                trialId: trialId,
                displayName: displayName,
                highestTierCleared: highestTierCleared,
                bestDamageMantissa: bestDamageMantissa,
                bestDamageExponent: bestDamageExponent,
                fastestClearSeconds: fastestClearSeconds,
                firstClearedAt: firstClearedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrandTrialsTable, GrandTrialRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GrandTrialsTable,
                    GrandTrialRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GrandTrialsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrandTrialsTable,
      GrandTrialRow,
      $$GrandTrialsTableFilterComposer,
      $$GrandTrialsTableOrderingComposer,
      $$GrandTrialsTableAnnotationComposer,
      $$GrandTrialsTableCreateCompanionBuilder,
      $$GrandTrialsTableUpdateCompanionBuilder,
      (
        GrandTrialRow,
        BaseReferences<_$AppDatabase, $GrandTrialsTable, GrandTrialRow>,
      ),
      GrandTrialRow,
      PrefetchHooks Function()
    >;
typedef $$ScribeProfilesTableCreateCompanionBuilder =
    ScribeProfilesCompanion Function({
      Value<int> id,
      Value<String> username,
      Value<String> activeTitle,
      Value<String> hankoRadical,
      Value<int> peakDpsExponent,
      Value<double> peakDpsMantissa,
    });
typedef $$ScribeProfilesTableUpdateCompanionBuilder =
    ScribeProfilesCompanion Function({
      Value<int> id,
      Value<String> username,
      Value<String> activeTitle,
      Value<String> hankoRadical,
      Value<int> peakDpsExponent,
      Value<double> peakDpsMantissa,
    });

class $$ScribeProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ScribeProfilesTable> {
  $$ScribeProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeTitle => $composableBuilder(
    column: $table.activeTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hankoRadical => $composableBuilder(
    column: $table.hankoRadical,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get peakDpsExponent => $composableBuilder(
    column: $table.peakDpsExponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get peakDpsMantissa => $composableBuilder(
    column: $table.peakDpsMantissa,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScribeProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScribeProfilesTable> {
  $$ScribeProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeTitle => $composableBuilder(
    column: $table.activeTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hankoRadical => $composableBuilder(
    column: $table.hankoRadical,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get peakDpsExponent => $composableBuilder(
    column: $table.peakDpsExponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get peakDpsMantissa => $composableBuilder(
    column: $table.peakDpsMantissa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScribeProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScribeProfilesTable> {
  $$ScribeProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get activeTitle => $composableBuilder(
    column: $table.activeTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hankoRadical => $composableBuilder(
    column: $table.hankoRadical,
    builder: (column) => column,
  );

  GeneratedColumn<int> get peakDpsExponent => $composableBuilder(
    column: $table.peakDpsExponent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get peakDpsMantissa => $composableBuilder(
    column: $table.peakDpsMantissa,
    builder: (column) => column,
  );
}

class $$ScribeProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScribeProfilesTable,
          ScribeProfileRow,
          $$ScribeProfilesTableFilterComposer,
          $$ScribeProfilesTableOrderingComposer,
          $$ScribeProfilesTableAnnotationComposer,
          $$ScribeProfilesTableCreateCompanionBuilder,
          $$ScribeProfilesTableUpdateCompanionBuilder,
          (
            ScribeProfileRow,
            BaseReferences<
              _$AppDatabase,
              $ScribeProfilesTable,
              ScribeProfileRow
            >,
          ),
          ScribeProfileRow,
          PrefetchHooks Function()
        > {
  $$ScribeProfilesTableTableManager(
    _$AppDatabase db,
    $ScribeProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScribeProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScribeProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScribeProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> activeTitle = const Value.absent(),
                Value<String> hankoRadical = const Value.absent(),
                Value<int> peakDpsExponent = const Value.absent(),
                Value<double> peakDpsMantissa = const Value.absent(),
              }) => ScribeProfilesCompanion(
                id: id,
                username: username,
                activeTitle: activeTitle,
                hankoRadical: hankoRadical,
                peakDpsExponent: peakDpsExponent,
                peakDpsMantissa: peakDpsMantissa,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> activeTitle = const Value.absent(),
                Value<String> hankoRadical = const Value.absent(),
                Value<int> peakDpsExponent = const Value.absent(),
                Value<double> peakDpsMantissa = const Value.absent(),
              }) => ScribeProfilesCompanion.insert(
                id: id,
                username: username,
                activeTitle: activeTitle,
                hankoRadical: hankoRadical,
                peakDpsExponent: peakDpsExponent,
                peakDpsMantissa: peakDpsMantissa,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScribeProfilesTable, ScribeProfileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScribeProfilesTable,
                    ScribeProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScribeProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScribeProfilesTable,
      ScribeProfileRow,
      $$ScribeProfilesTableFilterComposer,
      $$ScribeProfilesTableOrderingComposer,
      $$ScribeProfilesTableAnnotationComposer,
      $$ScribeProfilesTableCreateCompanionBuilder,
      $$ScribeProfilesTableUpdateCompanionBuilder,
      (
        ScribeProfileRow,
        BaseReferences<_$AppDatabase, $ScribeProfilesTable, ScribeProfileRow>,
      ),
      ScribeProfileRow,
      PrefetchHooks Function()
    >;
typedef $$ScribeMilestoneTitlesTableCreateCompanionBuilder =
    ScribeMilestoneTitlesCompanion Function({
      required String titleKey,
      required String displayTitle,
      Value<bool> isUnlocked,
      Value<DateTime?> unlockedAt,
      Value<int> rowid,
    });
typedef $$ScribeMilestoneTitlesTableUpdateCompanionBuilder =
    ScribeMilestoneTitlesCompanion Function({
      Value<String> titleKey,
      Value<String> displayTitle,
      Value<bool> isUnlocked,
      Value<DateTime?> unlockedAt,
      Value<int> rowid,
    });

class $$ScribeMilestoneTitlesTableFilterComposer
    extends Composer<_$AppDatabase, $ScribeMilestoneTitlesTable> {
  $$ScribeMilestoneTitlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScribeMilestoneTitlesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScribeMilestoneTitlesTable> {
  $$ScribeMilestoneTitlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScribeMilestoneTitlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScribeMilestoneTitlesTable> {
  $$ScribeMilestoneTitlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get titleKey =>
      $composableBuilder(column: $table.titleKey, builder: (column) => column);

  GeneratedColumn<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUnlocked => $composableBuilder(
    column: $table.isUnlocked,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );
}

class $$ScribeMilestoneTitlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScribeMilestoneTitlesTable,
          ScribeMilestoneTitleRow,
          $$ScribeMilestoneTitlesTableFilterComposer,
          $$ScribeMilestoneTitlesTableOrderingComposer,
          $$ScribeMilestoneTitlesTableAnnotationComposer,
          $$ScribeMilestoneTitlesTableCreateCompanionBuilder,
          $$ScribeMilestoneTitlesTableUpdateCompanionBuilder,
          (
            ScribeMilestoneTitleRow,
            BaseReferences<
              _$AppDatabase,
              $ScribeMilestoneTitlesTable,
              ScribeMilestoneTitleRow
            >,
          ),
          ScribeMilestoneTitleRow,
          PrefetchHooks Function()
        > {
  $$ScribeMilestoneTitlesTableTableManager(
    _$AppDatabase db,
    $ScribeMilestoneTitlesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScribeMilestoneTitlesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScribeMilestoneTitlesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScribeMilestoneTitlesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> titleKey = const Value.absent(),
                Value<String> displayTitle = const Value.absent(),
                Value<bool> isUnlocked = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScribeMilestoneTitlesCompanion(
                titleKey: titleKey,
                displayTitle: displayTitle,
                isUnlocked: isUnlocked,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String titleKey,
                required String displayTitle,
                Value<bool> isUnlocked = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScribeMilestoneTitlesCompanion.insert(
                titleKey: titleKey,
                displayTitle: displayTitle,
                isUnlocked: isUnlocked,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScribeMilestoneTitlesTable,
                    ScribeMilestoneTitleRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScribeMilestoneTitlesTable,
                    ScribeMilestoneTitleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScribeMilestoneTitlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScribeMilestoneTitlesTable,
      ScribeMilestoneTitleRow,
      $$ScribeMilestoneTitlesTableFilterComposer,
      $$ScribeMilestoneTitlesTableOrderingComposer,
      $$ScribeMilestoneTitlesTableAnnotationComposer,
      $$ScribeMilestoneTitlesTableCreateCompanionBuilder,
      $$ScribeMilestoneTitlesTableUpdateCompanionBuilder,
      (
        ScribeMilestoneTitleRow,
        BaseReferences<
          _$AppDatabase,
          $ScribeMilestoneTitlesTable,
          ScribeMilestoneTitleRow
        >,
      ),
      ScribeMilestoneTitleRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayerProfilesTableTableManager get playerProfiles =>
      $$PlayerProfilesTableTableManager(_db, _db.playerProfiles);
  $$PathMasteriesTableTableManager get pathMasteries =>
      $$PathMasteriesTableTableManager(_db, _db.pathMasteries);
  $$InventoryMaterialsTableTableManager get inventoryMaterials =>
      $$InventoryMaterialsTableTableManager(_db, _db.inventoryMaterials);
  $$DisciplineSocketsTableTableManager get disciplineSockets =>
      $$DisciplineSocketsTableTableManager(_db, _db.disciplineSockets);
  $$EquippedStrokesTableTableManager get equippedStrokes =>
      $$EquippedStrokesTableTableManager(_db, _db.equippedStrokes);
  $$ArtifactItemsTableTableManager get artifactItems =>
      $$ArtifactItemsTableTableManager(_db, _db.artifactItems);
  $$BaseStatUpgradesTableTableManager get baseStatUpgrades =>
      $$BaseStatUpgradesTableTableManager(_db, _db.baseStatUpgrades);
  $$BossShrineUpgradesTableTableManager get bossShrineUpgrades =>
      $$BossShrineUpgradesTableTableManager(_db, _db.bossShrineUpgrades);
  $$GachaBannerStatesTableTableManager get gachaBannerStates =>
      $$GachaBannerStatesTableTableManager(_db, _db.gachaBannerStates);
  $$GrandTrialsTableTableManager get grandTrials =>
      $$GrandTrialsTableTableManager(_db, _db.grandTrials);
  $$ScribeProfilesTableTableManager get scribeProfiles =>
      $$ScribeProfilesTableTableManager(_db, _db.scribeProfiles);
  $$ScribeMilestoneTitlesTableTableManager get scribeMilestoneTitles =>
      $$ScribeMilestoneTitlesTableTableManager(_db, _db.scribeMilestoneTitles);
}
