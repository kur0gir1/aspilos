import 'package:material_ui/material_ui.dart';

import '../domain/path_id.dart';

/// Measured WCAG 2.1 colour tokens for ÁSPILOS (see docs/PALETTE.md §1.4, §1.5 & §7).
@immutable
class AspilosColors extends ThemeExtension<AspilosColors> {
  const AspilosColors({
    required this.canvasBg,
    required this.surfaceRecessed,
    required this.inkPrimary,
    required this.inkBody,
    required this.inkMuted,
    required this.borderControl,
    required this.dividerSubtle,
    required this.onInkPrimary,
    required this.statusDanger,
    required this.statusSuccess,
    required this.statusWarning,
    this.rarityInk = lightRarityInk,
    this.enemyDeathFlash = const Color(0xFFA61C1C),
    this.enemyCritFlash = const Color(0xFFB38200),
    this.pathColors = lightPathColors,
  });

  static const List<Color> lightRarityInk = <Color>[
    Color(0xFFB01E1E), // R1 Red
    Color(0xFFA34200), // R2 Orange
    Color(0xFF785400), // R3 Yellow
    Color(0xFF1D6138), // R4 Green
    Color(0xFF144FA6), // R5 Blue
    Color(0xFF3C30A6), // R6 Indigo
    Color(0xFF6F269E), // R7 Violet
    Color(0xFF1A1A1A), // R8 White
    Color(0xFFFFFFFF), // R9 Black
    Color(0xFF4B2A99), // R10 Rainbow
  ];

  static const List<Color> darkRarityInk = <Color>[
    Color(0xFFF47171), // R1 Red
    Color(0xFFF59E4C), // R2 Orange
    Color(0xFFE8C547), // R3 Yellow
    Color(0xFF6AD497), // R4 Green
    Color(0xFF6BA8FF), // R5 Blue
    Color(0xFF9A90FF), // R6 Indigo
    Color(0xFFC98BFF), // R7 Violet
    Color(0xFF111111), // R8 White
    Color(0xFFF5F4F0), // R9 Black
    Color(0xFFD4B3FF), // R10 Rainbow
  ];

  static const Map<PathId, Color> lightPathColors = <PathId, Color>{
    PathId.warrior: Color(0xFFA81D1D), // Crimson Ink
    PathId.mage: Color(0xFF5E2B97), // Indigo Ink
    PathId.rogue: Color(0xFF186343), // Jade Ink
    PathId.scribe: Color(0xFF164E9E), // Cobalt Ink
    PathId.cook: Color(0xFF805300), // Amber Ink
    PathId.blacksmith: Color(0xFF9E4108), // Forge Rust
    PathId.archer: Color(0xFF0F5E59), // Pine Teal
    PathId.monk: Color(0xFF9E2B14), // Cinnabar Ink
    PathId.alchemist: Color(0xFF3B5E14), // Viridian Ink
    PathId.puppeteer: Color(0xFF7D2258), // Mulberry Ink
    PathId.merchant: Color(0xFF6E520A), // Gilded Bronze
    PathId.astronomer: Color(0xFF34495E), // Night Slate
    PathId.musashi: Color(0xFF9A2317), // Vermilion Gold
    PathId.arthur: Color(0xFF1A3D8F), // Royal Azure
    PathId.sunWukong: Color(0xFF9C5A00), // Imperial Saffron
    PathId.joan: Color(0xFF4A4E69), // Argent Slate
    PathId.nezha: Color(0xFFB82914), // Lotus Vermilion
    PathId.gilgamesh: Color(0xFF8C6200), // Babylon Gold
    PathId.susanoo: Color(0xFF1D4E89), // Tempest Indigo
    PathId.anubis: Color(0xFF4B2E6B), // Duat Plum
    PathId.athena: Color(0xFF2E5E4E), // Olive Aegis
    PathId.cuChulainn: Color(0xFF8F1D2C), // Gae Crimson
    PathId.tesla: Color(0xFF0B5C78), // Arc Cyan
    PathId.daVinci: Color(0xFF6B4F2A), // Sepia Umber
    PathId.simoHayha: Color(0xFF2B5B6C), // Winter Slate
    PathId.bruceLee: Color(0xFF8A5A00), // Dragon Ochre
    PathId.huaMulan: Color(0xFF9C2748), // Magnolia Carmine
    PathId.genghisKhan: Color(0xFF3E4E2C), // Steppe Olive
    PathId.mahoraga: Color(0xFF5C4B1F), // Dharma Brass
    PathId.sukuna: Color(0xFF8F0E1F), // Shrine Blood
    PathId.gojo: Color(0xFF3D2B8F), // Hollow Violet
    PathId.nanami: Color(0xFF2D5566), // Ratio Petrol
    PathId.frieren: Color(0xFF265C7A), // Arcane Azure
    PathId.stark: Color(0xFFA62626), // Scarlet Axe
    PathId.himmel: Color(0xFF1D4F91), // Hero Cerulean
  };

