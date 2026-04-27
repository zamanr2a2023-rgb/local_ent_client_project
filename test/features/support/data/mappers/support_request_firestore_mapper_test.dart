import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/support/data/mappers/support_request_firestore_mapper.dart';
import 'package:local_transport/features/support/domain/entities/support_request.dart';

void main() {
  group('SupportRequestFirestoreMapper', () {
    const mapper = SupportRequestFirestoreMapper();

    test('maps general support ticket fields', () {
      final requestedAt = DateTime.utc(2026, 4, 27, 10);
      final mapped = mapper.fromJson({
        'type': 'general',
        'subject': 'Ajuda com viagem',
        'message': 'Preciso de confirmar uma cobrança.',
        'userId': 'client_1',
        'role': 'client',
        'displayName': 'Cliente Teste',
        'email': 'cliente@example.com',
        'status': 'open',
        'requestedAt': Timestamp.fromDate(requestedAt),
        'requestedBy': 'client_support_ticket',
      }, 'ticket_1');

      expect(mapped.id, 'ticket_1');
      expect(mapped.type, 'general');
      expect(mapped.subject, 'Ajuda com viagem');
      expect(mapped.message, 'Preciso de confirmar uma cobrança.');
      expect(mapped.userId, 'client_1');
      expect(mapped.status, SupportRequestStatus.open);
      expect(mapped.requestedAt?.toUtc(), requestedAt);
      expect(mapped.requestedBy, 'client_support_ticket');
    });
  });
}
