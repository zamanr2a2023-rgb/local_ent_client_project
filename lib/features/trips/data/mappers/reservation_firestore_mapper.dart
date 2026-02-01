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
      clientId: json['clientId'] as String? ?? '',
      scheduledAt: _mapDate(json['scheduledAt']) ?? DateTime(1970),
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
      'scheduledMinutesLocal':
          _calculateScheduledMinutesLocal(reservation.scheduledAt),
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
      'scheduledMinutesLocal':
          _calculateScheduledMinutesLocal(reservation.scheduledAt),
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
    final raw = value?.toString();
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
      default:
        return ReservationStatus.pending;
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
    if (value is Map) {
      return TripLocation(
        latitude: (value['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (value['longitude'] as num?)?.toDouble() ?? 0,
        address: value['address'] as String? ?? '',
      );
    }
    return const TripLocation(latitude: 0, longitude: 0, address: '');
  }

  Map<String, dynamic> _locationToJson(TripLocation location) {
    return {
      'latitude': location.latitude,
      'longitude': location.longitude,
      'address': location.address,
    };
  }

  TripTransportType _mapTransportType(Object? value) {
    if (value is Map) {
      return TripTransportType(
        id: value['id'] as String? ?? '',
        name: value['name'] as String? ?? '',
      );
    }
    return const TripTransportType(id: '', name: '');
  }

  Map<String, dynamic> _transportTypeToJson(
    TripTransportType transportType,
  ) {
    return {'id': transportType.id, 'name': transportType.name};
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
