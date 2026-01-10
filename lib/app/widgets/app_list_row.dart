import 'package:flutter/material.dart';

import '../theme/semantic/app_spacing_semantics.dart';
import 'app_icon.dart';
import 'app_text.dart';

class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint('AppListRow: title="$title" hasAction=${onTap != null}');
      return true;
    }());

    final resolvedTrailing = trailing ?? _buildChevron();

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacingSemantics.controlMinHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacingSemantics.insetCard,
            vertical: AppSpacingSemantics.gapInline,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: AppSpacingSemantics.gapInline),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      style: AppTextStyle.bodyMedium,
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: AppSpacingSemantics.gapCompact),
                      AppText(
                        subtitle!,
                        style: AppTextStyle.bodySmall,
                        tone: AppTextTone.secondary,
                      ),
                    ],
                  ],
                ),
              ),
              if (resolvedTrailing != null) ...[
                SizedBox(width: AppSpacingSemantics.gapInline),
                resolvedTrailing,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget? _buildChevron() {
    if (onTap == null || !showChevron) {
      return null;
    }
    return const AppIcon(
      Icons.chevron_right,
      size: AppIconSize.small,
    );
  }
}
