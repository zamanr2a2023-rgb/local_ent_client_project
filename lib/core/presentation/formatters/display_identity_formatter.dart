import 'dart:developer' as developer;

import '../../domain/services/short_reference_formatter.dart';
import 'display_identity.dart';

class DisplayIdentityFormatter {
  const DisplayIdentityFormatter({
    ShortReferenceFormatter shortReferenceFormatter =
        const ShortReferenceFormatter(),
  }) : _shortReferenceFormatter = shortReferenceFormatter;

  final ShortReferenceFormatter _shortReferenceFormatter;

  DisplayIdentity person({
    String? displayName,
    String? fullName,
    String? name,
    String? email,
    String? phone,
    String? id,
    required String referenceLabel,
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
    final shortReference = _shortReferenceFormatter.format(id);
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
        shortReference: shortReference.isEmpty ? null : shortReference,
      );
    }
    return _fallbackIdentity(
      referenceLabel: referenceLabel,
      shortReference: shortReference,
      logContext: logContext,
      entity: 'person',
    );
  }

  DisplayIdentity vehicle({
    String? plate,
    String? model,
    String? transportType,
    String? id,
    required String referenceLabel,
    String? logContext,
  }) {
    final primary = _firstNonEmpty(<String?>[plate, model, transportType]);
    final shortReference = _shortReferenceFormatter.format(id);
    if (primary != null) {
      final subtitle = _firstNonEmpty(<String?>[
        _subtitleCandidate(model, primary),
        _subtitleCandidate(transportType, primary),
      ]);
      return DisplayIdentity(
        title: primary,
        subtitle: subtitle,
        shortReference: shortReference.isEmpty ? null : shortReference,
      );
    }
    return _fallbackIdentity(
      referenceLabel: referenceLabel,
      shortReference: shortReference,
      logContext: logContext,
      entity: 'vehicle',
    );
  }

  String tripTitle({
    required String? pickupAddress,
    required String? destinationAddress,
    required String fallbackTitle,
  }) {
    final pickup = _normalize(pickupAddress);
    final destination = _normalize(destinationAddress);
    if (pickup != null && destination != null) {
      return '$pickup -> $destination';
    }
    if (pickup != null) {
      return pickup;
    }
    if (destination != null) {
      return destination;
    }
    return fallbackTitle;
  }

  DisplayIdentity _fallbackIdentity({
    required String referenceLabel,
    required String shortReference,
    required String entity,
    String? logContext,
  }) {
    if (shortReference.isEmpty) {
      if (logContext != null) {
        developer.log(
          'CRITICAL: fallback identity sem referência para $entity.',
          name: logContext,
        );
      }
      return DisplayIdentity(title: referenceLabel);
    }
    if (logContext != null) {
      developer.log(
        'CRITICAL: fallback identity aplicado para $entity ($shortReference).',
        name: logContext,
      );
    }
    return DisplayIdentity(
      title: '$referenceLabel $shortReference',
      shortReference: shortReference,
    );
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
