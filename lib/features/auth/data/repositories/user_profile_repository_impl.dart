import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../mappers/user_profile_firestore_mapper.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final UserProfileFirestoreMapper _mapper;

  @override
  Future<UserProfile?> fetchProfile(String uid) {
    final path = _profilePath(uid);
    developer.log(
      'A obter perfil do utilizador em $path.',
      name: 'UserProfileRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, uid: uid),
    );
  }

  @override
  Future<void> createProfile(UserProfile profile) {
    final path = _profilePath(profile.uid);
    developer.log(
      'A criar perfil do utilizador em $path.',
      name: 'UserProfileRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: profile,
      toFirestore: _mapper.toCreateJson,
    );
  }

  @override
  Future<void> updateUiCurrency({
    required String uid,
    required CurrencyCode uiCurrency,
  }) {
    final path = _profilePath(uid);
    developer.log(
      'A atualizar uiCurrency em $path para ${uiCurrency.code}.',
      name: 'UserProfileRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'uiCurrency': uiCurrency.code,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  String _profilePath(String uid) {
    return 'users/$uid';
  }
}
