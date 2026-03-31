import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firebase_storage_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/media/image_compression_service.dart';
import '../../../../core/data/media/media_file_extension.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_request.dart';
import '../../domain/entities/trip_package_delete_result.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../../domain/repositories/trip_package_repository.dart';
import '../mappers/trip_package_booking_firestore_mapper.dart';
import '../mappers/trip_package_firestore_mapper.dart';

class TripPackageRepositoryImpl implements TripPackageRepository {
  TripPackageRepositoryImpl({
    required FirestoreService firestoreService,
    required FunctionsService functionsService,
    required FirebaseStorageService storageService,
    required ImageCompressionService compressionService,
    required TripPackageFirestoreMapper packageMapper,
    required TripPackageBookingFirestoreMapper bookingMapper,
  }) : _firestoreService = firestoreService,
       _functionsService = functionsService,
       _storageService = storageService,
       _compressionService = compressionService,
       _packageMapper = packageMapper,
       _bookingMapper = bookingMapper;

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final FirebaseStorageService _storageService;
  final ImageCompressionService _compressionService;
  final TripPackageFirestoreMapper _packageMapper;
  final TripPackageBookingFirestoreMapper _bookingMapper;

  @override
  Stream<List<TripPackage>> watchManagementPackages() {
    return _firestoreService.streamCollection(
      path: 'tripPackages',
      queryBuilder: (collection) =>
          collection.orderBy('updatedAt', descending: true),
      fromFirestore: (json, id) => _packageMapper.fromJson(json, id: id),
    );
  }

  @override
  Stream<List<TripPackage>> watchActivePackages() {
    return _firestoreService.streamCollection(
      path: 'tripPackages',
      queryBuilder: (collection) => collection
          .where('isActive', isEqualTo: true)
          .where('archivedAt', isNull: true)
          .orderBy('name'),
      fromFirestore: (json, id) => _packageMapper.fromJson(json, id: id),
    );
  }

  @override
  Stream<TripPackage?> watchPackage(String packageId) {
    return _firestoreService.streamDocument(
      path: 'tripPackages/$packageId',
      fromFirestore: (json) => _packageMapper.fromJson(json, id: packageId),
    );
  }

  @override
  Stream<TripPackageDeparture?> watchDeparture(String departureId) {
    return _firestoreService.streamDocument(
      path: 'tripPackageDepartures/$departureId',
      fromFirestore: (json) =>
          _packageMapper.fromDepartureJson(json, id: departureId),
    );
  }

  @override
  Stream<List<TripPackageDeparture>> watchClientDeparturesForPackage(
    String packageId,
  ) {
    return _streamDeparturesForPackage(packageId);
  }

  @override
  Stream<List<TripPackageDeparture>> watchManagementDeparturesForPackage(
    String packageId,
  ) {
    return _streamDeparturesForPackage(packageId);
  }

  Stream<List<TripPackageDeparture>> _streamDeparturesForPackage(
    String packageId,
  ) {
    return _firestoreService.streamCollection(
      path: 'tripPackageDepartures',
      queryBuilder: (collection) => collection
          .where('packageId', isEqualTo: packageId)
          .orderBy('startsAt'),
      fromFirestore: (json, id) =>
          _packageMapper.fromDepartureJson(json, id: id),
    );
  }

