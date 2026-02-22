import 'package:flutter/services.dart';

import '../../../../core/domain/value_objects/money.dart';
import 'admin_tariff_money_codec.dart';

class AdminTariffMoneyInputFormatter extends TextInputFormatter {
  const AdminTariffMoneyInputFormatter({
    required this.codec,
    required this.currency,
    required this.locale,
  });

  final AdminTariffMoneyCodec codec;
  final CurrencyCode currency;
  final String locale;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text == oldValue.text) {
      return newValue;
    }
    if (newValue.text.isEmpty || !_containsDigits(newValue.text)) {
      return TextEditingValue.empty;
    }

    final digitsBeforeCaret = _countDigitsBeforeOffset(
      newValue.text,
      newValue.selection.extentOffset,
    );
    final amountMinor = codec.parseToMinor(
      raw: newValue.text,
      currency: currency,
      locale: locale,
    );
    if (amountMinor == null) {
      return oldValue;
    }

    final formatted = codec.formatMinor(
      amountMinor: amountMinor,
      currency: currency,
      locale: locale,
    );
    if (formatted.isEmpty) {
      return oldValue;
    }

    final nextOffset = _resolveCaretOffset(
      formatted,
      desiredDigitCount: digitsBeforeCaret,
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: nextOffset),
      composing: TextRange.empty,
    );
  }

  bool _containsDigits(String value) {
    return RegExp(r'\d').hasMatch(value);
  }

  int _countDigitsBeforeOffset(String text, int offset) {
    final safeOffset = offset.clamp(0, text.length);
    var count = 0;
    for (var index = 0; index < safeOffset; index++) {
      if (_isDigitCodeUnit(text.codeUnitAt(index))) {
        count++;
      }
    }
    return count;
  }

  int _resolveCaretOffset(String text, {required int desiredDigitCount}) {
    if (desiredDigitCount <= 0) {
      return 0;
    }

    var seenDigits = 0;
    for (var index = 0; index < text.length; index++) {
      if (_isDigitCodeUnit(text.codeUnitAt(index))) {
        seenDigits++;
        if (seenDigits >= desiredDigitCount) {
          return index + 1;
        }
      }
    }
    return text.length;
  }

  bool _isDigitCodeUnit(int codeUnit) {
    return codeUnit >= 48 && codeUnit <= 57;
  }
}
