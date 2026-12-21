import 'package:intl/intl.dart';

class AppFormatter {
  /// Format a Date into a readable string (e.g., 05-Sep-2025)
  static String formatDate(DateTime? date) {
    date ??= DateTime.now();
    return DateFormat('dd-MMM-yyyy').format(date);
  }

  /// Format a double into currency (default: USD)
  static String formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'en_US', symbol: '\$').format(amount);
  }

  /// Format phone number in Indian style: +91 98765 43210
  static String formatPhoneNumber(String phoneNumber) {
    final trimmed = phoneNumber.trim();
    if (trimmed.isEmpty) return '';

    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');

    // Standard 10-digit Indian mobile number
    if (digitsOnly.length == 10) {
      return '+91 ${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
    }
    // 11-digit number with leading 0 (e.g., 09876543210)
    if (digitsOnly.length == 11 && digitsOnly.startsWith('0')) {
      final local = digitsOnly.substring(1);
      return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
    }
    // 12-digit number with Indian country code 91 (e.g., 919876543210 / +91 98765 43210)
    if (digitsOnly.length == 12 && digitsOnly.startsWith('91')) {
      final local = digitsOnly.substring(2);
      return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
    }

    // Default: return original trimmed value
    return trimmed;
  }

  /// Format an international phone number with country code
  /// Example: +1 123 456 7890  or  +91 98765 43210
  static String internationalFormatPhoneNumber(String phoneNumber) {
  // Remove any non-digit characters
  var digitsOnly = phoneNumber.replaceAll(RegExp(r'\D'), '');

  // Extract country code (first 2 digits, e.g. "91" for India)
  String countryCode = '+${digitsOnly.substring(0, 2)}';
  digitsOnly = digitsOnly.substring(2);

  // Build formatted number
  final formattedNumber = StringBuffer();
  formattedNumber.write('$countryCode ');

  int i = 0;
    while (i < digitsOnly.length) {
      int groupLength = 2;

      // Special handling for US numbers
      if (i == 0 && countryCode == '+1') {
        groupLength = 3;
      }

      int end = i + groupLength;
      // if (end > digitsOnly.length) end = digitsOnly.length;
      formattedNumber.write(digitsOnly.substring(i, end));

      if (end < digitsOnly.length) {
        formattedNumber.write(' ');
      }
      i = end;
    }
    return formattedNumber.toString();
  }
}