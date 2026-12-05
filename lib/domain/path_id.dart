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
  ),
  archer(
    id: 'archer',
    displayName: 'Archer',
    materialId: 'bamboo_splinters',
    materialName: 'Bamboo Splinters',
    strokeId: 'stroke_archer_longbow',
    defaultDrawOrder: 6,
  ),
  monk(
    id: 'monk',
    displayName: 'Monk',
    materialId: 'cinnabar_paste',
    materialName: 'Cinnabar Paste',
    strokeId: 'stroke_monk_prayer_beads',
    defaultDrawOrder: 7,
  ),
  alchemist(
    id: 'alchemist',
    displayName: 'Alchemist',
    materialId: 'sulfur_powder',
    materialName: 'Sulfur Powder',
    strokeId: 'stroke_alchemist_gourd',
    defaultDrawOrder: 8,
  ),
  puppeteer(
    id: 'puppeteer',
    displayName: 'Puppeteer',
    materialId: 'washi_scraps',
    materialName: 'Washi Scraps',
    strokeId: 'stroke_puppeteer_cranes',
    defaultDrawOrder: 9,
  ),
  merchant(
    id: 'merchant',
    displayName: 'Merchant',
    materialId: 'gold_leaf',
    materialName: 'Gold Leaf',
    strokeId: 'stroke_merchant_abacus',
    defaultDrawOrder: 10,
  ),
  astronomer(
    id: 'astronomer',
    displayName: 'Astronomer',
    materialId: 'bronze_shards',
    materialName: 'Bronze Shards',
    strokeId: 'stroke_astronomer_ring',
    defaultDrawOrder: 11,
  ),
  // Myth Classes (summonable via Mythic Altar; locked until pulled).
  musashi(
    id: 'musashi',
    displayName: 'Musashi',
    materialId: 'driftwood_shavings',
    materialName: 'Driftwood Shavings',
    strokeId: 'stroke_musashi_twin_blades',
    defaultDrawOrder: 12,
    isMythic: true,
  ),
  arthur(
    id: 'arthur',
    displayName: 'Arthur',
    materialId: 'crown_filings',
    materialName: 'Meteoric Filings',
    strokeId: 'stroke_arthur_excalibur_crown',
    defaultDrawOrder: 13,
    isMythic: true,
  ),
  sunWukong(
    id: 'sun_wukong',
    displayName: 'Sun Wukong',
    materialId: 'cloud_silk',
    materialName: 'Cloud Silk',
    strokeId: 'stroke_wukong_ruyi_plumes',
    defaultDrawOrder: 14,
    isMythic: true,
  ),
  joan(
    id: 'joan',
    displayName: 'Joan',
    materialId: 'banner_ash',
    materialName: 'Banner Ash',
    strokeId: 'stroke_joan_war_standard',
    defaultDrawOrder: 15,
    isMythic: true,
  );

  const PathId({
    required this.id,
    required this.displayName,
    required this.materialId,
    required this.materialName,
    required this.strokeId,
    required this.defaultDrawOrder,
    this.isMythic = false,
  });

  final String id;
  final String displayName;
  final String materialId;
  final String materialName;
  final String strokeId;
  final int defaultDrawOrder;
  final bool isMythic;

  /// The 12 always-unlocked Standard Paths (also the 50/50 standard banner pool).
  static List<PathId> get standardPaths =>
      values.where((p) => !p.isMythic).toList(growable: false);

  /// The Myth Classes unlocked through the Mythic Altar banner.
  static List<PathId> get mythicPaths =>
      values.where((p) => p.isMythic).toList(growable: false);
}

/// Total Discipline Socket capacity (one per class; unlocks automatically as
/// each class is maxed out at Lv. 100).
int get kDisciplineSocketCount => PathId.values.length;

int unlockedSocketCount(int masteredCount, {int bonusSockets = 0}) {
  return (masteredCount + bonusSockets).clamp(0, kDisciplineSocketCount);
}

bool isSocketUnlocked(
  int socketIndex,
  int masteredCount, {
  int bonusSockets = 0,
}) {
  if (socketIndex < 0 || socketIndex >= kDisciplineSocketCount) {
    return false;
  }
  return (masteredCount + bonusSockets) > socketIndex;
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
