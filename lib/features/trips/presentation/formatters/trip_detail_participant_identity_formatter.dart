import 'dart:developer' as developer;

import '../../../../core/presentation/formatters/display_identity.dart';

class TripDetailParticipantIdentityFormatter {
  const TripDetailParticipantIdentityFormatter();

  DisplayIdentity person({
    String? displayName,
    String? fullName,
    String? name,
    String? email,
    String? phone,
    required String unavailableLabel,
    String? logContext,
  }) {
    final primary = _firstNonEmpty(
      <String?>[
        displayName,
        fullName,
        name,
        email,
        phone,
      ],
    );
    if (primary != null) {
      final subtitle = _firstNonEmpty(
        <String?>[
          _subtitleCandidate(email, primary),
          _subtitleCandidate(phone, primary),
        ],
      );
      return DisplayIdentity(
        title: primary,
        subtitle: subtitle,
      );
    }
    return _fallbackIdentity(
      unavailableLabel: unavailableLabel,
      entity: 'person',
      logContext: logContext,
    );
  }

  DisplayIdentity vehicle({
    String? plate,
    String? model,
    String? transportType,
    required String unavailableLabel,
    String? logContext,
  }) {
    final primary = _firstNonEmpty(<String?>[plate, model, transportType]);
    if (primary != null) {
      final subtitle = _firstNonEmpty(<String?>[
        _subtitleCandidate(model, primary),
        _subtitleCandidate(transportType, primary),
      ]);
      return DisplayIdentity(
        title: primary,
        subtitle: subtitle,
      );
    }
    return _fallbackIdentity(
      unavailableLabel: unavailableLabel,
      entity: 'vehicle',
      logContext: logContext,
    );
  }

  DisplayIdentity _fallbackIdentity({
    required String unavailableLabel,
    required String entity,
    String? logContext,
  }) {
    if (logContext != null) {
      developer.log(
        'CRITICAL: participante sem identidade human-friendly para $entity.',
        name: logContext,
      );
    }
    return DisplayIdentity(title: unavailableLabel);
  }

  String? _subtitleCandidate(String? value, String primary) {
    final normalized = _normalize(value);
    if (normalized == null || normalized == primary) {
      return null;
    }
    return normalized;
  }

  String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final normalized = _normalize(value);
      if (normalized != null) {
        return normalized;
      }
    }
    return null;
  }

  String? _normalize(String? value) {
    final normalized = value?.trim() ?? '';
    return normalized.isEmpty ? null : normalized;
  }
}
