import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class TripPackageInfoTag extends StatelessWidget {
  const TripPackageInfoTag({
    required this.label,
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandContainer,
        borderRadius: BorderRadius.circular(AppSpacing.s24),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.onBrandContainer,
        ),
      ),
    );
  }
}
