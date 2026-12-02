import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/aspilos_colors.dart';

/// Immutable floating combat damage number rendered above the enemy on canvas.
@immutable
class FloatingDamageNumber {
  const FloatingDamageNumber({
    required this.id,
    required this.text,
    this.isCrit = false,
    this.isDot = false,
    this.isExecute = false,
    this.ageSeconds = 0.0,
    this.horizontalJitter = 0.0,
  });

  /// Maximum lifetime before a floating damage number fades out completely.
  static const double maxLifetimeSeconds = 0.70;

  final int id;
  final String text;
  final bool isCrit;
  final bool isDot;
  final bool isExecute;

  /// Age in seconds (`0.0` .. `0.70`).
  final double ageSeconds;

  /// Normalized horizontal spread around enemy center (`-1.0` .. `+1.0`).
  final double horizontalJitter;

  /// Smooth fade-out opacity over [maxLifetimeSeconds].
  double get opacity =>
      (1.0 - (ageSeconds / maxLifetimeSeconds)).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FloatingDamageNumber &&
        other.id == id &&
        other.text == text &&
        other.isCrit == isCrit &&
        other.isDot == isDot &&
        other.isExecute == isExecute &&
        other.ageSeconds == ageSeconds &&
        other.horizontalJitter == horizontalJitter;
  }

  @override
  int get hashCode => Object.hash(
    id,
    text,
    isCrit,
    isDot,
    isExecute,
    ageSeconds,
    horizontalJitter,
  );
}

/// Paints floating `JetBrainsMono` combat damage numbers above [enemyAnchor].
void paintFloatingDamages(
  Canvas canvas,
  Size size,
  Offset enemyAnchor,
  List<FloatingDamageNumber> damages,
  AspilosColors colors,
  bool disableAnimations,
) {
  if (size.isEmpty || damages.isEmpty) {
    return;
  }

  for (final damage in damages) {
    final alpha = damage.opacity;
    if (alpha <= 0.0) {
      continue;
    }

    final lifeFraction =
        (damage.ageSeconds / FloatingDamageNumber.maxLifetimeSeconds).clamp(
          0.0,
          1.0,
        );
    final riseOffset = disableAnimations ? 0.0 : lifeFraction * 28.0;
    final jitterX = disableAnimations
        ? 0.0
        : damage.horizontalJitter.clamp(-1.0, 1.0) * 18.0;

    final label = _formatDamageLabel(damage);
    final fontSize = _fontSizeForDamage(damage);
    final textColor = _textColorForDamage(damage, colors, alpha);

    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'JetBrainsMono',
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: damage.isCrit || damage.isExecute ? 0.4 : 0.0,
          color: textColor,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final rawX = enemyAnchor.dx + jitterX - painter.width / 2.0;
    final rawY = enemyAnchor.dy - riseOffset - painter.height;
    final maxX = math.max(4.0, size.width - painter.width - 4.0);
    final maxY = math.max(2.0, size.height - painter.height - 2.0);
    final dx = rawX.clamp(4.0, maxX);
    final dy = rawY.clamp(2.0, maxY);
    final textOffset = Offset(dx, dy);

    if (damage.isCrit && !damage.isExecute) {
      // Inverted ink tag behind critical hits for sharp sumi-e contrast.
      final tagRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          dx - 5.0,
          dy - 2.0,
          painter.width + 10.0,
          painter.height + 4.0,
        ),
        const Radius.circular(2.0),
      );
      canvas.drawRRect(
        tagRect,
        Paint()
          ..color = colors.inkPrimary.withValues(alpha: alpha)
          ..style = PaintingStyle.fill,
      );
    } else {
      // Subtle canvas-colored halo keeps text legible over HP bars and ink.
      final haloPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: damage.isCrit || damage.isExecute ? 0.4 : 0.0,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..strokeJoin = StrokeJoin.round
              ..color = colors.canvasBg.withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      haloPainter.paint(canvas, textOffset);
      haloPainter.dispose();
    }

    painter.paint(canvas, textOffset);
    painter.dispose();
  }
}

String _formatDamageLabel(FloatingDamageNumber damage) {
  if (damage.isExecute) {
    return damage.text.contains('[EXEC]')
        ? damage.text
        : '[EXEC] ${damage.text}';
  }
  if (damage.isCrit) {
    return damage.text.contains('[CRIT]')
        ? damage.text
        : '[CRIT] ${damage.text}';
  }
  return damage.text;
}

double _fontSizeForDamage(FloatingDamageNumber damage) {
  if (damage.isExecute) return 15.0;
  if (damage.isCrit) return 15.5;
  if (damage.isDot) return 11.5;
  return 13.0;
}

Color _textColorForDamage(
  FloatingDamageNumber damage,
  AspilosColors colors,
  double alpha,
) {
  if (damage.isExecute) {
    return colors.statusDanger.withValues(alpha: alpha);
  }
  if (damage.isCrit) {
    return colors.onInkPrimary.withValues(alpha: alpha);
  }
  if (damage.isDot) {
    return colors.inkBody.withValues(alpha: alpha);
  }
  return colors.inkPrimary.withValues(alpha: alpha);
}
