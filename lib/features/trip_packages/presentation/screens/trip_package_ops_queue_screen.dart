import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/services/europe_lisbon_time.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_ops_queue_bucket.dart';
import '../formatters/trip_package_booking_labels.dart';
import '../providers/trip_package_providers.dart';

class TripPackageOpsQueueScreen extends ConsumerStatefulWidget {
  const TripPackageOpsQueueScreen({
    super.key,
    this.showScaffold = true,
    this.showSettingsAction = true,
  });

  final bool showScaffold;
  final bool showSettingsAction;

  @override
  ConsumerState<TripPackageOpsQueueScreen> createState() =>
      _TripPackageOpsQueueScreenState();
}

class _TripPackageOpsQueueScreenState
    extends ConsumerState<TripPackageOpsQueueScreen> {
  final Set<String> _processingBookingIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bookingsAsync = ref.watch(opsTripPackageBookingsProvider);
    final content = SafeArea(
      child: bookingsAsync.when(
        data: _buildContent,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _TripPackageOpsQueueErrorState(
          onRetry: () => ref.invalidate(opsTripPackageBookingsProvider),
        ),
      ),
    );
    if (!widget.showScaffold) {
      return content;
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.tripPackageOpsTitle),
        actions: widget.showSettingsAction
            ? <Widget>[
                SettingsActionButton(tooltip: l10n.settingsAction),
              ]
            : const <Widget>[],
      ),
      body: content,
    );
  }

  Widget _buildContent(List<TripPackageBooking> bookings) {
    final l10n = AppLocalizations.of(context);
    final sections = <TripPackageOpsQueueBucket, List<TripPackageBooking>>{
      for (final bucket in TripPackageOpsQueueBucket.values)
        bucket: bookings
            .where((booking) => booking.opsQueueBucket == bucket)
            .toList(),
    };

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s24),
      children: <Widget>[
        Text(
          l10n.tripPackageOpsQueueSectionTitle,
          style: AppTypography.headline,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.tripPackageOpsQueueDescription,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.s24),
        if (bookings.isEmpty)
          Text(
            l10n.tripPackageOpsQueueEmpty,
            style: AppTypography.body,
          ),
        for (final bucket in TripPackageOpsQueueBucket.values)
          if (sections[bucket]!.isNotEmpty) ...<Widget>[
            Text(
              tripPackageOpsQueueBucketLabel(bucket),
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.s12),
            ...sections[bucket]!.map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: _TripPackageOpsQueueCard(
                  booking: booking,
                  isProcessing: _processingBookingIds.contains(booking.id),
                  onApprove: _canApprove(booking)
                      ? () => _approveBooking(booking.id)
                      : null,
                  onReject: _canApprove(booking)
                      ? () => _rejectBooking(booking.id)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
      ],
    );
  }

  bool _canApprove(TripPackageBooking booking) {
    return booking.status == TripPackageBookingStatus.pendingApproval &&
        booking.approval.isPending;
  }

  Future<void> _approveBooking(String bookingId) async {
    setState(() {
      _processingBookingIds.add(bookingId);
    });
    try {
      developer.log(
        'A aprovar booking de package $bookingId a partir da fila ops.',
        name: 'TripPackageOpsQueueScreen',
      );
      await ref.read(tripPackageRepositoryProvider).approveBooking(bookingId);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).tripPackageOpsBookingApprovedSuccess,
          ),
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao aprovar booking de package.',
        name: 'TripPackageOpsQueueScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).tripPackageOpsBookingApproveError,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingBookingIds.remove(bookingId);
        });
      }
    }
  }

  Future<void> _rejectBooking(String bookingId) async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context);
    try {
      final reason = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.tripPackageOpsRejectDialogTitle),
          content: TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.tripPackageOpsRejectReasonLabel,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonCancelAction),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
              child: Text(l10n.tripPackageOpsRejectAction),
            ),
          ],
        ),
      );
      final trimmedReason = reason?.trim() ?? '';
      if (trimmedReason.isEmpty || !mounted) {
        return;
      }
      setState(() {
        _processingBookingIds.add(bookingId);
      });
      developer.log(
        'A rejeitar booking de package $bookingId a partir da fila ops.',
        name: 'TripPackageOpsQueueScreen',
      );
      await ref
          .read(tripPackageRepositoryProvider)
          .rejectBooking(
            bookingId: bookingId,
            reason: trimmedReason,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tripPackageOpsBookingRejectedSuccess)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao rejeitar booking de package.',
        name: 'TripPackageOpsQueueScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tripPackageOpsBookingRejectError)),
      );
    } finally {
      controller.dispose();
      if (mounted) {
        setState(() {
          _processingBookingIds.remove(bookingId);
        });
      }
    }
  }
}

class _TripPackageOpsQueueCard extends StatelessWidget {
  const _TripPackageOpsQueueCard({
    required this.booking,
    required this.isProcessing,
    required this.onApprove,
    required this.onReject,
  });

  final TripPackageBooking booking;
  final bool isProcessing;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(booking.packageSnapshot.name, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s8),
            Text(
              tripPackageBookingStatusLabel(booking.status),
              style: AppTypography.label,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.tripPackageOpsBookingIdLabel(booking.id),
              style: AppTypography.bodySmall,
            ),
            Text(
              l10n.tripPackageOpsDepartureLabel(
                _formatLisbonDateTime(booking.scheduledAt),
              ),
              style: AppTypography.bodySmall,
            ),
            Text(
              l10n.tripPackageOpsPickupLabel(booking.pickup.address),
              style: AppTypography.bodySmall,
            ),
            Text(
              l10n.tripPackageOpsNextActionLabel(
                _buildNextActionLabel(l10n, booking),
              ),
              style: AppTypography.bodySmall,
            ),
            Text(
              l10n.tripPackageOpsIncidentLabel(
                tripPackageOpsIssueCodeLabel(booking.opsLastIssueCode),
              ),
              style: AppTypography.bodySmall,
            ),
            if (booking.approval.reason?.trim().isNotEmpty ?? false)
              Text(
                l10n.tripPackageOpsReasonLabel(
                  booking.approval.reason!.trim(),
                ),
                style: AppTypography.bodySmall,
              ),
            if (onApprove != null || onReject != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppPrimaryButton(
                      label: isProcessing
                          ? l10n.commonProcessingLabel
                          : l10n.tripPackageOpsApproveAction,
                      onPressed: isProcessing ? null : onApprove,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isProcessing ? null : onReject,
                      child: Text(l10n.tripPackageOpsRejectAction),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _buildNextActionLabel(
    AppLocalizations l10n,
    TripPackageBooking booking,
  ) {
    if (booking.opsNextActionAt == null) {
      return l10n.tripPackageOpsNoDateDefined;
    }
    return _formatLisbonDateTime(booking.opsNextActionAt!);
  }
}

class _TripPackageOpsQueueErrorState extends StatelessWidget {
  const _TripPackageOpsQueueErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.tripPackageOpsQueueLoadError,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(l10n.retryAction),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatLisbonDateTime(DateTime instant) {
  final projected = projectInstantToEuropeLisbon(instant);
  final day = projected.day.toString().padLeft(2, '0');
  final month = projected.month.toString().padLeft(2, '0');
  final year = projected.year.toString().padLeft(4, '0');
  final hour = projected.hour.toString().padLeft(2, '0');
  final minute = projected.minute.toString().padLeft(2, '0');
  return '$day/$month/$year $hour:$minute';
}
