import 'dart:developer';

import '../repositories/trip_share_repository.dart';

class ShareTripEtaRequest {
  ShareTripEtaRequest({
    required this.tripId,
    required this.driverName,
    required this.clientName,
    required this.etaValue,
    required this.subject,
    required this.title,
    required this.driverLabel,
    required this.clientLabel,
    required this.etaLabel,
    required this.footerLabel,
    required this.appName,
  });

  final String tripId;
  final String driverName;
  final String clientName;
  final String etaValue;
  final String subject;
  final String title;
  final String driverLabel;
  final String clientLabel;
  final String etaLabel;
  final String footerLabel;
  final String appName;
}

class ShareTripEtaUseCase {
  ShareTripEtaUseCase(this._repository);

  final TripShareRepository _repository;

  Future<void> execute(ShareTripEtaRequest request) async {
    log(
      'ShareTripEtaUseCase: sharing ETA for tripId=${request.tripId}.',
      name: 'ShareTripEtaUseCase',
    );
    final message = _buildMessage(request);
    await _repository.shareEta(
      message: message,
      subject: request.subject,
    );
  }

  String _buildMessage(ShareTripEtaRequest request) {
    final buffer = StringBuffer()
      ..writeln(request.title)
      ..writeln('${request.driverLabel} ${request.driverName}')
      ..writeln('${request.clientLabel} ${request.clientName}')
      ..writeln('${request.etaLabel} ${request.etaValue}');

    if (request.footerLabel.trim().isNotEmpty) {
      buffer.writeln('${request.footerLabel} ${request.appName}');
    }

    return buffer.toString().trim();
  }
}
