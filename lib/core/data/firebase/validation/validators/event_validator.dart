import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class EventValidator implements FirestoreCollectionValidator {
  static const _minReminderOffsetMinutes = 1;
  static const _maxReminderOffsetWriteMinutes = 60;
  static const _maxReminderOffsetsPerEvent = 5;
  static const _maxTargetIdsPerEvent = 200;

  @override
  String get collectionKey => 'events';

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
    builder.requireString(data, 'targetType');
    builder.requireString(data, 'title');
    builder.requireString(data, 'message');
    builder.requireTimestamp(data, 'scheduledAt');
    builder.requireString(data, 'createdByAdminId');
    builder.requireString(data, 'status');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    _validateTargeting(
      builder,
      data,
      isCreate: false,
      shouldUseCriticalIssues: true,
    );
    _validateReminderOffsets(
      builder,
      data,
      shouldUseCriticalIssues: false,
      isWrite: false,
    );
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
    if (action == FirestoreWriteAction.create) {
      builder.requireString(data, 'targetType');
      builder.requireString(data, 'title');
      builder.requireString(data, 'message');
      builder.requireTimestamp(data, 'scheduledAt');
      builder.requireString(data, 'createdByAdminId');
      builder.requireString(data, 'status');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalString(data, 'targetType');
    _validateTargeting(
      builder,
      data,
      isCreate: action == FirestoreWriteAction.create,
      shouldUseCriticalIssues: true,
    );
    _validateReminderOffsets(
      builder,
      data,
      shouldUseCriticalIssues: true,
      isWrite: true,
    );
    builder.optionalString(data, 'title');
    builder.optionalString(data, 'message');
    builder.optionalTimestamp(data, 'scheduledAt');
    builder.optionalString(data, 'createdByAdminId');
    builder.optionalString(data, 'status');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }

  void _validateTargeting(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isCreate,
    required bool shouldUseCriticalIssues,
  }) {
    final targetTypeValue = data['targetType'];
    final targetIdsRaw = data['targetIds'];

    if (targetIdsRaw != null && targetIdsRaw is! List) {
      _reportIssue(
        builder,
        'targetIds deve ser lista.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
      return;
    }

    final targetIds = targetIdsRaw is List ? targetIdsRaw : const <dynamic>[];
    var hasInvalidTargetId = false;
    var hasDuplicateTargetIds = false;
    final normalizedTargetIds = <String>{};
    for (final targetId in targetIds) {
      if (targetId is! String || targetId.trim().isEmpty) {
        hasInvalidTargetId = true;
        break;
      }
      if (!normalizedTargetIds.add(targetId.trim())) {
        hasDuplicateTargetIds = true;
      }
    }
    if (hasInvalidTargetId) {
      _reportIssue(
        builder,
        'targetIds deve conter apenas strings não vazias.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }
    if (hasDuplicateTargetIds) {
      _reportIssue(
        builder,
        'targetIds não pode conter destinatários repetidos.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }
    if (targetIds.length > _maxTargetIdsPerEvent) {
      _reportIssue(
        builder,
        'targetIds excede o máximo de $_maxTargetIdsPerEvent.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }

    if (targetTypeValue is! String) {
      return;
    }

    final hasTargetIds = targetIds.isNotEmpty;
    final isBroadcastTarget = targetTypeValue == 'broadcast';

    if (isBroadcastTarget && hasTargetIds) {
      _reportIssue(
        builder,
        'targetIds deve estar vazio para eventos broadcast.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
      return;
    }

    if (!isCreate || isBroadcastTarget) {
      return;
    }

    if (!hasTargetIds) {
      _reportIssue(
        builder,
        'targetIds é obrigatório para eventos direcionados.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }
  }

  void _validateReminderOffsets(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool shouldUseCriticalIssues,
    required bool isWrite,
  }) {
    final rawOffsets = data['reminderOffsetsMinutes'];
    if (rawOffsets == null) {
      return;
    }
    if (rawOffsets is! List) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes deve ser lista.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
      return;
    }
    if (rawOffsets.isEmpty) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes não pode estar vazio.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
      return;
    }
    if (rawOffsets.length > _maxReminderOffsetsPerEvent) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes excede o máximo de $_maxReminderOffsetsPerEvent.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }

    final uniqueOffsets = <int>{};
    for (final rawOffset in rawOffsets) {
      if (rawOffset is! int) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes deve conter apenas inteiros.',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
        return;
      }
      if (rawOffset < _minReminderOffsetMinutes) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes deve conter valores >= $_minReminderOffsetMinutes.',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
        continue;
      }

      if (isWrite && rawOffset > _maxReminderOffsetWriteMinutes) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes deve conter valores <= $_maxReminderOffsetWriteMinutes em escrita.',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
        continue;
      }

      if (!isWrite && rawOffset > _maxReminderOffsetWriteMinutes) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes contém valor fora da política atual (> $_maxReminderOffsetWriteMinutes).',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
      }
      uniqueOffsets.add(rawOffset);
    }

    if (uniqueOffsets.length != rawOffsets.length) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes não pode conter valores repetidos.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message, {
    required bool shouldUseCriticalIssues,
  }) {
    if (shouldUseCriticalIssues) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
