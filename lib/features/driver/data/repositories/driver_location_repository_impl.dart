import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/geo/geohash_encoder.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../mappers/driver_location_firestore_mapper.dart';

class DriverLocationRepositoryImpl implements DriverLocationRepository {
  DriverLocationRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final DriverLocationFirestoreMapper _mapper;
  static const _staleThreshold = Duration(minutes: 2);
  static const _locationHashPrecision = 9;
  static const _availabilityCacheDuration = Duration(minutes: 2);
  static const _profileCacheDuration = Duration(minutes: 10);
  static const _locationCollection = 'driverLocations';
  static const _statusCollection = 'driverStatus';
  static const _profileCollection = 'users';
  final Map<String, _DriverAvailabilityCache> _availabilityCache = {};
  final Map<String, _DriverProfileCache> _profileCache = {};
  final GeoHashEncoder _geoHashEncoder = const GeoHashEncoder();

  @override
  Stream<DriverLocation?> watchLocation(String driverId) {
    final path = '$_locationCollection/$driverId';
    developer.log(
      'A iniciar stream de localização para o condutor $driverId em $path.',
      name: 'DriverLocationRepositoryImpl',
    );
    return _firestoreService
        .streamDocument(path: path, fromFirestore: _mapper.fromJson)
        .map((location) {
          if (location == null) {
            developer.log(
              'Localização vazia para o condutor $driverId.',
              name: 'DriverLocationRepositoryImpl',
            );
            return null;
          }
          final lastUpdate = location.lastUpdatedAt ?? location.updatedAt;
          if (lastUpdate == null) {
            developer.log(
              'Localização sem timestamp para o condutor $driverId.',
              name: 'DriverLocationRepositoryImpl',
            );
            return location;
          }
          final now = DateTime.now();
          if (now.difference(lastUpdate) > _staleThreshold) {
            developer.log(
              'Localização do condutor $driverId está desatualizada.',
              name: 'DriverLocationRepositoryImpl',
            );
            return null;
          }
          return location;
        });
  }

  @override
  Future<void> updateLocation(String driverId, DriverLocation location) async {
    final path = '$_locationCollection/$driverId';
    final geohash = _geoHashEncoder.encode(
      latitude: location.latitude,
      longitude: location.longitude,
      precision: _locationHashPrecision,
    );
    developer.log(
      'A atualizar localização do condutor em $path com geohash $geohash.',
      name: 'DriverLocationRepositoryImpl',
    );
    final availability = await _fetchAvailabilityFlags(driverId);
    final data = _mapper.toJson(
      location: location,
      geohash: geohash,
      position: GeoPoint(location.latitude, location.longitude),
      isAvailable: availability?.isAvailable,
      isActive: availability?.isActive,
      availability: availability?.availability,
    );
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: path,
      value: data,
      toFirestore: (value) => value,
      options: SetOptions(merge: true),
    );
  }

  @override
  Future<void> clearLocation(String driverId) {
    final path = '$_locationCollection/$driverId';
    developer.log(
      'A limpar localização do condutor em $path.',
      name: 'DriverLocationRepositoryImpl',
    );
    return _firestoreService.deleteDocument(path: path);
  }

  Future<_DriverAvailabilityFlags?> _fetchAvailabilityFlags(
    String driverId,
  ) async {
    final now = DateTime.now();
    final cachedAvailability = _availabilityCache[driverId];
    if (cachedAvailability != null &&
        now.difference(cachedAvailability.fetchedAt) <
            _availabilityCacheDuration) {
      return cachedAvailability.flags;
    }
    final cachedProfile = _profileCache[driverId];
    if (cachedProfile == null ||
        now.difference(cachedProfile.fetchedAt) > _profileCacheDuration) {
      final profile = await _firestoreService.getDocument<Map<String, dynamic>>(
        path: '$_profileCollection/$driverId',
        fromFirestore: (json) => json,
      );
      if (profile != null) {
        _profileCache[driverId] = _DriverProfileCache(
          flags: _DriverProfileFlags(
            isActive: profile['isActive'] as bool?,
            availability: profile['availability'] as bool?,
          ),
          fetchedAt: now,
        );
      }
    }
    final status = await _firestoreService.getDocument<Map<String, dynamic>>(
      path: '$_statusCollection/$driverId',
      fromFirestore: (json) => json,
    );
    final profileFlags = _profileCache[driverId]?.flags;
    if (status == null && profileFlags == null) {
      developer.log(
        'Sem dados de disponibilidade para $driverId.',
        name: 'DriverLocationRepositoryImpl',
      );
      return null;
    }
    final flags = _DriverAvailabilityFlags(
      isAvailable: status?['isAvailable'] as bool?,
      isActive: profileFlags?.isActive,
      availability: profileFlags?.availability,
    );
    _availabilityCache[driverId] = _DriverAvailabilityCache(
      flags: flags,
      fetchedAt: now,
    );
    return flags;
  }
}

class _DriverAvailabilityFlags {
  const _DriverAvailabilityFlags({
    required this.isAvailable,
    required this.isActive,
    required this.availability,
  });

  final bool? isAvailable;
  final bool? isActive;
  final bool? availability;
}

class _DriverAvailabilityCache {
  const _DriverAvailabilityCache({
    required this.flags,
    required this.fetchedAt,
  });

  final _DriverAvailabilityFlags flags;
  final DateTime fetchedAt;
}

class _DriverProfileFlags {
  const _DriverProfileFlags({
    required this.isActive,
    required this.availability,
  });

  final bool? isActive;
  final bool? availability;
}

class _DriverProfileCache {
  const _DriverProfileCache({
    required this.flags,
    required this.fetchedAt,
  });

  final _DriverProfileFlags flags;
  final DateTime fetchedAt;
}
