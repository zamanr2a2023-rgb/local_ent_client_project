import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/validation/firestore_schema_validation_exception.dart';
import '../../domain/entities/pricing_schedule.dart';
import '../../domain/repositories/pricing_schedule_repository.dart';
import '../mappers/pricing_schedule_firestore_mapper.dart';

class PricingScheduleRepositoryImpl implements PricingScheduleRepository {
  PricingScheduleRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final PricingScheduleFirestoreMapper _mapper;

  @override
  Future<List<PricingSchedule>> fetchSchedulesFor(DateTime date) async {
    try {
      final schedules = await _firestoreService
          .getCollectionQuery<PricingSchedule>(
            path: 'pricingSchedules',
            queryBuilder: (collection) =>
                collection.where('isActive', isEqualTo: true),
            fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
          );
      if (schedules.isEmpty) {
        developer.log(
          'Nenhum horário ativo encontrado para a data ${date.toIso8601String()}.',
          name: 'PricingScheduleRepositoryImpl',
        );
      }
      return schedules;
    } on FirestoreSchemaValidationException {
      rethrow;
    } catch (error) {
      developer.log(
        'Erro ao obter horários de preço: $error',
        name: 'PricingScheduleRepositoryImpl',
      );
      return <PricingSchedule>[];
    }
  }
}
