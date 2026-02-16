import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class AdminPhotoPicker extends StatelessWidget {
  const AdminPhotoPicker({
    required this.title,
    required this.actionLabel,
    required this.onTap,
    required this.previewSize,
    this.imageProvider,
    this.helperText,
    this.isCircular = false,
    super.key,
  });

  final String title;
  final String? helperText;
  final String actionLabel;
  final VoidCallback onTap;
  final ImageProvider? imageProvider;
  final double previewSize;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    final preview = Container(
      width: previewSize,
      height: previewSize,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: isCircular ? null : BorderRadius.circular(AppSpacing.s12),
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        border: Border.all(color: AppColors.border),
      ),
      child: imageProvider == null
          ? const Icon(
              Icons.photo_camera_outlined,
              color: AppColors.icon,
            )
          : (isCircular
                ? ClipOval(
                    child: Image(
                      image: imageProvider!,
                      fit: BoxFit.cover,
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.s12),
                    child: Image(
                      image: imageProvider!,
                      fit: BoxFit.cover,
                    ),
                  )),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s8),
        Row(
          children: [
            preview,
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (helperText != null) ...[
                    Text(
                      helperText!,
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                  ],
                  OutlinedButton(
                    onPressed: onTap,
                    child: Text(actionLabel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
