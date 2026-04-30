import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/support_request.dart';
import '../../domain/entities/support_trip_snapshot.dart';

class SupportRequestFirestoreMapper {
  const SupportRequestFirestoreMapper();

  SupportRequest fromJson(Map<String, dynamic> json, String id) {
    return SupportRequest(
      id: id,
      userId: _normalizeString(json['userId']),
      role: _normalizeString(json['role']),
      displayName: _normalizeString(json['displayName']),
      email: _normalizeString(json['email']),
      type: _normalizeString(json['type']),
      sourceType: _normalizeString(json['sourceType']),
      subject: _normalizeString(json['subject']),
      message: _normalizeString(json['message']),
      tripId: _normalizeString(json['tripId']),
      chatThreadId: _normalizeString(json['chatThreadId']),
      tripSnapshot: _mapTripSnapshot(json['tripSnapshot']),
      status: _parseStatus(json['status']),
      requestedAt: _asDateTime(json['requestedAt']),
      requestedBy: _normalizeString(json['requestedBy']),
      resolvedAt: _asDateTime(json['resolvedAt']),
      resolvedBy: _normalizeString(json['resolvedBy']),
      updatedAt: _asDateTime(json['updatedAt']),
    );
  }

  SupportTripSnapshot? _mapTripSnapshot(Object? value) {
    if (value is! Map) {
      return null;
    }
    return SupportTripSnapshot(
      status: _normalizeString(value['status']),
      pickupAddress: _normalizeString(value['pickupAddress']),
      destinationAddress: _normalizeString(value['destinationAddress']),
      transportTypeName: _normalizeString(value['transportTypeName']),
      clientName: _normalizeString(value['clientName']),
      driverName: _normalizeString(value['driverName']),
      vehiclePlate: _normalizeString(value['vehiclePlate']),
      requestedAt: _asDateTime(value['requestedAt']),
      startedAt: _asDateTime(value['startedAt']),
    );
  }

  SupportRequestStatus _parseStatus(Object? value) {
    final normalized = _normalizeString(value)?.toLowerCase();
    switch (normalized) {
      case 'open':
        return SupportRequestStatus.open;
      case 'resolved':
        return SupportRequestStatus.resolved;
      default:
        return SupportRequestStatus.unknown;
    }
  }

  DateTime? _asDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  String? _normalizeString(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }
}
