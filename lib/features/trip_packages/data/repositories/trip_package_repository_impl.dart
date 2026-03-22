import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firebase_storage_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/media/image_compression_service.dart';
import '../../../../core/data/media/media_file_extension.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_leg.dart';
import '../../domain/entities/trip_package_booking_request.dart';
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
    required String? Function() getCurrentUserId,
    required TripPackageFirestoreMapper packageMapper,
    required TripPackageBookingFirestoreMapper bookingMapper,
  }) : _firestoreService = firestoreService,
       _functionsService = functionsService,
       _storageService = storageService,
       _compressionService = compressionService,
       _getCurrentUserId = getCurrentUserId,
       _packageMapper = packageMapper,
       _bookingMapper = bookingMapper;

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final FirebaseStorageService _storageService;
  final ImageCompressionService _compressionService;
  final String? Function() _getCurrentUserId;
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
      queryBuilder: (collection) =>
          collection.where('isActive', isEqualTo: true).orderBy('name'),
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
  Stream<List<TripPackageBookingLeg>> watchBookingLegs(String bookingId) {
    return _firestoreService.streamCollection(
      path: 'tripPackageBookings/$bookingId/legs',
      queryBuilder: (collection) => collection.orderBy('pickupAt'),
      fromFirestore: (json, id) => _bookingMapper.fromLegJson(json, id: id),
    );
  }

  @override
  Future<void> savePackage(TripPackageDraft draft) async {
    final actorId = draft.actorId.trim();
    final currentActorId = _getCurrentUserId()?.trim() ?? actorId;
    final draftId = draft.id?.trim();
    final packageId = draftId?.isNotEmpty ?? false
        ? draftId!
        : FirebaseFirestore.instance.collection('tripPackages').doc().id;
    developer.log(
      'A guardar pacote $packageId.',
      name: 'TripPackageRepositoryImpl',
    );
    String? photoUrl = draft.photoUrl?.trim();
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
    final package = TripPackage(
      id: packageId,
      name: draft.name,
      description: draft.description,
      photoUrl: photoUrl ?? '',
      destination: draft.destination,
      transportType: draft.transportType,
      oneWayPrice: draft.oneWayPrice,
      roundTripPrice: draft.roundTripPrice,
      isActive: draft.isActive,
      minimumLeadTimeMinutes: draft.minimumLeadTimeMinutes,
      minimumReturnGapMinutes: draft.minimumReturnGapMinutes,
      activationLeadTimeMinutes: draft.activationLeadTimeMinutes,
      snapshotVersion: draft.id == null ? 1 : (draft.snapshotVersion ?? 0) + 1,
      checkoutCopy: draft.checkoutCopy,
    );
    if (draft.id == null) {
      await _firestoreService.setDocument<Map<String, dynamic>>(
        path: 'tripPackages/$packageId',
        value: _packageMapper.toJson(package, actorId: currentActorId),
        toFirestore: (value) => value,
      );
      return;
    }
    await _firestoreService.updateDocument(
      path: 'tripPackages/$packageId',
      data: _packageMapper.toUpdateJson(package, actorId: currentActorId),
    );
  }

  @override
  Future<String> confirmBooking(TripPackageBookingRequest request) async {
    final payload = await _functionsService.call<Map<String, dynamic>>(
      name: 'confirmTripPackageBooking',
      parameters: <String, dynamic>{
        'packageId': request.packageId,
        'pickup': <String, dynamic>{
          'latitude': request.pickup.latitude,
          'longitude': request.pickup.longitude,
          'address': request.pickup.address,
        },
        'outboundPickupAt': request.outboundPickupAt.toIso8601String(),
        'mode': request.mode == TripPackageBookingMode.roundTrip
            ? 'roundTrip'
            : 'oneWay',
        if (request.returnPickupAt != null)
          'returnPickupAt': request.returnPickupAt!.toIso8601String(),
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

  @override
  Future<void> cancelReturnLeg(String bookingId) {
    return _functionsService.call<void>(
      name: 'cancelTripPackageReturnLeg',
      parameters: <String, dynamic>{'bookingId': bookingId},
    );
  }
}
