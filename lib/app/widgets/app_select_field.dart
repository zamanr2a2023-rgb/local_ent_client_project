import 'package:flutter/material.dart';

import '../theme/semantic/app_spacing_semantics.dart';

class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.isExpanded = true,
    this.enabled = true,
    this.debugLabel,
  });

  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final bool isExpanded;
  final bool enabled;
  final String? debugLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedOnChanged = enabled && onChanged != null
        ? (T? selection) {
            debugPrint(
              'AppSelectField: ${debugLabel ?? labelText ?? 'selection'} changed to $selection',
            );
            onChanged?.call(selection);
          }
        : null;

    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: resolvedOnChanged,
      isExpanded: isExpanded,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        contentPadding: AppSpacingSemantics.control.paddingRegular,
      ).applyDefaults(theme.inputDecorationTheme),
    );
  }
}
