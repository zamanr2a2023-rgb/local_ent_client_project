import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/app/presentation/navigation/app_routes.dart';

void main() {
  group('AppRoutes operational incidents', () {
    test('builds and parses admin incident detail route', () {
      final route = AppRoutes.adminOperationalIncidentDetail('incident_123');

      expect(route, '/admin/operational-incidents/incident_123');
      expect(
        AppRoutes.parseAdminOperationalIncidentDetail(route),
        'incident_123',
      );
    });

    test('builds and parses manager incident detail route', () {
      final route = AppRoutes.managerOperationalIncidentDetail('incident_456');

      expect(route, '/manager/operational-incidents/incident_456');
      expect(
        AppRoutes.parseManagerOperationalIncidentDetail(route),
        'incident_456',
      );
    });

    test('returns null when operational incident route is invalid', () {
      expect(
        AppRoutes.parseAdminOperationalIncidentDetail(
          '/admin/operational-incidents/',
        ),
        isNull,
      );
      expect(
        AppRoutes.parseManagerOperationalIncidentDetail(
          '/manager/trips/trip_1',
        ),
        isNull,
      );
      expect(AppRoutes.parseAdminOperationalIncidentDetail(null), isNull);
    });
  });

  group('AppRoutes chat', () {
    test('builds and parses ops chat detail route', () {
      final route = AppRoutes.opsChatDetail('trip_trip123');

      expect(route, '/ops/chats/trip_trip123');
      expect(AppRoutes.parseOpsChatDetail(route), 'trip_trip123');
    });

    test('returns null when ops chat detail route is invalid', () {
      expect(AppRoutes.parseOpsChatDetail('/ops/chats/'), isNull);
      expect(AppRoutes.parseOpsChatDetail('/ops/chat/trip_trip123'), isNull);
      expect(AppRoutes.parseOpsChatDetail(null), isNull);
    });
  });
}
