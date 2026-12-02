import 'package:flutter_test/flutter_test.dart';
import 'package:gharkhoj/core/utils/formatters.dart';

void main() {
  group('Formatters.inrShort', () {
    test('crore shorthand', () {
      expect(Formatters.inrShort(18500000), '₹1.85 Cr');
      expect(Formatters.inrShort(10000000), '₹1 Cr');
      expect(Formatters.inrShort(12500000), '₹1.25 Cr');
    });

    test('lakh shorthand', () {
      expect(Formatters.inrShort(8500000), '₹85 L');
      expect(Formatters.inrShort(9500000), '₹95 L');
    });

    test('falls back to full amount below 1 lakh', () {
      expect(Formatters.inrShort(45000), '₹45,000');
    });
  });

  group('Formatters.inr', () {
    test('Indian grouping', () {
      expect(Formatters.inr(45000), '₹45,000');
      expect(Formatters.inr(2500), '₹2,500');
    });
  });

  test('rent line', () {
    expect(Formatters.rent(45000), '₹45,000/mo');
  });

  test('area', () {
    expect(Formatters.area(1650), '1,650 sq ft');
  });
}
