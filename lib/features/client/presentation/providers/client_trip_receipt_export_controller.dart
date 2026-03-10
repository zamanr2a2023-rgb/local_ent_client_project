import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../../../core/domain/services/short_reference_formatter.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_receipt_pdf_document.dart';
import '../../../trips/domain/entities/trip_receipt_pdf_share_outcome.dart';
import '../models/trip_receipt_content.dart';

enum ClientTripReceiptExportStatus {
  idle,
  loading,
  error,
}

class ClientTripReceiptExportState {
  const ClientTripReceiptExportState._({
    required this.status,
  });

  const ClientTripReceiptExportState.idle()
    : this._(status: ClientTripReceiptExportStatus.idle);

  const ClientTripReceiptExportState.loading()
    : this._(status: ClientTripReceiptExportStatus.loading);

  const ClientTripReceiptExportState.error()
    : this._(status: ClientTripReceiptExportStatus.error);

  final ClientTripReceiptExportStatus status;

  bool get isLoading => status == ClientTripReceiptExportStatus.loading;
  bool get hasError => status == ClientTripReceiptExportStatus.error;
}

class ClientTripReceiptExportController
    extends StateNotifier<ClientTripReceiptExportState> {
  ClientTripReceiptExportController(this._ref)
    : super(const ClientTripReceiptExportState.idle());

  final Ref _ref;
  static const ShortReferenceFormatter _referenceFormatter =
      ShortReferenceFormatter();

  Future<void> export({
    required Trip trip,
    required TripReceiptContent receiptContent,
    required String title,
    required String referenceLabel,
    required String dateLabel,
    required String pickupLabel,
    required String destinationLabel,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    if (state.isLoading) {
      return;
    }
    developer.log(
      'A iniciar exportação PDF do recibo da viagem ${trip.id}.',
      name: 'ClientTripReceiptExportController',
    );
    state = const ClientTripReceiptExportState.loading();
    try {
      final tripReference = _referenceFormatter.format(trip.id);
      final document = TripReceiptPdfDocument(
        title: title,
        referenceLabel: referenceLabel,
        referenceValue: tripReference.isEmpty ? trip.id : tripReference,
        dateLabel: dateLabel,
        pickupLabel: pickupLabel,
        pickupValue: trip.pickup.address,
        destinationLabel: destinationLabel,
        destinationValue: trip.destination.address,
        note: receiptContent.note,
        lineItems: receiptContent.lines
            .map(
              (line) => TripReceiptPdfLineItem(
                label: line.label,
                value: line.value,
                isHighlighted: line.isHighlighted,
              ),
            )
            .toList(growable: false),
      );
      final outcome = await _ref
          .read(tripReceiptPdfShareServiceProvider)
          .shareReceiptPdf(
            document: document,
            baseFileName: _buildBaseFileName(tripReference),
            subject: title,
            shareAnchorBounds: shareAnchorBounds,
          );
      developer.log(
        'Exportação PDF do recibo concluída com outcome ${outcome.name}.',
        name: 'ClientTripReceiptExportController',
      );
      switch (outcome) {
        case TripReceiptPdfShareOutcome.shared:
        case TripReceiptPdfShareOutcome.sharedUnknown:
        case TripReceiptPdfShareOutcome.dismissed:
          state = const ClientTripReceiptExportState.idle();
          return;
        case TripReceiptPdfShareOutcome.failed:
          state = const ClientTripReceiptExportState.error();
          return;
      }
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao exportar recibo PDF da viagem ${trip.id}.',
        name: 'ClientTripReceiptExportController',
        error: error,
        stackTrace: stackTrace,
      );
      state = const ClientTripReceiptExportState.error();
    }
  }

  void clear() {
    state = const ClientTripReceiptExportState.idle();
  }

  String _buildBaseFileName(String tripReference) {
    final normalizedReference = tripReference
        .replaceAll('...', '-')
        .replaceAll(RegExp('[^A-Za-z0-9-]+'), '-')
        .replaceAll(RegExp('-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '')
        .toLowerCase();
    if (normalizedReference.isEmpty) {
      return 'recibo-viagem';
    }
    return 'recibo-viagem-$normalizedReference';
  }
}

final clientTripReceiptExportControllerProvider = StateNotifierProvider
    .autoDispose
    .family<
      ClientTripReceiptExportController,
      ClientTripReceiptExportState,
      String
    >((ref, tripId) {
      return ClientTripReceiptExportController(ref);
    });
