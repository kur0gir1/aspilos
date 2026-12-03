import 'dart:math' as math;

/// Normalized scientific-notation number ($m \times 10^e$) preventing IEEE 754 overflow.
///
/// Invariants:
/// - Zero is represented strictly as `mantissa == 0.0 && exponent == 0`.
/// - Non-zero values satisfy `1.0 <= mantissa < 10.0` with finite `mantissa`.
class BigNum implements Comparable<BigNum> {
  const BigNum._(this.mantissa, this.exponent);

  static const BigNum zero = BigNum._(0.0, 0);
  static const BigNum one = BigNum._(1.0, 0);

  /// Addition precision cutoff: operands more than 15 orders of magnitude smaller
  /// than the larger operand are dropped to keep simulation ticks O(1).
  static const int _additionPrecisionCutoff = 15;

  final double mantissa;
  final int exponent;

  bool get isZero => mantissa == 0.0 && exponent == 0;

  /// Normalizes [mantissa] * 10^[exponent] into `[1.0, 10.0)` or [BigNum.zero].
  ///
  /// Non-finite values trigger an assertion in debug mode and clamp to [BigNum.zero]
  /// (invoking [onAnomaly] if provided) in release mode.
  factory BigNum.normalize(
    double mantissa,
    int exponent, {
    void Function(String code)? onAnomaly,
  }) {
    assert(mantissa.isFinite, 'BigNum mantissa must be finite');
    if (!mantissa.isFinite) {
      onAnomaly?.call('non_finite_mantissa');
      return BigNum.zero;
    }
    if (mantissa <= 0.0) {
      return BigNum.zero;
    }

    var m = mantissa;
    var e = exponent;
    if (m >= 10.0 || m < 1.0) {
      final shift = (math.log(m) / math.ln10).floor();
      // Split large shifts into two halves so 10^shift never underflows/overflows double.
      if (shift.abs() > 300) {
        final half = shift ~/ 2;
        m /= math.pow(10.0, half).toDouble();
        m /= math.pow(10.0, shift - half).toDouble();
      } else if (shift != 0) {
        m /= math.pow(10.0, shift).toDouble();
      }
      e += shift;
    }

    while (m >= 10.0) {
      m /= 10.0;
      e += 1;
    }
    while (m > 0.0 && m < 1.0) {
      m *= 10.0;
      e -= 1;
    }

    if (!m.isFinite || m <= 0.0) {
      onAnomaly?.call('normalization_overflow');
      return BigNum.zero;
    }
    return BigNum._(m, e);
  }

  /// Validates persisted or imported parts without throwing; returns `null` if invalid.
  static BigNum? tryFromParts(
    double mantissa,
    int exponent, {
    int maxAbsExponent = 1000000,
  }) {
    if (!mantissa.isFinite || mantissa < 0.0) {
      return null;
    }
    if (exponent.abs() > maxAbsExponent) {
      return null;
    }
    if (mantissa == 0.0) {
      return exponent == 0 ? BigNum.zero : null;
    }
    final normalized = BigNum.normalize(mantissa, exponent);
    if (normalized.exponent.abs() > maxAbsExponent) {
      return null;
    }
    return normalized;
  }

  factory BigNum.fromDouble(
    double value, {
    void Function(String code)? onAnomaly,
  }) {
    return BigNum.normalize(value, 0, onAnomaly: onAnomaly);
  }

  factory BigNum.fromInt(int value) {
    if (value <= 0) return BigNum.zero;
    return BigNum.normalize(value.toDouble(), 0);
  }

  /// Computes `base^exp` in log10 space so high floors never overflow `double`.
  static BigNum powBase(double base, num exp) {
    assert(base.isFinite && exp.isFinite, 'powBase inputs must be finite');
    if (!base.isFinite || !exp.isFinite) return BigNum.zero;
    if (exp == 0) return BigNum.one;
    if (base <= 0.0) return BigNum.zero;

    final log10Val = exp.toDouble() * (math.log(base) / math.ln10);
    if (!log10Val.isFinite) return BigNum.zero;
    final e = log10Val.floor();
    final frac = log10Val - e;
    final m = math.pow(10.0, frac).toDouble();
    return BigNum.normalize(m, e);
  }

