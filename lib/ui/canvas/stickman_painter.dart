import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/path_id.dart';
import '../../theme/aspilos_colors.dart';

/// Procedural sumi-e vector combat canvas painter.
///
/// Renders strictly monochromatic vector brush work using only the measured
/// canvas palette tokens from [AspilosColors]: `canvasBg`, `inkPrimary`,
/// `inkBody`, `borderControl`, and `onInkPrimary`.
class StickmanPainter extends CustomPainter {
  const StickmanPainter({
    required this.colors,
    required this.activePathLevel,
    required this.isBossEncounter,
    required this.enemyHpFraction,
    required this.attackPhase,
    required this.tickCount,
    required this.disableAnimations,
    required this.critFlashActive,
    required this.visibleMasteredStrokes,
  });

  /// Maximum procedural brush jitter per control point when motion is enabled.
  static const double maxJitterDp = 1.2;

  final AspilosColors colors;
  final int activePathLevel;
  final bool isBossEncounter;
  final double enemyHpFraction;
  final double attackPhase;
  final int tickCount;
  final bool disableAnimations;
  final bool critFlashActive;
  final List<PathId> visibleMasteredStrokes;

  /// Linearly scales core stickman stroke weight from `1.5 dp` (Lv. 1) to
  /// `4.0 dp` (Lv. 100) per `docs/PALETTE.md` §6.
  static double strokeWidthForLevel(int level) =>
      1.5 + 2.5 * ((level.clamp(1, 100) - 1) / 99.0);

  /// Perturbs [point] deterministically within `[-intensity, +intensity]`.
  ///
  /// Returns [point] unmodified when [intensity] is `<= 0.0`.
  static Offset applyJitter(
    Offset point,
    double intensity,
    math.Random random,
  ) {
    if (intensity <= 0.0) {
      return point;
    }
    final dx = (random.nextDouble() * 2.0 - 1.0) * intensity;
    final dy = (random.nextDouble() * 2.0 - 1.0) * intensity;
    return Offset(point.dx + dx, point.dy + dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final w = size.width;
    final h = size.height;
    final unit = math.min(w * 0.28, h * 0.42);
    final groundY = h * 0.80;

    final jitterIntensity = disableAnimations ? 0.0 : maxJitterDp;
    final random = math.Random(tickCount);
    Offset j(Offset p) => applyJitter(p, jitterIntensity, random);

    // 1. Parchment / Dark Sumi canvas fill.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = colors.canvasBg
        ..style = PaintingStyle.fill,
    );

    // 2. Parchment ground brush stroke.
    final gStart = j(Offset(w * 0.06, groundY));
    final gMid = j(Offset(w * 0.50, groundY - 1.0));
    final gEnd = j(Offset(w * 0.94, groundY));
    final groundPath = Path()
      ..moveTo(gStart.dx, gStart.dy)
      ..quadraticBezierTo(gMid.dx, gMid.dy, gEnd.dx, gEnd.dy);
    canvas.drawPath(groundPath, _strokePaint(colors.borderControl, 1.5));

    // 3. Stickman kinematics (lunge suppressed under disableAnimations).
    final clampedPhase = attackPhase.clamp(0.0, 1.0);
    final lunge = disableAnimations ? 0.0 : math.sin(clampedPhase * math.pi);
    final heroX = w * 0.28 + lunge * w * 0.08;
    final heroStroke = strokeWidthForLevel(activePathLevel);

    final rig = _StickmanRig(
      unit: unit,
      groundY: groundY,
      heroX: heroX,
      lunge: lunge,
    );

    final heroPaint = _strokePaint(colors.inkPrimary, heroStroke);
    final accentStrokePaint = _strokePaint(
      colors.inkBody,
      math.max(1.2, heroStroke * 0.72),
    );
    final inkFillPaint = Paint()
      ..color = colors.inkPrimary
      ..style = PaintingStyle.fill;
    final bodyFillPaint = Paint()
      ..color = colors.inkBody
      ..style = PaintingStyle.fill;
    final contrastStrokePaint = _strokePaint(
      colors.onInkPrimary,
      math.max(1.2, heroStroke * 0.65),
    );

    // 4. Core stickman warrior figure.
    _drawStickman(canvas, rig, heroPaint, j);

    // 5. Mastered Signature Brush layers rendered back-to-front in draw order.
    for (final pathId in visibleMasteredStrokes) {
      switch (pathId) {
        case PathId.warrior:
          _drawWarriorGreatsword(canvas, rig, heroPaint, bodyFillPaint, j);
        case PathId.mage:
          _drawMageInkOrbs(canvas, rig, inkFillPaint, accentStrokePaint, j);
        case PathId.rogue:
          _drawRogueInkScarf(canvas, rig, heroPaint, bodyFillPaint, j);
        case PathId.scribe:
          _drawScribeCalligraphyBrush(
            canvas,
            rig,
            heroPaint,
            inkFillPaint,
            accentStrokePaint,
            j,
          );
        case PathId.cook:
          _drawCookApronAndCleaver(
            canvas,
            rig,
            heroPaint,
            accentStrokePaint,
            bodyFillPaint,
            j,
          );
        case PathId.blacksmith:
          _drawBlacksmithPauldrons(
            canvas,
            rig,
            heroPaint,
            bodyFillPaint,
            contrastStrokePaint,
            j,
          );
      }
    }

    // 6. Enemy or Boss silhouette + vector HP bar on the right.
    final enemyX = w * 0.72;
    _drawEnemyAndHpBar(
      canvas: canvas,
      size: size,
      enemyX: enemyX,
      groundY: groundY,
      unit: unit,
      j: j,
    );

    // 7. Strike arc & scoped polarity-inverted impact frame on crit pulse.
    if (critFlashActive) {
      _drawScopedCritImpact(
        canvas: canvas,
        size: size,
        rig: rig,
        enemyX: enemyX,
        groundY: groundY,
        unit: unit,
        j: j,
      );
    } else if (!disableAnimations &&
        clampedPhase > 0.15 &&
        clampedPhase < 0.85) {
      _drawNormalStrikeArc(
        canvas: canvas,
        rig: rig,
        enemyX: enemyX,
        groundY: groundY,
        unit: unit,
        paint: heroPaint,
        j: j,
      );
    }
  }

