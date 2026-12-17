/// Custom exception class to handle various format-related errors.
class AppFormatException implements Exception {
  /// The error message associated with the exception.
  final String message;

  /// Default constructor with a generic error message.
  const AppFormatException([
    this.message = 'An unexpected format error occurred. Please check your input.',
  ]);

  /// Create a format exception from a specific error message.
  factory AppFormatException.fromMessage(String message) {
    return AppFormatException(message);
  }

  /// Get the corresponding error message.
  String get formattedMessage => message;

  /// Create a format exception from a specific error code.
  factory AppFormatException.fromCode(String code) {
    switch (code) {
      case 'invalid-email-format':
        return const AppFormatException(
          'The email address format is invalid. Please enter a valid email.',
        );
      case 'invalid-phone-number-format':
        return const AppFormatException(
          'The provided phone number format is invalid. Please enter a valid number.',
        );
      case 'invalid-date-format':
        return const AppFormatException(
          'The date format is invalid. Please enter a valid date.',
        );
      case 'invalid-time-format':
        return const AppFormatException(
          'The time format is invalid. Please enter a valid time.',
        );
      case 'invalid-datetime-format':
        return const AppFormatException(
          'The date and time format is invalid. Please enter a valid date and time.',
        );
      case 'invalid-url-format':
        return const AppFormatException(
          'The URL format is invalid. Please enter a valid URL.',
        );
      case 'invalid-credit-card-format':
        return const AppFormatException(
          'The credit card format is invalid. Please enter a valid card number.',
        );
      case 'invalid-cvv-format':
        return const AppFormatException(
          'The CVV format is invalid. Please enter a valid security code.',
        );
      case 'invalid-expiry-date-format':
        return const AppFormatException(
          'The card expiry date format is invalid. Please use MM/YY format.',
        );
      case 'invalid-numeric-format':
        return const AppFormatException(
          'The input should be a valid numeric format.',
        );
      case 'invalid-currency-format':
        return const AppFormatException(
          'The currency or price format is invalid. Please enter a valid amount.',
        );
      case 'invalid-postal-code-format':
      case 'invalid-zip-code-format':
        return const AppFormatException(
          'The postal or ZIP code format is invalid. Please enter a valid code.',
        );
      case 'invalid-json-format':
        return const AppFormatException(
          'The JSON data format is invalid or malformed.',
        );
      case 'invalid-base64-format':
        return const AppFormatException(
          'The Base64 string format is invalid.',
        );
      case 'invalid-hex-color-format':
        return const AppFormatException(
          'The hex color format is invalid. Please use a valid hex code (e.g., #FFFFFF).',
        );
      case 'invalid-uuid-format':
        return const AppFormatException(
          'The UUID format is invalid.',
        );
      case 'invalid-otp-format':
        return const AppFormatException(
          'The verification code format is invalid. Please enter a valid OTP.',
        );
      case 'invalid-password-format':
        return const AppFormatException(
          'The password format does not meet the required criteria.',
        );
      case 'invalid-username-format':
        return const AppFormatException(
          'The username format is invalid. Use only allowed characters.',
        );
      case 'invalid-file-format':
        return const AppFormatException(
          'The file format is invalid or unsupported.',
        );
      case 'invalid-image-format':
        return const AppFormatException(
          'The image format is invalid. Please use a supported image type.',
        );
      case 'empty-input':
      case 'missing-required-field':
        return const AppFormatException(
          'A required input is empty or missing.',
        );
      default:
        return const AppFormatException();
    }
  }

  @override
  String toString() => message;
}
