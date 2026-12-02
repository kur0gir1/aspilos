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
          ..write('themeMode: $themeMode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
  );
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
          other.themeMode == this.themeMode);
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
          ..write('themeMode: $themeMode')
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
  @override
  List<GeneratedColumn> get $columns => [
    pathId,
    currentLevel,
    expMantissa,
    expExponent,
    statLevel,
    isMastered,
    masteredAtEpochMs,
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
  const PathMastery({
    required this.pathId,
    required this.currentLevel,
    required this.expMantissa,
    required this.expExponent,
    required this.statLevel,
    required this.isMastered,
    this.masteredAtEpochMs,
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
          ..write('masteredAtEpochMs: $masteredAtEpochMs')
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
          other.masteredAtEpochMs == this.masteredAtEpochMs);
}

class PathMasteriesCompanion extends UpdateCompanion<PathMastery> {
  final Value<String> pathId;
  final Value<int> currentLevel;
  final Value<double> expMantissa;
  final Value<int> expExponent;
  final Value<int> statLevel;
  final Value<bool> isMastered;
  final Value<int?> masteredAtEpochMs;
  final Value<int> rowid;
  const PathMasteriesCompanion({
    this.pathId = const Value.absent(),
    this.currentLevel = const Value.absent(),
    this.expMantissa = const Value.absent(),
    this.expExponent = const Value.absent(),
    this.statLevel = const Value.absent(),
    this.isMastered = const Value.absent(),
    this.masteredAtEpochMs = const Value.absent(),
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
                Value<int> rowid = const Value.absent(),
              }) => PathMasteriesCompanion(
                pathId: pathId,
                currentLevel: currentLevel,
                expMantissa: expMantissa,
                expExponent: expExponent,
                statLevel: statLevel,
                isMastered: isMastered,
                masteredAtEpochMs: masteredAtEpochMs,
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
                Value<int> rowid = const Value.absent(),
              }) => PathMasteriesCompanion.insert(
                pathId: pathId,
                currentLevel: currentLevel,
                expMantissa: expMantissa,
                expExponent: expExponent,
                statLevel: statLevel,
                isMastered: isMastered,
                masteredAtEpochMs: masteredAtEpochMs,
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
}