  static const Map<PathId, Color> darkPathColors = <PathId, Color>{
    PathId.warrior: Color(0xFFF47171), // Crimson Ink Dark
    PathId.mage: Color(0xFFC28BFF), // Indigo Ink Dark
    PathId.rogue: Color(0xFF5CD69D), // Jade Ink Dark
    PathId.scribe: Color(0xFF6EA8FF), // Cobalt Ink Dark
    PathId.cook: Color(0xFFF0C04A), // Amber Ink Dark
    PathId.blacksmith: Color(0xFFF59A52), // Forge Rust Dark
    PathId.archer: Color(0xFF56D6CC), // Pine Teal Dark
    PathId.monk: Color(0xFFF57E64), // Cinnabar Ink Dark
    PathId.alchemist: Color(0xFF98D957), // Viridian Ink Dark
    PathId.puppeteer: Color(0xFFE87EC0), // Mulberry Ink Dark
    PathId.merchant: Color(0xFFE6C25C), // Gilded Bronze Dark
    PathId.astronomer: Color(0xFF8EB2D6), // Night Slate Dark
    PathId.musashi: Color(0xFFFF8474), // Vermilion Gold Dark
    PathId.arthur: Color(0xFF7DA6FF), // Royal Azure Dark
    PathId.sunWukong: Color(0xFFFFC247), // Imperial Saffron Dark
    PathId.joan: Color(0xFFD6DCFF), // Argent Slate Dark
    PathId.nezha: Color(0xFFFF7A59), // Lotus Vermilion Dark
    PathId.gilgamesh: Color(0xFFFFD15C), // Babylon Gold Dark
    PathId.susanoo: Color(0xFF74B3FF), // Tempest Indigo Dark
    PathId.anubis: Color(0xFFC69BFF), // Duat Plum Dark
    PathId.athena: Color(0xFF74D6B2), // Olive Aegis Dark
    PathId.cuChulainn: Color(0xFFFF7A8C), // Gae Crimson Dark
    PathId.tesla: Color(0xFF66E0FF), // Arc Cyan Dark
    PathId.daVinci: Color(0xFFE6BE8A), // Sepia Umber Dark
    PathId.simoHayha: Color(0xFF9AD9EC), // Winter Slate Dark
    PathId.bruceLee: Color(0xFFFFD24C), // Dragon Ochre Dark
    PathId.huaMulan: Color(0xFFFF85A8), // Magnolia Carmine Dark
    PathId.genghisKhan: Color(0xFFB2D485), // Steppe Olive Dark
    PathId.mahoraga: Color(0xFFE6CB78), // Dharma Brass Dark
    PathId.sukuna: Color(0xFFFF6B7A), // Shrine Blood Dark
    PathId.gojo: Color(0xFFB8A3FF), // Hollow Violet Dark
    PathId.nanami: Color(0xFF80CFE6), // Ratio Petrol Dark
    PathId.frieren: Color(0xFF8AD8FF), // Arcane Azure Dark
    PathId.stark: Color(0xFFFF7D7D), // Scarlet Axe Dark
    PathId.himmel: Color(0xFF82B8FF), // Hero Cerulean Dark
  };

  final Color canvasBg;
  final Color surfaceRecessed;
  final Color inkPrimary;
  final Color inkBody;
  final Color inkMuted;
  final Color borderControl;
  final Color dividerSubtle;
  final Color onInkPrimary;
  final Color statusDanger;
  final Color statusSuccess;
  final Color statusWarning;
  final List<Color> rarityInk;
  final Color enemyDeathFlash;
  final Color enemyCritFlash;
  final Map<PathId, Color> pathColors;

  static const light = AspilosColors(
    canvasBg: Color(0xFFF5F4F0),
    surfaceRecessed: Color(0xFFE9E7E0),
    inkPrimary: Color(0xFF000000),
    inkBody: Color(0xFF1A1A1A),
    inkMuted: Color(0xFF595853),
    borderControl: Color(0xFF76746D),
    dividerSubtle: Color(0xFFC8C5BC),
    onInkPrimary: Color(0xFFFFFFFF),
    statusDanger: Color(0xFFA61C1C),
    statusSuccess: Color(0xFF1F5C3A),
    statusWarning: Color(0xFF7A4F00),
    rarityInk: lightRarityInk,
    enemyDeathFlash: Color(0xFFA61C1C),
    enemyCritFlash: Color(0xFFB38200),
    pathColors: lightPathColors,
  );

  static const dark = AspilosColors(
    canvasBg: Color(0xFF111111),
    surfaceRecessed: Color(0xFF1E1E1E),
    inkPrimary: Color(0xFFFFFFFF),
    inkBody: Color(0xFFF5F4F0),
    inkMuted: Color(0xFFA8A69E),
    borderControl: Color(0xFF6B6963),
    dividerSubtle: Color(0xFF3A3A38),
    onInkPrimary: Color(0xFF000000),
    statusDanger: Color(0xFFF26D6D),
    statusSuccess: Color(0xFF6FD199),
    statusWarning: Color(0xFFE8B84B),
    rarityInk: darkRarityInk,
    enemyDeathFlash: Color(0xFFF26D6D),
    enemyCritFlash: Color(0xFFF5D042),
    pathColors: darkPathColors,
  );

