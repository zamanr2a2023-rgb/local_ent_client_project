import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/support_contact_config.dart';
import '../../domain/repositories/support_config_repository.dart';
import '../mappers/support_contact_config_firestore_mapper.dart';

class SupportConfigRepositoryImpl implements SupportConfigRepository {
  SupportConfigRepositoryImpl(this._firestoreService, this._mapper);

  static const String _configPath = 'config/support';

  final FirestoreService _firestoreService;
  final SupportContactConfigFirestoreMapper _mapper;

  @override
  Future<SupportContactConfig?> fetchConfig() {
    developer.log(
      'A carregar configuração de suporte em $_configPath.',
      name: 'SupportConfigRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: _configPath,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Stream<SupportContactConfig?> watchConfig() {
    developer.log(
      'A subscrever configuração de suporte em $_configPath.',
      name: 'SupportConfigRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: _configPath,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> saveConfig(SupportContactConfigDraft draft) {
    developer.log(
      'A guardar configuração de suporte em $_configPath.',
      name: 'SupportConfigRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: _configPath,
      value: draft,
      toFirestore: _mapper.toCreateJson,
      options: SetOptions(merge: true),
    );
  }
}
