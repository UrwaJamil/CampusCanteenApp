import 'package:flutter/services.dart';

/// Card number: digits only, max 16, a space after every 4 digits
/// ("1253 4567 8901 2345"). The caret is kept at the end.
class CardNumberInputFormatter extends TextInputFormatter {
  const CardNumberInputFormatter();

  static const int maxDigits = 16;
  static const int groupSize = 4;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % groupSize == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Expiry: digits only, max 6 (MMYYYY), "/" inserted after the month once
/// the year starts ("12" → "12", "122" → "12/2", "122030" → "12/2030").
class ExpiryDateInputFormatter extends TextInputFormatter {
  const ExpiryDateInputFormatter();

  static const int maxDigits = 6;
  static const int monthDigits = 2;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    final text = digits.length > monthDigits
        ? '${digits.substring(0, monthDigits)}/${digits.substring(monthDigits)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// CVV: digits only, max 4.
class CvvInputFormatters {
  CvvInputFormatters._();

  static const int maxDigits = 4;

  static final List<TextInputFormatter> all = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(maxDigits),
  ];
}
