import 'package:intl/intl.dart';

/// Indian money/area formatting — wireframes §1.1 and §10.3.
///
/// - Full amounts use Indian digit grouping: ₹1,20,000 / ₹1,20,00,000
/// - Big sale prices use Lakh/Crore shorthand: ₹85 L / ₹1.85 Cr
/// - Rent lines: ₹45,000/mo
class Formatters {
  Formatters._();

  static final NumberFormat _inrFull =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final NumberFormat _grouped = NumberFormat.decimalPattern('en_IN');

  /// Full INR with Indian grouping, e.g. ₹1,20,00,000 / ₹45,000.
  static String inr(num value) => _inrFull.format(value);

  /// Shorthand for big numbers: ₹1.85 Cr / ₹85 L, falls back to full.
  static String inrShort(num value) {
    if (value >= 10000000) {
      return '₹${_trim(value / 10000000)} Cr';
    }
    if (value >= 100000) {
      return '₹${_trim(value / 100000)} L';
    }
    return inr(value);
  }

  /// Rent price line, e.g. ₹45,000/mo.
  static String rent(num pricePerMonth) => '${inr(pricePerMonth)}/mo';

  /// Area in sq ft, e.g. 1,650 sq ft.
  static String area(num sqft) => '${_grouped.format(sqft)} sq ft';

  /// 1.85 -> "1.85", 85.00 -> "85", 12.50 -> "12.5"
  static String _trim(double v) {
    var s = v.toStringAsFixed(2);
    s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return s;
  }
}
