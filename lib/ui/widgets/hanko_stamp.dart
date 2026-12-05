import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/aspilos_colors.dart';

/// Authentic vermilion sumi-e Inkan / Hanko square seal stamp.
///
/// Uses `colors.statusDanger` (Vermilion Seal `#A61C1C` light / `#F26D6D` dark)
/// per `docs/PALETTE.md` so contrast stays measured across Light & Dark themes.
class HankoStamp extends StatelessWidget {
  const HankoStamp({
    super.key,
    required this.radical,
    this.size = 40.0,
    this.angleRadians = -0.06,
    this.opacity = 0.88,
  });

  final String radical;
  final double size;
  final double angleRadians;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final vermilion = colors.statusDanger;

    return Semantics(
      label: 'Inscription Hanko Seal $radical',
      child: Opacity(
        opacity: opacity.clamp(0.1, 1.0),
        child: Transform.rotate(
          angle: angleRadians,
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _HankoBorderPainter(color: vermilion),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: EdgeInsets.all(size * 0.14),
                    child: Text(
                      radical.isEmpty ? '一' : radical,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: size * 0.54,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                        color: vermilion,
                      ),
                    ),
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

class _HankoBorderPainter extends CustomPainter {
  const _HankoBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3);
    final innerRect = outerRect.deflate(2.5);

    final outerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(3)),
      fillPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(3)),
      outerPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(1.5)),
      innerPaint,
    );

    // Subtle hand-carved corner notches for authentic stone stamp texture.
    final notchPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    final rng = math.Random(42);
    for (var i = 0; i < 4; i++) {
      final px = 4.0 + rng.nextDouble() * (size.width - 8.0);
      final py = 4.0 + rng.nextDouble() * (size.height - 8.0);
      canvas.drawCircle(Offset(px, py), 0.7, notchPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HankoBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