  /// Returns the measured class accent ink colour for [pathId].
  Color pathColorFor(PathId pathId) => pathColors[pathId] ?? inkPrimary;

  /// Returns the measured rarity ink colour for [tierIndex] clamped to `0..9`.
  Color rarityInkAt(int tierIndex) {
    if (rarityInk.isEmpty) {
      return inkPrimary;
    }
    return rarityInk[tierIndex.clamp(0, rarityInk.length - 1)];
  }

  /// Returns the card surface fill for [tierIndex] (`0..9`):
  /// White (`7`) uses `#FFFFFF`, Black (`8`) uses `#000000`, else [canvasBg].
  Color rarityCardBgAt(int tierIndex) {
    switch (tierIndex.clamp(0, 9)) {
      case 7:
        return const Color(0xFFFFFFFF);
      case 8:
        return const Color(0xFF000000);
      default:
        return canvasBg;
    }
  }

  /// Returns the frame border ink for [tierIndex] (`0..9`):
  /// White (`7`) uses [inkPrimary], Black (`8`) uses `#FFFFFF`,
  /// Rainbow (`9`) uses `rarityInkAt(9)`, else `rarityInkAt(tierIndex)`.
  Color rarityBorderAt(int tierIndex) {
    final idx = tierIndex.clamp(0, 9);
    switch (idx) {
      case 7:
        return inkPrimary;
      case 8:
        return const Color(0xFFFFFFFF);
      case 9:
        return rarityInkAt(9);
      default:
        return rarityInkAt(idx);
    }
  }

  /// Measured ROYGBIV ink stops for the R10 Rainbow prismatic border gradient.
  List<Color> get rainbowSweepColors => List<Color>.unmodifiable(<Color>[
    for (var i = 0; i < 7; i++) rarityInkAt(i),
    rarityInkAt(0),
  ]);

  @override
  AspilosColors copyWith({
    Color? canvasBg,
    Color? surfaceRecessed,
    Color? inkPrimary,
    Color? inkBody,
    Color? inkMuted,
    Color? borderControl,
    Color? dividerSubtle,
    Color? onInkPrimary,
    Color? statusDanger,
    Color? statusSuccess,
    Color? statusWarning,
    List<Color>? rarityInk,
    Color? enemyDeathFlash,
    Color? enemyCritFlash,
    Map<PathId, Color>? pathColors,
  }) {
    return AspilosColors(
      canvasBg: canvasBg ?? this.canvasBg,
      surfaceRecessed: surfaceRecessed ?? this.surfaceRecessed,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkBody: inkBody ?? this.inkBody,
      inkMuted: inkMuted ?? this.inkMuted,
      borderControl: borderControl ?? this.borderControl,
      dividerSubtle: dividerSubtle ?? this.dividerSubtle,
      onInkPrimary: onInkPrimary ?? this.onInkPrimary,
      statusDanger: statusDanger ?? this.statusDanger,
      statusSuccess: statusSuccess ?? this.statusSuccess,
      statusWarning: statusWarning ?? this.statusWarning,
      rarityInk: rarityInk ?? this.rarityInk,
      enemyDeathFlash: enemyDeathFlash ?? this.enemyDeathFlash,
      enemyCritFlash: enemyCritFlash ?? this.enemyCritFlash,
      pathColors: pathColors ?? this.pathColors,
    );
  }

  @override
  AspilosColors lerp(ThemeExtension<AspilosColors>? other, double t) {
    if (other is! AspilosColors) return this;
    return AspilosColors(
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      surfaceRecessed: Color.lerp(surfaceRecessed, other.surfaceRecessed, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkBody: Color.lerp(inkBody, other.inkBody, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      borderControl: Color.lerp(borderControl, other.borderControl, t)!,
      dividerSubtle: Color.lerp(dividerSubtle, other.dividerSubtle, t)!,
      onInkPrimary: Color.lerp(onInkPrimary, other.onInkPrimary, t)!,
      statusDanger: Color.lerp(statusDanger, other.statusDanger, t)!,
      statusSuccess: Color.lerp(statusSuccess, other.statusSuccess, t)!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      rarityInk: <Color>[
        for (var i = 0; i < 10; i++)
          Color.lerp(rarityInkAt(i), other.rarityInkAt(i), t)!,
      ],
      enemyDeathFlash: Color.lerp(enemyDeathFlash, other.enemyDeathFlash, t)!,
      enemyCritFlash: Color.lerp(enemyCritFlash, other.enemyCritFlash, t)!,
      pathColors: <PathId, Color>{
        for (final path in PathId.values)
          path: Color.lerp(pathColorFor(path), other.pathColorFor(path), t)!,
      },
    );
  }
}
