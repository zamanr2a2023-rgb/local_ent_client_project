import 'dart:developer' as developer;

import '../../../../core/presentation/formatters/display_identity_formatter.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/admin_user_password_help_note.dart';
import '../models/admin_driver_card_presentation.dart';

class AdminDriverListIdentityPresenter {
  const AdminDriverListIdentityPresenter({
    DisplayIdentityFormatter identityFormatter =
        const DisplayIdentityFormatter(),
  }) : _identityFormatter = identityFormatter;

  final DisplayIdentityFormatter _identityFormatter;

  AdminDriverCardPresentation present({
    required AdminUser user,
    required String? assignedVehicleId,
    required Vehicle? assignedVehicle,
    required String referenceLabel,
    required String unassignedVehicleLabel,
    required String logContext,
  }) {
    final personIdentity = _identityFormatter.person(
      displayName: user.name,
      email: user.email,
      phone: user.phone,
      id: user.id,
      referenceLabel: referenceLabel,
      logContext: logContext,
    );
    final contactLine = _contactLine(
      phone: user.phone,
      email: user.email,
    );
    final normalizedVehicleId = _normalize(assignedVehicleId);
    if (normalizedVehicleId != null && assignedVehicle == null) {
      developer.log(
        'CRITICAL: motorista ${user.id} com viatura atribuída sem metadados locais ($normalizedVehicleId).',
        name: logContext,
        level: 1000,
      );
    }
    final hasAssignedVehicle = normalizedVehicleId != null;
    final vehicleIdentity = hasAssignedVehicle
        ? _identityFormatter.vehicle(
            plate: assignedVehicle?.plate,
            model: assignedVehicle?.model,
            id: normalizedVehicleId,
            referenceLabel: referenceLabel,
            logContext: logContext,
          )
        : null;

    return AdminDriverCardPresentation(
      userId: user.id,
      role: user.role,
      isActive: user.isActive,
      driverAvailability: user.driverAvailability,
      displayName: personIdentity.title,
      contactLine: contactLine,
      vehicleLabel: hasAssignedVehicle
          ? vehicleIdentity!.title
          : unassignedVehicleLabel,
      assignedVehicleId: normalizedVehicleId,
      assignedVehiclePlate: assignedVehicle?.plate,
      hasOpenPasswordHelp:
          user.passwordHelpNote?.status == AdminUserPasswordHelpStatus.open,
      hasResolvedPasswordHelp:
          user.passwordHelpNote?.status == AdminUserPasswordHelpStatus.resolved,
      passwordHelpRequestedAt: user.passwordHelpNote?.requestedAt,
      shortReference: personIdentity.shortReference,
      photoUrl: user.photoUrl,
    );
  }

  String? _contactLine({
    required String phone,
    required String? email,
  }) {
    final normalizedPhone = _normalize(phone);
    final normalizedEmail = _normalize(email);
    if (normalizedPhone == null && normalizedEmail == null) {
      return null;
    }
    if (normalizedPhone != null && normalizedEmail != null) {
      return '$normalizedPhone · $normalizedEmail';
    }
    return normalizedPhone ?? normalizedEmail;
  }

  String? _normalize(String? value) {
    final normalized = value?.trim() ?? '';
    return normalized.isEmpty ? null : normalized;
  }
}