  @override
  int compareTo(BigNum other) {
    if (isZero && other.isZero) return 0;
    if (isZero) return -1;
    if (other.isZero) return 1;
    final expCmp = exponent.compareTo(other.exponent);
    if (expCmp != 0) return expCmp;
    return mantissa.compareTo(other.mantissa);
  }

  bool operator <(BigNum other) => compareTo(other) < 0;
  bool operator <=(BigNum other) => compareTo(other) <= 0;
  bool operator >(BigNum other) => compareTo(other) > 0;
  bool operator >=(BigNum other) => compareTo(other) >= 0;

  BigNum operator +(BigNum other) {
    if (isZero) return other;
    if (other.isZero) return this;
    final diff = exponent - other.exponent;
    if (diff > _additionPrecisionCutoff) return this;
    if (diff < -_additionPrecisionCutoff) return other;
    if (diff >= 0) {
      final shifted = other.mantissa * math.pow(10.0, -diff).toDouble();
      return BigNum.normalize(mantissa + shifted, exponent);
    } else {
      final shifted = mantissa * math.pow(10.0, diff).toDouble();
      return BigNum.normalize(other.mantissa + shifted, other.exponent);
    }
  }

  /// Clamps underflow to [BigNum.zero] so progression inventories never go negative.
  BigNum operator -(BigNum other) {
    if (this <= other) return BigNum.zero;
    final diff = exponent - other.exponent;
    if (diff > _additionPrecisionCutoff) return this;
    final shifted = other.mantissa * math.pow(10.0, -diff).toDouble();
    return BigNum.normalize(mantissa - shifted, exponent);
  }

  BigNum operator *(BigNum other) {
    if (isZero || other.isZero) return BigNum.zero;
    return BigNum.normalize(
      mantissa * other.mantissa,
      exponent + other.exponent,
    );
  }

  BigNum operator /(BigNum other) {
    if (other.isZero) {
      throw ArgumentError.value(other, 'other', 'Division by zero');
    }
    if (isZero) return BigNum.zero;
    return BigNum.normalize(
      mantissa / other.mantissa,
      exponent - other.exponent,
    );
  }

  BigNum scale(double factor) {
    assert(factor.isFinite, 'BigNum scale factor must be finite');
    if (!factor.isFinite || factor <= 0.0 || isZero) {
      return BigNum.zero;
    }
    return this * BigNum.fromDouble(factor);
  }

  BigNum floor() {
    if (isZero || exponent < 0) return BigNum.zero;
    if (exponent >= _additionPrecisionCutoff) return this;
    return BigNum.fromDouble(toDouble().floorToDouble());
  }

  double toDouble() {
    if (isZero || exponent < -308) return 0.0;
    if (exponent > 308) return double.infinity;
    return mantissa * math.pow(10.0, exponent).toDouble();
  }

  /// Computes `this / other` as a `double`, avoiding intermediate overflow when
  /// both operands exceed `1e308`.
  double ratioTo(BigNum other) {
    if (other.isZero) return double.infinity;
    if (isZero) return 0.0;
    return (this / other).toDouble();
  }

  static const List<String> _compactSuffixes = <String>[
    '',
    'K',
    'M',
    'B',
    'T',
    'Qa',
    'Qi',
    'Sx',
    'Sp',
    'Oc',
    'No',
    'Dc',
  ];

  String formatCompact() {
    if (isZero) return '0';
    if (exponent < 3) {
      final val = toDouble();
      if (exponent >= 0 && (val - val.roundToDouble()).abs() < 1e-9) {
        return val.round().toString();
      }
      return val.toStringAsFixed(exponent < 0 ? 2 : 1);
    }
    var tier = exponent ~/ 3;
    final rem = exponent % 3;
    var scaled = mantissa * (rem == 0 ? 1.0 : (rem == 1 ? 10.0 : 100.0));
    if (scaled >= 999.995) {
      scaled /= 1000.0;
      tier += 1;
    }
    if (tier < _compactSuffixes.length) {
      return '${scaled.toStringAsFixed(2)}${_compactSuffixes[tier]}';
    }
    return '${mantissa.toStringAsFixed(2)}e$exponent';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BigNum &&
            mantissa == other.mantissa &&
            exponent == other.exponent);
  }

  @override
  int get hashCode => Object.hash(mantissa, exponent);

  @override
  String toString() =>
      isZero ? '0' : '${mantissa.toStringAsFixed(4)}e$exponent';
}
