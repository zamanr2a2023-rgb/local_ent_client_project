import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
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

  String _profilePath(String uid) {
    return 'users/$uid';
  }
}
