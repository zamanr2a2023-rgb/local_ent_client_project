import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/currency_fx_config.dart';
import '../../domain/repositories/currency_fx_repository.dart';
import '../mappers/currency_fx_config_firestore_mapper.dart';

class CurrencyFxRepositoryImpl implements CurrencyFxRepository {
  CurrencyFxRepositoryImpl(this._firestoreService, this._mapper);

  static const String _configPath = 'config/currency';

  final FirestoreService _firestoreService;
  final CurrencyFxConfigFirestoreMapper _mapper;

  @override
  Future<CurrencyFxConfig?> fetchConfig() {
    developer.log(
      'A obter configuração cambial em $_configPath.',
      name: 'CurrencyFxRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: _configPath,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Stream<CurrencyFxConfig?> watchConfig() {
    developer.log(
      'A subscrever configuração cambial em $_configPath.',
      name: 'CurrencyFxRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: _configPath,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> saveConfig(CurrencyFxConfigDraft draft) {
    developer.log(
      'A guardar configuração cambial em $_configPath.',
      name: 'CurrencyFxRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: _configPath,
      value: draft,
      toFirestore: _mapper.toCreateJson,
      options: SetOptions(merge: true),
    );
  }
}
