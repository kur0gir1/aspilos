import 'package:material_ui/material_ui.dart';

/// Measured WCAG 2.1 colour tokens for ÁSPILOS (see docs/PALETTE.md §7).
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
  });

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
  );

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
    );
  }
}
