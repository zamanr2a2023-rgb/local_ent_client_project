import 'dart:developer' as developer;

import 'package:flutter/material.dart';

class FormFieldFocusTarget {
  const FormFieldFocusTarget({
    required this.fieldKey,
    required this.focusNode,
  });

  final GlobalKey<FormFieldState<String>> fieldKey;
  final FocusNode focusNode;
}

class FormFocusHelper {
  const FormFocusHelper._();

  static Future<bool> focusFirstInvalidOnSubmit({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required List<FormFieldFocusTarget> orderedTargets,
  }) async {
    final isValid = formKey.currentState?.validate() ?? false;
    if (isValid) {
      return true;
    }

    for (final target in orderedTargets) {
      final fieldState = target.fieldKey.currentState;
      if (fieldState == null || !fieldState.hasError) {
        continue;
      }
      developer.log(
        'Form inválido no primeiro campo com erro. A focar campo.',
        name: 'FormFocusHelper',
      );
      final fieldContext = target.fieldKey.currentContext;
      if (fieldContext != null) {
        await Scrollable.ensureVisible(
          fieldContext,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: 0.12,
        );
      }
      if (context.mounted) {
        target.focusNode.requestFocus();
      }
      return false;
    }

    return false;
  }
}
