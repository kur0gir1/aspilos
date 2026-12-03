import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/aspilos_colors.dart';

/// Hand-drawn sumi-e vector icon suite for ÁSPILOS v2.0.
///
/// All glyphs are 100% self-contained Dart `CustomPainter` paths styled with
/// bold round calligraphy caps and dry-brush bristle accents.
enum BrushIconType {
  sword,
  upgrade,
  artifact,
  socket,
  paths,
  wardrobe,
  stats,
  settings,
  gold,
  material,
  dust,
  seal,
  reforge,
  boss,
  lock,
  salvage,
  play,
  skip,
  flame,
  anvil,
  quill,
  cleaver,
  dagger,
  orbs,
  inkstone,
  scroll,
  mantle,
  more,
}

/// Renders a hand-drawn sumi-e vector icon from [BrushIconType].
class BrushIcon extends StatelessWidget {
  const BrushIcon({super.key, required this.type, this.size = 20, this.color});

  final BrushIconType type;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AspilosColors>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? AspilosColors.dark
            : AspilosColors.light);
    final resolvedColor = color ?? colors.inkPrimary;

    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _BrushIconPainter(type: type, color: resolvedColor),
      ),
    );
  }
}

class _BrushIconPainter extends CustomPainter {
  const _BrushIconPainter({required this.type, required this.color});

