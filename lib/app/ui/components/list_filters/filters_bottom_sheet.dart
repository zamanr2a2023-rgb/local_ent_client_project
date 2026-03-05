import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

class FiltersBottomSheet extends StatelessWidget {
  const FiltersBottomSheet({
    required this.title,
    required this.child,
    required this.onClear,
    required this.onApply,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback onClear;
  final VoidCallback onApply;

  static Future<void> show({
    required BuildContext context,
    required String title,
    required Widget child,
    required VoidCallback onClear,
    required VoidCallback onApply,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FiltersBottomSheet(
        title: title,
        onClear: onClear,
        onApply: onApply,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24 + viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s16),
            Flexible(child: child),
            const SizedBox(height: AppSpacing.s16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onClear,
                    child: Text(l10n.listFiltersClearAction),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: FilledButton(
                    onPressed: onApply,
                    child: Text(l10n.listFiltersApplyAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
