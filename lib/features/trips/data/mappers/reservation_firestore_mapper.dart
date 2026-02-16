import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reservation.dart';
import '../../domain/entities/reservation_status.dart';
import '../../domain/entities/trip_location.dart';
import '../../domain/entities/trip_transport_type.dart';

class ReservationFirestoreMapper {
  const ReservationFirestoreMapper();

  Reservation fromJson(Map<String, dynamic> json, {required String id}) {
    return Reservation(
      id: id,
      clientId: _requireNonEmptyString(json, 'clientId'),
      scheduledAt: _requireDate(json['scheduledAt'], 'scheduledAt'),
      status: _mapStatus(json['status']),
      pickup: _mapLocation(json['pickup']),
      destination: _mapLocation(json['destination']),
      transportType: _mapTransportType(json['transportType']),
      assignedDriverId: json['assignedDriverId'] as String?,
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(Reservation reservation) {
    return {
      'clientId': reservation.clientId,
      'scheduledAt': Timestamp.fromDate(reservation.scheduledAt),
      'scheduledDayKey': _formatScheduledDayKey(reservation.scheduledAt),
      'scheduledMinutesLocal': _calculateScheduledMinutesLocal(
        reservation.scheduledAt,
      ),
      'status': _statusToValue(reservation.status),
      'pickup': _locationToJson(reservation.pickup),
      'destination': _locationToJson(reservation.destination),
      'transportType': _transportTypeToJson(reservation.transportType),
      if (reservation.assignedDriverId != null)
        'assignedDriverId': reservation.assignedDriverId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateJson(Reservation reservation) {
    return {
      'scheduledAt': Timestamp.fromDate(reservation.scheduledAt),
      'scheduledDayKey': _formatScheduledDayKey(reservation.scheduledAt),
      'scheduledMinutesLocal': _calculateScheduledMinutesLocal(
        reservation.scheduledAt,
      ),
      'status': _statusToValue(reservation.status),
      'pickup': _locationToJson(reservation.pickup),
      'destination': _locationToJson(reservation.destination),
      'transportType': _transportTypeToJson(reservation.transportType),
      if (reservation.assignedDriverId != null)
        'assignedDriverId': reservation.assignedDriverId,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ReservationStatus _mapStatus(Object? value) {
    if (value == null) {
      throw StateError('status inválido.');
    }
    final raw = value.toString().toLowerCase();
    switch (raw) {
      case 'scheduled':
        return ReservationStatus.scheduled;
      case 'confirmed':
        return ReservationStatus.confirmed;
      case 'cancelled':
        return ReservationStatus.cancelled;
      case 'failed':
        return ReservationStatus.failed;
      case 'completed':
        return ReservationStatus.completed;
      case 'pending':
        return ReservationStatus.pending;
      default:
        throw StateError('status inválido: $value');
    }
  }

  String _statusToValue(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.scheduled:
        return 'scheduled';
      case ReservationStatus.pending:
        return 'pending';
      case ReservationStatus.confirmed:
        return 'confirmed';
      case ReservationStatus.cancelled:
        return 'cancelled';
      case ReservationStatus.failed:
        return 'failed';
      case ReservationStatus.completed:
        return 'completed';
    }
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  TripLocation _mapLocation(Object? value) {
    final map = _requireMap(value, 'location');
    return TripLocation(
      latitude: _requireDouble(map, 'latitude'),
      longitude: _requireDouble(map, 'longitude'),
      address: _requireNonEmptyString(map, 'address'),
    );
  }

  Map<String, dynamic> _locationToJson(TripLocation location) {
    return {
      'latitude': location.latitude,
      'longitude': location.longitude,
      'address': location.address,
    };
  }

  TripTransportType _mapTransportType(Object? value) {
    final map = _requireMap(value, 'transportType');
    return TripTransportType(
      id: _requireNonEmptyString(map, 'id'),
      name: _requireNonEmptyString(map, 'name'),
    );
  }

  Map<String, dynamic> _transportTypeToJson(
    TripTransportType transportType,
  ) {
    return {'id': transportType.id, 'name': transportType.name};
  }

  DateTime _requireDate(Object? value, String field) {
    final parsed = _mapDate(value);
    if (parsed != null) {
      return parsed;
    }
    throw StateError('$field inválido.');
  }

  Map<String, dynamic> _requireMap(Object? value, String field) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw StateError('$field inválido.');
  }

  String _requireNonEmptyString(
    Map<String, dynamic> data,
    String key,
  ) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw StateError('$key inválido.');
  }

  double _requireDouble(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is num) {
      return value.toDouble();
    }
    throw StateError('$key inválido.');
  }

  String _formatScheduledDayKey(DateTime scheduledAt) {
    final local = scheduledAt.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  int _calculateScheduledMinutesLocal(DateTime scheduledAt) {
    final local = scheduledAt.toLocal();
    return local.hour * 60 + local.minute;
  }
}
