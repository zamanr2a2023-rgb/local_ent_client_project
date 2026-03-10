import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

class TechnicalDetailItem {
  const TechnicalDetailItem({
    required this.label,
    required this.value,
    this.copyValue,
  });

  final String label;
  final String value;
  final String? copyValue;
}

class TechnicalDetailsSection extends StatelessWidget {
  const TechnicalDetailsSection({
    required this.title,
    required this.items,
    required this.copyTooltip,
    required this.copiedMessage,
    super.key,
  });

  final String title;
  final List<TechnicalDetailItem> items;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    final visibleItems = items
        .where((item) => item.value.trim().isNotEmpty)
        .toList(growable: false);
    if (visibleItems.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s4,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          0,
          AppSpacing.s16,
          AppSpacing.s12,
        ),
        title: Text(title, style: AppTypography.title),
        children: visibleItems
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.label,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(item.value, style: AppTypography.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: copyTooltip,
                      icon: const Icon(Icons.content_copy, size: 18),
                      onPressed: () =>
                          _copy(context, item.copyValue ?? item.value),
                    ),
                  ],
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  Future<void> _copy(BuildContext context, String value) async {
    if (value.trim().isEmpty) {
      return;
    }
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(copiedMessage)));
    } catch (error, stackTrace) {
      developer.log(
        'CRITICAL: falha ao copiar detalhe técnico para clipboard.',
        name: 'TechnicalDetailsSection',
        error: error,
        stackTrace: stackTrace,
        level: 1000,
      );
    }
  }
}
