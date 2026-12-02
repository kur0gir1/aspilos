import 'package:material_ui/material_ui.dart';

import 'aspilos_colors.dart';

ThemeData buildAspilosTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final colors = isDark ? AspilosColors.dark : AspilosColors.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'JetBrainsMono',
    scaffoldBackgroundColor: colors.canvasBg,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.inkPrimary,
      onPrimary: colors.onInkPrimary,
      secondary: colors.inkBody,
      onSecondary: colors.onInkPrimary,
      error: colors.statusDanger,
      onError: colors.onInkPrimary,
      surface: colors.canvasBg,
      onSurface: colors.inkBody,
      outline: colors.borderControl,
    ),
    dividerColor: colors.dividerSubtle,
    extensions: <ThemeExtension<dynamic>>[colors],
  );
}
