import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/trip_receipt_pdf_share_service.dart';
import '../services/trip_receipt_pdf_share_service_factory.dart';

final tripReceiptPdfShareServiceImplementationProvider =
    Provider<TripReceiptPdfShareService>((ref) {
      return createTripReceiptPdfShareService();
    });
