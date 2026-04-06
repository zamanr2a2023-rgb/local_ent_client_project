import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../domain/repositories/chat_repository.dart';
import '../mappers/chat_message_firestore_mapper.dart';
import '../mappers/chat_thread_firestore_mapper.dart';
import '../repositories/chat_repository_impl.dart';

final chatRepositoryImplementationProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    ref.watch(functionsServiceProvider),
    const ChatThreadFirestoreMapper(),
    const ChatMessageFirestoreMapper(),
  );
});
