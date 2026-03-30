import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/operational_monitoring_config.dart';
import '../../domain/repositories/operational_monitoring_config_repository.dart';
import '../mappers/operational_monitoring_config_firestore_mapper.dart';

class OperationalMonitoringConfigRepositoryImpl
    implements OperationalMonitoringConfigRepository {
  OperationalMonitoringConfigRepositoryImpl(
    this._firestoreService,
    this._mapper,
  );

  static const String _configPath = 'config/operations_monitoring';

  final FirestoreService _firestoreService;
  final OperationalMonitoringConfigFirestoreMapper _mapper;

  @override
  Future<OperationalMonitoringConfig?> fetchConfig() {
    developer.log(
      'A obter configuração de monitorização operacional em $_configPath.',
      name: 'OperationalMonitoringConfigRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: _configPath,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> saveConfig(OperationalMonitoringConfigDraft draft) {
    developer.log(
      'A guardar configuração de monitorização operacional em $_configPath.',
      name: 'OperationalMonitoringConfigRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: _configPath,
      value: draft,
      toFirestore: _mapper.toCreateJson,
      options: SetOptions(merge: true),
    );
  }

  @override
  Stream<OperationalMonitoringConfig?> watchConfig() {
    developer.log(
      'A subscrever configuração de monitorização operacional em $_configPath.',
      name: 'OperationalMonitoringConfigRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: _configPath,
      fromFirestore: _mapper.fromJson,
    );
  }
}
