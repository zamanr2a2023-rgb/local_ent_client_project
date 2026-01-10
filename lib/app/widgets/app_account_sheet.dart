import 'package:flutter/material.dart';

import '../l10n/app_localizations_ext.dart';
import '../theme/primitives/app_size_primitives.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/typography.dart';
import 'app_bottom_sheet.dart';
import 'app_list_tile.dart';

class AppAccountSheet extends StatelessWidget {
  const AppAccountSheet({
    super.key,
    required this.userName,
    required this.onSignOut,
  });

  final String userName;
  final VoidCallback onSignOut;

  static Future<void> show({
    required BuildContext context,
    required String userName,
    required VoidCallback onSignOut,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      title: context.l10n.accountSheetTitle,
      subtitle: context.l10n.accountSheetSubtitle,
      child: AppAccountSheet(
        userName: userName,
        onSignOut: onSignOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppListTile(
          title: userName,
          subtitle: context.l10n.accountSheetSignedInLabel,
          leading: CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Text(_initialsFor(userName)),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
          child: Text(
            context.l10n.accountSheetPreferencesHint,
            style: textTheme.caption.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Divider(height: 1),
        AppListTile(
          title: context.l10n.logoutAction,
          leading: Icon(
            Icons.logout,
            color: colorScheme.error,
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: AppSizePrimitives.iconSm,
            color: colorScheme.onSurfaceVariant,
          ),
          onTap: () {
            Navigator.of(context).pop();
            onSignOut();
          },
        ),
      ],
    );
  }

  String _initialsFor(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.characters.first.toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}
