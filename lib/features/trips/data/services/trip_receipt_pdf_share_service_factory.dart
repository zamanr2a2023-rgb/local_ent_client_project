import '../../domain/services/trip_receipt_pdf_share_service.dart';
import 'trip_receipt_pdf_share_service_stub.dart'
    if (dart.library.io) 'trip_receipt_pdf_share_service_io.dart'
    as implementation;

TripReceiptPdfShareService createTripReceiptPdfShareService() {
  return implementation.buildTripReceiptPdfShareService();
}
