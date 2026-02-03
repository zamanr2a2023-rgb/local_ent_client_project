import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.max = 5,
    this.onChanged,
    this.size = AppSpacing.s24,
  });

  final int rating;
  final int max;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(max, (index) {
        final starValue = index + 1;
        final isSelected = starValue <= rating;
        final color = isSelected ? AppColors.brand : AppColors.textSecondary;
        if (onChanged == null) {
          return Icon(
            isSelected ? Icons.star : Icons.star_border,
            color: color,
            size: size,
          );
        }
        return IconButton(
          iconSize: size,
          onPressed: () => onChanged?.call(starValue),
          color: color,
          icon: Icon(isSelected ? Icons.star : Icons.star_border),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: '$starValue',
        );
      }),
    );
  }
}
