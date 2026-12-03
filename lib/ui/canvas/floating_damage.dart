import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/floating_damage_number.dart';
import '../../theme/aspilos_colors.dart';

export '../../domain/floating_damage_number.dart';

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
    final baseFontSize = _fontSizeForDamage(damage);
    // Crisp entry pop (1.28x -> 1.0x over first 18% of lifetime) when motion is enabled.
    final popScale = (!disableAnimations && lifeFraction < 0.18)
        ? 1.0 + (1.0 - lifeFraction / 0.18) * (damage.isCrit ? 0.34 : 0.24)
        : 1.0;
    final fontSize = baseFontSize * popScale;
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
              ..strokeWidth = 3.4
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
  if (damage.isExecute) return 16.0;
  if (damage.isCrit) return 16.5;
  if (damage.isDot) return 12.5;
  return 14.5;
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
