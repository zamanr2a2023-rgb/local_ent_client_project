import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

class IdentityAvatar extends StatelessWidget {
  const IdentityAvatar({
    required this.displayName,
    this.photoUrl,
    this.size = AppSpacing.s48,
    super.key,
  });

  final String displayName;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl?.trim().isNotEmpty ?? false;
    final borderRadius = BorderRadius.circular(AppSpacing.s12);
    if (hasPhoto) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          photoUrl!.trim(),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _fallbackAvatar(),
        ),
      );
    }
    return _fallbackAvatar();
  }

  Widget _fallbackAvatar() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(displayName),
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _initials(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return '?';
    }
    final words = normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) {
      return '?';
    }
    if (words.length == 1) {
      final token = words.first;
      return token.substring(0, token.length > 1 ? 2 : 1).toUpperCase();
    }
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }
}
