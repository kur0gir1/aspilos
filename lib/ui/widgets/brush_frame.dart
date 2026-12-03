import 'dart:async' show Timer, unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/aspilos_colors.dart';
import 'brush_icons.dart';

/// Asymmetric rough dry-brush sumi-e ink frame wrapping [child].
///
/// Supports optional 10-tier [rarityIndex] (`0..9`) styling:
/// - `0..6` (Red..Violet): measured rarity ink dry-brush border on `canvasBg`.
/// - `7` (White): stark `#FFFFFF` card with crisp double dry-brush border.
/// - `8` (Black): sumi `#000000` card with stark white dry-brush border.
/// - `9` (Rainbow): prismatic ROYGBIV sweep gradient border (respects
///   `MediaQuery.disableAnimationsOf(context)`).
class DryBrushFrame extends StatelessWidget {
  const DryBrushFrame({
    super.key,
    required this.child,
    this.borderColor,
    this.backgroundColor,
    this.rarityIndex,
    this.padding = const EdgeInsets.all(10),
    this.isSelected = false,
    this.isDoubleBorder = false,
    this.seed = 7,
  });

  final Widget child;
  final Color? borderColor;
  final Color? backgroundColor;
  final int? rarityIndex;
  final EdgeInsetsGeometry padding;
  final bool isSelected;
  final bool isDoubleBorder;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AspilosColors>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? AspilosColors.dark
            : AspilosColors.light);

    final clampedRarity = rarityIndex?.clamp(0, 9);
    final effectiveBg =
        backgroundColor ??
        (clampedRarity != null
            ? colors.rarityCardBgAt(clampedRarity)
            : colors.canvasBg);
    final effectiveBorder =
        borderColor ??
        (clampedRarity != null
            ? colors.rarityBorderAt(clampedRarity)
            : (isSelected ? colors.inkPrimary : colors.borderControl));
    final effectiveDouble = isDoubleBorder || clampedRarity == 7;
    final isRainbow = clampedRarity == 9;
    final rainbowColors = isRainbow ? colors.rainbowSweepColors : null;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final paddedChild = Padding(padding: padding, child: child);

    if (isRainbow && !disableAnimations) {
      return _PrismaticDryBrushPaint(
        borderColor: effectiveBorder,
        backgroundColor: effectiveBg,
        isSelected: isSelected,
        isDoubleBorder: effectiveDouble,
        seed: seed,
        rainbowColors: rainbowColors!,
        child: paddedChild,
      );
    }

    return CustomPaint(
      painter: _DryBrushFramePainter(
        borderColor: effectiveBorder,
        backgroundColor: effectiveBg,
        isSelected: isSelected,
        isDoubleBorder: effectiveDouble,
        seed: seed,
        rainbowColors: rainbowColors,
        rainbowPhase: 0.0,
      ),
      child: paddedChild,
    );
  }
}

class _PrismaticDryBrushPaint extends StatefulWidget {
  const _PrismaticDryBrushPaint({
    required this.borderColor,
    required this.backgroundColor,
    required this.isSelected,
    required this.isDoubleBorder,
    required this.seed,
    required this.rainbowColors,
    required this.child,
  });

  final Color borderColor;
  final Color backgroundColor;
  final bool isSelected;
  final bool isDoubleBorder;
  final int seed;
  final List<Color> rainbowColors;
  final Widget child;

  @override
  State<_PrismaticDryBrushPaint> createState() =>
      _PrismaticDryBrushPaintState();
}

