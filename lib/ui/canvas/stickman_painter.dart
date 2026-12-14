import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/path_id.dart';
import '../../theme/aspilos_colors.dart';
import 'chapter_landscape.dart';
import 'combat_animation_state.dart';
import 'floating_damage.dart';

/// Procedural sumi-e vector combat canvas painter.
///
/// Renders vector brush work using only measured tokens from [AspilosColors]:
/// core ink & paper tokens, `statusDanger`, `enemyCritFlash` (enemy-only crit
/// silhouette tint), and per-Path class accent inks via `pathColorFor`.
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
    this.activePath = PathId.warrior,
    this.enemyDeathProgress = 0.0,
    this.floatingDamages = const <FloatingDamageNumber>[],
    this.hitShakeIntensity = 0.0,
    this.lastTriggeredUltimate,
    this.lastUltimateTick = -1,
    this.elite = false,
    this.rare = false,
    this.floor = 1,
    this.enemyVariant = 0,
    this.animationState,
    this.inkTension = 0.0,
    this.isOverResonant = false,
    this.socketedVocations = const <PathId>{},
  }) : super(repaint: animationState);

  /// Maximum procedural brush jitter per control point when motion is enabled.
  static const double maxJitterDp = 1.2;

  /// Subtle hand-drawn ink boil amplitude (~7fps) to avoid violent jitter.
  static const double _activeBoilJitterDp = 0.45;

  final AspilosColors colors;
  final int activePathLevel;
  final bool isBossEncounter;
  final double enemyHpFraction;
  final double attackPhase;
  final int tickCount;
  final bool disableAnimations;
  final bool critFlashActive;
  final List<PathId> visibleMasteredStrokes;
  final PathId activePath;
  final double enemyDeathProgress;
  final List<FloatingDamageNumber> floatingDamages;
  final double hitShakeIntensity;
  final PathId? lastTriggeredUltimate;
  final int lastUltimateTick;
  final bool elite, rare;
  final int floor;
  final int enemyVariant;
  final CombatAnimationState? animationState;
  final double inkTension;
  final bool isOverResonant;
  final Set<PathId> socketedVocations;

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

    final anim = animationState;
    final jitterIntensity = disableAnimations ? 0.0 : _activeBoilJitterDp;
    // Step jitter to ~7 fps ("boiling on 3s") instead of 20Hz static noise.
    final boilSeed = anim != null ? anim.boilFrame : (tickCount ~/ 3);
    final random = math.Random(boilSeed);
    Offset j(Offset p) => applyJitter(p, jitterIntensity, random);

    // 1. Parchment / Dark Sumi canvas fill (or Over-Resonance inverted stark contrast).
    final invertContrast = isOverResonant && !disableAnimations;
    final bgColor = invertContrast ? const Color(0xFF000000) : colors.canvasBg;
    final accentStrokeColor = invertContrast
        ? const Color(0xFFFFFFFF)
        : colors.inkPrimary;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = bgColor
        ..style = PaintingStyle.fill,
    );
    paintChapter(canvas, size, floor, accentStrokeColor, colors.statusDanger);
    final horizonBand = Rect.fromLTWH(
      0,
      groundY - unit * 0.22,
      w,
      h - (groundY - unit * 0.22),
    );
    canvas.drawRect(
      horizonBand,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentStrokeColor.withValues(alpha: 0.0),
            accentStrokeColor.withValues(alpha: invertContrast ? 0.14 : 0.045),
            accentStrokeColor.withValues(alpha: invertContrast ? 0.05 : 0.015),
          ],
          stops: const [0.0, 0.35, 1.0],
        ).createShader(horizonBand),
    );

    // 1b. Dynamic Ink Bleed & Parchment Margin Tension splatters
    if (!disableAnimations && (inkTension > 0.12 || invertContrast)) {
      final effTension = invertContrast ? 1.0 : inkTension.clamp(0.0, 1.0);
      final dropCount = (effTension * 18).round();
      final spatterRng = math.Random(boilSeed ^ 0x5F3759DF);
      final spatterPaint = Paint()
        ..color = accentStrokeColor.withValues(alpha: 0.10 + 0.18 * effTension)
        ..style = PaintingStyle.fill;
      for (var i = 0; i < dropCount; i++) {
        final edge = i % 4;
        final double sx;
        final double sy;
        if (edge == 0) {
          sx = spatterRng.nextDouble() * w * 0.10;
          sy = spatterRng.nextDouble() * h;
        } else if (edge == 1) {
          sx = w - spatterRng.nextDouble() * w * 0.10;
          sy = spatterRng.nextDouble() * h;
        } else if (edge == 2) {
          sx = spatterRng.nextDouble() * w;
          sy = spatterRng.nextDouble() * h * 0.12;
        } else {
          sx = spatterRng.nextDouble() * w;
          sy = h - spatterRng.nextDouble() * h * 0.12;
        }
        final radius = 1.2 + spatterRng.nextDouble() * (2.6 * effTension);
        canvas.drawCircle(Offset(sx, sy), radius, spatterPaint);
      }
    }

    // 1c. Over-Resonance stark-white speed slashes
    if (invertContrast) {
      final slashPaint = Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.24)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 6; i++) {
        final y = h * (0.14 + i * 0.13);
        canvas.drawLine(
          Offset(w * 0.04, y + 6),
          Offset(w * 0.96, y - 6),
          slashPaint,
        );
      }
    }

    // Directional impact camera kick (suppressed when disableAnimations is true).
    final Offset shakeOffset;
    if (disableAnimations) {
      shakeOffset = Offset.zero;
    } else if (anim != null) {
      shakeOffset = Offset(anim.cameraKickX, anim.cameraKickY);
    } else {
      final clampedShake = hitShakeIntensity.clamp(0.0, 1.0);
      shakeOffset = clampedShake <= 0.0
          ? Offset.zero
          : Offset(
              math.sin(tickCount * 2.3) * 2.5 * clampedShake,
              math.cos(tickCount * 3.1) * 1.4 * clampedShake,
            );
    }
    if (shakeOffset != Offset.zero) {
      canvas.save();
      canvas.translate(shakeOffset.dx, shakeOffset.dy);
    }

    // 2. Parchment ground brush stroke.
    final gStart = j(Offset(w * 0.06, groundY));
    final gMid = j(Offset(w * 0.50, groundY - 1.0));
    final gEnd = j(Offset(w * 0.94, groundY));
    final groundPath = Path()
      ..moveTo(gStart.dx, gStart.dy)
      ..quadraticBezierTo(gMid.dx, gMid.dy, gEnd.dx, gEnd.dy);
    canvas.drawPath(groundPath, _strokePaint(colors.borderControl, 1.5));

    // 3. Stickman kinematics (4-phase keyframed attack + idle breathing).
    final clampedPhase = attackPhase.clamp(0.0, 1.0);
    final elapsedSeconds = math.max(
      anim?.elapsedSeconds ?? 0.0,
      tickCount * 0.05,
    );
    final idleBreath = disableAnimations ? 0.0 : math.sin(elapsedSeconds * 3.2);
    final visualSwingProgress = disableAnimations
        ? 1.0
        : (anim != null
              ? anim.attackProgress
              : (clampedPhase > 0.01 ? clampedPhase : 1.0));
    final comboStep = anim?.comboStep ?? 0;
    final heroStroke = strokeWidthForLevel(activePathLevel);

    final rig = _StickmanRig.fromPose(
      unit: unit,
      groundY: groundY,
      baseHeroX: w * 0.28,
      dashSpan: w * 0.13,
      swingProgress: visualSwingProgress,
      idleBreath: idleBreath,
      comboStep: comboStep,
      activePath: activePath,
      disableAnimations: disableAnimations,
    );
    final heroX = rig.hip.dx;

    // Ground contact shadows under hero and enemy for stage depth.
    final shadowPaint = Paint()
      ..color = accentStrokeColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(heroX, groundY + 1.5),
        width: unit * 0.52,
        height: math.max(4.0, unit * 0.075),
      ),
      shadowPaint,
    );

    // 3b. Stance Interpolation aura from equipped socketed vocations
    if (socketedVocations.isNotEmpty) {
      final hasMartial =
          socketedVocations.contains(PathId.warrior) ||
          socketedVocations.contains(PathId.rogue) ||
          socketedVocations.contains(PathId.blacksmith);
      final hasOccult =
          socketedVocations.contains(PathId.mage) ||
          socketedVocations.contains(PathId.scribe) ||
          socketedVocations.contains(PathId.alchemist) ||
          socketedVocations.any((p) => p.isMythic);
      final hasCadence =
          socketedVocations.contains(PathId.cook) ||
          socketedVocations.contains(PathId.monk) ||
          socketedVocations.contains(PathId.archer);

      if (hasMartial) {
        final stancePaint = Paint()
          ..color = accentStrokeColor.withValues(alpha: 0.28)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(heroX - unit * 0.42, groundY - 2),
          Offset(heroX + unit * 0.22, groundY - 2),
          stancePaint,
        );
      }
      if (hasOccult) {
        final sigilPaint = Paint()
          ..color = accentStrokeColor.withValues(alpha: 0.36)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke;
        for (var i = 0; i < 3; i++) {
          final theta =
              (disableAnimations ? 0.0 : elapsedSeconds * 1.8) + i * 2.094;
          final ox = heroX + math.cos(theta) * unit * 0.42;
          final oy =
              rig.torsoMid.dy + math.sin(theta) * unit * 0.18 - unit * 0.12;
          final p = Path()
            ..moveTo(ox, oy - 4)
            ..lineTo(ox + 3.5, oy)
            ..lineTo(ox, oy + 4)
            ..lineTo(ox - 3.5, oy)
            ..close();
          canvas.drawPath(p, sigilPaint);
        }
      }
      if (hasCadence) {
        final windPaint = Paint()
          ..color = accentStrokeColor.withValues(alpha: 0.24)
          ..strokeWidth = 1.3
          ..style = PaintingStyle.stroke;
        for (var i = 0; i < 2; i++) {
          final wy = rig.shoulder.dy + i * 9.0;
          canvas.drawLine(
            Offset(heroX - unit * 0.48, wy),
            Offset(heroX - unit * 0.22, wy - 3),
            windPaint,
          );
        }
      }
    }

    final enemyRecoil = disableAnimations ? 0.0 : (anim?.enemyRecoil ?? 0.0);
    final enemyX = w * 0.72 + enemyRecoil * unit * 0.14;
    final deathAlpha = (1.0 - enemyDeathProgress.clamp(0.0, 1.0)).clamp(
      0.0,
      1.0,
    );
    if (deathAlpha > 0.0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(enemyX, groundY + 1.5),
          width: unit * (isBossEncounter ? 0.88 : 0.56),
          height: math.max(4.0, unit * (isBossEncounter ? 0.095 : 0.075)),
        ),
        Paint()
          ..color = colors.inkPrimary.withValues(alpha: 0.16 * deathAlpha)
          ..style = PaintingStyle.fill,
      );
    }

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

    // 4. Core stickman warrior figure + active held class weapon.
    _drawStickman(canvas, rig, heroPaint, j);
    _drawHeldClassWeapon(
      canvas: canvas,
      rig: rig,
      heroPaint: heroPaint,
      heroStroke: heroStroke,
      j: j,
    );

    // 4b. Tapered sumi-e weapon smear arc anchored to the weapon tip sweep.
    if (!disableAnimations &&
        visualSwingProgress >= 0.18 &&
        visualSwingProgress <= 0.56) {
      _drawWeaponSmearArc(
        canvas: canvas,
        rig: rig,
        swingProgress: visualSwingProgress,
        comboStep: comboStep,
        heroStroke: heroStroke,
        j: j,
      );
    }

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
        case PathId.archer:
          _drawArcherLongbow(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.monk:
          _drawMonkPrayerBeads(canvas, rig, inkFillPaint, accentStrokePaint, j);
        case PathId.alchemist:
          _drawAlchemistGourd(canvas, rig, heroPaint, bodyFillPaint, j);
        case PathId.puppeteer:
          _drawPuppeteerCranes(
            canvas,
            rig,
            accentStrokePaint,
            bodyFillPaint,
            j,
          );
        case PathId.merchant:
          _drawMerchantAbacus(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.astronomer:
          _drawAstronomerRing(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.musashi:
          _drawMusashiTwinBlades(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.arthur:
          _drawArthurCrown(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.sunWukong:
          _drawWukongPlumes(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.joan:
          _drawJoanStandard(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.nezha:
          _drawNezhaFlameWheels(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.mahoraga:
          _drawMahoragaWheel(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.gojo:
          _drawGojoInfinity(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.sukuna:
          _drawSukunaShrine(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.gilgamesh:
        case PathId.athena:
        case PathId.daVinci:
          _drawAstronomerRing(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.susanoo:
        case PathId.huaMulan:
        case PathId.himmel:
        case PathId.nanami:
          _drawMusashiTwinBlades(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.anubis:
        case PathId.frieren:
        case PathId.tesla:
          _drawMageInkOrbs(canvas, rig, inkFillPaint, accentStrokePaint, j);
        case PathId.cuChulainn:
        case PathId.genghisKhan:
        case PathId.simoHayha:
          _drawArcherLongbow(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.bruceLee:
          _drawWukongPlumes(canvas, rig, heroPaint, accentStrokePaint, j);
        case PathId.stark:
          _drawWarriorGreatsword(canvas, rig, heroPaint, accentStrokePaint, j);
      }
    }

    // 6. Enemy or Boss silhouette + vector HP bar on the right.
    final enemyTopY = _drawEnemyAndHpBar(
      canvas: canvas,
      size: size,
      enemyX: enemyX,
      groundY: groundY,
      unit: unit,
      elapsedSeconds: elapsedSeconds,
      recoil: enemyRecoil,
      trailingHpFraction: anim?.trailingHpFraction,
      j: j,
    );

    // 7. Per-class sumi-e attack impact VFX near enemy (tinted in class ink).
    final double? vfxProgress;
    if (anim != null && !disableAnimations) {
      vfxProgress = (visualSwingProgress >= 0.22 && visualSwingProgress <= 0.78)
          ? ((visualSwingProgress - 0.22) / 0.56).clamp(0.0, 1.0)
          : null;
    } else if (clampedPhase > 0.35) {
      vfxProgress = ((clampedPhase - 0.35) / 0.65).clamp(0.0, 1.0);
    } else {
      vfxProgress = null;
    }
    if (vfxProgress != null) {
      _drawPathAttackVfx(
        canvas: canvas,
        enemyX: enemyX,
        groundY: groundY,
        unit: unit,
        heroStroke: heroStroke,
        attackProgress: vfxProgress,
        j: j,
      );
    }

    // 7b. Dynamic ink splatter droplets bursting from enemy impact.
    if (!disableAnimations && anim != null && anim.particles.isNotEmpty) {
      _drawInkParticles(
        canvas: canvas,
        particles: anim.particles,
        impactOrigin: Offset(
          enemyX - unit * 0.04,
          groundY - unit * (isBossEncounter ? 0.56 : 0.42),
        ),
        unit: unit,
      );
    }

    // 7c. Manual tap/strike sumi-e seal ripple feedback.
    if (!disableAnimations &&
        anim != null &&
        anim.tapRippleProgress < 1.0 &&
        anim.tapNormalizedX != null &&
        anim.tapNormalizedY != null) {
      _drawTapRipple(
        canvas: canvas,
        center: Offset(w * anim.tapNormalizedX!, h * anim.tapNormalizedY!),
        unit: unit,
        progress: anim.tapRippleProgress,
      );
    }

    // 8. Class-unique compact crit impact animation near enemy (no arena border).
    if (critFlashActive) {
      _drawClassCritImpact(
        canvas: canvas,
        enemyX: enemyX,
        groundY: groundY,
        unit: unit,
        heroStroke: heroStroke,
        j: j,
      );
    }

    // 8b. Separate Ultimate animation (12 distinct sumi-e animations, 0.5s window).
    final ultAgeTicks = tickCount - lastUltimateTick;
    if (lastTriggeredUltimate != null &&
        lastUltimateTick >= 0 &&
        ultAgeTicks >= 0 &&
        ultAgeTicks <= 10) {
      _drawUltimateAnimation(
        canvas: canvas,
        ultimatePath: lastTriggeredUltimate!,
        heroX: heroX,
        enemyX: enemyX,
        groundY: groundY,
        unit: unit,
        heroStroke: heroStroke,
        progress: (ultAgeTicks / 10.0).clamp(0.0, 1.0),
        j: j,
      );
    }

    if (shakeOffset != Offset.zero) {
      canvas.restore();
    }

    // 9. Crisp floating combat damage numbers above the enemy.
    paintFloatingDamages(
      canvas,
      size,
      Offset(enemyX, enemyTopY - 18.0),
      floatingDamages,
      colors,
      disableAnimations,
    );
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

  /// Draws the active Path's weapon directly in `rig.frontHand` from Lv. 1.
  void _drawHeldClassWeapon({
    required Canvas canvas,
    required _StickmanRig rig,
    required Paint heroPaint,
    required double heroStroke,
    required Offset Function(Offset) j,
  }) {
    final u = rig.unit;
    final grip = rig.frontHand;
    final tip = rig.weaponTip;
    final dirVec = tip - grip;
    final len = dirVec.distance;
    if (len < 1e-3) return;
    final dir = dirVec / len;
    final perp = Offset(-dir.dy, dir.dx);
    final classColor = colors.pathColorFor(activePath);

    final classStroke = _strokePaint(
      classColor,
      math.max(1.8, heroStroke * 0.92),
    );
    final bladePaint = _strokePaint(
      colors.inkPrimary,
      math.max(2.0, heroStroke * 1.08),
    );

    switch (activePath) {
      case PathId.warrior:
      case PathId.arthur:
      case PathId.joan:
      case PathId.susanoo:
      case PathId.huaMulan:
      case PathId.himmel:
      case PathId.gilgamesh:
      case PathId.mahoraga:
      case PathId.stark:
        // Sumi-e katana / broadsword / greataxe with crossguard + class-ink fuller.
        final pommel = grip - dir * (u * 0.08);
        final guardL = grip + dir * (u * 0.04) + perp * (u * 0.09);
        final guardR = grip + dir * (u * 0.04) - perp * (u * 0.09);
        canvas.drawLine(j(pommel), j(tip), bladePaint);
        canvas.drawLine(
          j(grip + dir * (u * 0.07) + perp * (u * 0.018)),
          j(tip - dir * (u * 0.05)),
          classStroke,
        );
        canvas.drawLine(j(guardL), j(guardR), classStroke);
      case PathId.nezha:
      case PathId.athena:
      case PathId.cuChulainn:
      case PathId.anubis:
      case PathId.frieren:
      case PathId.tesla:
        // Long spear / mage staff / jackal staff with glowing class-ink tip.
        final butt = grip - dir * (u * 0.24);
        final spearTip = tip + dir * (u * 0.14);
        canvas.drawLine(j(butt), j(spearTip), bladePaint);
        canvas.drawCircle(j(spearTip), u * 0.05, classStroke);
        canvas.drawLine(
          j(spearTip - dir * (u * 0.10) + perp * (u * 0.06)),
          j(spearTip - dir * (u * 0.10) - perp * (u * 0.06)),
          classStroke,
        );
      case PathId.rogue:
      case PathId.musashi:
      case PathId.sukuna:
      case PathId.nanami:
      case PathId.bruceLee:
      case PathId.daVinci:
      case PathId.gojo:
      case PathId.simoHayha:
      case PathId.genghisKhan:
        // Twin blades / cleaver / focused strike silhouette.
        canvas.drawLine(j(grip - dir * (u * 0.05)), j(tip), bladePaint);
        canvas.drawLine(
          j(grip + perp * (u * 0.06)),
          j(grip - perp * (u * 0.06)),
          classStroke,
        );
        final backTip = rig.backHand + Offset(-dir.dx * u * 0.24, u * 0.14);
        canvas.drawLine(j(rig.backHand), j(backTip), classStroke);
      case PathId.cook:
        // Heavy rectangular butcher cleaver.
        final c1 = grip + dir * (u * 0.06);
        final c2 = grip + dir * (u * 0.30);
        final cleaver = _buildPolyline(
          [c1, c2, c2 + perp * (u * 0.13), c1 + perp * (u * 0.11)],
          j,
          close: true,
        );
        canvas.drawPath(
          cleaver,
          Paint()
            ..color = colors.inkBody
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(cleaver, classStroke);
        canvas.drawLine(j(grip - dir * (u * 0.06)), j(c1), bladePaint);
      case PathId.blacksmith:
        // Heavy forge warhammer.
        final shaftTop = grip + dir * (u * 0.32);
        canvas.drawLine(j(grip - dir * (u * 0.08)), j(shaftTop), bladePaint);
        final headRect = _buildPolyline(
          [
            shaftTop - dir * (u * 0.05) + perp * (u * 0.12),
            shaftTop + dir * (u * 0.06) + perp * (u * 0.12),
            shaftTop + dir * (u * 0.06) - perp * (u * 0.12),
            shaftTop - dir * (u * 0.05) - perp * (u * 0.12),
          ],
          j,
          close: true,
        );
        canvas.drawPath(
          headRect,
          Paint()
            ..color = colors.inkPrimary
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(headRect, classStroke);
      case PathId.archer:
        // Curved sumi-e yumi bow + taut bowstring.
        final topLimb = grip + perp * (u * 0.28) - dir * (u * 0.05);
        final botLimb = grip - perp * (u * 0.26) - dir * (u * 0.05);
        final bowMid = grip + dir * (u * 0.14);
        final bowPath = Path()
          ..moveTo(j(topLimb).dx, j(topLimb).dy)
          ..quadraticBezierTo(
            j(bowMid).dx,
            j(bowMid).dy,
            j(botLimb).dx,
            j(botLimb).dy,
          );
        canvas.drawPath(bowPath, bladePaint);
        canvas.drawLine(j(topLimb), j(botLimb), classStroke);
      case PathId.monk:
        // Glowing palm chi seal around striking hand.
        canvas.drawCircle(j(grip + dir * (u * 0.05)), u * 0.075, classStroke);
      case PathId.sunWukong:
        // Long Ruyi Jingu Bang iron staff with gilded end-caps.
        final backEnd = grip - dir * (u * 0.26);
        final frontEnd = tip + dir * (u * 0.08);
        canvas.drawLine(j(backEnd), j(frontEnd), bladePaint);
        canvas.drawLine(
          j(frontEnd - dir * (u * 0.08)),
          j(frontEnd),
          classStroke,
        );
        canvas.drawLine(j(backEnd), j(backEnd + dir * (u * 0.08)), classStroke);
      case PathId.mage:
      case PathId.scribe:
      case PathId.alchemist:
      case PathId.puppeteer:
      case PathId.merchant:
      case PathId.astronomer:
        // Calligraphy brush / mystic catalyst staff with glowing tip orb.
        final staffEnd = grip + dir * (u * 0.30);
        canvas.drawLine(j(grip - dir * (u * 0.10)), j(staffEnd), bladePaint);
        canvas.drawCircle(
          j(staffEnd + dir * (u * 0.05)),
          u * 0.048,
          classStroke,
        );
    }
  }

  /// Draws a tapered sumi-e motion smear arc anchored to the weapon tip.
  void _drawWeaponSmearArc({
    required Canvas canvas,
    required _StickmanRig rig,
    required double swingProgress,
    required int comboStep,
    required double heroStroke,
    required Offset Function(Offset) j,
  }) {
    final t = ((swingProgress - 0.18) / 0.38).clamp(0.0, 1.0);
    final alpha = t < 0.25 ? (t / 0.25) : (1.0 - (t - 0.25) / 0.75);
    final smearAlpha = (alpha * 0.76).clamp(0.0, 0.80);
    if (smearAlpha <= 0.02) return;

    final classColor = colors.pathColorFor(activePath);
    final pivot = rig.shoulder;
    final tipVec = rig.weaponTip - pivot;
    final radius = math.max(rig.unit * 0.38, tipVec.distance);
    final tipAngle = math.atan2(tipVec.dy, tipVec.dx);

    // Trail behind the live weapon tip in the opposite direction of the swing.
    final trailSpan = (0.85 - 0.30 * t) * (comboStep == 0 ? -1.0 : 1.0);
    final rect = Rect.fromCircle(center: j(pivot), radius: radius);

    canvas.drawArc(
      rect,
      tipAngle,
      trailSpan,
      false,
      _strokePaint(
        classColor.withValues(alpha: smearAlpha),
        math.max(2.8, heroStroke * (1.95 - 0.95 * t)),
      ),
    );
    canvas.drawArc(
      Rect.fromCircle(center: j(pivot), radius: radius * 0.86),
      tipAngle + trailSpan * 0.12,
      trailSpan * 0.72,
      false,
      _strokePaint(
        colors.inkPrimary.withValues(alpha: smearAlpha * 0.55),
        math.max(1.2, heroStroke * (0.90 - 0.40 * t)),
      ),
    );
  }

  /// Renders a sumi-e brush seal ripple where the player tapped the arena.
  void _drawTapRipple({
    required Canvas canvas,
    required Offset center,
    required double unit,
    required double progress,
  }) {
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    if (fade <= 0.02) return;
    final classColor = colors.pathColorFor(activePath);
    final radius = unit * (0.10 + 0.36 * progress);
    canvas.drawCircle(
      center,
      radius,
      _strokePaint(
        classColor.withValues(alpha: fade * 0.75),
        math.max(1.4, 3.2 * fade),
      ),
    );
    canvas.drawCircle(
      center,
      radius * 0.58,
      _strokePaint(
        colors.inkPrimary.withValues(alpha: fade * 0.45),
        math.max(1.0, 1.8 * fade),
      ),
    );
  }

  /// Renders dynamic ink splatter droplets emitted on hit.
  void _drawInkParticles({
    required Canvas canvas,
    required List<InkParticle> particles,
    required Offset impactOrigin,
    required double unit,
  }) {
    final classColor = colors.pathColorFor(activePath);
    for (final p in particles) {
      final fade = (1.0 - p.progress).clamp(0.0, 1.0);
      if (fade <= 0.02) continue;
      final pos = impactOrigin + Offset(p.x * unit, p.y * unit);
      final r = math.max(1.1, p.radius * unit * (0.45 + 0.55 * fade));
      final color = p.isCrit ? classColor : colors.inkPrimary;
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..color = color.withValues(alpha: fade * (p.isCrit ? 0.90 : 0.78))
          ..style = PaintingStyle.fill,
      );
    }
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

  double _drawEnemyAndHpBar({
    required Canvas canvas,
    required Size size,
    required double enemyX,
    required double groundY,
    required double unit,
    required double elapsedSeconds,
    required double recoil,
    required double? trailingHpFraction,
    required Offset Function(Offset) j,
  }) {
    final bob = disableAnimations
        ? 0.0
        : math.sin(elapsedSeconds * 2.6 + 1.1) * 2.2;
    final deathClamped = enemyDeathProgress.clamp(0.0, 1.0);
    final enemyAlpha = (1.0 - deathClamped).clamp(0.0, 1.0);
    final isDying = deathClamped > 0.0;
    final deathSilhouetteColor = Color.lerp(
      colors.statusDanger,
      colors.inkPrimary,
      0.25,
    )!.withValues(alpha: enemyAlpha);

    final enemyStroke = _strokePaint(
      isDying ? deathSilhouetteColor : colors.inkPrimary,
      isBossEncounter ? 3.0 : 2.2,
    );
    final enemyFill = Paint()
      ..color = isDying
          ? deathSilhouetteColor
          : (critFlashActive ? colors.enemyCritFlash : colors.inkBody)
      ..style = PaintingStyle.fill;
    final eyePaint = _strokePaint(
      colors.onInkPrimary.withValues(alpha: enemyAlpha),
      isBossEncounter ? 2.4 : 1.8,
    );

    // Apply brief knockback tilt + horizontal squash around enemy base on hit.
    final hasRecoilTransform = !disableAnimations && recoil > 0.005;
    if (hasRecoilTransform) {
      canvas.save();
      canvas.translate(enemyX, groundY);
      canvas.rotate(recoil * 0.11);
      canvas.scale(1.0 - recoil * 0.07, 1.0 + recoil * 0.04);
      canvas.translate(-enemyX, -groundY);
    }

    if (elite && !isBossEncounter) {
      final halo = Paint()
        ..color = (rare ? const Color(0xffbd872d) : colors.statusDanger)
            .withValues(alpha: .62 * enemyAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * .026;
      final center = Offset(enemyX, groundY - unit * .43);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: unit * .46),
        -.9,
        5.9,
        false,
        halo,
      );
      if (rare) {
        halo.strokeWidth = unit * .009;
        canvas.drawCircle(center, unit * .52, halo);
      }
    }
    late final double silhouetteTopY;

    if (isBossEncounter) {
      final height = unit * 1.24;
      final topY = groundY - height + bob;
      silhouetteTopY = topY - unit * 0.14;

      if (enemyAlpha > 0.0) {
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
        if (!disableAnimations && deathClamped > 0) {
          final t = math.min(1.0, deathClamped * 3);
          final slash = Path()
            ..moveTo(enemyX - unit * .65, groundY)
            ..lineTo(enemyX + unit * (.65 * (2 * t - 1)), groundY - height * t)
            ..lineTo(enemyX - unit * .18, groundY - height * .43)
            ..close();
          canvas.drawPath(
            slash,
            Paint()..color = colors.statusDanger.withValues(alpha: enemyAlpha),
          );
        }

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
      }
    } else {
      final height = unit * 0.84;
      final topY = groundY - height + bob;
      silhouetteTopY = topY - unit * 0.06;

      if (enemyAlpha > 0.0) {
        _drawRegularEnemyArchetype(
          canvas: canvas,
          enemyX: enemyX,
          groundY: groundY,
          topY: topY,
          height: height,
          unit: unit,
          bob: bob,
          enemyFill: enemyFill,
          enemyStroke: enemyStroke,
          eyePaint: eyePaint,
          j: j,
        );
      }
    }

    if (hasRecoilTransform) {
      canvas.restore();
    }

    if (isDying && enemyAlpha > 0.0) {
      _drawEnemyDeathFlecks(
        canvas: canvas,
        enemyX: enemyX,
        groundY: groundY,
        unit: unit,
        deathProgress: deathClamped,
        alpha: enemyAlpha,
        j: j,
      );
    }

    // Thin vector HP bar positioned above the enemy silhouette (fades out on death).
    final hpBarAlpha = isDying
        ? (1.0 - deathClamped * 2.0).clamp(0.0, 1.0)
        : 1.0;
    if (hpBarAlpha > 0.0) {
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

      // Delayed damage ghost bar so heavy hits visibly chunk enemy health.
      final trailClamped = (trailingHpFraction ?? hpClamped).clamp(0.0, 1.0);
      if (!disableAnimations && trailClamped > hpClamped + 0.005) {
        canvas.drawRect(
          Rect.fromLTWH(barLeft, barTop, barWidth * trailClamped, barHeight),
          Paint()
            ..color = colors.statusDanger.withValues(alpha: hpBarAlpha * 0.52)
            ..style = PaintingStyle.fill,
        );
      }

      if (hpClamped > 0.0) {
        canvas.drawRect(
          Rect.fromLTWH(barLeft, barTop, barWidth * hpClamped, barHeight),
          Paint()
            ..color = colors.inkPrimary.withValues(alpha: hpBarAlpha)
            ..style = PaintingStyle.fill,
        );
      }

      canvas.drawRect(
        trackRect,
        _strokePaint(colors.borderControl.withValues(alpha: hpBarAlpha), 1.5),
      );
    }

    return silhouetteTopY;
  }

  /// Renders 4 rotating sumi-e regular enemy archetypes so floors feel distinct:
  /// 0 = Horned Oni + Kanabo club, 1 = Kasa Straw-Hat Ronin + Katana,
  /// 2 = Tattered Lantern Wraith, 3 = Armored Ink Golem.
  void _drawRegularEnemyArchetype({
    required Canvas canvas,
    required double enemyX,
    required double groundY,
    required double topY,
    required double height,
    required double unit,
    required double bob,
    required Paint enemyFill,
    required Paint enemyStroke,
    required Paint eyePaint,
    required Offset Function(Offset) j,
  }) {
    final kind = enemyVariant.abs() % 4;
    switch (kind) {
      case 0:
        // Horned Oni with broad shoulders + spiked kanabo club facing left.
        final oni = _buildPolyline(
          [
            Offset(enemyX - unit * 0.22, groundY - unit * 0.02),
            Offset(enemyX - unit * 0.28, groundY - height * 0.56),
            Offset(enemyX - unit * 0.17, topY + unit * 0.14),
            Offset(enemyX - unit * 0.22, topY - unit * 0.05), // left horn
            Offset(enemyX - unit * 0.08, topY + unit * 0.06),
            Offset(enemyX + unit * 0.08, topY + unit * 0.06),
            Offset(enemyX + unit * 0.22, topY - unit * 0.05), // right horn
            Offset(enemyX + unit * 0.17, topY + unit * 0.14),
            Offset(enemyX + unit * 0.28, groundY - height * 0.56),
            Offset(enemyX + unit * 0.22, groundY - unit * 0.02),
            Offset(enemyX + unit * 0.07, groundY - unit * 0.02),
            Offset(enemyX, groundY - height * 0.26),
            Offset(enemyX - unit * 0.07, groundY - unit * 0.02),
          ],
          j,
          close: true,
        );
        canvas.drawPath(oni, enemyFill);
        canvas.drawPath(oni, enemyStroke);
        // Kanabo club held forward toward hero.
        canvas.drawLine(
          j(Offset(enemyX - unit * 0.20, groundY - height * 0.48)),
          j(Offset(enemyX - unit * 0.42, groundY - height * 0.72)),
          enemyStroke,
        );
        final eyeY = topY + height * 0.26;
        canvas.drawLine(
          j(Offset(enemyX - unit * 0.11, eyeY - unit * 0.02)),
          j(Offset(enemyX - unit * 0.03, eyeY + unit * 0.015)),
          eyePaint,
        );
        canvas.drawLine(
          j(Offset(enemyX + unit * 0.03, eyeY + unit * 0.015)),
          j(Offset(enemyX + unit * 0.11, eyeY - unit * 0.02)),
          eyePaint,
        );
      case 1:
        // Kasa Straw-Hat Ronin with forward katana guard.
        final robe = _buildPolyline(
          [
            Offset(enemyX - unit * 0.22, groundY - unit * 0.02),
            Offset(enemyX - unit * 0.16, topY + height * 0.22),
            Offset(enemyX + unit * 0.16, topY + height * 0.22),
            Offset(enemyX + unit * 0.24, groundY - unit * 0.02),
            Offset(enemyX + unit * 0.05, groundY - unit * 0.06),
            Offset(enemyX - unit * 0.05, groundY - unit * 0.02),
          ],
          j,
          close: true,
        );
        canvas.drawPath(robe, enemyFill);
        canvas.drawPath(robe, enemyStroke);
        // Wide conical kasa straw hat.
        final kasa = _buildPolyline(
          [
            Offset(enemyX - unit * 0.34, topY + height * 0.24),
            Offset(enemyX, topY - unit * 0.02),
            Offset(enemyX + unit * 0.34, topY + height * 0.24),
          ],
          j,
          close: true,
        );
        canvas.drawPath(kasa, enemyFill);
        canvas.drawPath(kasa, enemyStroke);
        // Forward-drawn katana blade.
        canvas.drawLine(
          j(Offset(enemyX - unit * 0.10, groundY - height * 0.44)),
          j(Offset(enemyX - unit * 0.44, groundY - height * 0.62)),
          enemyStroke,
        );
        final eyeY = topY + height * 0.29;
        canvas.drawLine(
          j(Offset(enemyX - unit * 0.09, eyeY)),
          j(Offset(enemyX - unit * 0.02, eyeY)),
          eyePaint,
        );
      case 2:
        // Tattered Lantern Wraith hovering above the ground with cyclops spirit eye.
        final hoverTop = topY - unit * 0.04;
        final wraith = _buildPolyline(
          [
            Offset(enemyX - unit * 0.18, groundY - unit * 0.10),
            Offset(enemyX - unit * 0.26, groundY - height * 0.52 + bob),
            Offset(enemyX - unit * 0.15, hoverTop + unit * 0.10),
            Offset(enemyX, hoverTop),
            Offset(enemyX + unit * 0.15, hoverTop + unit * 0.10),
            Offset(enemyX + unit * 0.26, groundY - height * 0.52 + bob),
            Offset(enemyX + unit * 0.18, groundY - unit * 0.10),
            Offset(enemyX + unit * 0.07, groundY - unit * 0.22),
            Offset(enemyX, groundY - unit * 0.08),
            Offset(enemyX - unit * 0.07, groundY - unit * 0.22),
          ],
          j,
          close: true,
        );
        canvas.drawPath(wraith, enemyFill);
        canvas.drawPath(wraith, enemyStroke);
        // Glowing central lantern eye.
        final eyeCenter = j(
          Offset(enemyX - unit * 0.02, hoverTop + height * 0.30),
        );
        canvas.drawCircle(eyeCenter, unit * 0.055, eyePaint);
      default:
        // Hulking Armored Ink Golem with angular shoulder plates.
        final golem = _buildPolyline(
          [
            Offset(enemyX - unit * 0.26, groundY - unit * 0.02),
            Offset(enemyX - unit * 0.32, groundY - height * 0.62),
            Offset(enemyX - unit * 0.16, topY + unit * 0.06),
            Offset(enemyX + unit * 0.16, topY + unit * 0.06),
            Offset(enemyX + unit * 0.32, groundY - height * 0.62),
            Offset(enemyX + unit * 0.26, groundY - unit * 0.02),
            Offset(enemyX + unit * 0.08, groundY - unit * 0.02),
            Offset(enemyX + unit * 0.05, groundY - height * 0.28),
            Offset(enemyX - unit * 0.05, groundY - height * 0.28),
            Offset(enemyX - unit * 0.08, groundY - unit * 0.02),
          ],
          j,
          close: true,
        );
        canvas.drawPath(golem, enemyFill);
        canvas.drawPath(golem, enemyStroke);
        // Visor slit across chest/head plate.
        final visorY = topY + height * 0.24;
        canvas.drawLine(
          j(Offset(enemyX - unit * 0.13, visorY)),
          j(Offset(enemyX + unit * 0.09, visorY)),
          eyePaint,
        );
    }
  }

  void _drawEnemyDeathFlecks({
    required Canvas canvas,
    required double enemyX,
    required double groundY,
    required double unit,
    required double deathProgress,
    required double alpha,
    required Offset Function(Offset) j,
  }) {
    final centerY = groundY - unit * (isBossEncounter ? 0.58 : 0.40);
    final dangerFill = Paint()
      ..color = colors.statusDanger.withValues(alpha: alpha)
      ..style = PaintingStyle.fill;
    final inkFill = Paint()
      ..color = colors.inkPrimary.withValues(alpha: alpha * 0.85)
      ..style = PaintingStyle.fill;

    final spread = disableAnimations ? 0.35 : deathProgress;
    const fleckCount = 10;
    for (var i = 0; i < fleckCount; i++) {
      final angle = -math.pi * 0.85 + (i / (fleckCount - 1)) * math.pi * 0.70;
      final dist = unit * (0.14 + 0.38 * spread) * (0.75 + (i % 3) * 0.20);
      final pos = Offset(
        enemyX + math.cos(angle) * dist,
        centerY + math.sin(angle) * dist - unit * 0.16 * spread,
      );
      final radius = math.max(1.4, unit * (0.030 - (i % 3) * 0.006));
      canvas.drawCircle(j(pos), radius, i.isEven ? dangerFill : inkFill);
    }
  }

  void _drawPathAttackVfx({
    required Canvas canvas,
    required double enemyX,
    required double groundY,
    required double unit,
    required double heroStroke,
    required double attackProgress,
    required Offset Function(Offset) j,
  }) {
    final alpha = (1.0 - attackProgress * 0.45).clamp(0.25, 1.0);
    final classColor = colors.pathColorFor(activePath);
    final primaryPaint = _strokePaint(
      classColor.withValues(alpha: alpha),
      math.max(2.0, heroStroke * 1.15),
    );
    final accentPaint = _strokePaint(
      classColor.withValues(alpha: alpha * 0.85),
      math.max(1.4, heroStroke * 0.70),
    );
    final fillPaint = Paint()
      ..color = classColor.withValues(alpha: alpha)
      ..style = PaintingStyle.fill;

    final impactCenter = Offset(
      enemyX - unit * 0.05,
      groundY - unit * (isBossEncounter ? 0.56 : 0.42),
    );

    switch (activePath) {
      case PathId.warrior:
        // Bold diagonal cleave arc across enemy.
        final cleave = Path()
          ..moveTo(
            j(impactCenter + Offset(-unit * 0.30, -unit * 0.32)).dx,
            j(impactCenter + Offset(-unit * 0.30, -unit * 0.32)).dy,
          )
          ..quadraticBezierTo(
            j(impactCenter + Offset(unit * 0.10, -unit * 0.08)).dx,
            j(impactCenter + Offset(unit * 0.10, -unit * 0.08)).dy,
            j(impactCenter + Offset(unit * 0.28, unit * 0.30)).dx,
            j(impactCenter + Offset(unit * 0.28, unit * 0.30)).dy,
          );
        canvas.drawPath(
          cleave,
          _strokePaint(
            classColor.withValues(alpha: alpha),
            math.max(3.0, heroStroke * 1.45),
          ),
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.18, -unit * 0.28)),
          j(impactCenter + Offset(unit * 0.20, unit * 0.14)),
          accentPaint,
        );
      case PathId.mage:
        // Swirling ink-burn ember arcs + orbiting ember flecks.
        final arcA = Path()
          ..moveTo(
            j(impactCenter + Offset(-unit * 0.24, unit * 0.12)).dx,
            j(impactCenter + Offset(-unit * 0.24, unit * 0.12)).dy,
          )
          ..quadraticBezierTo(
            j(impactCenter + Offset(-unit * 0.10, -unit * 0.32)).dx,
            j(impactCenter + Offset(-unit * 0.10, -unit * 0.32)).dy,
            j(impactCenter + Offset(unit * 0.24, -unit * 0.14)).dx,
            j(impactCenter + Offset(unit * 0.24, -unit * 0.14)).dy,
          );
        final arcB = Path()
          ..moveTo(
            j(impactCenter + Offset(unit * 0.24, -unit * 0.04)).dx,
            j(impactCenter + Offset(unit * 0.24, -unit * 0.04)).dy,
          )
          ..quadraticBezierTo(
            j(impactCenter + Offset(unit * 0.06, unit * 0.34)).dx,
            j(impactCenter + Offset(unit * 0.06, unit * 0.34)).dy,
            j(impactCenter + Offset(-unit * 0.22, unit * 0.18)).dx,
            j(impactCenter + Offset(-unit * 0.22, unit * 0.18)).dy,
          );
        canvas.drawPath(arcA, primaryPaint);
        canvas.drawPath(arcB, accentPaint);
        for (var i = 0; i < 4; i++) {
          final theta =
              (i * math.pi / 2.0) +
              (disableAnimations ? 0.2 : attackProgress * 1.8);
          final ember =
              impactCenter +
              Offset(
                math.cos(theta) * unit * 0.22,
                math.sin(theta) * unit * 0.22,
              );
          canvas.drawCircle(j(ember), math.max(1.8, unit * 0.026), fillPaint);
        }
      case PathId.rogue:
        // Rapid twin X-incision slashes.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.26, -unit * 0.26)),
          j(impactCenter + Offset(unit * 0.26, unit * 0.24)),
          primaryPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(unit * 0.26, -unit * 0.24)),
          j(impactCenter + Offset(-unit * 0.26, unit * 0.26)),
          primaryPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.32, -unit * 0.10)),
          j(impactCenter + Offset(-unit * 0.10, unit * 0.08)),
          accentPaint,
        );
      case PathId.scribe:
        // Stamped square calligraphy seal + ink splatter.
        final sealSize = unit * 0.32;
        final sealRect = Rect.fromCenter(
          center: j(impactCenter),
          width: sealSize,
          height: sealSize,
        );
        canvas.drawRect(sealRect, primaryPaint);
        canvas.drawRect(sealRect.deflate(3.5), accentPaint);
        canvas.drawLine(
          j(impactCenter + Offset(-sealSize * 0.28, 0)),
          j(impactCenter + Offset(sealSize * 0.28, 0)),
          accentPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(0, -sealSize * 0.28)),
          j(impactCenter + Offset(0, sealSize * 0.28)),
          accentPaint,
        );
        const splatters = <Offset>[
          Offset(-0.28, -0.22),
          Offset(0.28, -0.20),
          Offset(0.26, 0.24),
          Offset(-0.24, 0.26),
        ];
        for (final offset in splatters) {
          canvas.drawCircle(
            j(impactCenter + Offset(offset.dx * unit, offset.dy * unit)),
            math.max(1.6, unit * 0.025),
            fillPaint,
          );
        }
      case PathId.cook:
        // Triple rapid chop lines + coarse salt flecks.
        for (var i = -1; i <= 1; i++) {
          final dy = i * unit * 0.14;
          canvas.drawLine(
            j(impactCenter + Offset(-unit * 0.24, dy - unit * 0.10)),
            j(impactCenter + Offset(unit * 0.24, dy + unit * 0.06)),
            i == 0 ? primaryPaint : accentPaint,
          );
        }
        const saltOffsets = <Offset>[
          Offset(-0.18, -0.24),
          Offset(0.14, -0.22),
          Offset(0.26, 0.02),
          Offset(-0.22, 0.22),
          Offset(0.16, 0.24),
        ];
        final saltPaint = Paint()
          ..color = colors.onInkPrimary.withValues(alpha: alpha)
          ..style = PaintingStyle.fill;
        for (final offset in saltOffsets) {
          final pt = j(
            impactCenter + Offset(offset.dx * unit, offset.dy * unit),
          );
          canvas.drawRect(
            Rect.fromCenter(center: pt, width: 3.0, height: 3.0),
            saltPaint,
          );
          canvas.drawRect(
            Rect.fromCenter(center: pt, width: 3.0, height: 3.0),
            _strokePaint(classColor.withValues(alpha: alpha), 0.9),
          );
        }
      case PathId.blacksmith:
        // Heavy horizontal concussive shockwave arcs.
        final wave1 = Path()
          ..moveTo(
            j(impactCenter + Offset(-unit * 0.14, -unit * 0.28)).dx,
            j(impactCenter + Offset(-unit * 0.14, -unit * 0.28)).dy,
          )
          ..quadraticBezierTo(
            j(impactCenter + Offset(unit * 0.08, 0)).dx,
            j(impactCenter + Offset(unit * 0.08, 0)).dy,
            j(impactCenter + Offset(-unit * 0.14, unit * 0.28)).dx,
            j(impactCenter + Offset(-unit * 0.14, unit * 0.28)).dy,
          );
        final wave2 = Path()
          ..moveTo(
            j(impactCenter + Offset(unit * 0.04, -unit * 0.34)).dx,
            j(impactCenter + Offset(unit * 0.04, -unit * 0.34)).dy,
          )
          ..quadraticBezierTo(
            j(impactCenter + Offset(unit * 0.30, 0)).dx,
            j(impactCenter + Offset(unit * 0.30, 0)).dy,
            j(impactCenter + Offset(unit * 0.04, unit * 0.34)).dx,
            j(impactCenter + Offset(unit * 0.04, unit * 0.34)).dy,
          );
        canvas.drawPath(
          wave1,
          _strokePaint(
            classColor.withValues(alpha: alpha),
            math.max(2.8, heroStroke * 1.35),
          ),
        );
        canvas.drawPath(wave2, accentPaint);
      case PathId.archer:
        // Fast horizontal bamboo arrow piercing the target.
        final start = impactCenter + Offset(-unit * 0.45, -unit * 0.04);
        final tip = impactCenter + Offset(unit * 0.30, unit * 0.02);
        canvas.drawLine(j(start), j(tip), primaryPaint);
        canvas.drawLine(
          j(tip + Offset(-unit * 0.10, -unit * 0.08)),
          j(tip),
          accentPaint,
        );
        canvas.drawLine(
          j(tip + Offset(-unit * 0.10, unit * 0.08)),
          j(tip),
          accentPaint,
        );
      case PathId.monk:
        // Twin concentric palm shockwave rings.
        canvas.drawCircle(
          j(impactCenter),
          unit * (0.12 + 0.16 * attackProgress),
          primaryPaint,
        );
        canvas.drawCircle(
          j(impactCenter),
          unit * (0.06 + 0.10 * attackProgress),
          accentPaint,
        );
      case PathId.alchemist:
        // Corrosive splatter arcs and rising droplets.
        for (var i = 0; i < 5; i++) {
          final theta = -math.pi * 0.8 + i * 0.42;
          final r = unit * (0.14 + 0.18 * attackProgress);
          final pos =
              impactCenter + Offset(math.cos(theta) * r, math.sin(theta) * r);
          canvas.drawCircle(j(pos), math.max(2.2, unit * 0.032), fillPaint);
        }
        canvas.drawArc(
          Rect.fromCircle(center: j(impactCenter), radius: unit * 0.22),
          -math.pi * 0.75,
          math.pi * 0.9,
          false,
          primaryPaint,
        );
      case PathId.puppeteer:
        // Diagonal ink threads + folded diamond crane swoop.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.30, -unit * 0.42)),
          j(impactCenter + Offset(unit * 0.12, unit * 0.18)),
          accentPaint,
        );
        canvas.drawPath(
          _buildPolyline(
            <Offset>[
              impactCenter + Offset(-unit * 0.16, -unit * 0.04),
              impactCenter + Offset(0, -unit * 0.16),
              impactCenter + Offset(unit * 0.20, 0),
              impactCenter + Offset(0, unit * 0.12),
            ],
            j,
            close: true,
          ),
          primaryPaint,
        );
      case PathId.merchant:
        // Gilded coin ring & vertical stamp stroke.
        canvas.drawCircle(j(impactCenter), unit * 0.16, primaryPaint);
        canvas.drawRect(
          Rect.fromCenter(
            center: j(impactCenter),
            width: unit * 0.10,
            height: unit * 0.10,
          ),
          accentPaint,
        );
      case PathId.astronomer:
        // Descending diagonal astral ink ray.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.22, -unit * 0.44)),
          j(impactCenter + Offset(unit * 0.14, unit * 0.28)),
          primaryPaint,
        );
        canvas.drawCircle(j(impactCenter), unit * 0.10, accentPaint);
      case PathId.musashi:
        // Twin crossed Niten katana ink slashes.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.26, -unit * 0.22)),
          j(impactCenter + Offset(unit * 0.26, unit * 0.22)),
          primaryPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.22, unit * 0.24)),
          j(impactCenter + Offset(unit * 0.24, -unit * 0.20)),
          accentPaint,
        );
      case PathId.arthur:
        // Horizontal radiant Excalibur ink arc.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.34, 0)),
          j(impactCenter + Offset(unit * 0.34, 0)),
          primaryPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(0, -unit * 0.22)),
          j(impactCenter + Offset(0, unit * 0.22)),
          accentPaint,
        );
      case PathId.sunWukong:
        // Sweeping Ruyi staff strike + ink dust ring.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.36, -unit * 0.14)),
          j(impactCenter + Offset(unit * 0.36, unit * 0.14)),
          primaryPaint,
        );
        canvas.drawCircle(j(impactCenter), unit * 0.14, accentPaint);
      case PathId.joan:
      case PathId.nezha:
      case PathId.cuChulainn:
      case PathId.athena:
      case PathId.simoHayha:
      case PathId.genghisKhan:
        // Piercing lance / spear / volley thrust + class crest.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.32, unit * 0.08)),
          j(impactCenter + Offset(unit * 0.30, -unit * 0.08)),
          primaryPaint,
        );
        canvas.drawCircle(
          j(impactCenter + Offset(unit * 0.20, -unit * 0.06)),
          unit * 0.09,
          accentPaint,
        );
      case PathId.sukuna:
      case PathId.nanami:
      case PathId.mahoraga:
      case PathId.susanoo:
      case PathId.huaMulan:
      case PathId.stark:
      case PathId.himmel:
        // Crisscrossing domain / heavy blade slashes.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.34, -unit * 0.24)),
          j(impactCenter + Offset(unit * 0.34, unit * 0.24)),
          primaryPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.30, unit * 0.24)),
          j(impactCenter + Offset(unit * 0.30, -unit * 0.24)),
          accentPaint,
        );
      case PathId.gojo:
      case PathId.frieren:
      case PathId.tesla:
      case PathId.anubis:
      case PathId.gilgamesh:
      case PathId.daVinci:
      case PathId.bruceLee:
        // Arcane / energy / shockwave pulse rings.
        canvas.drawCircle(j(impactCenter), unit * 0.22, primaryPaint);
        canvas.drawCircle(j(impactCenter), unit * 0.11, accentPaint);
    }
  }

  void _drawClassCritImpact({
    required Canvas canvas,
    required double enemyX,
    required double groundY,
    required double unit,
    required double heroStroke,
    required Offset Function(Offset) j,
  }) {
    final classColor = colors.pathColorFor(activePath);
    final boldPaint = _strokePaint(
      classColor,
      math.max(3.0, heroStroke * 1.35),
    );
    final accentPaint = _strokePaint(
      classColor.withValues(alpha: 0.90),
      math.max(1.6, heroStroke * 0.72),
    );
    final corePaint = _strokePaint(
      colors.inkPrimary,
      math.max(1.4, heroStroke * 0.55),
    );
    final fillPaint = Paint()
      ..color = classColor
      ..style = PaintingStyle.fill;

    final impactCenter = Offset(
      enemyX - unit * 0.04,
      groundY - unit * (isBossEncounter ? 0.56 : 0.42),
    );

    switch (activePath) {
      case PathId.warrior:
        // Heavy X-slash with secondary edge-shear strokes.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.34, -unit * 0.32)),
          j(impactCenter + Offset(unit * 0.34, unit * 0.32)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(unit * 0.34, -unit * 0.32)),
          j(impactCenter + Offset(-unit * 0.34, unit * 0.32)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.22, -unit * 0.36)),
          j(impactCenter + Offset(unit * 0.24, unit * 0.14)),
          accentPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.18, -unit * 0.18)),
          j(impactCenter + Offset(unit * 0.18, unit * 0.18)),
          corePaint,
        );
      case PathId.mage:
        // Ink orb burst: central arcane ring + 6 radiating orbs & curved flares.
        final ringRadius = unit * 0.18;
        canvas.drawCircle(j(impactCenter), ringRadius, boldPaint);
        final phaseOffset = disableAnimations ? 0.0 : (tickCount % 6) * 0.08;
        for (var i = 0; i < 6; i++) {
          final theta = phaseOffset + (i * math.pi / 3.0);
          final orbDist = unit * (i.isEven ? 0.32 : 0.26);
          final orbPos =
              impactCenter +
              Offset(math.cos(theta) * orbDist, math.sin(theta) * orbDist);
          canvas.drawCircle(
            j(orbPos),
            math.max(2.4, unit * (i.isEven ? 0.042 : 0.030)),
            fillPaint,
          );
          if (i.isEven) {
            final inner =
                impactCenter +
                Offset(
                  math.cos(theta) * ringRadius,
                  math.sin(theta) * ringRadius,
                );
            canvas.drawLine(j(inner), j(orbPos), accentPaint);
          }
        }
      case PathId.rogue:
        // Twin crossed razor cuts with serrated parallel needle flicks.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.36, -unit * 0.24)),
          j(impactCenter + Offset(unit * 0.32, unit * 0.20)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.30, -unit * 0.12)),
          j(impactCenter + Offset(unit * 0.36, unit * 0.30)),
          accentPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(unit * 0.34, -unit * 0.28)),
          j(impactCenter + Offset(-unit * 0.34, unit * 0.26)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(unit * 0.24, -unit * 0.32)),
          j(impactCenter + Offset(-unit * 0.26, unit * 0.16)),
          corePaint,
        );
      case PathId.scribe:
        // Calligraphic rune ring with cardinal brush ticks and inner diamond.
        final outerR = unit * 0.28;
        final innerR = unit * 0.15;
        canvas.drawCircle(j(impactCenter), outerR, boldPaint);
        canvas.drawPath(
          _buildPolyline(
            <Offset>[
              impactCenter + Offset(0, -innerR),
              impactCenter + Offset(innerR, 0),
              impactCenter + Offset(0, innerR),
              impactCenter + Offset(-innerR, 0),
            ],
            j,
            close: true,
          ),
          accentPaint,
        );
        const cardinals = <Offset>[
          Offset(0, -1),
          Offset(1, 0),
          Offset(0, 1),
          Offset(-1, 0),
        ];
        for (final dir in cardinals) {
          canvas.drawLine(
            j(impactCenter + dir * (outerR * 0.82)),
            j(impactCenter + dir * (outerR * 1.24)),
            boldPaint,
          );
        }
      case PathId.cook:
        // Sizzle sparks: 6 radial heat-spark streaks + 4 diamond salt/ember pips.
        for (var i = 0; i < 6; i++) {
          final theta = (i * math.pi / 3.0) + math.pi / 6.0;
          final inner =
              impactCenter +
              Offset(
                math.cos(theta) * unit * 0.12,
                math.sin(theta) * unit * 0.12,
              );
          final outer =
              impactCenter +
              Offset(
                math.cos(theta) * unit * 0.34,
                math.sin(theta) * unit * 0.34,
              );
          canvas.drawLine(
            j(inner),
            j(outer),
            i.isEven ? boldPaint : accentPaint,
          );
        }
        const pipOffsets = <Offset>[
          Offset(-0.22, -0.24),
          Offset(0.24, -0.20),
          Offset(0.22, 0.22),
          Offset(-0.24, 0.20),
        ];
        final pipR = math.max(2.6, unit * 0.042);
        for (final offset in pipOffsets) {
          final c = impactCenter + Offset(offset.dx * unit, offset.dy * unit);
          canvas.drawPath(
            _buildPolyline(
              <Offset>[
                c + Offset(0, -pipR),
                c + Offset(pipR, 0),
                c + Offset(0, pipR),
                c + Offset(-pipR, 0),
              ],
              j,
              close: true,
            ),
            fillPaint,
          );
        }
      case PathId.blacksmith:
        // Anvil spark shower: concussive strike bar + upward-outward spark fountain.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.32, unit * 0.08)),
          j(impactCenter + Offset(unit * 0.32, unit * 0.08)),
          boldPaint,
        );
        const sparkAngles = <double>[-2.55, -2.15, -1.75, -1.35, -0.95, -0.55];
        for (var i = 0; i < sparkAngles.length; i++) {
          final angle = sparkAngles[i];
          final start = impactCenter + Offset(0, unit * 0.04);
          final len = unit * (i.isEven ? 0.36 : 0.27);
          final tip =
              start + Offset(math.cos(angle) * len, math.sin(angle) * len);
          canvas.drawLine(
            j(
              start +
                  Offset(
                    math.cos(angle) * unit * 0.08,
                    math.sin(angle) * unit * 0.08,
                  ),
            ),
            j(tip),
            i.isEven ? boldPaint : accentPaint,
          );
          canvas.drawCircle(j(tip), math.max(2.0, unit * 0.028), fillPaint);
        }
      case PathId.archer:
        // Crosshair reticle + piercing twin shaft lines.
        canvas.drawCircle(j(impactCenter), unit * 0.24, boldPaint);
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.38, 0)),
          j(impactCenter + Offset(unit * 0.38, 0)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(0, -unit * 0.32)),
          j(impactCenter + Offset(0, unit * 0.32)),
          accentPaint,
        );
      case PathId.monk:
        // Triple radiating palm burst rings + 4 cardinal ki strikes.
        canvas.drawCircle(j(impactCenter), unit * 0.28, boldPaint);
        canvas.drawCircle(j(impactCenter), unit * 0.16, accentPaint);
        for (var i = 0; i < 4; i++) {
          final theta = i * math.pi / 2.0 + math.pi / 4.0;
          canvas.drawLine(
            j(
              impactCenter +
                  Offset(
                    math.cos(theta) * unit * 0.16,
                    math.sin(theta) * unit * 0.16,
                  ),
            ),
            j(
              impactCenter +
                  Offset(
                    math.cos(theta) * unit * 0.36,
                    math.sin(theta) * unit * 0.36,
                  ),
            ),
            boldPaint,
          );
        }
      case PathId.alchemist:
        // Bursting flask cloud: 8 splatter droplets + jagged vapor arc.
        for (var i = 0; i < 8; i++) {
          final theta = i * math.pi / 4.0;
          final dist = unit * (i.isEven ? 0.32 : 0.22);
          canvas.drawCircle(
            j(
              impactCenter +
                  Offset(math.cos(theta) * dist, math.sin(theta) * dist),
            ),
            math.max(2.4, unit * 0.038),
            fillPaint,
          );
        }
        canvas.drawCircle(j(impactCenter), unit * 0.14, boldPaint);
      case PathId.puppeteer:
        // Crossed marionette strings + sharp origami diamond burst.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.32, -unit * 0.36)),
          j(impactCenter + Offset(unit * 0.32, unit * 0.36)),
          accentPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(unit * 0.32, -unit * 0.36)),
          j(impactCenter + Offset(-unit * 0.32, unit * 0.36)),
          accentPaint,
        );
        canvas.drawPath(
          _buildPolyline(
            <Offset>[
              impactCenter + Offset(0, -unit * 0.26),
              impactCenter + Offset(unit * 0.26, 0),
              impactCenter + Offset(0, unit * 0.26),
              impactCenter + Offset(-unit * 0.26, 0),
            ],
            j,
            close: true,
          ),
          boldPaint,
        );
      case PathId.merchant:
        // Double gilded coin ring with inner square stamp.
        canvas.drawCircle(j(impactCenter), unit * 0.26, boldPaint);
        canvas.drawCircle(j(impactCenter), unit * 0.18, accentPaint);
        canvas.drawRect(
          Rect.fromCenter(
            center: j(impactCenter),
            width: unit * 0.14,
            height: unit * 0.14,
          ),
          corePaint,
        );
      case PathId.astronomer:
        // 4-point celestial star flash + orbital crescent.
        for (var i = 0; i < 4; i++) {
          final theta = i * math.pi / 2.0;
          canvas.drawLine(
            j(impactCenter),
            j(
              impactCenter +
                  Offset(
                    math.cos(theta) * unit * 0.36,
                    math.sin(theta) * unit * 0.36,
                  ),
            ),
            boldPaint,
          );
        }
        canvas.drawCircle(j(impactCenter), unit * 0.20, accentPaint);
      case PathId.musashi:
        // Five Rings twin-blade X-burst.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.38, -unit * 0.34)),
          j(impactCenter + Offset(unit * 0.38, unit * 0.34)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.34, unit * 0.38)),
          j(impactCenter + Offset(unit * 0.34, -unit * 0.38)),
          boldPaint,
        );
        canvas.drawCircle(j(impactCenter), unit * 0.22, accentPaint);
      case PathId.arthur:
        // Excalibur cross-beam flash.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.46, 0)),
          j(impactCenter + Offset(unit * 0.46, 0)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(0, -unit * 0.38)),
          j(impactCenter + Offset(0, unit * 0.38)),
          corePaint,
        );
      case PathId.sunWukong:
        // Expanding golden headband shockwave.
        canvas.drawCircle(j(impactCenter), unit * 0.32, boldPaint);
        canvas.drawCircle(j(impactCenter), unit * 0.18, corePaint);
      case PathId.joan:
      case PathId.nezha:
      case PathId.gilgamesh:
      case PathId.susanoo:
      case PathId.anubis:
      case PathId.athena:
      case PathId.cuChulainn:
      case PathId.tesla:
      case PathId.daVinci:
      case PathId.simoHayha:
      case PathId.bruceLee:
      case PathId.huaMulan:
      case PathId.genghisKhan:
      case PathId.mahoraga:
      case PathId.sukuna:
      case PathId.gojo:
      case PathId.nanami:
      case PathId.frieren:
      case PathId.stark:
      case PathId.himmel:
        // Radiant Mythic crit starburst & shockwave ring.
        canvas.drawLine(
          j(impactCenter + Offset(-unit * 0.42, 0)),
          j(impactCenter + Offset(unit * 0.42, 0)),
          boldPaint,
        );
        canvas.drawLine(
          j(impactCenter + Offset(0, -unit * 0.36)),
          j(impactCenter + Offset(0, unit * 0.36)),
          corePaint,
        );
        canvas.drawCircle(j(impactCenter), unit * 0.26, accentPaint);
    }
  }

  /// Renders the unique sumi-e canvas animation for each of the 12 Ultimates.
  void _drawUltimateAnimation({
    required Canvas canvas,
    required PathId ultimatePath,
    required double heroX,
    required double enemyX,
    required double groundY,
    required double unit,
    required double heroStroke,
    required double progress,
    required Offset Function(Offset) j,
  }) {
    final ultColor = colors.pathColorFor(ultimatePath);
    final alpha = disableAnimations
        ? 0.85
        : (1.0 - progress * 0.65).clamp(0.25, 1.0);
    final bold = _strokePaint(
      ultColor.withValues(alpha: alpha),
      math.max(3.2, heroStroke * 1.55),
    );
    final thin = _strokePaint(
      ultColor.withValues(alpha: alpha * 0.85),
      math.max(1.6, heroStroke * 0.75),
    );
    final fill = Paint()
      ..color = ultColor.withValues(alpha: alpha)
      ..style = PaintingStyle.fill;
    final center = Offset(
      enemyX,
      groundY - unit * (isBossEncounter ? 0.56 : 0.44),
    );
    final t = disableAnimations ? 0.5 : progress;

    switch (ultimatePath) {
      case PathId.warrior:
        // Executioner's Weight: vertical crimson guillotine stroke splitting enemy.
        canvas.drawLine(
          j(center + Offset(0, -unit * 0.65)),
          j(center + Offset(0, unit * (0.10 + 0.45 * t))),
          bold,
        );
        canvas.drawLine(
          j(center + Offset(-unit * 0.28, unit * 0.10)),
          j(center + Offset(unit * 0.28, unit * 0.10)),
          thin,
        );
      case PathId.mage:
        // Cataclysmic Resonance: spiraling orbital ink ring erupting around enemy.
        final r = unit * (0.20 + 0.26 * t);
        canvas.drawCircle(j(center), r, bold);
        for (var i = 0; i < 3; i++) {
          final theta = t * math.pi * 2.0 + i * (2 * math.pi / 3);
          canvas.drawCircle(
            j(center + Offset(math.cos(theta) * r, math.sin(theta) * r)),
            math.max(3.5, unit * 0.055),
            fill,
          );
        }
      case PathId.rogue:
        // Serrated Flurry: 3-frame rapid criss-cross X-slashes across enemy.
        for (var i = -1; i <= 1; i++) {
          final off = i * unit * 0.12;
          canvas.drawLine(
            j(center + Offset(-unit * 0.40, -unit * 0.28 + off)),
            j(center + Offset(unit * 0.40, unit * 0.28 + off)),
            bold,
          );
          canvas.drawLine(
            j(center + Offset(unit * 0.40, -unit * 0.28 + off)),
            j(center + Offset(-unit * 0.40, unit * 0.28 + off)),
            thin,
          );
        }
      case PathId.scribe:
        // Palimpsest Scrape: broad dry-brush horizontal eraser sweep across boss.
        final sweepX = -unit * 0.45 + unit * 0.90 * t;
        canvas.drawLine(
          j(center + Offset(-unit * 0.45, -unit * 0.14)),
          j(center + Offset(sweepX, -unit * 0.14)),
          bold,
        );
        canvas.drawLine(
          j(center + Offset(-unit * 0.45, unit * 0.12)),
          j(center + Offset(sweepX, unit * 0.12)),
          bold,
        );
      case PathId.cook:
        // Rush Hour Surge: rising steam plumes + rhythmic cleaver arcs behind hero.
        for (var i = 0; i < 3; i++) {
          final x = heroX + (i - 1) * unit * 0.18;
          canvas.drawLine(
            j(Offset(x, groundY - unit * 0.20)),
            j(Offset(x + unit * 0.05, groundY - unit * (0.65 + 0.25 * t))),
            i == 1 ? bold : thin,
          );
        }
      case PathId.blacksmith:
        // Masterwork Alloy: anvil stamp seal + radial ember fountain.
        canvas.drawRect(
          Rect.fromCenter(
            center: j(center + Offset(0, -unit * 0.10)),
            width: unit * 0.34,
            height: unit * 0.34,
          ),
          bold,
        );
        for (var i = 0; i < 6; i++) {
          final theta = i * math.pi / 3.0;
          final r = unit * (0.22 + 0.20 * t);
          canvas.drawCircle(
            j(center + Offset(math.cos(theta) * r, math.sin(theta) * r)),
            2.8,
            fill,
          );
        }
      case PathId.archer:
        // Deadeye Zenith: full-arena horizontal teal ink beam from hero to enemy.
        canvas.drawLine(
          j(Offset(heroX + unit * 0.18, center.dy)),
          j(Offset(enemyX + unit * 0.34, center.dy)),
          bold,
        );
        canvas.drawCircle(j(center), unit * (0.14 + 0.18 * t), thin);
      case PathId.monk:
        // Thousand Palms: 3 expanding cinnabar shockwave rings from stickman toward enemy.
        for (var i = 0; i < 3; i++) {
          final x = heroX + (enemyX - heroX) * ((i + 1) / 3.0);
          canvas.drawCircle(
            j(Offset(x, center.dy)),
            unit * (0.12 + 0.14 * t),
            i == 2 ? bold : thin,
          );
        }
      case PathId.alchemist:
        // Volatile Catalyst: rising corrosive ink explosion above enemy.
        canvas.drawCircle(j(center), unit * (0.18 + 0.28 * t), bold);
        for (var i = 0; i < 7; i++) {
          final theta = -math.pi + i * (math.pi / 6);
          final r = unit * (0.20 + 0.32 * t);
          canvas.drawCircle(
            j(center + Offset(math.cos(theta) * r, math.sin(theta) * r)),
            3.2,
            fill,
          );
        }
      case PathId.puppeteer:
        // Origami Flock: twin swooping folded paper cranes on visible ink threads.
        for (final dy in const <double>[-0.24, 0.14]) {
          final p = center + Offset(-unit * 0.30 + unit * 0.60 * t, unit * dy);
          canvas.drawLine(j(Offset(p.dx, p.dy - unit * 0.40)), j(p), thin);
          canvas.drawPath(
            _buildPolyline(
              <Offset>[
                p + Offset(-unit * 0.14, 0),
                p + Offset(0, -unit * 0.10),
                p + Offset(unit * 0.16, 0),
                p + Offset(0, unit * 0.08),
              ],
              j,
              close: true,
            ),
            bold,
          );
        }
      case PathId.merchant:
        // Compound Ledger: cascading gilded ink coins raining down on enemy.
        for (var i = -2; i <= 2; i++) {
          final cx = center.dx + i * unit * 0.14;
          final cy =
              center.dy - unit * 0.42 + unit * 0.65 * t + (i.abs() * 5.0);
          canvas.drawCircle(j(Offset(cx, cy)), unit * 0.08, bold);
        }
      case PathId.astronomer:
        // Eclipse Dial: rotating celestial astrolabe ring + stark crescent beam.
        final r = unit * 0.36;
        canvas.drawCircle(j(center), r, bold);
        canvas.drawArc(
          Rect.fromCircle(center: j(center), radius: r * 0.72),
          t * math.pi * 2.0,
          math.pi * 1.25,
          false,
          thin,
        );
        canvas.drawLine(
          j(center + Offset(0, -unit * 0.60)),
          j(center + Offset(0, unit * 0.40)),
          bold,
        );
      case PathId.musashi:
        // Book of Five Rings: 5 cascading ink rings & twin cross-slash.
        for (var i = 0; i < 5; i++) {
          final r = unit * (0.12 + i * 0.07);
          canvas.drawCircle(j(center), r, i.isEven ? bold : thin);
        }
      case PathId.arthur:
        // Excalibur Dawn: sweeping golden-ink pillar beam.
        canvas.drawLine(
          j(center + Offset(-unit * 0.60, 0)),
          j(center + Offset(unit * 0.60, 0)),
          bold,
        );
        canvas.drawLine(
          j(center + Offset(0, -unit * 0.55)),
          j(center + Offset(0, unit * 0.45)),
          thin,
        );
      case PathId.sunWukong:
        // Ruyi Jingu Bang: colossal sweeping ink staff arc.
        canvas.drawLine(
          j(center + Offset(-unit * 0.65, -unit * 0.25 + unit * 0.50 * t)),
          j(center + Offset(unit * 0.65, unit * 0.25 - unit * 0.50 * t)),
          bold,
        );
      case PathId.joan:
      case PathId.nezha:
      case PathId.gilgamesh:
      case PathId.susanoo:
      case PathId.anubis:
      case PathId.athena:
      case PathId.cuChulainn:
      case PathId.tesla:
      case PathId.daVinci:
      case PathId.simoHayha:
      case PathId.bruceLee:
      case PathId.huaMulan:
      case PathId.genghisKhan:
      case PathId.mahoraga:
      case PathId.sukuna:
      case PathId.gojo:
      case PathId.nanami:
      case PathId.frieren:
      case PathId.stark:
      case PathId.himmel:
        // Mythic ultimate domain burst.
        canvas.drawLine(
          j(center + Offset(0, -unit * 0.55)),
          j(center + Offset(0, unit * 0.45)),
          bold,
        );
        canvas.drawCircle(
          j(center + Offset(0, -unit * 0.15)),
          unit * (0.20 + 0.18 * t),
          thin,
        );
    }
  }

  void _drawNezhaFlameWheels(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    // Twin spinning Wind-Fire Wheels under both feet.
    final wheelR = u * 0.11;
    for (final foot in <Offset>[rig.frontFoot, rig.backFoot]) {
      final c = foot + Offset(0, -wheelR * 0.4);
      canvas.drawCircle(j(c), wheelR, accentPaint);
      canvas.drawCircle(j(c), wheelR * 0.45, strokePaint);
    }
    // Flowing Red Armillary Sash arching behind shoulders.
    final sash = Path()
      ..moveTo(j(rig.shoulder + Offset(-u * 0.10, 0)).dx, j(rig.shoulder).dy)
      ..quadraticBezierTo(
        j(rig.shoulder + Offset(-u * 0.36, -u * 0.22)).dx,
        j(rig.shoulder + Offset(-u * 0.36, -u * 0.22)).dy,
        j(rig.hip + Offset(-u * 0.32, u * 0.08)).dx,
        j(rig.hip + Offset(-u * 0.32, u * 0.08)).dy,
      );
    canvas.drawPath(sash, accentPaint);
  }

  void _drawMahoragaWheel(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final center = rig.headCenter + Offset(-u * 0.08, -u * 0.26);
    final r = u * 0.16;
    canvas.drawCircle(j(center), r, accentPaint);
    for (var i = 0; i < 8; i++) {
      final a = (i * math.pi / 4.0) + (tickCount * 0.02);
      final p1 = center + Offset(math.cos(a) * r * 0.4, math.sin(a) * r * 0.4);
      final p2 =
          center + Offset(math.cos(a) * r * 1.35, math.sin(a) * r * 1.35);
      canvas.drawLine(j(p1), j(p2), strokePaint);
    }
  }

  void _drawGojoInfinity(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final center = rig.headCenter + Offset(0, -u * 0.20);
    canvas.drawCircle(j(center + Offset(-u * 0.18, 0)), u * 0.07, accentPaint);
    canvas.drawCircle(j(center + Offset(u * 0.18, 0)), u * 0.07, strokePaint);
    canvas.drawCircle(j(center), u * 0.24, accentPaint);
  }

  void _drawSukunaShrine(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final u = rig.unit;
    final top = rig.headCenter + Offset(-u * 0.24, -u * 0.24);
    canvas.drawLine(
      j(top + Offset(-u * 0.18, 0)),
      j(top + Offset(u * 0.18, 0)),
      accentPaint,
    );
    canvas.drawLine(
      j(top + Offset(-u * 0.10, 0)),
      j(top + Offset(-u * 0.10, u * 0.34)),
      strokePaint,
    );
    canvas.drawLine(
      j(top + Offset(u * 0.10, 0)),
      j(top + Offset(u * 0.10, u * 0.34)),
      strokePaint,
    );
  }

  void _drawArcherLongbow(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final top = rig.shoulder + Offset(-rig.unit * 0.18, -rig.unit * 0.28);
    final mid = rig.torsoMid + Offset(-rig.unit * 0.30, 0);
    final bot = rig.hip + Offset(-rig.unit * 0.16, rig.unit * 0.18);
    final bow = Path()
      ..moveTo(j(top).dx, j(top).dy)
      ..quadraticBezierTo(j(mid).dx, j(mid).dy, j(bot).dx, j(bot).dy);
    canvas.drawPath(bow, strokePaint);
    canvas.drawLine(j(top), j(bot), accentPaint);
  }

  void _drawMonkPrayerBeads(
    Canvas canvas,
    _StickmanRig rig,
    Paint fillPaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final r = rig.unit * 0.22;
    canvas.drawCircle(j(rig.headCenter), r, accentPaint);
    for (var i = 0; i < 6; i++) {
      final theta = i * math.pi / 3.0;
      canvas.drawCircle(
        j(rig.headCenter + Offset(math.cos(theta) * r, math.sin(theta) * r)),
        math.max(2.0, rig.unit * 0.03),
        fillPaint,
      );
    }
  }

  void _drawAlchemistGourd(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint fillPaint,
    Offset Function(Offset) j,
  ) {
    final hipPos = rig.hip + Offset(-rig.unit * 0.18, rig.unit * 0.04);
    canvas.drawCircle(j(hipPos), rig.unit * 0.085, fillPaint);
    canvas.drawCircle(
      j(hipPos + Offset(0, -rig.unit * 0.09)),
      rig.unit * 0.055,
      strokePaint,
    );
  }

  void _drawPuppeteerCranes(
    Canvas canvas,
    _StickmanRig rig,
    Paint accentPaint,
    Paint fillPaint,
    Offset Function(Offset) j,
  ) {
    final c = rig.headCenter + Offset(rig.unit * 0.28, -rig.unit * 0.18);
    canvas.drawPath(
      _buildPolyline(
        <Offset>[
          c + Offset(-rig.unit * 0.10, 0),
          c + Offset(0, -rig.unit * 0.08),
          c + Offset(rig.unit * 0.12, 0),
          c + Offset(0, rig.unit * 0.06),
        ],
        j,
        close: true,
      ),
      fillPaint,
    );
    canvas.drawLine(j(c), j(rig.frontHand), accentPaint);
  }

  void _drawMerchantAbacus(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final center = rig.hip + Offset(-rig.unit * 0.20, -rig.unit * 0.06);
    canvas.drawRect(
      Rect.fromCenter(
        center: j(center),
        width: rig.unit * 0.18,
        height: rig.unit * 0.14,
      ),
      strokePaint,
    );
    canvas.drawLine(
      j(center + Offset(-rig.unit * 0.09, 0)),
      j(center + Offset(rig.unit * 0.09, 0)),
      accentPaint,
    );
  }

  void _drawAstronomerRing(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    canvas.drawCircle(j(rig.headCenter), rig.unit * 0.26, strokePaint);
    canvas.drawCircle(
      j(rig.headCenter + Offset(rig.unit * 0.26, 0)),
      math.max(2.4, rig.unit * 0.036),
      accentPaint,
    );
  }

  void _drawMusashiTwinBlades(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    canvas.drawLine(
      j(rig.shoulder + Offset(-rig.unit * 0.26, -rig.unit * 0.20)),
      j(rig.hip + Offset(rig.unit * 0.22, rig.unit * 0.14)),
      strokePaint,
    );
    canvas.drawLine(
      j(rig.shoulder + Offset(rig.unit * 0.24, -rig.unit * 0.18)),
      j(rig.hip + Offset(-rig.unit * 0.20, rig.unit * 0.16)),
      accentPaint,
    );
  }

  void _drawArthurCrown(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final top = rig.headCenter + Offset(0, -rig.unit * 0.18);
    canvas.drawLine(
      j(top + Offset(-rig.unit * 0.14, 0)),
      j(top + Offset(rig.unit * 0.14, 0)),
      accentPaint,
    );
    canvas.drawLine(
      j(top + Offset(-rig.unit * 0.12, 0)),
      j(top + Offset(-rig.unit * 0.06, -rig.unit * 0.10)),
      strokePaint,
    );
    canvas.drawLine(
      j(top + Offset(0, 0)),
      j(top + Offset(0, -rig.unit * 0.12)),
      accentPaint,
    );
    canvas.drawLine(
      j(top + Offset(rig.unit * 0.12, 0)),
      j(top + Offset(rig.unit * 0.06, -rig.unit * 0.10)),
      strokePaint,
    );
  }

  void _drawWukongPlumes(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final brow = rig.headCenter + Offset(0, -rig.unit * 0.10);
    canvas.drawLine(
      j(brow + Offset(-rig.unit * 0.12, 0)),
      j(brow + Offset(rig.unit * 0.12, 0)),
      accentPaint,
    );
    canvas.drawLine(
      j(brow),
      j(brow + Offset(-rig.unit * 0.28, -rig.unit * 0.22)),
      strokePaint,
    );
    canvas.drawLine(
      j(brow),
      j(brow + Offset(-rig.unit * 0.20, -rig.unit * 0.28)),
      accentPaint,
    );
  }

  void _drawJoanStandard(
    Canvas canvas,
    _StickmanRig rig,
    Paint strokePaint,
    Paint accentPaint,
    Offset Function(Offset) j,
  ) {
    final base = rig.hip + Offset(-rig.unit * 0.22, rig.unit * 0.22);
    final tip = rig.headCenter + Offset(-rig.unit * 0.22, -rig.unit * 0.34);
    canvas.drawLine(j(base), j(tip), strokePaint);
    canvas.drawLine(
      j(tip),
      j(tip + Offset(-rig.unit * 0.22, rig.unit * 0.10)),
      accentPaint,
    );
    canvas.drawLine(
      j(tip + Offset(0, rig.unit * 0.16)),
      j(tip + Offset(-rig.unit * 0.22, rig.unit * 0.10)),
      accentPaint,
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
        activePath != oldDelegate.activePath ||
        enemyDeathProgress != oldDelegate.enemyDeathProgress ||
        hitShakeIntensity != oldDelegate.hitShakeIntensity ||
        lastTriggeredUltimate != oldDelegate.lastTriggeredUltimate ||
        lastUltimateTick != oldDelegate.lastUltimateTick ||
        elite != oldDelegate.elite ||
        rare != oldDelegate.rare ||
        floor != oldDelegate.floor ||
        enemyVariant != oldDelegate.enemyVariant ||
        !identical(animationState, oldDelegate.animationState) ||
        !_strokesEqual(
          visibleMasteredStrokes,
          oldDelegate.visibleMasteredStrokes,
        ) ||
        !_floatingDamagesEqual(floatingDamages, oldDelegate.floatingDamages);
  }

  static bool _colorsEqual(AspilosColors a, AspilosColors b) {
    if (identical(a, b)) return true;
    if (a.canvasBg != b.canvasBg ||
        a.inkPrimary != b.inkPrimary ||
        a.inkBody != b.inkBody ||
        a.borderControl != b.borderControl ||
        a.onInkPrimary != b.onInkPrimary ||
        a.statusDanger != b.statusDanger ||
        a.enemyCritFlash != b.enemyCritFlash) {
      return false;
    }
    for (final path in PathId.values) {
      if (a.pathColorFor(path) != b.pathColorFor(path)) {
        return false;
      }
    }
    return true;
  }

  static bool _strokesEqual(List<PathId> a, List<PathId> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _floatingDamagesEqual(
    List<FloatingDamageNumber> a,
    List<FloatingDamageNumber> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Internal angle-based kinematic rig derived from 4-phase combat keyframes.
///
/// Uses fixed bone lengths and joint angles so limbs swing cleanly through
/// anticipation -> explosive strike -> follow-through -> recovery without
/// stretching or jittering.
class _StickmanRig {
  _StickmanRig._({
    required this.unit,
    required this.hip,
    required this.shoulder,
    required this.headRadius,
    required this.headCenter,
    required this.torsoMid,
    required this.backKnee,
    required this.backFoot,
    required this.frontKnee,
    required this.frontFoot,
    required this.backElbow,
    required this.backHand,
    required this.frontElbow,
    required this.frontHand,
    required this.weaponTip,
  });

  factory _StickmanRig.fromPose({
    required double unit,
    required double groundY,
    required double baseHeroX,
    required double dashSpan,
    required double swingProgress,
    required double idleBreath,
    required int comboStep,
    required PathId activePath,
    required bool disableAnimations,
  }) {
    final isRangedOrCast =
        activePath == PathId.archer ||
        activePath == PathId.mage ||
        activePath == PathId.astronomer ||
        activePath == PathId.puppeteer;

    // 4-phase keyframe weights:
    //   0.00..0.22: Anticipation (coil back & crouch)
    //   0.22..0.40: Strike (explosive easeOutExpo snap forward)
    //   0.40..1.00: Follow-through & recovery (easeOutCubic back to stance)
    // Angles are carefully kept outside the head cone [-1.75, -0.78] rad
    // so arms never slice across `headCenter`.
    double dashNorm = 0.0;
    double crouchNorm = 0.0;
    double torsoLean = 0.08;
    double frontUpperArmAngle = -0.22;
    double frontForearmBend = -0.45;
    double backUpperArmAngle = 2.30;
    double backForearmBend = 0.62;
    double wristBladePitch =
        -0.35; // angle offset of weapon relative to forearm

    if (!disableAnimations && swingProgress < 1.0) {
      final p = swingProgress.clamp(0.0, 1.0);
      if (p < 0.22) {
        // Phase 1: Anticipation (coil back, cock weapon without crossing head).
        final t = _easeOutCubic(p / 0.22);
        dashNorm = -0.18 * t;
        crouchNorm = 0.55 * t;
        torsoLean = _lerp(0.08, -0.18, t);
        if (isRangedOrCast) {
          frontUpperArmAngle = _lerp(-0.22, -0.48, t);
          frontForearmBend = _lerp(-0.45, -0.65, t);
          backUpperArmAngle = _lerp(2.30, 2.68, t);
          wristBladePitch = _lerp(-0.35, -0.15, t);
        } else if (comboStep == 0) {
          // High forward-cocked guard (elbow forward, blade cocked back-up).
          frontUpperArmAngle = _lerp(-0.22, -0.58, t);
          frontForearmBend = _lerp(-0.45, -0.82, t);
          backUpperArmAngle = _lerp(2.30, 1.95, t);
          wristBladePitch = _lerp(-0.35, -0.78, t);
        } else {
          // Low hip-coiled guard for rising diagonal slash.
          frontUpperArmAngle = _lerp(-0.22, 0.92, t);
          frontForearmBend = _lerp(-0.45, 0.38, t);
          backUpperArmAngle = _lerp(2.30, 2.55, t);
          wristBladePitch = _lerp(-0.35, 0.35, t);
        }
      } else if (p < 0.40) {
        // Phase 2: Fast explosive strike.
        final t = _easeOutExpo((p - 0.22) / 0.18);
        dashNorm = _lerp(-0.18, isRangedOrCast ? 0.35 : 1.0, t);
        crouchNorm = _lerp(0.55, 0.82, t);
        torsoLean = _lerp(-0.18, isRangedOrCast ? 0.16 : 0.34, t);
        if (isRangedOrCast) {
          frontUpperArmAngle = _lerp(-0.48, -0.04, t);
          frontForearmBend = _lerp(-0.65, 0.04, t);
          backUpperArmAngle = _lerp(2.68, 2.08, t);
          wristBladePitch = _lerp(-0.15, 0.0, t);
        } else if (comboStep == 0) {
          // Explosive downward cleave cleanly in front of torso.
          frontUpperArmAngle = _lerp(-0.58, 0.46, t);
          frontForearmBend = _lerp(-0.82, -0.06, t);
          backUpperArmAngle = _lerp(1.95, 2.65, t);
          wristBladePitch = _lerp(-0.78, 0.18, t);
        } else {
          // Explosive rising slash (stays below chin at -0.34 rad; blade angles up!).
          frontUpperArmAngle = _lerp(0.92, -0.34, t);
          frontForearmBend = _lerp(0.38, -0.18, t);
          backUpperArmAngle = _lerp(2.55, 2.02, t);
          wristBladePitch = _lerp(0.35, -0.52, t);
        }
      } else {
        // Phase 3: Follow-through & smooth recovery to combat stance.
        final t = _easeOutCubic((p - 0.40) / 0.60);
        dashNorm = _lerp(isRangedOrCast ? 0.35 : 1.0, 0.0, t);
        crouchNorm = _lerp(0.82, 0.0, t);
        torsoLean = _lerp(isRangedOrCast ? 0.16 : 0.34, 0.08, t);
        if (isRangedOrCast) {
          frontUpperArmAngle = _lerp(-0.04, -0.22, t);
          frontForearmBend = _lerp(0.04, -0.45, t);
          backUpperArmAngle = _lerp(2.08, 2.30, t);
          wristBladePitch = _lerp(0.0, -0.35, t);
        } else if (comboStep == 0) {
          frontUpperArmAngle = _lerp(0.46, -0.22, t);
          frontForearmBend = _lerp(-0.06, -0.45, t);
          backUpperArmAngle = _lerp(2.65, 2.30, t);
          wristBladePitch = _lerp(0.18, -0.35, t);
        } else {
          frontUpperArmAngle = _lerp(-0.34, -0.22, t);
          frontForearmBend = _lerp(-0.18, -0.45, t);
          backUpperArmAngle = _lerp(2.02, 2.30, t);
          wristBladePitch = _lerp(-0.52, -0.35, t);
        }
      }
    } else if (!disableAnimations) {
      // Subtle idle combat breathing & ready weapon sway.
      crouchNorm = (idleBreath * 0.5 + 0.5) * 0.12;
      torsoLean = 0.08 + idleBreath * 0.03;
      frontUpperArmAngle = -0.22 + idleBreath * 0.05;
      frontForearmBend = -0.45 - idleBreath * 0.04;
      backUpperArmAngle = 2.30 - idleBreath * 0.05;
      wristBladePitch = -0.35 + idleBreath * 0.04;
    }

    // Core skeleton geometry with fixed bone lengths.
    final heroX = baseHeroX + dashNorm * dashSpan;
    final hipY = groundY - unit * (0.38 - 0.045 * crouchNorm);
    final hip = Offset(heroX, hipY);

    final torsoLen = unit * 0.34;
    final shoulder = Offset(
      hip.dx + math.sin(torsoLean) * torsoLen,
      hip.dy - math.cos(torsoLean) * torsoLen,
    );
    final torsoMid = Offset(
      (hip.dx + shoulder.dx) * 0.5 + math.sin(torsoLean) * unit * 0.02,
      (hip.dy + shoulder.dy) * 0.5,
    );

    final headRadius = unit * 0.115;
    final headCenter = Offset(
      shoulder.dx + math.sin(torsoLean) * (headRadius * 1.32),
      shoulder.dy - math.cos(torsoLean) * (headRadius * 1.32),
    );

    // Grounded combat stance legs (front foot steps out on strike).
    final frontStep = math.max(0.0, dashNorm) * unit * 0.11;
    final backAnchor = math.max(0.0, dashNorm) * unit * 0.04;
    final backFoot = Offset(heroX - unit * 0.18 - backAnchor, groundY);
    final frontFoot = Offset(heroX + unit * 0.18 + frontStep, groundY);

    final backKnee = Offset(
      (hip.dx + backFoot.dx) * 0.5 - unit * (0.02 + 0.03 * crouchNorm),
      (hip.dy + backFoot.dy) * 0.5 - unit * 0.01,
    );
    final frontKnee = Offset(
      (hip.dx + frontFoot.dx) * 0.5 + unit * (0.04 + 0.04 * crouchNorm),
      (hip.dy + frontFoot.dy) * 0.5 - unit * 0.01,
    );

    // Fixed-length angle-driven arms + held weapon vector.
    final upperArmLen = unit * 0.19;
    final forearmLen = unit * 0.19;

    final frontElbow = Offset(
      shoulder.dx + math.cos(frontUpperArmAngle) * upperArmLen,
      shoulder.dy + math.sin(frontUpperArmAngle) * upperArmLen,
    );
    final frontForearmAngle = frontUpperArmAngle + frontForearmBend;
    final frontHand = Offset(
      frontElbow.dx + math.cos(frontForearmAngle) * forearmLen,
      frontElbow.dy + math.sin(frontForearmAngle) * forearmLen,
    );
    final weaponAngle = frontForearmAngle + wristBladePitch;
    final weaponLen = unit * 0.36;
    final weaponTip = Offset(
      frontHand.dx + math.cos(weaponAngle) * weaponLen,
      frontHand.dy + math.sin(weaponAngle) * weaponLen,
    );

    final backElbow = Offset(
      shoulder.dx + math.cos(backUpperArmAngle) * (upperArmLen * 0.92),
      shoulder.dy + math.sin(backUpperArmAngle) * (upperArmLen * 0.92),
    );
    final backForearmAngle = backUpperArmAngle + backForearmBend;
    final backHand = Offset(
      backElbow.dx + math.cos(backForearmAngle) * (forearmLen * 0.88),
      backElbow.dy + math.sin(backForearmAngle) * (forearmLen * 0.88),
    );

    return _StickmanRig._(
      unit: unit,
      hip: hip,
      shoulder: shoulder,
      headRadius: headRadius,
      headCenter: headCenter,
      torsoMid: torsoMid,
      backKnee: backKnee,
      backFoot: backFoot,
      frontKnee: frontKnee,
      frontFoot: frontFoot,
      backElbow: backElbow,
      backHand: backHand,
      frontElbow: frontElbow,
      frontHand: frontHand,
      weaponTip: weaponTip,
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
  static double _easeOutCubic(double t) {
    final inv = 1.0 - t.clamp(0.0, 1.0);
    return 1.0 - inv * inv * inv;
  }

  static double _easeOutExpo(double t) {
    final c = t.clamp(0.0, 1.0);
    return c >= 1.0 ? 1.0 : 1.0 - math.pow(2.0, -10.0 * c).toDouble();
  }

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
  final Offset weaponTip;
}
