import 'package:flutter/material.dart';

import '../theme/semantic/app_spacing_semantics.dart';

enum AppListTileSize { compact, regular }

class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.isThreeLine = false,
    this.size = AppListTileSize.regular,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isThreeLine;
  final AppListTileSize size;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: _paddingForSize(),
      leading: leading,
      trailing: trailing,
      title: Text(title, style: textTheme.titleMedium),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: textTheme.bodyMedium),
      isThreeLine: isThreeLine,
      onTap: onTap,
    );
  }

  EdgeInsets _paddingForSize() {
    switch (size) {
      case AppListTileSize.compact:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacingSemantics.gap.stack,
          vertical: AppSpacingSemantics.gap.compact,
        );
      case AppListTileSize.regular:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacingSemantics.inset.card,
          vertical: AppSpacingSemantics.gap.inline,
        );
    }
  }
}
