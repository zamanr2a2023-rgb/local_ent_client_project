import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reservation.dart';
import '../../domain/entities/reservation_status.dart';

class ReservationFirestoreMapper {
  const ReservationFirestoreMapper();

  Reservation fromJson(Map<String, dynamic> json, {required String id}) {
    return Reservation(
      id: id,
      clientId: json['clientId'] as String? ?? '',
      scheduledAt: _mapDate(json['scheduledAt']) ?? DateTime(1970),
      status: _mapStatus(json['status']),
      assignedDriverId: json['assignedDriverId'] as String?,
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(Reservation reservation) {
    return {
      'clientId': reservation.clientId,
      'scheduledAt': Timestamp.fromDate(reservation.scheduledAt),
      'status': _statusToValue(reservation.status),
      if (reservation.assignedDriverId != null)
        'assignedDriverId': reservation.assignedDriverId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ReservationStatus _mapStatus(Object? value) {
    final raw = value?.toString();
    switch (raw) {
      case 'confirmed':
        return ReservationStatus.confirmed;
      case 'cancelled':
        return ReservationStatus.cancelled;
      case 'completed':
        return ReservationStatus.completed;
      case 'pending':
      default:
        return ReservationStatus.pending;
    }
  }

  String _statusToValue(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return 'pending';
      case ReservationStatus.confirmed:
        return 'confirmed';
      case ReservationStatus.cancelled:
        return 'cancelled';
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
}
