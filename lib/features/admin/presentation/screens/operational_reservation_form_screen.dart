import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../client/domain/entities/transport_type.dart';
import '../../../trip_packages/presentation/widgets/trip_package_location_picker_sheet.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/domain/entities/reservation_source.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/operational_reservation_clients_provider.dart';
import '../providers/operational_reservation_drivers_provider.dart';
import '../providers/operational_reservation_transport_types_provider.dart';

class OperationalReservationFormScreen extends ConsumerStatefulWidget {
  const OperationalReservationFormScreen({super.key});

  @override
  ConsumerState<OperationalReservationFormScreen> createState() =>
      _OperationalReservationFormScreenState();
}

class _OperationalReservationFormScreenState
    extends ConsumerState<OperationalReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _reservationId;
  String? _clientId;
  String? _driverId;
  TripLocation? _pickup;
  TripLocation? _destination;
  TransportType? _transportType;
  DateTime _scheduledAt = DateTime.now().add(const Duration(hours: 2));
  String? _createdByUserId;
  String? _createdByRole;
  ReservationStatus _status = ReservationStatus.scheduled;
  bool _isSubmitting = false;
  bool _didLoadInitial = false;

  bool get _isEditing => _reservationId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadInitial) {
      return;
    }
    final initialReservation =
        ModalRoute.of(context)?.settings.arguments as Reservation?;
    if (initialReservation != null) {
      _reservationId = initialReservation.id;
      _clientId = initialReservation.clientId;
      _driverId = initialReservation.assignedDriverId;
      _pickup = initialReservation.pickup;
      _destination = initialReservation.destination;
      _transportType = TransportType(
        id: initialReservation.transportType.id,
        name: initialReservation.transportType.name,
        description: initialReservation.transportType.name,
        packagePriceMultiplierBasisPoints: 10000,
      );
      _scheduledAt = initialReservation.scheduledAt;
      _createdByUserId = initialReservation.createdByUserId;
      _createdByRole = initialReservation.createdByRole;
      _status = initialReservation.status;
    }
    _didLoadInitial = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clientsAsync = ref.watch(operationalReservationClientsProvider);
    final driversAsync = ref.watch(operationalReservationDriversProvider);
    final transportTypesAsync = ref.watch(
      operationalReservationTransportTypesProvider,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEditing
              ? l10n.operationalReservationsFormEditTitle
              : l10n.operationalReservationsFormCreateTitle,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: [
              _buildUserField(
                title: l10n.operationalReservationsClientLabel,
                usersAsync: clientsAsync,
                selectedUserId: _clientId,
                onChanged: (value) => setState(() => _clientId = value),
              ),
              const SizedBox(height: AppSpacing.s16),
              _buildUserField(
                title: l10n.operationalReservationsDriverLabel,
                usersAsync: driversAsync,
                selectedUserId: _driverId,
                onChanged: (value) => setState(() => _driverId = value),
              ),
              const SizedBox(height: AppSpacing.s16),
              _buildDateTimeField(context, l10n),
              const SizedBox(height: AppSpacing.s16),
              _LocationPickerField(
                label: l10n.operationalReservationsPickupLabel,
                value: _pickup?.address,
                onTap: () => _pickLocation(
                  title: l10n.operationalReservationsPickupLabel,
                  onSelected: (value) => setState(() => _pickup = value),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              _LocationPickerField(
                label: l10n.operationalReservationsDestinationLabel,
                value: _destination?.address,
                onTap: () => _pickLocation(
                  title: l10n.operationalReservationsDestinationLabel,
                  onSelected: (value) => setState(() => _destination = value),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              _buildTransportTypeField(transportTypesAsync, l10n),
              const SizedBox(height: AppSpacing.s24),
              AppPrimaryButton(
                label: l10n.saveActionLabel,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserField({
    required String title,
    required AsyncValue<List<AdminUser>> usersAsync,
    required String? selectedUserId,
    required ValueChanged<String?> onChanged,
  }) {
    final l10n = AppLocalizations.of(context);
    return usersAsync.when(
      data: (users) {
        return DropdownButtonFormField<String>(
          initialValue: users.any((user) => user.id == selectedUserId)
              ? selectedUserId
              : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: title,
            border: const OutlineInputBorder(),
          ),
          items: users
              .map(
                (user) => DropdownMenuItem<String>(
                  value: user.id,
                  child: Text(
                    '${user.name} (${user.email?.trim().isNotEmpty ?? false ? user.email!.trim() : user.id})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return l10n.operationalReservationsRequiredFieldError;
            }
            return null;
          },
          onChanged: onChanged,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return Text(
          l10n.operationalReservationsLoadError,
          style: AppTypography.bodySmall.copyWith(color: AppColors.error),
        );
      },
    );
  }

  Widget _buildDateTimeField(BuildContext context, AppLocalizations l10n) {
    return InkWell(
      onTap: _pickDateTime,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.operationalReservationsScheduledAtLabel,
          border: const OutlineInputBorder(),
        ),
        child: Text(
          '${MaterialLocalizations.of(context).formatMediumDate(_scheduledAt)} '
          '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_scheduledAt))}',
        ),
      ),
    );
  }

  Widget _buildTransportTypeField(
    AsyncValue<List<TransportType>> transportTypesAsync,
    AppLocalizations l10n,
  ) {
    return transportTypesAsync.when(
      data: (transportTypes) {
        return DropdownButtonFormField<String>(
          initialValue:
              transportTypes.any((type) => type.id == _transportType?.id)
              ? _transportType?.id
              : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.operationalReservationsTransportTypeLabel,
            border: const OutlineInputBorder(),
          ),
          items: transportTypes
              .map(
                (type) => DropdownMenuItem<String>(
                  value: type.id,
                  child: Text(
                    type.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return l10n.operationalReservationsRequiredFieldError;
            }
            return null;
          },
          onChanged: (value) {
            TransportType? selected;
            for (final type in transportTypes) {
              if (type.id == value) {
                selected = type;
                break;
              }
            }
            setState(() {
              _transportType = selected;
            });
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return Text(
          l10n.transportTypeLoadFailed,
          style: AppTypography.bodySmall.copyWith(color: AppColors.error),
        );
      },
    );
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _scheduledAt,
    );
    if (pickedDate == null || !mounted) {
      return;
    }
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
    );
    if (pickedTime == null || !mounted) {
      return;
    }
    setState(() {
      _scheduledAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _pickLocation({
    required String title,
    required ValueChanged<TripLocation> onSelected,
  }) async {
    final l10n = AppLocalizations.of(context);
    final location = await showModalBottomSheet<TripLocation>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return TripPackageLocationPickerSheet(
          title: title,
          searchLabel: title,
          searchHint: l10n.clientTripLocationSearchHint,
        );
      },
    );
    if (location != null) {
      onSelected(location);
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final pickup = _pickup;
    final destination = _destination;
    final transportType = _transportType;
    if (!_formKey.currentState!.validate() ||
        pickup == null ||
        destination == null ||
        transportType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalReservationsRequiredFieldError)),
      );
      return;
    }

    final driverId = _driverId!;
    setState(() => _isSubmitting = true);
    try {
      final isAvailable = await ref.read(validateReservationAssignmentProvider)(
        driverId: driverId,
        scheduledAt: _scheduledAt,
        pickup: pickup,
        destination: destination,
        excludeReservationId: _reservationId,
      );
      if (!isAvailable) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.operationalReservationsAssignmentUnavailable),
          ),
        );
        return;
      }

      final currentUserId =
          _createdByUserId ?? ref.read(getCurrentUserIdProvider)();
      final authStatus = ref.read(authStatusProvider).valueOrNull;
      final createdByRole = _createdByRole ?? authStatus?.role.name;
      if (currentUserId == null ||
          currentUserId.isEmpty ||
          createdByRole == null ||
          createdByRole.isEmpty) {
        throw StateError('Criador da reserva indisponível.');
      }

      final draft = ReservationDraft(
        scheduledAt: _scheduledAt,
        pickup: pickup,
        destination: destination,
        transportType: TripTransportType(
          id: transportType.id,
          name: transportType.name,
        ),
        assignedDriverId: driverId,
      );

      developer.log(
        'A submeter reserva operacional. '
        'editing=$_isEditing clientId=$_clientId driverId=$driverId scheduledAt=$_scheduledAt',
        name: 'OperationalReservationFormScreen',
        level: 1000,
      );

      if (_isEditing) {
        final reservation = Reservation(
          id: _reservationId!,
          source: ReservationSource.internalStaff,
          clientId: _clientId!,
          assignedDriverId: driverId,
          scheduledAt: _scheduledAt,
          status: _status,
          pickup: pickup,
          destination: destination,
          transportType: TripTransportType(
            id: transportType.id,
            name: transportType.name,
          ),
          createdByUserId: currentUserId,
          createdByRole: createdByRole,
        );
        await ref.read(updateReservationProvider)(reservation);
      } else {
        await ref.read(createReservationProvider)(
          clientId: _clientId!,
          createdByUserId: currentUserId,
          createdByRole: createdByRole,
          draft: draft,
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar reserva operacional.',
        name: 'OperationalReservationFormScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalReservationsSaveError)),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _LocationPickerField extends StatelessWidget {
  const _LocationPickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(
          value ??
              AppLocalizations.of(context).operationalReservationsPickPlace,
          style: value == null
              ? AppTypography.body.copyWith(color: AppColors.textSecondary)
              : AppTypography.body,
        ),
      ),
    );
  }
}
