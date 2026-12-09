import 'package:decimal/decimal.dart';
import 'package:decimal/intl.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inrFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _numberFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '',
    decimalDigits: 2,
  );

  /// Formats an exact [Decimal] into Indian Rupee format (e.g., ₹1,25,450.50).
  static String formatINR(Decimal value) {
    return _inrFormatter.format(DecimalIntl(value));
  }

  /// Formats a signed [Decimal] change with explicit + or - prefix (e.g., +₹14.25 or -₹8.10).
  static String formatSignedINR(Decimal value) {
    if (value > Decimal.zero) {
      return '+${_inrFormatter.format(DecimalIntl(value))}';
    } else if (value < Decimal.zero) {
      return '-${_inrFormatter.format(DecimalIntl(value.abs()))}';
    }
    return _inrFormatter.format(DecimalIntl(Decimal.zero));
  }

  /// Formats a plain decimal without currency symbol (e.g., 2,950.00).
  static String formatPlain(Decimal value) {
    return _numberFormatter.format(DecimalIntl(value)).trim();
  }

  /// Formats a percentage value with explicit + or - prefix (e.g., +1.45% or -0.82%).
  static String formatPercentage(Decimal pct) {
    final rounded = pct.round(scale: 2);
    final formatted = _numberFormatter
        .format(DecimalIntl(rounded.abs()))
        .trim();
    if (rounded > Decimal.zero) {
      return '+$formatted%';
    } else if (rounded < Decimal.zero) {
      return '-$formatted%';
    }
    return '0.00%';
  }
}
