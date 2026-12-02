/// The 6 launch Paths (ancient vocations) and Discipline Socket unlock schedule.
enum PathId {
  warrior(
    id: 'warrior',
    displayName: 'Warrior',
    materialId: 'iron_shavings',
    materialName: 'Iron Shavings',
    strokeId: 'stroke_warrior_greatsword',
    defaultDrawOrder: 0,
  ),
  mage(
    id: 'mage',
    displayName: 'Mage',
    materialId: 'lampblack_soot',
    materialName: 'Lampblack Soot',
    strokeId: 'stroke_mage_ink_orbs',
    defaultDrawOrder: 1,
  ),
  rogue(
    id: 'rogue',
    displayName: 'Rogue',
    materialId: 'graphite_dust',
    materialName: 'Graphite Dust',
    strokeId: 'stroke_rogue_ink_scarf',
    defaultDrawOrder: 2,
  ),
  scribe(
    id: 'scribe',
    displayName: 'Scribe',
    materialId: 'oak_gall_ink',
    materialName: 'Oak Gall Ink',
    strokeId: 'stroke_scribe_calligraphy_brush',
    defaultDrawOrder: 3,
  ),
  cook(
    id: 'cook',
    displayName: 'Cook',
    materialId: 'coarse_salt',
    materialName: 'Coarse Salt',
    strokeId: 'stroke_cook_apron_cleaver',
    defaultDrawOrder: 4,
  ),
  blacksmith(
    id: 'blacksmith',
    displayName: 'Blacksmith',
    materialId: 'coal_cinders',
    materialName: 'Coal Cinders',
    strokeId: 'stroke_blacksmith_pauldrons',
    defaultDrawOrder: 5,
  );

  const PathId({
    required this.id,
    required this.displayName,
    required this.materialId,
    required this.materialName,
    required this.strokeId,
    required this.defaultDrawOrder,
  });

  final String id;
  final String displayName;
  final String materialId;
  final String materialName;
  final String strokeId;
  final int defaultDrawOrder;
}

/// Floor milestones unlocking each of the 5 Discipline Sockets (indices 0..4).
const List<int> kSocketUnlockFloors = <int>[100, 200, 300, 400, 500];

int unlockedSocketCount(int highestFloor) {
  var count = 0;
  for (final floor in kSocketUnlockFloors) {
    if (highestFloor >= floor) count++;
  }
  return count;
}

bool isSocketUnlocked(int socketIndex, int highestFloor) {
  if (socketIndex < 0 || socketIndex >= kSocketUnlockFloors.length) {
    return false;
  }
  return highestFloor >= kSocketUnlockFloors[socketIndex];
}

PathId? pathIdFromString(String id) {
  for (final value in PathId.values) {
    if (value.id == id) return value;
  }
  return null;
}

PathId? pathIdFromMaterialId(String materialId) {
  for (final value in PathId.values) {
    if (value.materialId == materialId) return value;
  }
  return null;
}

PathId? pathIdFromStrokeId(String strokeId) {
  for (final value in PathId.values) {
    if (value.strokeId == strokeId) return value;
  }
  return null;
}
