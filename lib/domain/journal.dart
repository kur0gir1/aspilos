import 'artifact.dart';
import 'grand_trial.dart';
import 'path_id.dart';

const buildNames = ['Climb', 'Farm', 'Trial'];
const landscapes = [
  'Bamboo Grove',
  'Silent Monastery',
  'Crimson River',
  'Hollow Mountains',
  'Forgotten Shrine',
];

/// A preset refers to owned items only. It never stores their stats or duplicates gear.
class BuildPreset {
  const BuildPreset(this.items, this.sockets);
  final Map<ArtifactSlot, String> items;
  final List<PathId?> sockets;
  Map<String, Object> toJson() => {
    'items': {for (final e in items.entries) e.key.id: e.value},
    'sockets': [for (final p in sockets) p?.id],
  };

  factory BuildPreset.fromJson(Object? raw) {
    if (raw is! Map || raw['items'] is! Map || raw['sockets'] is! List) {
      throw const FormatException();
    }
    final items = <ArtifactSlot, String>{};
    for (final e in (raw['items'] as Map).entries) {
      final slot = artifactSlotFromString(e.key as String);
      if (slot == null ||
          e.value is! String ||
          (e.value as String).length > 120) {
        throw const FormatException();
      }
      items[slot] = e.value as String;
    }
    final sockets = <PathId?>[];
    for (final id in raw['sockets'] as List) {
      final p = id is String ? pathIdFromString(id) : null;
      if (id != null && (p == null || sockets.contains(p))) {
        throw const FormatException();
      }
      sockets.add(p);
    }
    if (sockets.length > kDisciplineSocketCount) throw const FormatException();
    return BuildPreset(items, sockets);
  }
}

class Journal {
  const Journal({
    this.day = 0,
    this.kills = 0,
    this.crits = 0,
    this.paths = const {},
    this.elites = 0,
    this.bosses = 0,
    this.weekWon = -1,
    this.builds = const {},
    this.sound = false,
  });
  final int day, kills, crits, elites, bosses, weekWon;
  final Set<PathId> paths;
  final bool sound;
  final Map<String, BuildPreset> builds;
  bool get eliteReward => elites >= 10;
  bool get bossReward => bosses >= 10;
  int get week => (day + 3) ~/ 7;
  GrandTrialId get featured =>
      GrandTrialId.values[week % GrandTrialId.values.length];
  int get killGoal => 20 + 10 * (day % 3);
  int get critGoal => 5 + 5 * ((day + 1) % 3);
  int get pathCount => paths.length;
  int get completed =>
      (kills >= killGoal ? 1 : 0) +
      (crits >= critGoal ? 1 : 0) +
      (pathCount >= 2 ? 1 : 0);
  Journal advance(
    int ms, {
    bool kill = false,
    bool crit = false,
    bool elite = false,
    bool boss = false,
    PathId? path,
    GrandTrialId? victory,
  }) {
    final today = ms ~/ Duration.millisecondsPerDay;
    if (today < day) return this;
    final reset = today > day;
    if (!reset && !kill && !crit && victory == null) return this;
    final w = (today + 3) ~/ 7;
    return Journal(
      day: today,
      kills: (reset ? 0 : kills) + (kill ? 1 : 0),
      crits: (reset ? 0 : crits) + (crit ? 1 : 0),
      paths: {if (!reset) ...paths, ?path},
      elites: elites + (elite ? 1 : 0),
      bosses: bosses + (boss ? 1 : 0),
      weekWon: victory == GrandTrialId.values[w % GrandTrialId.values.length]
          ? w
          : weekWon,
      builds: builds,
      sound: sound,
    );
  }

  Journal settings({Map<String, BuildPreset>? builds, bool? sound}) => Journal(
    day: day,
    kills: kills,
    crits: crits,
    paths: paths,
    elites: elites,
    bosses: bosses,
    weekWon: weekWon,
    builds: builds ?? this.builds,
    sound: sound ?? this.sound,
  );
  Map<String, Object> toJson() => {
    'day': day,
    'kills': kills,
    'crits': crits,
    'paths': [for (final path in paths) path.id],
    'elites': elites,
    'bosses': bosses,
    'weekWon': weekWon,
    'sound': sound,
    'builds': {for (final e in builds.entries) e.key: e.value.toJson()},
  };
  factory Journal.fromJson(Object? raw) {
    if (raw == null) return const Journal();
    if (raw is! Map || raw['builds'] is! Map || raw['sound'] is! bool) {
      throw const FormatException();
    }
    int read(String key) {
      final v = raw[key];
      if (v is! int || v < (key == 'weekWon' ? -1 : 0) || v > 0x7fffffff) {
        throw const FormatException();
      }
      return v;
    }

    if (raw['paths'] is! List) throw const FormatException();
    final paths = <PathId>{};
    for (final id in raw['paths'] as List) {
      final path = id is String ? pathIdFromString(id) : null;
      if (path == null) throw const FormatException();
      paths.add(path);
    }
    final builds = <String, BuildPreset>{};
    for (final e in (raw['builds'] as Map).entries) {
      if (!PathId.values.any(
        (p) => buildNames.any((n) => e.key == '${p.id}:$n'),
      )) {
        throw const FormatException();
      }
      builds[e.key as String] = BuildPreset.fromJson(e.value);
    }
    return Journal(
      day: read('day'),
      kills: read('kills'),
      crits: read('crits'),
      paths: paths,
      elites: read('elites'),
      bosses: read('bosses'),
      weekWon: read('weekWon'),
      builds: builds,
      sound: raw['sound'] as bool,
    );
  }
}