  Paint _strokePaint(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Path _buildPolyline(
    List<Offset> points,
    Offset Function(Offset) j, {
    bool close = false,
  }) {
    final path = Path();
    if (points.isEmpty) {
      return path;
    }
    final first = j(points.first);
    path.moveTo(first.dx, first.dy);
    for (var i = 1; i < points.length; i++) {
      final pt = j(points[i]);
      path.lineTo(pt.dx, pt.dy);
    }
    if (close) {
      path.close();
    }
    return path;
  }

  void _drawStickman(
    Canvas canvas,
    _StickmanRig rig,
    Paint paint,
    Offset Function(Offset) j,
  ) {
    // Head circle.
    canvas.drawCircle(j(rig.headCenter), rig.headRadius, paint);

    // Torso brush stroke.
    final shoulder = j(rig.shoulder);
    final torsoMid = j(rig.torsoMid);
    final hip = j(rig.hip);
    final torso = Path()
      ..moveTo(shoulder.dx, shoulder.dy)
      ..quadraticBezierTo(torsoMid.dx, torsoMid.dy, hip.dx, hip.dy);
    canvas.drawPath(torso, paint);

    // Back and front legs.
    canvas.drawPath(
      _buildPolyline([rig.hip, rig.backKnee, rig.backFoot], j),
      paint,
    );
    canvas.drawPath(
      _buildPolyline([rig.hip, rig.frontKnee, rig.frontFoot], j),
      paint,
    );

    // Guard (back) arm and striking (front) arm.
    canvas.drawPath(
      _buildPolyline([rig.shoulder, rig.backElbow, rig.backHand], j),
      paint,
    );
    canvas.drawPath(
      _buildPolyline([rig.shoulder, rig.frontElbow, rig.frontHand], j),
      paint,
    );
  }

  void _drawWarriorGreatsword(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint fillPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final hiltBase = Offset(rig.hip.dx + u * 0.16, rig.hip.dy + u * 0.10);
    final crossCenter = Offset(rig.hip.dx + u * 0.08, rig.hip.dy + u * 0.02);

    // Broad jagged greatsword blade slung diagonally across the back.
    final blade = _buildPolyline(
      [
        crossCenter + Offset(-u * 0.05, u * 0.05),
        Offset(rig.shoulder.dx - u * 0.08, rig.shoulder.dy + u * 0.08),
        Offset(rig.shoulder.dx - u * 0.17, rig.shoulder.dy + u * 0.05),
        Offset(rig.shoulder.dx - u * 0.20, rig.shoulder.dy - u * 0.08),
        Offset(rig.shoulder.dx - u * 0.28, rig.shoulder.dy - u * 0.10),
        Offset(rig.shoulder.dx - u * 0.34, rig.headCenter.dy - u * 0.24),
        Offset(rig.shoulder.dx - u * 0.16, rig.headCenter.dy - u * 0.12),
        crossCenter + Offset(u * 0.06, -u * 0.04),
      ],
      j,
      close: true,
    );
    canvas.drawPath(blade, fillPaint);
    canvas.drawPath(blade, strokePaint);

    // Crossguard and pommel.
    canvas.drawLine(
      j(crossCenter + Offset(-u * 0.10, -u * 0.08)),
      j(crossCenter + Offset(u * 0.10, u * 0.08)),
      strokePaint,
    );
    canvas.drawLine(j(crossCenter), j(hiltBase), strokePaint);
  }

  void _drawMageInkOrbs(
    Canvas canvas,
    _StickmanRig rig,
    Paint fillPaint,
    Paint orbitPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final orbitCenter = Offset(
      rig.headCenter.dx,
      rig.headCenter.dy - rig.headRadius * 2.15,
    );
    final rx = u * 0.26;
    final ry = u * 0.075;

    canvas.drawOval(
      Rect.fromCenter(center: j(orbitCenter), width: rx * 2, height: ry * 2),
      orbitPaint,
    );

    final baseAngle = disableAnimations ? 0.0 : tickCount * 0.08;
    final orbRadius = math.max(2.5, u * 0.045);

    for (var i = 0; i < 3; i++) {
      final theta = baseAngle + (i * 2.0 * math.pi / 3.0);
      final pos = Offset(
        orbitCenter.dx + math.cos(theta) * rx,
        orbitCenter.dy + math.sin(theta) * ry,
      );
      canvas.drawCircle(j(pos), orbRadius, fillPaint);
    }
  }

  void _drawRogueInkScarf(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint fillPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final neck = Offset(rig.shoulder.dx, rig.shoulder.dy - u * 0.03);
    final wave = disableAnimations
        ? 0.0
        : math.sin(tickCount * 0.18) * u * 0.05;

    final p0 = j(neck);
    final topCtrl = j(Offset(neck.dx - u * 0.22, neck.dy - u * 0.06 + wave));
    final tipTop = j(Offset(neck.dx - u * 0.44, neck.dy + u * 0.02 - wave));
    final notch = j(
      Offset(neck.dx - u * 0.36, neck.dy + u * 0.07 - wave * 0.6),
    );
    final tipBot = j(
      Offset(neck.dx - u * 0.41, neck.dy + u * 0.12 - wave * 0.4),
    );
    final botCtrl = j(
      Offset(neck.dx - u * 0.18, neck.dy + u * 0.07 + wave * 0.5),
    );
    final collarEnd = j(Offset(neck.dx + u * 0.03, neck.dy + u * 0.05));

    final scarf = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(topCtrl.dx, topCtrl.dy, tipTop.dx, tipTop.dy)
      ..lineTo(notch.dx, notch.dy)
      ..lineTo(tipBot.dx, tipBot.dy)
      ..quadraticBezierTo(botCtrl.dx, botCtrl.dy, collarEnd.dx, collarEnd.dy)
      ..close();

    canvas.drawPath(scarf, fillPaint);
    canvas.drawPath(scarf, strokePaint);
  }

  void _drawScribeCalligraphyBrush(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint fillPaint,
    Paint detailPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final grip = rig.frontHand;
    final butt = Offset(grip.dx - u * 0.24, grip.dy + u * 0.24);
    final ferrule = Offset(grip.dx + u * 0.28, grip.dy - u * 0.28);
    final tip = Offset(ferrule.dx + u * 0.14, ferrule.dy - u * 0.14);

    // Long bamboo-style brush shaft.
    canvas.drawLine(j(butt), j(ferrule), strokePaint);

    // Pointed ink-laden bristle tuft.
    final tStart = j(ferrule + Offset(-u * 0.03, -u * 0.03));
    final tCtrlA = j(ferrule + Offset(u * 0.04, -u * 0.11));
    final tTip = j(tip);
    final tCtrlB = j(ferrule + Offset(u * 0.11, -u * 0.04));
    final tEnd = j(ferrule + Offset(u * 0.03, u * 0.03));
    final tuft = Path()
      ..moveTo(tStart.dx, tStart.dy)
      ..quadraticBezierTo(tCtrlA.dx, tCtrlA.dy, tTip.dx, tTip.dy)
      ..quadraticBezierTo(tCtrlB.dx, tCtrlB.dy, tEnd.dx, tEnd.dy)
      ..close();
    canvas.drawPath(tuft, fillPaint);
    canvas.drawPath(tuft, detailPaint);

    // Falling ink droplets below the brush tip.
    for (var i = 0; i < 3; i++) {
      final dropCycle = disableAnimations
          ? (i + 1) / 3.5
          : (((tickCount * 0.06) + i * 0.33) % 1.0);
      final dropY = tip.dy + u * 0.08 + dropCycle * u * 0.28;
      final dropX = tip.dx - u * 0.02 * i;
      final dropRadius = math.max(1.5, u * (0.024 - i * 0.004));
      canvas.drawCircle(j(Offset(dropX, dropY)), dropRadius, fillPaint);
    }
  }

  void _drawCookApronAndCleaver(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint hatchPaint,
    Paint fillPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final waistY = rig.hip.dy - u * 0.04;
    final hemY = rig.hip.dy + u * 0.22;
    final leftTop = Offset(rig.hip.dx - u * 0.10, waistY);
    final rightTop = Offset(rig.hip.dx + u * 0.11, waistY);
    final rightBot = Offset(rig.hip.dx + u * 0.15, hemY);
    final leftBot = Offset(rig.hip.dx - u * 0.13, hemY);

    // Apron silhouette and cross-hatched rough lines.
    canvas.drawPath(
      _buildPolyline([leftTop, rightTop, rightBot, leftBot], j, close: true),
      strokePaint,
    );
    for (var i = 0; i < 3; i++) {
      final t = (i + 1) / 4.0;
      final a = Offset.lerp(leftTop, leftBot, t)!;
      final b = Offset.lerp(rightTop, rightBot, (t + 0.15).clamp(0.0, 1.0))!;
      canvas.drawLine(j(a), j(b), hatchPaint);

      final c = Offset.lerp(rightTop, rightBot, t)!;
      final d = Offset.lerp(leftTop, leftBot, (t + 0.15).clamp(0.0, 1.0))!;
      canvas.drawLine(j(c), j(d), hatchPaint);
    }

    // Notched cleaver held at the guard hand.
    final hand = rig.backHand;
    canvas.drawLine(
      j(hand),
      j(Offset(hand.dx + u * 0.04, hand.dy + u * 0.09)),
      strokePaint,
    );
    final cleaver = _buildPolyline(
      [
        hand,
        Offset(hand.dx - u * 0.19, hand.dy - u * 0.05),
        Offset(hand.dx - u * 0.16, hand.dy - u * 0.15),
        Offset(hand.dx - u * 0.10, hand.dy - u * 0.13),
        Offset(hand.dx - u * 0.08, hand.dy - u * 0.09),
        Offset(hand.dx - u * 0.04, hand.dy - u * 0.12),
        Offset(hand.dx + u * 0.01, hand.dy - u * 0.10),
      ],
      j,
      close: true,
    );
    canvas.drawPath(cleaver, fillPaint);
    canvas.drawPath(cleaver, strokePaint);
  }

  void _drawBlacksmithPauldrons(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint fillPaint,
    Paint ridgePaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final s = rig.shoulder;

    final leftPauldron = _buildPolyline(
      [
        Offset(s.dx - u * 0.03, s.dy - u * 0.04),
        Offset(s.dx - u * 0.16, s.dy - u * 0.08),
        Offset(s.dx - u * 0.25, s.dy - u * 0.20),
        Offset(s.dx - u * 0.21, s.dy + u * 0.05),
        Offset(s.dx - u * 0.04, s.dy + u * 0.06),
      ],
      j,
      close: true,
    );
    final rightPauldron = _buildPolyline(
      [
        Offset(s.dx + u * 0.03, s.dy - u * 0.04),
        Offset(s.dx + u * 0.16, s.dy - u * 0.08),
        Offset(s.dx + u * 0.25, s.dy - u * 0.20),
        Offset(s.dx + u * 0.21, s.dy + u * 0.05),
        Offset(s.dx + u * 0.04, s.dy + u * 0.06),
      ],
      j,
      close: true,
    );

    canvas.drawPath(leftPauldron, fillPaint);
    canvas.drawPath(leftPauldron, strokePaint);
    canvas.drawPath(rightPauldron, fillPaint);
    canvas.drawPath(rightPauldron, strokePaint);

    // Forged iron ridge highlights.
    canvas.drawLine(
      j(Offset(s.dx - u * 0.16, s.dy - u * 0.01)),
      j(Offset(s.dx - u * 0.07, s.dy + u * 0.01)),
      ridgePaint,
    );
    canvas.drawLine(
      j(Offset(s.dx + u * 0.07, s.dy + u * 0.01)),
      j(Offset(s.dx + u * 0.16, s.dy - u * 0.01)),
      ridgePaint,
    );
  }

  void _drawEnemyAndHpBar({
    required Canvas canvas,
    required Size size,
    required double enemyX,
    required double groundY,
    required double unit,
    required Offset Function(Offset) j,
  }) {
    final bob = disableAnimations ? 0.0 : math.sin(tickCount * 0.12) * 2.0;
    final enemyStroke = _strokePaint(
      colors.inkPrimary,
      isBossEncounter ? 3.0 : 2.2,
    );
    final enemyFill = Paint()
      ..color = colors.inkBody
      ..style = PaintingStyle.fill;
    final eyePaint = _strokePaint(
      colors.onInkPrimary,
      isBossEncounter ? 2.4 : 1.8,
    );

    late final double silhouetteTopY;

    if (isBossEncounter) {
      final height = unit * 1.24;
      final topY = groundY - height + bob;
      silhouetteTopY = topY - unit * 0.14;

      final bossBody = _buildPolyline(
        [
          Offset(enemyX - unit * 0.34, groundY - unit * 0.04),
          Offset(enemyX - unit * 0.42, groundY - height * 0.56 + bob),
          Offset(enemyX - unit * 0.24, groundY - height * 0.80 + bob),
          Offset(enemyX - unit * 0.36, topY - unit * 0.12),
          Offset(enemyX - unit * 0.14, topY + unit * 0.04),
          Offset(enemyX, topY - unit * 0.14),
          Offset(enemyX + unit * 0.14, topY + unit * 0.04),
          Offset(enemyX + unit * 0.36, topY - unit * 0.12),
          Offset(enemyX + unit * 0.24, groundY - height * 0.80 + bob),
          Offset(enemyX + unit * 0.42, groundY - height * 0.56 + bob),
          Offset(enemyX + unit * 0.34, groundY - unit * 0.04),
          Offset(enemyX + unit * 0.14, groundY - unit * 0.12),
          Offset(enemyX, groundY - unit * 0.02),
          Offset(enemyX - unit * 0.14, groundY - unit * 0.12),
        ],
        j,
        close: true,
      );
      canvas.drawPath(bossBody, enemyFill);
      canvas.drawPath(bossBody, enemyStroke);

      final eyeY = topY + height * 0.24;
      canvas.drawLine(
        j(Offset(enemyX - unit * 0.16, eyeY - unit * 0.02)),
        j(Offset(enemyX - unit * 0.05, eyeY + unit * 0.02)),
        eyePaint,
      );
      canvas.drawLine(
        j(Offset(enemyX + unit * 0.05, eyeY + unit * 0.02)),
        j(Offset(enemyX + unit * 0.16, eyeY - unit * 0.02)),
        eyePaint,
      );
    } else {
      final height = unit * 0.82;
      final topY = groundY - height + bob;
      silhouetteTopY = topY;

      final shade = _buildPolyline(
        [
          Offset(enemyX - unit * 0.20, groundY - unit * 0.04),
          Offset(enemyX - unit * 0.24, groundY - height * 0.54 + bob),
          Offset(enemyX - unit * 0.14, topY + unit * 0.10),
          Offset(enemyX, topY),
          Offset(enemyX + unit * 0.14, topY + unit * 0.10),
          Offset(enemyX + unit * 0.24, groundY - height * 0.54 + bob),
          Offset(enemyX + unit * 0.20, groundY - unit * 0.04),
          Offset(enemyX, groundY - unit * 0.10),
        ],
        j,
        close: true,
      );
      canvas.drawPath(shade, enemyFill);
      canvas.drawPath(shade, enemyStroke);

      final eyeY = topY + height * 0.28;
      canvas.drawLine(
        j(Offset(enemyX - unit * 0.10, eyeY)),
        j(Offset(enemyX - unit * 0.03, eyeY + unit * 0.01)),
        eyePaint,
      );
      canvas.drawLine(
        j(Offset(enemyX + unit * 0.03, eyeY + unit * 0.01)),
        j(Offset(enemyX + unit * 0.10, eyeY)),
        eyePaint,
      );
    }

    // Thin vector HP bar positioned above the enemy silhouette.
    final barWidth = math.min(
      size.width * 0.40,
      isBossEncounter ? unit * 1.05 : unit * 0.72,
    );
    final barHeight = isBossEncounter ? 6.0 : 4.5;
    final maxBarLeft = math.max(8.0, size.width - barWidth - 8.0);
    final barLeft = (enemyX - barWidth / 2.0).clamp(8.0, maxBarLeft);
    final maxBarTop = math.max(4.0, groundY - barHeight - 4.0);
    final barTop = (silhouetteTopY - 14.0).clamp(4.0, maxBarTop);
    final trackRect = Rect.fromLTWH(barLeft, barTop, barWidth, barHeight);

    final hpClamped = enemyHpFraction.clamp(0.0, 1.0);
    if (hpClamped > 0.0) {
      canvas.drawRect(
        Rect.fromLTWH(barLeft, barTop, barWidth * hpClamped, barHeight),
        Paint()
          ..color = colors.inkPrimary
          ..style = PaintingStyle.fill,
      );
    }

    canvas.drawRect(trackRect, _strokePaint(colors.borderControl, 1.5));
  }

  void _drawNormalStrikeArc({
    required Canvas canvas,
    required _StickmanRig rig,
    required double enemyX,
    required double groundY,
    required double unit,
    required Paint paint,
    required Offset Function(Offset) j,
  }) {
    final midX = (rig.frontHand.dx + enemyX) * 0.5;
    final top = j(Offset(midX + unit * 0.04, groundY - unit * 0.86));
    final ctrl = j(Offset(midX + unit * 0.24, groundY - unit * 0.52));
    final bot = j(Offset(midX - unit * 0.02, groundY - unit * 0.20));

    final arc = Path()
      ..moveTo(top.dx, top.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, bot.dx, bot.dy);
    canvas.drawPath(arc, paint);
  }

  void _drawScopedCritImpact({
    required Canvas canvas,
    required Size size,
    required _StickmanRig rig,
    required double enemyX,
    required double groundY,
    required double unit,
    required Offset Function(Offset) j,
  }) {
    // 1. Scoped inverted canvas border frame (never full-screen strobe).
    final insetOuter = Rect.fromLTWH(
      2.5,
      2.5,
      math.max(0.0, size.width - 5.0),
      math.max(0.0, size.height - 5.0),
    );
    final insetInner = insetOuter.deflate(3.5);
    canvas.drawRect(insetOuter, _strokePaint(colors.inkPrimary, 5.0));
    if (insetInner.width > 0 && insetInner.height > 0) {
      canvas.drawRect(insetInner, _strokePaint(colors.onInkPrimary, 1.5));
    }

    // 2. Localized inverted ink impact burst at the strike zone.
    final impactCenter = Offset(
      (rig.frontHand.dx + enemyX) * 0.56,
      groundY - unit * 0.52,
    );
    final burst = _buildPolyline(
      [
        impactCenter + Offset(0, -unit * 0.34),
        impactCenter + Offset(unit * 0.14, -unit * 0.12),
        impactCenter + Offset(unit * 0.30, 0),
        impactCenter + Offset(unit * 0.12, unit * 0.14),
        impactCenter + Offset(0, unit * 0.34),
        impactCenter + Offset(-unit * 0.14, unit * 0.12),
        impactCenter + Offset(-unit * 0.30, 0),
        impactCenter + Offset(-unit * 0.12, -unit * 0.14),
      ],
      j,
      close: true,
    );
    canvas.drawPath(
      burst,
      Paint()
        ..color = colors.inkPrimary
        ..style = PaintingStyle.fill,
    );

    // 3. Polarity-inverted impact strike arc across the burst.
    final arcStart = j(impactCenter + Offset(-unit * 0.18, -unit * 0.28));
    final arcCtrl = j(impactCenter + Offset(unit * 0.18, -unit * 0.02));
    final arcEnd = j(impactCenter + Offset(-unit * 0.16, unit * 0.28));
    final strikeArc = Path()
      ..moveTo(arcStart.dx, arcStart.dy)
      ..quadraticBezierTo(arcCtrl.dx, arcCtrl.dy, arcEnd.dx, arcEnd.dy);
    canvas.drawPath(strikeArc, _strokePaint(colors.onInkPrimary, 3.2));

    canvas.drawLine(
      j(impactCenter + Offset(-unit * 0.20, unit * 0.08)),
      j(impactCenter + Offset(unit * 0.22, -unit * 0.10)),
      _strokePaint(colors.onInkPrimary, 1.8),
    );
  }

  @override
  bool shouldRepaint(covariant StickmanPainter oldDelegate) {
    return !_colorsEqual(colors, oldDelegate.colors) ||
        activePathLevel != oldDelegate.activePathLevel ||
        isBossEncounter != oldDelegate.isBossEncounter ||
        enemyHpFraction != oldDelegate.enemyHpFraction ||
        attackPhase != oldDelegate.attackPhase ||
        tickCount != oldDelegate.tickCount ||
        disableAnimations != oldDelegate.disableAnimations ||
        critFlashActive != oldDelegate.critFlashActive ||
        !_strokesEqual(
          visibleMasteredStrokes,
          oldDelegate.visibleMasteredStrokes,
        );
  }

  static bool _colorsEqual(AspilosColors a, AspilosColors b) {
    if (identical(a, b)) return true;
    return a.canvasBg == b.canvasBg &&
        a.inkPrimary == b.inkPrimary &&
        a.inkBody == b.inkBody &&
        a.borderControl == b.borderControl &&
        a.onInkPrimary == b.onInkPrimary;
  }

  static bool _strokesEqual(List<PathId> a, List<PathId> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Internal kinematic joint positions derived from canvas scale and lunge.
class _StickmanRig {
  _StickmanRig({
    required this.unit,
    required double groundY,
    required double heroX,
    required double lunge,
  }) : hip = Offset(heroX, groundY - unit * 0.38),
       shoulder = Offset(heroX + lunge * unit * 0.06, groundY - unit * 0.72),
       headRadius = unit * 0.115,
       headCenter = Offset(
         heroX + lunge * unit * 0.09,
         groundY - unit * 0.72 - unit * 0.115 * 1.28,
       ),
       torsoMid = Offset(heroX + lunge * unit * 0.04, groundY - unit * 0.55),
       backKnee = Offset(heroX - unit * 0.10, groundY - unit * 0.19),
       backFoot = Offset(heroX - unit * 0.18, groundY),
       frontKnee = Offset(
         heroX + unit * (0.12 + 0.04 * lunge),
         groundY - unit * 0.19,
       ),
       frontFoot = Offset(heroX + unit * (0.18 + 0.06 * lunge), groundY),
       backElbow = Offset(
         heroX + lunge * unit * 0.06 - unit * 0.14,
         groundY - unit * 0.59,
       ),
       backHand = Offset(
         heroX + lunge * unit * 0.06 - unit * 0.21,
         groundY - unit * 0.67,
       ),
       frontElbow = Offset(
         heroX + lunge * unit * 0.06 + unit * (0.15 + 0.08 * lunge),
         groundY - unit * (0.64 + 0.06 * lunge),
       ),
       frontHand = Offset(
         heroX + lunge * unit * 0.06 + unit * (0.29 + 0.16 * lunge),
         groundY - unit * (0.71 + 0.10 * lunge),
       );

  final double unit;
  final Offset hip;
  final Offset shoulder;
  final double headRadius;
  final Offset headCenter;
  final Offset torsoMid;
  final Offset backKnee;
  final Offset backFoot;
  final Offset frontKnee;
  final Offset frontFoot;
  final Offset backElbow;
  final Offset backHand;
  final Offset frontElbow;
  final Offset frontHand;
}
