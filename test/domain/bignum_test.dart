import 'package:aspilos/domain/bignum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BigNum', () {
    test('represents zero strictly and clamps non-positive inputs', () {
      expect(BigNum.zero.isZero, isTrue);
      expect(BigNum.zero.mantissa, 0.0);
      expect(BigNum.zero.exponent, 0);
      expect(BigNum.fromInt(0), BigNum.zero);
      expect(BigNum.fromInt(-42), BigNum.zero);
      expect(BigNum.fromDouble(-0.001), BigNum.zero);
    });

    test('normalizes mantissas across huge and subnormal scales', () {
      final large = BigNum.normalize(1234.5, 2);
      expect(large.mantissa, closeTo(1.2345, 1e-12));
      expect(large.exponent, 5);

      final small = BigNum.normalize(0.0045, 3);
      expect(small.mantissa, closeTo(4.5, 1e-12));
      expect(small.exponent, 0);

      final subnormal = BigNum.normalize(1e-320, 0);
      expect(subnormal.mantissa, inInclusiveRange(1.0, 9.999999999999));
      expect(subnormal.exponent, anyOf(-320, -321));

      final smallNormal = BigNum.normalize(1e-300, 0);
      expect(smallNormal.mantissa, closeTo(1.0, 1e-12));
      expect(smallNormal.exponent, -300);
    });

    test('applies 15-order precision cutoff on addition', () {
      final a = BigNum.normalize(1.0, 20);
      final tiny = BigNum.normalize(9.0, 4); // diff = 16 > 15
      expect(a + tiny, a);

      final near = BigNum.normalize(5.0, 19); // diff = 1 <= 15
      final sum = a + near;
      expect(sum.mantissa, closeTo(1.5, 1e-12));
      expect(sum.exponent, 20);
    });

    test('subtracts and clamps underflow to zero', () {
      final diff = BigNum.fromInt(100) - BigNum.fromInt(35);
      expect(diff.toDouble(), closeTo(65.0, 1e-9));

      expect(BigNum.fromInt(5) - BigNum.fromInt(10), BigNum.zero);
      expect(BigNum.fromInt(5) - BigNum.fromInt(5), BigNum.zero);
    });

    test('multiplies, divides, and guards division by zero', () {
      final a = BigNum.normalize(2.0, 500);
      final b = BigNum.normalize(3.0, 400);
      final prod = a * b;
      expect(prod.mantissa, closeTo(6.0, 1e-12));
      expect(prod.exponent, 900);

      final quot = prod / a;
      expect(quot.mantissa, closeTo(3.0, 1e-12));
      expect(quot.exponent, 400);

      expect(() => a / BigNum.zero, throwsArgumentError);
    });

    test(
      'computes powBase without IEEE 754 double overflow at floor 10000',
      () {
        final big = BigNum.powBase(1.14, 10000);
        expect(big.isZero, isFalse);
        expect(big.mantissa, inInclusiveRange(1.0, 10.0));
        expect(big.exponent, 569);
        expect(big.mantissa, closeTo(1.118, 0.01));
      },
    );

    test('ratioTo stays finite across exponents exceeding 1e308', () {
      final hp = BigNum.normalize(6.0, 5000);
      final dps = BigNum.normalize(2.0, 5000);
      expect(hp.ratioTo(dps), closeTo(3.0, 1e-12));
      expect(hp.ratioTo(BigNum.zero), double.infinity);
      expect(BigNum.zero.ratioTo(dps), 0.0);
    });

    test('floors and formats compactly', () {
      expect(BigNum.zero.formatCompact(), '0');
      expect(BigNum.fromInt(42).formatCompact(), '42');
      expect(BigNum.fromInt(1500).formatCompact(), '1.50K');
      expect(BigNum.normalize(9.99999, 5).formatCompact(), '1.00M');
      expect(BigNum.normalize(2.5, 6).formatCompact(), '2.50M');
      expect(BigNum.normalize(1.23, 9).formatCompact(), '1.23B');
      expect(BigNum.normalize(4.56, 13).formatCompact(), '45.60T');
      expect(BigNum.normalize(7.89, 15).formatCompact(), '7.89Qa');
      expect(BigNum.normalize(3.21, 33).formatCompact(), '3.21Dc');
      expect(BigNum.normalize(1.5, 36).formatCompact(), '1.50e36');
      expect(BigNum.fromDouble(12.9).floor().toDouble(), closeTo(12.0, 1e-9));
      expect(BigNum.fromDouble(0.9).floor(), BigNum.zero);
    });

    test(
      'tryFromParts rejects non-finite, negative, or out-of-range parts',
      () {
        expect(BigNum.tryFromParts(0.0, 0), BigNum.zero);
        expect(BigNum.tryFromParts(0.0, 5), isNull);
        expect(BigNum.tryFromParts(-1.0, 0), isNull);
        expect(BigNum.tryFromParts(double.nan, 0), isNull);
        expect(BigNum.tryFromParts(double.infinity, 0), isNull);
        expect(BigNum.tryFromParts(1.0, 1000001), isNull);

        final valid = BigNum.tryFromParts(25.0, 2);
        expect(valid, isNotNull);
        expect(valid!.mantissa, closeTo(2.5, 1e-12));
        expect(valid.exponent, 3);
      },
    );
  });
}
