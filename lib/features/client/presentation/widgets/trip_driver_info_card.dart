import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';

class TripDriverInfoCard extends StatelessWidget {
  const TripDriverInfoCard({
    super.key,
    required this.driverName,
    required this.vehicleName,
    required this.plateNumber,
    required this.driverPhone,
    required this.driverPhotoUrl,
    required this.vehiclePhotoUrl,
  });

  final String? driverName;
  final String? vehicleName;
  final String? plateNumber;
  final String? driverPhone;
  final String? driverPhotoUrl;
  final String? vehiclePhotoUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.clientTripDriverInfoTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              _DriverPhoto(photoUrl: driverPhotoUrl),
              const SizedBox(width: AppSpacing.s12),
              Expanded(child: _VehiclePhoto(photoUrl: vehiclePhotoUrl)),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.clientTripDriverName(
              _resolveValue(
                driverName,
                l10n.clientTripDriverInfoUnavailable,
              ),
            ),
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.clientTripDriverVehicle(
              _resolveValue(
                vehicleName,
                l10n.clientTripDriverInfoUnavailable,
              ),
            ),
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.clientTripDriverPlate(
              _resolveValue(
                plateNumber,
                l10n.clientTripDriverInfoUnavailable,
              ),
            ),
            style: AppTypography.bodySmall,
          ),
          if (driverPhone != null && driverPhone!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              l10n.clientTripDriverPhone(driverPhone!.trim()),
              style: AppTypography.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  String _resolveValue(String? value, String fallback) {
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value.trim();
  }
}

class _DriverPhoto extends StatelessWidget {
  const _DriverPhoto({required this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final photoProvider = photoUrl == null || photoUrl!.trim().isEmpty
        ? null
        : NetworkImage(photoUrl!);
    return Container(
      width: AppSpacing.s72,
      height: AppSpacing.s72,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: photoProvider == null
          ? const Icon(Icons.person_outline, color: AppColors.icon)
          : ClipOval(
              child: Image(
                image: photoProvider,
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}

class _VehiclePhoto extends StatelessWidget {
  const _VehiclePhoto({required this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final photoProvider = photoUrl == null || photoUrl!.trim().isEmpty
        ? null
        : NetworkImage(photoUrl!);
    return Container(
      height: AppSpacing.s72,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: photoProvider == null
          ? const Icon(
              Icons.directions_car_outlined,
              color: AppColors.icon,
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.s12),
              child: Image(
                image: photoProvider,
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}
