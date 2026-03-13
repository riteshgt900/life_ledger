import 'package:intl/intl.dart';

class AppFormat {
  const AppFormat._();

  /// Formats currency with smart abbreviation for high values (Rupees/Crores/Lakhs).
  /// < 1L: ₹99,999
  /// 1L - 1Cr: ₹1.5L
  /// 1Cr - 100Cr: ₹12.5Cr
  /// > 100Cr: ₹2.5KCr
  static String smartCurrency(double amount, {String symbol = '₹'}) {
    final absAmount = amount.abs();
    final sign = amount < 0 ? '-' : '';
    
    String formatted;
    if (absAmount < 100000) {
      formatted = NumberFormat.currency(symbol: symbol, decimalDigits: 0).format(absAmount);
    } else if (absAmount < 10000000) {
      // Lakhs
      formatted = '$symbol${(absAmount / 100000).toStringAsFixed(1)}L';
    } else if (absAmount < 10000000000) {
      // Crores (up to 999.9Cr)
      formatted = '$symbol${(absAmount / 10000000).toStringAsFixed(1)}Cr';
    } else {
      // Thousand Crores / Billions (KCr)
      formatted = '$symbol${(absAmount / 10000000000).toStringAsFixed(1)}KCr';
    }

    // Clean up ".0" if present
    formatted = formatted.replaceAll('.0', '');
    return '$sign$formatted';
  }

  /// Compact currency for smaller UI chips
  static String compactCurrency(double amount) {
    return NumberFormat.compactSimpleCurrency(locale: 'en_IN').format(amount);
  }
}
