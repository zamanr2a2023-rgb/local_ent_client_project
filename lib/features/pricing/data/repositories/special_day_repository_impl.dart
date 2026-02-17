import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/validation/firestore_schema_validation_exception.dart';
import '../../domain/entities/special_day.dart';
import '../../domain/repositories/special_day_repository.dart';
import '../mappers/special_day_firestore_mapper.dart';

class SpecialDayRepositoryImpl implements SpecialDayRepository {
  SpecialDayRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final SpecialDayFirestoreMapper _mapper;

  @override
  Future<SpecialDay?> fetchSpecialDay(DateTime date) async {
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    try {
      final specialDays = await _firestoreService
          .getCollectionQuery<SpecialDay>(
            path: 'specialDays',
            queryBuilder: (collection) => collection
                .where(
                  'date',
                  isGreaterThanOrEqualTo: Timestamp.fromDate(dayStart),
                )
                .where(
                  'date',
                  isLessThan: Timestamp.fromDate(dayEnd),
                )
                .limit(1),
            fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
          );
      if (specialDays.isNotEmpty) {
        return specialDays.first;
      }
      developer.log(
        'Nenhum dia especial encontrado para ${dayStart.toIso8601String()}.',
        name: 'SpecialDayRepositoryImpl',
      );
    } on FirestoreSchemaValidationException {
      rethrow;
    } catch (error) {
      developer.log(
        'Erro ao obter dia especial: $error',
        name: 'SpecialDayRepositoryImpl',
      );
    }
    return null;
  }
}
