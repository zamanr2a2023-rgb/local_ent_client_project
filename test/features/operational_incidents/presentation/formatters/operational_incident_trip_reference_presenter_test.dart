import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/operational_incidents/presentation/formatters/operational_incident_trip_reference_presenter.dart';

void main() {
  const presenter = OperationalIncidentTripReferencePresenter();

  group('OperationalIncidentTripReferencePresenter', () {
    test('returns localized fallback when trip id is empty', () {
      final result = presenter.present(
        tripId: '  ',
        noTripLabel: 'Sem viagem',
      );

      expect(result, 'Sem viagem');
    });

    test('formats long trip ids with shared short formatter', () {
      final result = presenter.present(
        tripId: 'trip_1234567890',
        noTripLabel: 'Sem viagem',
      );

      expect(result, 'trip...7890');
    });

    test('keeps short trip ids readable', () {
      final result = presenter.present(
        tripId: 'TRIP-42',
        noTripLabel: 'Sem viagem',
      );

      expect(result, 'TRIP-42');
    });
  });
}
