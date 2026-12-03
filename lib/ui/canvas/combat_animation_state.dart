import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// A single sumi-e ink splatter droplet emitted on impact.
class InkParticle {
  InkParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.age,
    required this.lifetime,
    required this.isCrit,
  });

  /// Normalized position relative to enemy impact center (in `unit` multiples).
  double x;
  double y;

  /// Velocity in `unit` per second.
  double vx;
  double vy;

  /// Base droplet radius in `unit` multiples.
  final double radius;

  /// Elapsed lifetime in seconds.
  double age;
  final double lifetime;
  final bool isCrit;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isAlive => age < lifetime;
}

/// 60fps visual-only animation state decoupled from the 20Hz combat logic tick.
///
/// Passed directly as `CustomPainter(repaint: animState)` so visual frames
/// repaint only the combat canvas without rebuilding the Flutter widget tree.
class CombatAnimationState extends ChangeNotifier {
  CombatAnimationState({int seed = 42}) : _rng = math.Random(seed);

  /// Maximum visual attack cadence (full swing duration in seconds).
  static const double baseSwingDuration = 0.34;

  /// Hitstop freeze duration in seconds on critical strikes.
  static const double critHitstopDuration = 0.048;

  /// Cap on live ink droplets to guarantee O(1) memory and fast paint.
  static const int maxParticles = 28;

  final math.Random _rng;

  double _elapsedSeconds = 0.0;
  double _attackProgress = 1.0; // 1.0 = idle/finished, 0..1 = active swing
  double _swingDuration = baseSwingDuration;
  int _comboStep = 0; // Alternates 0 (overhead cleave) / 1 (rising slash)
  double _hitstopRemaining = 0.0;

  double _enemyRecoil = 0.0; // 0..1 knockback displacement
  double _enemyRecoilVelocity = 0.0;
  double _cameraKickX = 0.0;
  double _cameraKickY = 0.0;

  double _trailingHpFraction = 1.0;
  double _hpTrailHoldRemaining = 0.0;

  int _comboCount = 0;
  double _comboDecayRemaining = 0.0;

  double? _tapNormalizedX;
  double? _tapNormalizedY;
  double _tapRippleProgress = 1.0;

  final List<InkParticle> _particles = <InkParticle>[];

  /// Total elapsed visual time in seconds (drives idle breathing & stepped ink boil).
  double get elapsedSeconds => _elapsedSeconds;

  /// Stepped ~7 fps seed for authentic hand-drawn ink boil (not 20Hz static noise).
  int get boilFrame => (_elapsedSeconds * 7.0).floor();

  /// Normalized swing progress in `[0.0, 1.0]`. `1.0` means resting in combat stance.
  double get attackProgress => _attackProgress;

  /// True while an active attack swing is playing.
  bool get isAttacking => _attackProgress < 1.0;

  /// Alternates `0` and `1` across consecutive attacks for combo variety.
  int get comboStep => _comboStep;

  /// True during brief impact freeze-frame on crits.
  bool get isInHitstop => _hitstopRemaining > 0.0;

  /// Enemy knockback intensity (`0.0` at rest, peaks around `1.0` on hit).
  double get enemyRecoil => _enemyRecoil.clamp(0.0, 1.2);

  /// Directional impact camera kick in dp.
  double get cameraKickX => _cameraKickX;
  double get cameraKickY => _cameraKickY;

  /// Delayed white/crimson HP ghost bar fraction for chunky hit readability.
  double get trailingHpFraction => _trailingHpFraction;

  /// Consecutive combat hit chain (decays after 2.2s of inactivity).
  int get comboCount => _comboCount;

  /// Normalized tap ripple coordinates (`0..1`) and progress (`0..1`, `1` = inactive).
  double? get tapNormalizedX => _tapNormalizedX;
  double? get tapNormalizedY => _tapNormalizedY;
  double get tapRippleProgress => _tapRippleProgress;

  /// Active ink splatter particles in unit-normalized impact coordinates.
  List<InkParticle> get particles => _particles;

