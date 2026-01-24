import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/balance.dart';
import '../../domain/repositories/balance_repository.dart';
import '../mappers/balance_firestore_mapper.dart';

class BalanceRepositoryImpl implements BalanceRepository {
  BalanceRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final BalanceFirestoreMapper _mapper;

  @override
  Future<Balance?> fetchBalance(String clientId) {
    final path = _balancePath(clientId);
    developer.log(
      'A obter saldo em $path.',
      name: 'BalanceRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, clientId: clientId),
    );
  }

  @override
  Stream<Balance?> watchBalance(String clientId) {
    final path = _balancePath(clientId);
    developer.log(
      'A subscrever saldo em $path.',
      name: 'BalanceRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, clientId: clientId),
    );
  }

  @override
  Future<void> saveBalance(Balance balance) {
    final path = _balancePath(balance.clientId);
    developer.log(
      'A gravar saldo em $path.',
      name: 'BalanceRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: balance,
      toFirestore: _mapper.toUpdateJson,
    );
  }

  String _balancePath(String clientId) {
    return 'balances/$clientId';
  }
}
