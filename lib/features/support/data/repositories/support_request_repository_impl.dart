import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../domain/entities/support_request.dart';
import '../../domain/repositories/support_request_repository.dart';
import '../mappers/support_request_firestore_mapper.dart';

class SupportRequestRepositoryImpl implements SupportRequestRepository {
  SupportRequestRepositoryImpl(
    this._firestoreService,
    this._functionsService,
    this._mapper,
  );

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final SupportRequestFirestoreMapper _mapper;

  @override
  Stream<SupportRequest?> watchRequest(String requestId) {
    final normalizedRequestId = requestId.trim();
    developer.log(
      'A subscrever ticket de suporte $normalizedRequestId.',
      name: 'SupportRequestRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: 'supportRequests/$normalizedRequestId',
      fromFirestore: (json) => _mapper.fromJson(json, normalizedRequestId),
    );
  }

  @override
  Stream<List<SupportRequest>> watchRequests() {
    developer.log(
      'A subscrever pedidos de suporte de password.',
      name: 'SupportRequestRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'supportRequests',
      queryBuilder: (collection) =>
          collection.orderBy('requestedAt', descending: true).limit(200),
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Stream<List<SupportRequest>> watchClientRequests(String clientId) {
    final normalizedClientId = clientId.trim();
    developer.log(
      'A subscrever tickets de suporte do cliente $normalizedClientId.',
      name: 'SupportRequestRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'supportRequests',
      queryBuilder: (collection) => collection
          .where('userId', isEqualTo: normalizedClientId)
          .orderBy('requestedAt', descending: true)
          .limit(50),
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> requestTicket({
    required String subject,
    required String message,
  }) async {
    final normalizedSubject = subject.trim();
    final normalizedMessage = message.trim();
    developer.log(
      'A abrir ticket de suporte do cliente.',
      name: 'SupportRequestRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'requestSupportTicket',
      parameters: <String, dynamic>{
        'subject': normalizedSubject,
        'message': normalizedMessage,
      },
    );
  }

  @override
  Future<void> resolveRequest({required String requestId}) async {
    final normalizedId = requestId.trim();
    developer.log(
      'A resolver pedido de suporte $normalizedId.',
      name: 'SupportRequestRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'resolvePasswordHelpRequest',
      parameters: <String, dynamic>{'requestId': normalizedId},
    );
  }
}
