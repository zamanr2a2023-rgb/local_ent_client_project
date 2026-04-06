import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class ChatMessageValidator implements FirestoreCollectionValidator {
  static const Set<String> _allowedSenderRoles = <String>{
    'client',
    'driver',
    'admin',
    'manager',
    'ops',
    'system',
  };

  @override
  String get collectionKey => 'chatThreads/chatMessages';

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    _validate(builder, data, requireCoreFields: false);
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    _validate(
      builder,
      data,
      requireCoreFields: action == FirestoreWriteAction.create,
    );
    return builder.build();
  }

  void _validate(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool requireCoreFields,
  }) {
    if (requireCoreFields) {
      builder.requireNonEmptyString(data, 'threadId');
      builder.requireNonEmptyString(data, 'senderUserId');
      builder.requireNonEmptyString(data, 'senderRole');
      builder.requireNonEmptyString(data, 'senderDisplayName');
      builder.requireNonEmptyString(data, 'body');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireNonEmptyString(data, 'clientMessageId');
    }
    builder.optionalNonEmptyString(data, 'threadId');
    builder.optionalNonEmptyString(data, 'senderUserId');
    builder.optionalNonEmptyString(data, 'senderRole');
    builder.optionalNonEmptyString(data, 'senderDisplayName');
    builder.optionalNonEmptyString(data, 'body');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalNonEmptyString(data, 'clientMessageId');
    final senderRole = data['senderRole'];
    if (senderRole == null) {
      return;
    }
    if (senderRole is! String) {
      builder.warn('senderRole deve ser string.');
      return;
    }
    if (!_allowedSenderRoles.contains(senderRole.trim())) {
      builder.warn('senderRole inválido: $senderRole.');
    }
  }
}
