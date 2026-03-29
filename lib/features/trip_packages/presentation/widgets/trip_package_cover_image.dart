import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class TripPackageCoverImage extends StatelessWidget {
  const TripPackageCoverImage({
    super.key,
    required this.imageUrl,
    required this.height,
    this.width,
    this.borderRadius = AppSpacing.s16,
  });

  final String imageUrl;
  final double height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        imageUrl,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _TripPackageCoverFallback(
          height: height,
          width: width,
        ),
      ),
    );
  }
}

class _TripPackageCoverFallback extends StatelessWidget {
  const _TripPackageCoverFallback({
    required this.height,
    this.width,
  });

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: AppColors.surfaceElevated,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.textTertiary,
        size: AppSpacing.s32,
      ),
    );
  }
}