  /// True while any transient 60fps animation is still settling.
  bool hasActiveMotion(double targetEnemyHpFraction) {
    final targetHp = targetEnemyHpFraction.clamp(0.0, 1.0);
    return _attackProgress < 1.0 ||
        _hitstopRemaining > 0.0 ||
        _enemyRecoil > 0.001 ||
        _enemyRecoilVelocity.abs() > 0.001 ||
        _cameraKickX != 0.0 ||
        _cameraKickY != 0.0 ||
        _tapRippleProgress < 1.0 ||
        _particles.isNotEmpty ||
        (_trailingHpFraction - targetHp).abs() > 0.002;
  }

  /// Records a manual arena tap / strike button press for sumi-e ripple feedback.
  void triggerTapRipple({
    double normalizedX = 0.72,
    double normalizedY = 0.58,
  }) {
    _tapNormalizedX = normalizedX.clamp(0.05, 0.95);
    _tapNormalizedY = normalizedY.clamp(0.08, 0.92);
    _tapRippleProgress = 0.0;
    notifyListeners();
  }

  /// Triggers a new visual attack swing + impact feedback.
  ///
  /// When attack speed exceeds visual cadence, smoothly chains into the next
  /// combo swing once past the strike peak instead of vibrating in place.
  void triggerAttack({
    required bool isCrit,
    required double currentEnemyHpFraction,
  }) {
    // Allow re-triggering if idle or past the strike peak (0.42) so rapid
    // late-game attack speeds chain fluidly into alternating combo swings.
    if (_attackProgress >= 0.42) {
      _comboStep = (_comboStep + 1) % 2;
      _attackProgress = 0.0;
      _swingDuration = isCrit ? baseSwingDuration * 1.08 : baseSwingDuration;
    }

    // Enemy knockback impulse.
    _enemyRecoil = math.min(1.15, _enemyRecoil + (isCrit ? 0.95 : 0.55));
    _enemyRecoilVelocity = isCrit ? 4.5 : 2.8;

    // Directional camera kick (rightward/downward along the strike vector).
    final kickScale = isCrit ? 4.2 : 1.8;
    _cameraKickX = kickScale;
    _cameraKickY = (_comboStep == 0 ? 0.65 : -0.55) * kickScale;

    if (isCrit) {
      _hitstopRemaining = critHitstopDuration;
    }

    // Hold trailing HP bar briefly before draining down to new HP.
    if (currentEnemyHpFraction < _trailingHpFraction) {
      _hpTrailHoldRemaining = isCrit ? 0.28 : 0.16;
    } else {
      _trailingHpFraction = currentEnemyHpFraction;
    }

    _comboCount += 1;
    _comboDecayRemaining = 2.2;

    _spawnImpactParticles(count: isCrit ? 12 : 6, isCrit: isCrit);
    notifyListeners();
  }

  /// Syncs target enemy HP (e.g. when a new enemy spawns at full HP).
  void syncEnemyHp(double enemyHpFraction) {
    final clamped = enemyHpFraction.clamp(0.0, 1.0);
    if (clamped > _trailingHpFraction) {
      _trailingHpFraction = clamped;
      _hpTrailHoldRemaining = 0.0;
    }
  }