  final BrushIconType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final bold = _stroke(2.2);
    final medium = _stroke(1.65);
    final bristle = _stroke(1.05);
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    switch (type) {
      case BrushIconType.sword:
        // Diagonal katana/broadblade + guard slash + pommel dot + speed flick.
        _drawCurve(
          canvas,
          bold,
          const Offset(5, 19),
          const Offset(13, 10),
          const Offset(20.5, 3.5),
        );
        _drawLine(canvas, medium, const Offset(19, 5), const Offset(20.5, 3.5));
        _drawCurve(
          canvas,
          bold,
          const Offset(6, 13.5),
          const Offset(9, 15.5),
          const Offset(11.5, 18.5),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(11.5, 8.2),
          const Offset(15.5, 4.5),
        );
        canvas.drawCircle(const Offset(4.2, 19.8), 1.3, fill);
      case BrushIconType.upgrade:
        // Bold calligraphy upward arrow with twin bristle flicks.
        _drawCurve(
          canvas,
          bold,
          const Offset(12, 20.5),
          const Offset(11.6, 12),
          const Offset(12, 3.8),
        );
        final head = Path()
          ..moveTo(5.2, 10.6)
          ..quadraticBezierTo(9.0, 6.8, 12.0, 3.4)
          ..quadraticBezierTo(15.0, 6.8, 18.8, 10.6);
        canvas.drawPath(head, bold);
        _drawLine(
          canvas,
          bristle,
          const Offset(6.5, 16.5),
          const Offset(8.5, 14.2),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(17.5, 16.5),
          const Offset(15.5, 14.2),
        );
      case BrushIconType.artifact:
        // Relic diamond frame with inner sigil and corner energy ticks.
        final diamond = Path()
          ..moveTo(12, 2.5)
          ..quadraticBezierTo(16.5, 7.2, 21.0, 12.0)
          ..quadraticBezierTo(16.5, 16.8, 12, 21.5)
          ..quadraticBezierTo(7.5, 16.8, 3.0, 12.0)
          ..quadraticBezierTo(7.5, 7.2, 12, 2.5);
        canvas.drawPath(diamond, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(12, 7.2),
          const Offset(12, 16.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(7.5, 12),
          const Offset(16.5, 12),
        );
        canvas.drawCircle(const Offset(12, 12), 1.7, fill);
      case BrushIconType.socket:
        // Enso ring with inset faceted socket stone.
        final enso = Path()
          ..moveTo(17.8, 6.2)
          ..cubicTo(13.0, 2.0, 4.8, 4.2, 3.6, 10.8)
          ..cubicTo(2.4, 17.5, 8.6, 22.0, 15.2, 20.2)
          ..cubicTo(19.8, 18.9, 21.4, 13.8, 19.8, 9.2);
        canvas.drawPath(enso, bold);
        final core = Path()
          ..moveTo(12, 8.2)
          ..lineTo(15.6, 12)
          ..lineTo(12, 15.8)
          ..lineTo(8.4, 12)
          ..close();
        canvas.drawPath(core, medium);
      case BrushIconType.paths:
        // Three diverging calligraphy trails from a root stem.
        _drawLine(canvas, bold, const Offset(12, 20.5), const Offset(12, 13.2));
        _drawCurve(
          canvas,
          medium,
          const Offset(12, 13.5),
          const Offset(7, 10.5),
          const Offset(5.2, 5.0),
        );
        _drawCurve(
          canvas,
          medium,
          const Offset(12, 13.5),
          const Offset(12.2, 8.5),
          const Offset(12.0, 3.8),
        );
        _drawCurve(
          canvas,
          medium,
          const Offset(12, 13.5),
          const Offset(17, 10.5),
          const Offset(18.8, 5.0),
        );
        canvas.drawCircle(const Offset(5.2, 4.8), 1.5, fill);
        canvas.drawCircle(const Offset(12.0, 3.8), 1.5, fill);
        canvas.drawCircle(const Offset(18.8, 4.8), 1.5, fill);
      case BrushIconType.wardrobe:
        // Traditional haori robe silhouette with collar V and sash.
        final robe = Path()
          ..moveTo(8.5, 4.0)
          ..lineTo(3.2, 7.2)
          ..lineTo(5.0, 12.2)
          ..lineTo(7.4, 11.2)
          ..lineTo(6.8, 20.4)
          ..lineTo(17.2, 20.4)
          ..lineTo(16.6, 11.2)
          ..lineTo(19.0, 12.2)
          ..lineTo(20.8, 7.2)
          ..lineTo(15.5, 4.0);
        canvas.drawPath(robe, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(8.5, 4.0),
          const Offset(12.0, 11.0),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(15.5, 4.0),
          const Offset(12.0, 11.0),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(7.2, 14.5),
          const Offset(16.8, 14.5),
        );
      case BrushIconType.stats:
        // Three rising ink bars + diagonal growth slash.
        _drawLine(
          canvas,
          bold,
          const Offset(5.0, 19.5),
          const Offset(5.0, 14.0),
        );
        _drawLine(
          canvas,
          bold,
          const Offset(10.5, 19.5),
          const Offset(10.5, 10.5),
        );
        _drawLine(
          canvas,
          bold,
          const Offset(16.0, 19.5),
          const Offset(16.0, 6.5),
        );
        _drawCurve(
          canvas,
          medium,
          const Offset(4.0, 10.8),
          const Offset(11.0, 8.2),
          const Offset(19.5, 4.0),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(19.5, 4.0),
          const Offset(19.5, 7.8),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(19.5, 4.0),
          const Offset(16.0, 4.2),
        );
      case BrushIconType.settings:
        // Hand-brushed gear ring with 6 radial cogs.
        canvas.drawCircle(const Offset(12, 12), 5.4, bold);
        canvas.drawCircle(const Offset(12, 12), 1.8, fill);
        for (var i = 0; i < 6; i++) {
          final a = i * (math.pi / 3.0);
          final p1 = Offset(12 + math.cos(a) * 6.4, 12 + math.sin(a) * 6.4);
          final p2 = Offset(12 + math.cos(a) * 9.5, 12 + math.sin(a) * 9.5);
          _drawLine(canvas, bold, p1, p2);
        }
      case BrushIconType.gold:
        // Ancient square-holed coin with glint stroke.
        canvas.drawCircle(const Offset(12, 12), 8.2, bold);
        canvas.drawRect(const Rect.fromLTWH(9.5, 9.5, 5.0, 5.0), medium);
        _drawLine(
          canvas,
          bristle,
          const Offset(16.5, 5.0),
          const Offset(19.2, 3.5),
        );
      case BrushIconType.material:
        // Rough-hewn stacked ore/ingot blocks.
        final ore = Path()
          ..moveTo(4.0, 15.5)
          ..lineTo(7.2, 8.2)
          ..lineTo(15.5, 6.2)
          ..lineTo(20.0, 11.5)
          ..lineTo(17.0, 18.8)
          ..lineTo(7.5, 19.2)
          ..close();
        canvas.drawPath(ore, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(7.2, 8.2),
          const Offset(12.2, 12.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(12.2, 12.8),
          const Offset(20.0, 11.5),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(12.2, 12.8),
          const Offset(11.0, 19.0),
        );
      case BrushIconType.dust:
        // Swirling sumi-e dust arc with drifting flecks.
        _drawCurve(
          canvas,
          medium,
          const Offset(4.5, 15.5),
          const Offset(10.5, 18.5),
          const Offset(18.5, 13.0),
        );
        _drawCurve(
          canvas,
          bristle,
          const Offset(6.5, 10.5),
          const Offset(12.0, 6.5),
          const Offset(18.0, 9.2),
        );
        canvas.drawCircle(const Offset(7.5, 6.5), 1.4, fill);
        canvas.drawCircle(const Offset(14.5, 4.5), 1.1, fill);
        canvas.drawCircle(const Offset(19.5, 6.2), 1.4, fill);
        canvas.drawCircle(const Offset(12.5, 13.2), 1.5, fill);
        canvas.drawCircle(const Offset(5.2, 19.2), 1.1, fill);
      case BrushIconType.seal:
        // Traditional square hanko stamp border + stylized cross sigil.
        final stamp = Path()
          ..moveTo(4.2, 4.5)
          ..lineTo(19.5, 4.0)
          ..lineTo(20.0, 19.6)
          ..lineTo(4.0, 19.8)
          ..close();
        canvas.drawPath(stamp, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(8.0, 9.0),
          const Offset(16.0, 9.0),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(12.0, 7.0),
          const Offset(12.0, 17.0),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(8.2, 14.2),
          const Offset(15.8, 14.2),
        );
      case BrushIconType.reforge:
        // Circular renewal brush arc with opposing arrowheads + spark.
        final topArc = Path()
          ..moveTo(5.5, 10.5)
          ..cubicTo(7.5, 4.5, 16.5, 4.5, 18.8, 9.8);
        canvas.drawPath(topArc, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(18.8, 9.8),
          const Offset(19.6, 5.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(18.8, 9.8),
          const Offset(15.2, 9.4),
        );

        final bottomArc = Path()
          ..moveTo(18.5, 13.5)
          ..cubicTo(16.5, 19.5, 7.5, 19.5, 5.2, 14.2);
        canvas.drawPath(bottomArc, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(5.2, 14.2),
          const Offset(4.4, 18.2),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(5.2, 14.2),
          const Offset(8.8, 14.6),
        );
        canvas.drawCircle(const Offset(12.0, 12.0), 1.6, fill);
      case BrushIconType.boss:
        // Fierce horned oni mask crown & brow slash.
        _drawCurve(
          canvas,
          bold,
          const Offset(4.8, 3.8),
          const Offset(5.2, 9.0),
          const Offset(9.2, 9.5),
        );
        _drawCurve(
          canvas,
          bold,
          const Offset(19.2, 3.8),
          const Offset(18.8, 9.0),
          const Offset(14.8, 9.5),
        );
        final skull = Path()
          ..moveTo(5.8, 10.2)
          ..lineTo(18.2, 10.2)
          ..lineTo(16.6, 19.2)
          ..lineTo(12.0, 20.8)
          ..lineTo(7.4, 19.2)
          ..close();
        canvas.drawPath(skull, bold);
        _drawLine(
          canvas,
          medium,
          const Offset(8.2, 13.5),
          const Offset(10.8, 14.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(15.8, 13.5),
          const Offset(13.2, 14.8),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(9.5, 17.5),
          const Offset(14.5, 17.5),
        );
      case BrushIconType.lock:
        // Arched shackle + thick brushed padlock body + keyhole.
        final shackle = Path()
          ..moveTo(8.0, 10.8)
          ..cubicTo(8.0, 4.2, 16.0, 4.2, 16.0, 10.8);
        canvas.drawPath(shackle, bold);
        final body = Path()
          ..moveTo(5.5, 10.8)
          ..lineTo(18.5, 10.8)
          ..lineTo(18.2, 20.2)
          ..lineTo(5.8, 20.2)
          ..close();
        canvas.drawPath(body, bold);
        canvas.drawCircle(const Offset(12, 14.5), 1.5, fill);
        _drawLine(
          canvas,
          medium,
          const Offset(12, 15.5),
          const Offset(12, 17.8),
        );
      case BrushIconType.salvage:
        // Sharded fragments falling into a broad collection basin arc.
        _drawLine(
          canvas,
          bold,
          const Offset(7.2, 4.2),
          const Offset(10.2, 9.8),
        );
        _drawLine(
          canvas,
          bold,
          const Offset(16.8, 4.8),
          const Offset(13.5, 10.2),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(12.0, 3.5),
          const Offset(11.8, 7.5),
        );
        _drawCurve(
          canvas,
          bold,
          const Offset(4.2, 14.2),
          const Offset(12.0, 21.5),
          const Offset(19.8, 14.2),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(6.8, 14.8),
          const Offset(17.2, 14.8),
        );
      case BrushIconType.play:
        // Hand-brushed play triangle with slightly overhanging ends.
        final tri = Path()
          ..moveTo(6.5, 4.2)
          ..lineTo(19.4, 12.0)
          ..lineTo(6.5, 19.8)
          ..close();
        canvas.drawPath(tri, bold);
        _drawLine(
          canvas,
          bristle,
          const Offset(6.5, 3.2),
          const Offset(6.5, 20.8),
        );
      case BrushIconType.skip:
        // Double forward chevron + vertical stop stroke.
        final c1 = Path()
          ..moveTo(4.0, 5.5)
          ..lineTo(10.5, 12.0)
          ..lineTo(4.0, 18.5);
        final c2 = Path()
          ..moveTo(10.8, 5.5)
          ..lineTo(17.3, 12.0)
          ..lineTo(10.8, 18.5);
        canvas.drawPath(c1, bold);
        canvas.drawPath(c2, bold);
        _drawLine(
          canvas,
          bold,
          const Offset(19.8, 5.2),
          const Offset(19.8, 18.8),
        );
      case BrushIconType.flame:
        // Dynamic sumi-e flame tongue with inner ember curve.
        final outer = Path()
          ..moveTo(12.2, 3.2)
          ..cubicTo(17.5, 7.8, 19.6, 13.0, 17.0, 17.5)
          ..cubicTo(14.8, 21.2, 9.0, 21.2, 6.8, 17.4)
          ..cubicTo(4.6, 13.6, 6.8, 9.2, 9.2, 7.2)
          ..quadraticBezierTo(9.2, 10.6, 11.4, 10.8)
          ..quadraticBezierTo(11.0, 6.8, 12.2, 3.2);
        canvas.drawPath(outer, bold);
        _drawCurve(
          canvas,
          medium,
          const Offset(11.8, 18.2),
          const Offset(14.2, 15.2),
          const Offset(12.0, 12.2),
        );
      case BrushIconType.anvil:
        // Horned blacksmith anvil silhouette.
        final anvil = Path()
          ..moveTo(3.0, 9.0)
          ..lineTo(19.8, 7.6)
          ..lineTo(18.5, 11.8)
          ..lineTo(15.2, 12.4)
          ..lineTo(16.0, 17.5)
          ..lineTo(19.0, 19.4)
          ..lineTo(5.8, 19.4)
          ..lineTo(8.5, 17.5)
          ..lineTo(9.2, 12.6)
          ..quadraticBezierTo(5.0, 12.0, 3.0, 9.0);
        canvas.drawPath(anvil, bold);
        _drawLine(
          canvas,
          bristle,
          const Offset(7.2, 6.2),
          const Offset(16.8, 5.6),
        );
      case BrushIconType.quill:
        // Sweeping feather plume with spine and ink drop.
        final feather = Path()
          ..moveTo(19.8, 3.8)
          ..cubicTo(13.5, 3.5, 8.2, 8.2, 6.8, 15.2)
          ..lineTo(10.8, 14.8)
          ..cubicTo(16.2, 13.5, 19.5, 8.8, 19.8, 3.8);
        canvas.drawPath(feather, bold);
        _drawCurve(
          canvas,
          medium,
          const Offset(4.2, 20.0),
          const Offset(9.5, 13.8),
          const Offset(18.2, 5.2),
        );
        canvas.drawCircle(const Offset(4.2, 20.0), 1.2, fill);
      case BrushIconType.cleaver:
        // Heavy rectangular executioner cleaver blade + short tang.
        final blade = Path()
          ..moveTo(6.2, 4.0)
          ..lineTo(18.8, 5.2)
          ..lineTo(17.5, 15.2)
          ..lineTo(7.4, 14.0)
          ..close();
        canvas.drawPath(blade, bold);
        _drawLine(
          canvas,
          bold,
          const Offset(7.8, 14.2),
          const Offset(5.2, 20.2),
        );
        canvas.drawCircle(const Offset(15.2, 7.6), 1.2, fill);
      case BrushIconType.dagger:
        // Compact sharp stiletto blade pointing down-right with curved guard.
        _drawLine(
          canvas,
          bold,
          const Offset(6.5, 6.5),
          const Offset(18.8, 18.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(14.5, 11.8),
          const Offset(18.8, 18.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(11.8, 14.5),
          const Offset(18.8, 18.8),
        );
        _drawCurve(
          canvas,
          bold,
          const Offset(4.8, 11.2),
          const Offset(8.0, 8.0),
          const Offset(11.2, 4.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(6.5, 6.5),
          const Offset(4.0, 4.0),
        );
      case BrushIconType.orbs:
        // Trio of spirit spheres in triangular orbit with wisp arc.
        canvas.drawCircle(const Offset(12.0, 6.0), 2.8, bold);
        canvas.drawCircle(const Offset(6.6, 16.4), 2.8, bold);
        canvas.drawCircle(const Offset(17.4, 16.4), 2.8, bold);
        _drawCurve(
          canvas,
          bristle,
          const Offset(6.2, 9.2),
          const Offset(12.0, 12.8),
          const Offset(17.8, 9.2),
        );
      case BrushIconType.inkstone:
        // Carved rectangular suzuri inkstone slab with recessed ink well & stick.
        final slab = Path()
          ..moveTo(4.2, 6.5)
          ..lineTo(19.6, 5.8)
          ..lineTo(20.2, 18.4)
          ..lineTo(3.8, 19.0)
          ..close();
        canvas.drawPath(slab, bold);
        canvas.drawOval(const Rect.fromLTWH(6.8, 9.2, 7.6, 6.2), medium);
        canvas.drawCircle(const Offset(10.6, 12.3), 1.6, fill);
        _drawLine(
          canvas,
          bristle,
          const Offset(16.6, 8.6),
          const Offset(16.8, 16.2),
        );
      case BrushIconType.scroll:
        // Unrolled calligraphy makimono scroll with wooden rollers & ink script.
        final sheet = Path()
          ..moveTo(6.2, 5.2)
          ..lineTo(17.8, 5.2)
          ..lineTo(17.8, 18.8)
          ..lineTo(6.2, 18.8)
          ..close();
        canvas.drawPath(sheet, bold);
        _drawLine(
          canvas,
          bold,
          const Offset(3.5, 5.2),
          const Offset(20.5, 5.2),
        );
        _drawLine(
          canvas,
          bold,
          const Offset(3.5, 18.8),
          const Offset(20.5, 18.8),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(9.2, 9.2),
          const Offset(14.8, 9.2),
        );
        _drawLine(
          canvas,
          medium,
          const Offset(9.2, 12.2),
          const Offset(15.2, 12.2),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(9.2, 15.2),
          const Offset(13.4, 15.2),
        );
      case BrushIconType.mantle:
        // Draped traveler's sumi-e cloak/mantle with collar clasp & sweeping hem.
        final cloak = Path()
          ..moveTo(8.5, 4.4)
          ..quadraticBezierTo(12.0, 6.8, 15.5, 4.4)
          ..lineTo(19.8, 10.6)
          ..quadraticBezierTo(18.6, 16.2, 19.6, 20.0)
          ..quadraticBezierTo(12.0, 18.2, 4.4, 20.0)
          ..quadraticBezierTo(5.4, 16.2, 4.2, 10.6)
          ..close();
        canvas.drawPath(cloak, bold);
        canvas.drawCircle(const Offset(12.0, 7.6), 1.4, fill);
        _drawCurve(
          canvas,
          medium,
          const Offset(12.0, 8.8),
          const Offset(11.6, 13.8),
          const Offset(12.0, 18.6),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(7.4, 11.2),
          const Offset(6.8, 17.0),
        );
        _drawLine(
          canvas,
          bristle,
          const Offset(16.6, 11.2),
          const Offset(17.2, 17.0),
        );
      case BrushIconType.more:
        // Compact 2x2 sumi-e grid for the More menu tab
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4.0, 4.0, 6.2, 6.2),
            const Radius.circular(1.2),
          ),
          medium,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13.8, 4.0, 6.2, 6.2),
            const Radius.circular(1.2),
          ),
          medium,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4.0, 13.8, 6.2, 6.2),
            const Radius.circular(1.2),
          ),
          medium,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13.8, 13.8, 6.2, 6.2),
            const Radius.circular(1.2),
          ),
          medium,
        );
    }

    canvas.restore();
  }

  Paint _stroke(double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  void _drawLine(Canvas canvas, Paint paint, Offset a, Offset b) {
    canvas.drawLine(a, b, paint);
  }

  void _drawCurve(
    Canvas canvas,
    Paint paint,
    Offset start,
    Offset control,
    Offset end,
  ) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BrushIconPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}
