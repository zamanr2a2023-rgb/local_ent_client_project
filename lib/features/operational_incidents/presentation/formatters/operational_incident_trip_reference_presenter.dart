import '../../../../core/domain/services/short_reference_formatter.dart';

class OperationalIncidentTripReferencePresenter {
  const OperationalIncidentTripReferencePresenter({
    ShortReferenceFormatter shortReferenceFormatter =
        const ShortReferenceFormatter(),
  }) : _shortReferenceFormatter = shortReferenceFormatter;

  final ShortReferenceFormatter _shortReferenceFormatter;

  String present({
    required String? tripId,
    required String noTripLabel,
  }) {
    final normalizedTripId = tripId?.trim() ?? '';
    if (normalizedTripId.isEmpty) {
      return noTripLabel;
    }
    return _shortReferenceFormatter.format(normalizedTripId);
  }
}
