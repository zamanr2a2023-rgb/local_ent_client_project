import 'package:flutter/services.dart';

class AppInputFormatters {
  const AppInputFormatters._();

  static final TextInputFormatter integerOnly =
      FilteringTextInputFormatter.digitsOnly;

  static TextInputFormatter decimalLocalized({
    int maxDecimalDigits = 2,
  }) {
    return _LocalizedDecimalInputFormatter(
      maxDecimalDigits: maxDecimalDigits,
    );
  }

  static TextInputFormatter slugId({int maxLength = 40}) {
    return _SlugIdInputFormatter(maxLength: maxLength);
  }
}

class _LocalizedDecimalInputFormatter extends TextInputFormatter {
  _LocalizedDecimalInputFormatter({required this.maxDecimalDigits});

  final int maxDecimalDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    if (raw.isEmpty) {
      return newValue;
    }

    final normalized = raw.replaceAll(RegExp(r'\s+'), '').replaceAll('.', ',');
    final buffer = StringBuffer();
    var separatorSeen = false;
    var decimalsCount = 0;

    for (final rune in normalized.runes) {
      final char = String.fromCharCode(rune);
      final isDigit = rune >= 48 && rune <= 57;
      if (isDigit) {
        if (separatorSeen && decimalsCount >= maxDecimalDigits) {
          continue;
        }
        buffer.write(char);
        if (separatorSeen) {
          decimalsCount++;
        }
        continue;
      }
      if (char == ',' && !separatorSeen && maxDecimalDigits > 0) {
        separatorSeen = true;
        if (buffer.isEmpty) {
          buffer.write('0');
        }
        buffer.write(',');
      }
    }

    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
      composing: TextRange.empty,
    );
  }
}

class _SlugIdInputFormatter extends TextInputFormatter {
  _SlugIdInputFormatter({required this.maxLength});

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var value = newValue.text.toLowerCase();
    value = value.replaceAll(RegExp(r'\s+'), '-');
    value = value.replaceAll(RegExp('[^a-z0-9_-]'), '');
    if (value.length > maxLength) {
      value = value.substring(0, maxLength);
    }
    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
      composing: TextRange.empty,
    );
  }
}
