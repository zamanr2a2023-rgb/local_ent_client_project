import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../entities/trip_receipt_pdf_document.dart';
import '../entities/trip_receipt_pdf_share_outcome.dart';

abstract class TripReceiptPdfShareService {
  Future<TripReceiptPdfShareOutcome> shareReceiptPdf({
    required TripReceiptPdfDocument document,
    required String baseFileName,
    String? subject,
    ShareAnchorBounds? shareAnchorBounds,
  });
}
