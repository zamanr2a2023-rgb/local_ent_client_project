import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/data/firebase/functions_service.dart';
import '../../domain/entities/recurring_reservation_series_cancel_request.dart';
import '../../domain/entities/recurring_reservation_series_request.dart';
import '../../domain/entities/recurring_reservation_series_result.dart';
import '../mappers/reservation_firestore_mapper.dart';

class RecurringReservationSeriesCallableRepository {
  RecurringReservationSeriesCallableRepository(
    this._functionsService,
    this._mapper,
  );

  final FunctionsService _functionsService;
  final ReservationFirestoreMapper _mapper;

  Future<RecurringReservationSeriesResult> create({
    required RecurringReservationSeriesRequest request,
  }) {
    return _callRecurringReservationFunction(
      name: 'createRecurringReservationSeries',
      parameters: _buildRecurringReservationPayload(request),
    );
  }

  Future<RecurringReservationSeriesResult> update({
    required RecurringReservationSeriesRequest request,
  }) {
    if (request.seriesId == null || request.seriesId!.isEmpty) {
      throw ArgumentError('seriesId é obrigatório para atualizar série.');
    }
    return _callRecurringReservationFunction(
      name: 'updateRecurringReservationSeries',
      parameters: _buildRecurringReservationPayload(request),
    );
  }

  Future<RecurringReservationSeriesResult> cancel({
    required RecurringReservationSeriesCancelRequest request,
  }) {
    return _callRecurringReservationFunction(
      name: 'cancelRecurringReservationSeries',
      parameters: {
        'seriesId': request.seriesId,
        'idempotencyKey': request.idempotencyKey,
      },
    );
  }

  Map<String, dynamic> _buildRecurringReservationPayload(
    RecurringReservationSeriesRequest request,
  ) {
    return {
      if (request.seriesId != null) 'seriesId': request.seriesId,
      'seriesName': request.seriesName,
      'timeZone': request.timeZone,
      'localTime': request.localTime,
      'startDateLocal': request.startDateLocal,
      'endDateLocal': request.endDateLocal,
      'daysOfWeek': request.daysOfWeek,
      'pickup': _mapper.locationToJson(request.pickup),
      'destination': _mapper.locationToJson(request.destination),
      'transportType': _mapper.transportTypeToJson(request.transportType),
      'reminderOffsetsMinutes': request.reminderOffsetsMinutes,
      'notifyAtStart': request.notifyAtStart,
      'idempotencyKey': request.idempotencyKey,
    };
  }

  Future<RecurringReservationSeriesResult> _callRecurringReservationFunction({
    required String name,
    required Map<String, dynamic> parameters,
  }) async {
    try {
      final result = await _functionsService.call<Map<String, dynamic>>(
        name: name,
        parameters: parameters,
      );
      final payload = result ?? <String, dynamic>{};
      return RecurringReservationSeriesResult(
        seriesId: payload['seriesId']?.toString() ?? '',
        occurrencesCreated: _toInt(payload['occurrencesCreated']),
        occurrencesUpdated: _toInt(payload['occurrencesUpdated']),
        occurrencesCancelled: _toInt(payload['occurrencesCancelled']),
      );
    } on FirebaseFunctionsException catch (error, stackTrace) {
      developer.log(
        'Falha callable $name: ${error.code} ${error.message}.',
        name: 'RecurringReservationSeriesCallableRepository',
        error: error,
        stackTrace: stackTrace,
      );
      throw Exception(error.message ?? 'Falha ao processar série recorrente.');
    }
  }

  int _toInt(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }
}