class _PrismaticDryBrushPaintState extends State<_PrismaticDryBrushPaint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _DryBrushFramePainter(
            borderColor: widget.borderColor,
            backgroundColor: widget.backgroundColor,
            isSelected: widget.isSelected,
            isDoubleBorder: widget.isDoubleBorder,
            seed: widget.seed,
            rainbowColors: widget.rainbowColors,
            rainbowPhase: _controller.value,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _DryBrushFramePainter extends CustomPainter {
  const _DryBrushFramePainter({
    required this.borderColor,
    required this.backgroundColor,
    required this.isSelected,
    required this.isDoubleBorder,
    required this.seed,
    required this.rainbowColors,
    required this.rainbowPhase,
  });

  final Color borderColor;
  final Color backgroundColor;
  final bool isSelected;
  final bool isDoubleBorder;
  final int seed;
  final List<Color>? rainbowColors;
  final double rainbowPhase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Offset.zero & size;
    final rng = math.Random(seed);
    double j(double amp) => (rng.nextDouble() * 2.0 - 1.0) * amp;

    // Slight organic corner coordinates inset by ~2 dp so brush overhangs stay
    // inside widget bounds without clipping.
    const pad = 2.0;
    final tl = Offset(pad + j(0.7), pad + j(0.7));
    final tr = Offset(size.width - pad + j(0.7), pad + j(0.7));
    final br = Offset(size.width - pad + j(0.7), size.height - pad + j(0.7));
    final bl = Offset(pad + j(0.7), size.height - pad + j(0.7));

    // Fill card interior cleanly behind the rough calligraphy border.
    final fillPath = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx, br.dy)
      ..lineTo(bl.dx, bl.dy)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    final Shader? shader = rainbowColors != null
        ? SweepGradient(
            colors: rainbowColors!,
            transform: GradientRotation(rainbowPhase * 2.0 * math.pi),
          ).createShader(rect)
        : null;

    Paint makeStroke(double width, {double alpha = 1.0}) {
      final paint = Paint()
        ..color = borderColor.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      if (shader != null) {
        paint.shader = shader;
      }
      return paint;
    }

    final baseWidth = isSelected ? 3.1 : (rainbowColors != null ? 2.9 : 2.35);

    // Draw four overlapping asymmetric calligraphy edge strokes.
    _paintCalligraphyEdge(
      canvas,
      tl,
      tr,
      rng,
      baseWidth,
      makeStroke,
      overhangStart: 1.5,
      overhangEnd: 1.8,
      normalSign: -1.0,
    );
    _paintCalligraphyEdge(
      canvas,
      tr,
      br,
      rng,
      baseWidth * 0.94,
      makeStroke,
      overhangStart: 1.2,
      overhangEnd: 1.9,
      normalSign: 1.0,
    );
    _paintCalligraphyEdge(
      canvas,
      br,
      bl,
      rng,
      baseWidth * 1.06,
      makeStroke,
      overhangStart: 1.7,
      overhangEnd: 1.3,
      normalSign: 1.0,
    );
    _paintCalligraphyEdge(
      canvas,
      bl,
      tl,
      rng,
      baseWidth * 0.92,
      makeStroke,
      overhangStart: 1.4,
      overhangEnd: 1.7,
      normalSign: -1.0,
    );

    // Crisp inner double-ink border (White rarity or explicit double border).
    if (isDoubleBorder && size.width > 16 && size.height > 16) {
      const inset = 4.2;
      final itl = tl + Offset(inset + j(0.35), inset + j(0.35));
      final itr = tr + Offset(-inset + j(0.35), inset + j(0.35));
      final ibr = br + Offset(-inset + j(0.35), -inset + j(0.35));
      final ibl = bl + Offset(inset + j(0.35), -inset + j(0.35));
      final innerPaint = makeStroke(1.35, alpha: 0.92);
      final inner = Path()
        ..moveTo(itl.dx, itl.dy)
        ..lineTo(itr.dx, itr.dy)
        ..lineTo(ibr.dx, ibr.dy)
        ..lineTo(ibl.dx, ibl.dy)
        ..close();
      canvas.drawPath(inner, innerPaint);
    } else if (isSelected && size.width > 14 && size.height > 14) {
      const inset = 3.6;
      final accent = Path()
        ..moveTo(tl.dx + inset, tl.dy + inset)
        ..lineTo(tr.dx - inset, tr.dy + inset)
        ..moveTo(br.dx - inset, br.dy - inset)
        ..lineTo(bl.dx + inset, bl.dy - inset);
      canvas.drawPath(accent, makeStroke(1.2, alpha: 0.85));
    }
  }

  void _paintCalligraphyEdge(
    Canvas canvas,
    Offset start,
    Offset end,
    math.Random rng,
    double width,
    Paint Function(double width, {double alpha}) makeStroke, {
    required double overhangStart,
    required double overhangEnd,
    required double normalSign,
  }) {
    final delta = end - start;
    final len = delta.distance;
    if (len < 1.0) return;

    final dir = delta / len;
    final normal = Offset(-dir.dy, dir.dx) * normalSign;

    final p0 = start - dir * overhangStart;
    final p3 = end + dir * overhangEnd;
    final mid1 =
        Offset.lerp(p0, p3, 0.34)! + normal * (rng.nextDouble() * 1.1 - 0.55);
    final mid2 =
        Offset.lerp(p0, p3, 0.68)! + normal * (rng.nextDouble() * 1.1 - 0.55);

    // Primary thick ink stroke.
    final mainPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..cubicTo(mid1.dx, mid1.dy, mid2.dx, mid2.dy, p3.dx, p3.dy);
    canvas.drawPath(mainPath, makeStroke(width));

    // Tapered heavy start accent (emulates wet brush landing).
    final landEnd = Offset.lerp(p0, p3, 0.24)! + normal * 0.45;
    final landPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..lineTo(landEnd.dx, landEnd.dy);
    canvas.drawPath(landPath, makeStroke(width * 1.25, alpha: 0.9));

    // Subtle feathered dry-brush bristle streak along the outer edge.
    final bristleStart =
        Offset.lerp(p0, p3, 0.18 + rng.nextDouble() * 0.14)! +
        normal * (width * 0.62);
    final bristleEnd =
        Offset.lerp(p0, p3, 0.68 + rng.nextDouble() * 0.18)! +
        normal * (width * 0.52);
    canvas.drawLine(
      bristleStart,
      bristleEnd,
      makeStroke(math.max(0.85, width * 0.36), alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _DryBrushFramePainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.isSelected != isSelected ||
      oldDelegate.isDoubleBorder != isDoubleBorder ||
      oldDelegate.seed != seed ||
      oldDelegate.rainbowPhase != rainbowPhase ||
      !listEquals(oldDelegate.rainbowColors, rainbowColors);
}

/// Interactive dry-brush sumi-e button wrapping [DryBrushFrame].
///
/// Guarantees a minimum `48x48 dp` touch target, WCAG 2.1 contrast on both
/// primary (`inkPrimary` fill + `onInkPrimary` text) and secondary (`canvasBg`
/// fill + `inkPrimary` border) states, press squash animation (`0.96`, instant
/// when `MediaQuery.disableAnimationsOf(context)` is true), and `Semantics`.
class BrushButton extends StatefulWidget {
  const BrushButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.icon,
    this.isPrimary = false,
    this.enableHaptics = true,
    this.enableHoldRepeat = false,
    this.accentColor,
    this.rarityIndex,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.iconSize = 18,
    this.seed = 7,
    this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final BrushIconType? icon;
  final bool isPrimary;
  final bool enableHaptics;
  final bool enableHoldRepeat;
  final Color? accentColor;
  final int? rarityIndex;
  final EdgeInsetsGeometry padding;
  final double iconSize;
  final int seed;
  final TextStyle? textStyle;

  @override
  State<BrushButton> createState() => _BrushButtonState();
}

class _BrushButtonState extends State<BrushButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late final AnimationController _pulseController;
  Timer? _repeatTimer;

  bool get _isEnabled => widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void didUpdateWidget(covariant BrushButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEnabled) {
      _stopRepeat();
      _isPressed = false;
    }
  }

  @override
  void dispose() {
    _stopRepeat();
    _pulseController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _triggerFeedback({bool isRepeat = false}) {
    if (widget.enableHaptics) {
      if (isRepeat) {
        unawaited(HapticFeedback.selectionClick());
      } else if (widget.isPrimary) {
        unawaited(HapticFeedback.mediumImpact());
      } else {
        unawaited(HapticFeedback.lightImpact());
      }
    }
    if (mounted && !MediaQuery.disableAnimationsOf(context)) {
      _pulseController.forward(from: 0.0);
    }
  }

  void _handleTap() {
    if (!_isEnabled) return;
    _triggerFeedback();
    widget.onPressed?.call();
  }

  void _startRepeat() {
    if (!_isEnabled || !widget.enableHoldRepeat) return;
    _stopRepeat();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 85), (_) {
      if (!mounted || !_isEnabled) {
        _stopRepeat();
        return;
      }
      _triggerFeedback(isRepeat: true);
      widget.onPressed?.call();
    });
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AspilosColors>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? AspilosColors.dark
            : AspilosColors.light);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final Color bgColor;
    final Color fgColor;
    final Color borderColor;

    if (!_isEnabled) {
      bgColor = colors.surfaceRecessed;
      fgColor = colors.inkMuted;
      borderColor = colors.borderControl;
    } else if (widget.isPrimary) {
      bgColor = colors.inkPrimary;
      fgColor = colors.onInkPrimary;
      borderColor = widget.accentColor ?? colors.inkPrimary;
    } else {
      bgColor = colors.canvasBg;
      fgColor = colors.inkPrimary;
      borderColor = widget.accentColor ?? colors.inkPrimary;
    }

    final pulseColor =
        widget.accentColor ??
        (widget.isPrimary ? colors.onInkPrimary : colors.inkPrimary);

    final resolvedStyle =
        (widget.textStyle ??
                const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ))
            .copyWith(color: fgColor);

    return Semantics(
      container: true,
      button: true,
      enabled: _isEnabled,
      label: widget.semanticLabel ?? widget.label,
      onTap: _isEnabled ? _handleTap : null,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _isEnabled ? (_) => _setPressed(true) : null,
            onTapUp: _isEnabled ? (_) => _setPressed(false) : null,
            onTapCancel: _isEnabled
                ? () {
                    _stopRepeat();
                    _setPressed(false);
                  }
                : null,
            onTap: _isEnabled ? _handleTap : null,
            onLongPressStart: (_isEnabled && widget.enableHoldRepeat)
                ? (_) => _startRepeat()
                : null,
            onLongPressEnd: (_isEnabled && widget.enableHoldRepeat)
                ? (_) {
                    _stopRepeat();
                    _setPressed(false);
                  }
                : null,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final p = _pulseController.value;
                // Snappy overshoot pop (1.0 -> 1.045 -> 1.0) on activation!
                final popBonus = (!disableAnimations && p > 0.0 && p < 1.0)
                    ? math.sin(p * math.pi) * 0.045
                    : 0.0;
                final pressScale = (_isPressed && _isEnabled) ? 0.94 : 1.0;
                final effectiveScale = disableAnimations
                    ? 1.0
                    : (pressScale + popBonus);

                return Transform.scale(
                  scale: effectiveScale,
                  child: CustomPaint(
                    foregroundPainter:
                        (!disableAnimations && p > 0.0 && p < 1.0)
                        ? _ButtonInkPulsePainter(progress: p, color: pulseColor)
                        : null,
                    child: child,
                  ),
                );
              },
              child: DryBrushFrame(
                backgroundColor: bgColor,
                borderColor: borderColor,
                rarityIndex: _isEnabled ? widget.rarityIndex : null,
                padding: widget.padding,
                isSelected: widget.isPrimary && _isEnabled,
                seed: widget.seed,
                child: Center(
                  widthFactor: 1.0,
                  heightFactor: 1.0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        BrushIcon(
                          type: widget.icon!,
                          size: widget.iconSize,
                          color: fgColor,
                        ),
                        if (widget.label.isNotEmpty) const SizedBox(width: 8),
                      ],
                      if (widget.label.isNotEmpty)
                        Flexible(
                          child: Text(
                            widget.label,
                            style: resolvedStyle,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints a crisp sumi-e expanding seal ring + subtle ink wash on button tap.
class _ButtonInkPulsePainter extends CustomPainter {
  const _ButtonInkPulsePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    // Quick inner ink wash flash.
    final washAlpha = (fade * fade * 0.22).clamp(0.0, 0.25);
    if (washAlpha > 0.01) {
      canvas.drawRect(
        const Offset(2, 2) & Size(size.width - 4, size.height - 4),
        Paint()
          ..color = color.withValues(alpha: washAlpha)
          ..style = PaintingStyle.fill,
      );
    }
    // Expanding sumi-e seal ring around the button frame.
    final expand = progress * 4.5;
    final rect = Rect.fromLTWH(
      -expand,
      -expand,
      size.width + expand * 2,
      size.height + expand * 2,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = color.withValues(alpha: fade * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * fade + 0.6,
    );
  }

  @override
  bool shouldRepaint(covariant _ButtonInkPulsePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