  /// Advances all visual animations by [dtSeconds] (clamped to avoid huge jumps).
  void step(double dtSeconds, {required double targetEnemyHpFraction}) {
    final dt = dtSeconds.clamp(0.0, 0.05);
    if (dt <= 0.0) return;

    _elapsedSeconds += dt;

    // Hitstop pauses rig motion briefly while keeping particles/camera alive.
    final inHitstop = _hitstopRemaining > 0.0;
    if (inHitstop) {
      _hitstopRemaining = math.max(0.0, _hitstopRemaining - dt);
    }

    if (!inHitstop && _attackProgress < 1.0) {
      _attackProgress = math.min(1.0, _attackProgress + dt / _swingDuration);
    }

    // Critically damped spring-like decay for enemy recoil.
    if (!inHitstop &&
        (_enemyRecoil > 0.001 || _enemyRecoilVelocity.abs() > 0.001)) {
      const stiffness = 110.0;
      const damping = 18.0;
      final accel = -stiffness * _enemyRecoil - damping * _enemyRecoilVelocity;
      _enemyRecoilVelocity += accel * dt;
      _enemyRecoil = math.max(0.0, _enemyRecoil + _enemyRecoilVelocity * dt);
      if (_enemyRecoil < 0.002 && _enemyRecoilVelocity.abs() < 0.02) {
        _enemyRecoil = 0.0;
        _enemyRecoilVelocity = 0.0;
      }
    }

    // Exponential decay on directional camera kick.
    final kickDecay = math.exp(-22.0 * dt);
    _cameraKickX *= kickDecay;
    _cameraKickY *= kickDecay;
    if (_cameraKickX.abs() < 0.05) _cameraKickX = 0.0;
    if (_cameraKickY.abs() < 0.05) _cameraKickY = 0.0;

    // Delayed enemy HP ghost bar drain.
    final clampedTargetHp = targetEnemyHpFraction.clamp(0.0, 1.0);
    if (clampedTargetHp > _trailingHpFraction) {
      _trailingHpFraction = clampedTargetHp;
      _hpTrailHoldRemaining = 0.0;
    } else if (_trailingHpFraction > clampedTargetHp) {
      if (_hpTrailHoldRemaining > 0.0) {
        _hpTrailHoldRemaining = math.max(0.0, _hpTrailHoldRemaining - dt);
      } else {
        _trailingHpFraction = math.max(
          clampedTargetHp,
          _trailingHpFraction - dt * 1.45,
        );
      }
    }

    if (_tapRippleProgress < 1.0) {
      _tapRippleProgress = math.min(1.0, _tapRippleProgress + dt / 0.28);
    }

    if (_comboDecayRemaining > 0.0) {
      _comboDecayRemaining = math.max(0.0, _comboDecayRemaining - dt);
      if (_comboDecayRemaining <= 0.0 && _comboCount > 0) {
        _comboCount = 0;
      }
    }

    // Update ink splatter droplets (continue moving even during hitstop for juice).
    if (_particles.isNotEmpty) {
      const gravity = 3.2; // units/s^2 downward
      final drag = math.exp(-3.5 * dt);
      for (var i = _particles.length - 1; i >= 0; i--) {
        final p = _particles[i];
        p.age += dt;
        if (!p.isAlive) {
          _particles.removeAt(i);
          continue;
        }
        p.vx *= drag;
        p.vy = p.vy * drag + gravity * dt;
        p.x += p.vx * dt;
        p.y += p.vy * dt;
      }
    }

    notifyListeners();
  }

  /// Resets transient motion state (e.g. when `disableAnimations` is toggled on).
  void reset() {
    _attackProgress = 1.0;
    _hitstopRemaining = 0.0;
    _enemyRecoil = 0.0;
    _enemyRecoilVelocity = 0.0;
    _cameraKickX = 0.0;
    _cameraKickY = 0.0;
    _tapRippleProgress = 1.0;
    _comboCount = 0;
    _comboDecayRemaining = 0.0;
    _particles.clear();
    notifyListeners();
  }

  void _spawnImpactParticles({required int count, required bool isCrit}) {
    for (var i = 0; i < count; i++) {
      if (_particles.length >= maxParticles) {
        _particles.removeAt(0);
      }
      // Spray mostly away from the hero (rightward & upward cone).
      final angle = -math.pi * 0.55 + _rng.nextDouble() * math.pi * 0.95;
      final speed =
          (isCrit ? 1.15 : 0.72) + _rng.nextDouble() * (isCrit ? 1.25 : 0.75);
      _particles.add(
        InkParticle(
          x: (_rng.nextDouble() - 0.5) * 0.08,
          y: (_rng.nextDouble() - 0.5) * 0.14,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 0.35,
          radius: (isCrit ? 0.026 : 0.018) + _rng.nextDouble() * 0.018,
          age: 0.0,
          lifetime: (isCrit ? 0.42 : 0.28) + _rng.nextDouble() * 0.16,
          isCrit: isCrit,
        ),
      );
    }
  }
}
