import '../../../../core/domain/services/short_reference_formatter.dart';

class ReportIdentityPresenter {
  const ReportIdentityPresenter({
    ShortReferenceFormatter shortReferenceFormatter =
        const ShortReferenceFormatter(),
  }) : _shortReferenceFormatter = shortReferenceFormatter;

  final ShortReferenceFormatter _shortReferenceFormatter;

  String tripReference(String? tripId) {
    final shortReference = _shortReferenceFormatter.format(tripId);
    if (shortReference.isEmpty) {
      return 'Viagem sem referência';
    }
    return 'Viagem $shortReference';
  }

  String movementReference(String? entryId) {
    final shortReference = _shortReferenceFormatter.format(entryId);
    if (shortReference.isEmpty) {
      return 'Movimento sem referência';
    }
    return 'Mov. $shortReference';
  }

  String technicalId(String? value) {
    final normalized = value?.trim() ?? '';
    return normalized.isEmpty ? '—' : normalized;
  }

  String technicalReference(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return 'Sem referência técnica';
    }
    return 'Ref. técnica ${_shortReferenceFormatter.format(normalized)}';
  }

  String entityReference(
    String? value, {
    required String entityLabel,
  }) {
    final shortReference = _shortReferenceFormatter.format(value);
    if (shortReference.isEmpty) {
      return '$entityLabel sem referência';
    }
    return '$entityLabel $shortReference';
  }
}
