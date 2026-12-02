/// Pure-Dart model for floating combat damage numbers rendered above the enemy.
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

  FloatingDamageNumber copyWith({double? ageSeconds}) {
    return FloatingDamageNumber(
      id: id,
      text: text,
      isCrit: isCrit,
      isDot: isDot,
      isExecute: isExecute,
      ageSeconds: ageSeconds ?? this.ageSeconds,
      horizontalJitter: horizontalJitter,
    );
  }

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
