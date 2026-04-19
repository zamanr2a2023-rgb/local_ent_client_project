import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/firebase/firebase_storage_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/media/image_compression_service.dart';
import '../../../../core/data/media/media_file_extension.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_request.dart';
import '../../domain/entities/trip_package_delete_result.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../../domain/exceptions/trip_package_booking_exceptions.dart';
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
  Stream<List<TripPackageBooking>> watchOpsQueueBookings() {
    developer.log(
      'A subscrever fila operacional de packages.',
      name: 'TripPackageRepositoryImpl',
    );
    return _firestoreService
        .streamCollection(
          path: 'tripPackageBookings',
          queryBuilder: (collection) =>
              collection.orderBy('updatedAt', descending: true),
          fromFirestore: (json, id) =>
              _bookingMapper.fromBookingJson(json, id: id),
        )
        .map(_sortOpsQueueBookings);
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
    await _refreshPrivilegedSession(context: 'savePackage');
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
      description: draft.description,
      destination: draft.destination,
      price: draft.price,
      allowedTransportTypes: draft.allowedTransportTypes,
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
    return _runPrivilegedMutation(
      context: 'archivePackage',
      action: () => _functionsService.call<void>(
        name: 'archiveTripPackageTemplate',
        parameters: <String, dynamic>{'packageId': packageId},
      ),
    );
  }

  @override
  Future<TripPackageDeleteResult> deletePackage(String packageId) async {
    final payload = await _runPrivilegedMutation<Map<String, dynamic>?>(
      context: 'deletePackage',
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'deleteTripPackageTemplate',
        parameters: <String, dynamic>{'packageId': packageId},
      ),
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

  Future<T> _runPrivilegedMutation<T>({
    required String context,
    required Future<T> Function() action,
  }) async {
    await _refreshPrivilegedSession(context: context);
    return action();
  }

  Future<void> _refreshPrivilegedSession({required String context}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      developer.log(
        'Sessão privilegiada ausente antes de $context.',
        name: 'TripPackageRepositoryImpl',
        level: 1000,
      );
      return;
    }
    await user.getIdToken(true);
    developer.log(
      'Token Firebase refrescado antes de $context.',
      name: 'TripPackageRepositoryImpl',
    );
  }

  @override
  Future<String> confirmBooking(TripPackageBookingRequest request) async {
    final scheduledAtIso = request.scheduledAt.toUtc().toIso8601String();
    developer.log(
      'A confirmar booking do pacote ${request.packageId} para '
      '$scheduledAtIso.',
      name: 'TripPackageRepositoryImpl',
    );
    final payload = await _callConfirmBooking(request, scheduledAtIso);
    final bookingId = (payload?['bookingId'] as String? ?? '').trim();
    if (bookingId.isEmpty) {
      throw StateError('Callable confirmTripPackageBooking sem bookingId.');
    }
    return bookingId;
  }

  @override
  Future<void> approveBooking(String bookingId) async {
    developer.log(
      'A aprovar booking de package $bookingId.',
      name: 'TripPackageRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'approveTripPackageBooking',
      parameters: <String, dynamic>{'bookingId': bookingId},
    );
  }

  @override
  Future<void> rejectBooking({
    required String bookingId,
    required String reason,
  }) async {
    developer.log(
      'A rejeitar booking de package $bookingId.',
      name: 'TripPackageRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'rejectTripPackageBooking',
      parameters: <String, dynamic>{
        'bookingId': bookingId,
        'reason': reason,
      },
    );
  }

  Future<Map<String, dynamic>?> _callConfirmBooking(
    TripPackageBookingRequest request,
    String scheduledAtIso,
  ) async {
    try {
      return await _functionsService.call<Map<String, dynamic>>(
        name: 'confirmTripPackageBooking',
        parameters: <String, dynamic>{
          'packageId': request.packageId,
          'pickup': _packageMapper.locationToJson(request.pickup),
          'scheduledAt': scheduledAtIso,
          'transportType': _packageMapper.transportSnapshotToJson(
            request.transportType,
          ),
          'idempotencyKey': request.idempotencyKey,
        },
      );
    } on FirebaseFunctionsException catch (error, stackTrace) {
      final mapped = _mapConfirmBookingException(error);
      developer.log(
        'Erro tipado ao confirmar booking do pacote: $mapped',
        name: 'TripPackageRepositoryImpl',
        stackTrace: stackTrace,
        level: 1000,
      );
      throw mapped;
    }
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

  Exception _mapConfirmBookingException(FirebaseFunctionsException error) {
    final message = error.message?.trim();
    if (error.code == 'failed-precondition' &&
        message != null &&
        message.contains('menos de 1 hora de antecedência')) {
      return TripPackageBookingLateAvailabilityException(message: message);
    }
    return TripPackageBookingSubmissionException(
      code: error.code,
      message: message ?? 'Não foi possível confirmar o pacote.',
    );
  }

  List<TripPackageBooking> _sortOpsQueueBookings(
    List<TripPackageBooking> bookings,
  ) {
    final sorted = List<TripPackageBooking>.from(bookings);
    sorted.sort((left, right) {
      if (left.opsIsActionable != right.opsIsActionable) {
        return left.opsIsActionable ? -1 : 1;
      }
      final bucketComparison = left.opsQueueBucket.index.compareTo(
        right.opsQueueBucket.index,
      );
      if (bucketComparison != 0) {
        return bucketComparison;
      }
      final leftNextAction = left.opsNextActionAt;
      final rightNextAction = right.opsNextActionAt;
      if (leftNextAction != null && rightNextAction != null) {
        final comparison = leftNextAction.compareTo(rightNextAction);
        if (comparison != 0) {
          return comparison;
        }
      } else if (leftNextAction != null) {
        return -1;
      } else if (rightNextAction != null) {
        return 1;
      }
      return left.scheduledAt.compareTo(right.scheduledAt);
    });
    return sorted;
  }
}
