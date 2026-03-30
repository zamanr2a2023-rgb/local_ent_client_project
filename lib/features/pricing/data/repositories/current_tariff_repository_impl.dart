import 'dart:developer' as developer;

import '../../../../core/data/firebase/validation/firestore_schema_validation_exception.dart';
import '../../domain/entities/tariff.dart';
import '../../domain/repositories/current_tariff_repository.dart';
import '../../domain/repositories/tariff_repository.dart';

class CurrentTariffRepositoryImpl implements CurrentTariffRepository {
  CurrentTariffRepositoryImpl(this._tariffRepository);

  final TariffRepository _tariffRepository;

  static const String _defaultTariffId = 'public_default';

  @override
  Future<Tariff> fetchCurrentTariff() async {
    developer.log(
      'A obter tarifa atual com id $_defaultTariffId.',
      name: 'CurrentTariffRepositoryImpl',
    );
    try {
      final tariff = await _tariffRepository.fetchTariff(_defaultTariffId);
      if (tariff != null) {
        return tariff;
      }
      developer.log(
        'Tarifa não encontrada em $_defaultTariffId.',
        name: 'CurrentTariffRepositoryImpl',
        level: 900,
      );
      throw StateError(
        'Tarifa atual ausente para $_defaultTariffId.',
      );
    } on FirestoreSchemaValidationException catch (error, stackTrace) {
      developer.log(
        'Tarifa atual inválida em $_defaultTariffId. '
        'Issues=${error.issues.join(' | ')}',
        name: 'CurrentTariffRepositoryImpl',
        level: 1000,
        stackTrace: stackTrace,
      );
      rethrow;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao ler tarifa atual em $_defaultTariffId. Error=$error',
        name: 'CurrentTariffRepositoryImpl',
        level: 1000,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