  @override
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId) {
    return _firestoreService.streamCollection(
      path: 'tripPackageBookings',
      queryBuilder: (collection) => collection
          .where('clientId', isEqualTo: clientId)
          .orderBy('createdAt', descending: true),
      fromFirestore: (json, id) => _bookingMapper.fromBookingJson(json, id: id),
    );
  }

  @override
  Stream<TripPackageBooking?> watchBooking(String bookingId) {
    return _firestoreService.streamDocument(
      path: 'tripPackageBookings/$bookingId',
      fromFirestore: (json) =>
          _bookingMapper.fromBookingJson(json, id: bookingId),
    );
  }

  @override
  Future<String> savePackage(TripPackageDraft draft) async {
    final packageId = (draft.id?.trim().isNotEmpty ?? false)
        ? draft.id!.trim()
        : FirebaseFirestore.instance.collection('tripPackages').doc().id;
    var photoUrl = draft.photoUrl.trim();
    if (draft.photoBytes != null && draft.photoContentType != null) {
      final compressed = await _compressionService.compress(
        bytes: draft.photoBytes!,
        contentType: draft.photoContentType!,
      );
      final extension = mediaFileExtension(compressed.contentType);
      photoUrl = await _storageService.uploadBytes(
        path: 'tripPackages/$packageId/photo.$extension',
        bytes: compressed.bytes,
        contentType: compressed.contentType,
      );
    }
    if (photoUrl.isEmpty) {
      throw StateError('A fotografia do pacote é obrigatória.');
    }

    final package = TripPackage(
      id: packageId,
      name: draft.name,
      photoUrl: photoUrl,
      destinationLabel: draft.destinationLabel,
      description: draft.description,
      experience: draft.experience,
      activities: draft.activities,
      includesText: draft.includesText,
      excludesText: draft.excludesText,
      recommendationsText: draft.recommendationsText,
      bookingAdvice: draft.bookingAdvice,
      timeZone: draft.timeZone,
      operatingWeekdays: draft.operatingWeekdays,
      slotDefinitions: draft.slotDefinitions,
      pricePerSeat: draft.pricePerSeat,
      defaultSeatsTotal: draft.defaultSeatsTotal,
      defaultMinimumConfirmedSeats: draft.defaultMinimumConfirmedSeats,
      minimumConfirmedSeatsDeadlineOffsetMinutes:
          draft.minimumConfirmedSeatsDeadlineOffsetMinutes,
      defaultReminderOffsetMinutes: draft.defaultReminderOffsetMinutes,
      meetingPointMode: draft.meetingPointMode,
      fixedMeetingPoint: draft.fixedMeetingPoint,
      isActive: draft.isActive,
      snapshotVersion: draft.id == null ? 1 : (draft.snapshotVersion ?? 0) + 1,
      archivedAt: draft.archivedAt,
    );
    developer.log(
      'A guardar template de pacote $packageId.',
      name: 'TripPackageRepositoryImpl',
    );
    final payload = await _functionsService.call<Map<String, dynamic>>(
      name: 'saveTripPackageTemplate',
      parameters: _packageMapper.toCallablePayload(value: package),
    );
    final returnedPackageId = (payload?['packageId'] as String? ?? '').trim();
    return returnedPackageId.isEmpty ? packageId : returnedPackageId;
  }

  @override
  Future<void> archivePackage(String packageId) {
    return _functionsService.call<void>(
      name: 'archiveTripPackageTemplate',
      parameters: <String, dynamic>{'packageId': packageId},
    );
  }

  @override
  Future<TripPackageDeleteResult> deletePackage(String packageId) async {
    final payload = await _functionsService.call<Map<String, dynamic>>(
      name: 'deleteTripPackageTemplate',
      parameters: <String, dynamic>{'packageId': packageId},
    );
    final result = TripPackageDeleteResult(
      cancelledDeparturesCount: _toNonNegativeInt(
        payload?['cancelledDeparturesCount'],
      ),
      refundedBookingsCount: _toNonNegativeInt(
        payload?['refundedBookingsCount'],
      ),
    );
    developer.log(
      'Template de pacote $packageId eliminado. '
      'saidasCanceladas=${result.cancelledDeparturesCount}, '
      'reservasReembolsadas=${result.refundedBookingsCount}.',
      name: 'TripPackageRepositoryImpl',
    );
    return result;
  }

  @override
  Future<void> cancelDeparture(String departureId) {
    return _functionsService.call<void>(
      name: 'cancelTripPackageDeparture',
      parameters: <String, dynamic>{'departureId': departureId},
    );
  }

  @override
  Future<void> publishDepartureMeetingPoint({
    required String departureId,
    required String label,
    double? latitude,
    double? longitude,
  }) {
    return _functionsService.call<void>(
      name: 'publishTripPackageDepartureMeetingPoint',
      parameters: <String, dynamic>{
        'departureId': departureId,
        'label': label,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
  }

  @override
  Future<String> confirmBooking(TripPackageBookingRequest request) async {
    final payload = await _functionsService.call<Map<String, dynamic>>(
      name: 'confirmTripPackageBooking',
      parameters: <String, dynamic>{
        'packageId': request.packageId,
        'departureId': request.departureId,
        'seatCount': request.seatCount,
        'idempotencyKey': request.idempotencyKey,
      },
    );
    final bookingId = (payload?['bookingId'] as String? ?? '').trim();
    if (bookingId.isEmpty) {
      throw StateError('Callable confirmTripPackageBooking sem bookingId.');
    }
    return bookingId;
  }

  @override
  Future<void> cancelBooking(String bookingId) {
    return _functionsService.call<void>(
      name: 'cancelTripPackageBooking',
      parameters: <String, dynamic>{'bookingId': bookingId},
    );
  }

  int _toNonNegativeInt(Object? value) {
    if (value is num) {
      return value < 0 ? 0 : value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed == null || parsed < 0) {
        return 0;
      }
      return parsed;
    }
    return 0;
  }
}
