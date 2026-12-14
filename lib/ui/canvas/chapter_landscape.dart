import 'dart:math' as math;
import 'dart:ui';

/// A still landscape behind the moving figures. Coordinates span the combat pane.
void paintChapter(Canvas canvas, Size size, int floor, Color ink, Color seal) {
  final chapter = ((floor - 1) ~/ 100) % 5;
  final w = size.width;
  final h = size.height;
  final u = math.min(w, h);
  final wash = Paint()..color = ink.withValues(alpha: .085);
  canvas.drawCircle(
    Offset(w * (.32 + .08 * chapter), h * .28),
    u * .095,
    Paint()..color = seal.withValues(alpha: .13),
  );
  for (var layer = 0; layer < 3; layer++) {
    final ridge = Path()..moveTo(0, h * .8);
    for (var i = 0; i <= 48; i++) {
      final x = i / 48;
      final phase = x * (9 + chapter) + layer * 2 + chapter;
      final crest = (.5 + .5 * math.cos(phase)) * (chapter == 3 ? .38 : .21);
      ridge.lineTo(
        w * x,
        h *
            (.55 +
                .08 * layer -
                crest +
                .024 * math.sin(phase * 5) +
                .012 * math.sin(i * 7.5)),
      );
    }
    ridge.lineTo(w, h * .8);
    canvas.drawPath(ridge, wash);
  }
  wash.color = ink.withValues(alpha: .16);
  if (chapter == 0) {
    for (final side in [1, -1]) {
      canvas.save();
      if (side < 0) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      for (var i = 0; i < 3; i++) {
        final x = w * (.018 + .038 * i);
        for (var j = 0; j < 5 - i; j++) {
          final y = h * (.79 - .13 * j);
          canvas.drawLine(
            Offset(x, y),
            Offset(x, y - .12 * h),
            wash..strokeWidth = u * .012,
          );
          canvas.drawPath(
            Path()
              ..moveTo(x, y)
              ..quadraticBezierTo(
                x + .05 * u,
                y - .06 * u,
                x + .1 * u,
                y - .04 * u,
              )
              ..close(),
            wash,
          );
        }
      }
      canvas.restore();
    }
  } else if (chapter == 2) {
    wash.color = seal.withValues(alpha: .16);
    canvas.drawPath(
      Path()
        ..moveTo(w * .16, h * .51)
        ..cubicTo(w * 1.25, h * .46, w * .14, h * .64, w * .93, h * .8)
        ..lineTo(w * .34, h * .8)
        ..cubicTo(w * .32, h * .64, w * 1.07, h * .51, w * .16, h * .51),
      wash,
    );
    for (var i = 0; i < 9; i++) {
      final y = h * (.56 + .026 * i);
      canvas.drawLine(
        Offset(w * .48 - u * .009 * i, y),
        Offset(w * .48 + u * .012 * i, y),
        wash..strokeWidth = u * .007,
      );
    }
  } else if (chapter == 1 || chapter == 4) {
    final x = w * .15;
    if (chapter == 4) {
      for (final side in [-1, 1]) {
        canvas.drawRect(
          Rect.fromLTWH(x + side * u * .076, h * .4, u * .018, h * .28),
          wash,
        );
      }
      for (final y in [.4, .46]) {
        canvas.drawLine(
          Offset(x - u * .115, h * y),
          Offset(x + u * .13, h * y),
          wash..strokeWidth = u * .019,
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(x - .16 * u, h * .35)
          ..quadraticBezierTo(x, h * .42, x + .17 * u, h * .35)
          ..lineTo(x + .14 * u, h * .395)
          ..quadraticBezierTo(x, h * .45, x - .13 * u, h * .395)
          ..close(),
        wash,
      );
      return;
    }
    for (var i = 0; i < 4; i++) {
      final y = h * .57 - i * u * .056;
      final r = u * (.12 - i * .018);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, y + .03 * u),
          width: r,
          height: .06 * u,
        ),
        wash,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - r, y)
          ..quadraticBezierTo(x, y + .01 * u, x + r, y)
          ..lineTo(x, y - .05 * u)
          ..close(),
        wash,
      );
    }
  }
}
