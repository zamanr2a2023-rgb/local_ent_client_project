import 'package:flutter/material.dart';

import '../theme/spacing.dart';

class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.isThreeLine = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isThreeLine;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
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
}
