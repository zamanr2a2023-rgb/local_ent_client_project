import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../domain/entities/trip_receipt_pdf_document.dart';
import '../../domain/entities/trip_receipt_pdf_share_outcome.dart';
import '../../domain/services/trip_receipt_pdf_share_service.dart';

TripReceiptPdfShareService buildTripReceiptPdfShareService() {
  return const _StubTripReceiptPdfShareService();
}

class _StubTripReceiptPdfShareService implements TripReceiptPdfShareService {
  const _StubTripReceiptPdfShareService();

  @override
  Future<TripReceiptPdfShareOutcome> shareReceiptPdf({
    required TripReceiptPdfDocument document,
    required String baseFileName,
    String? subject,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    return TripReceiptPdfShareOutcome.failed;
  }
}
