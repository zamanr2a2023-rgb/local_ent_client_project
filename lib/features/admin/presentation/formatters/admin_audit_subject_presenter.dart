import '../../../../core/domain/services/short_reference_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';

class AdminAuditSubjectPresenter {
  const AdminAuditSubjectPresenter({
    required this.l10n,
    ShortReferenceFormatter shortReferenceFormatter =
        const ShortReferenceFormatter(),
  }) : _shortReferenceFormatter = shortReferenceFormatter;

  final AppLocalizations l10n;
  final ShortReferenceFormatter _shortReferenceFormatter;

  String? present(AuditEntry entry) {
    final rawSubject = entry.subject?.trim() ?? '';
    if (rawSubject.isEmpty) {
      return null;
    }
    if (!_looksTechnical(rawSubject)) {
      return rawSubject;
    }
    final shortReference = _shortReferenceFormatter.format(
      _extractTailReference(rawSubject),
    );
    if (shortReference.isEmpty) {
      return rawSubject;
    }
    final label = switch (entry.actionType) {
      AuditActionType.tripSurcharge => l10n.adminAuditSubjectTripLabel,
      AuditActionType.balanceAdjustment => l10n.adminAuditSubjectClientLabel,
      AuditActionType.tariffEdit => l10n.adminAuditSubjectTariffLabel,
    };
    return '$label · ${l10n.identityReferenceLabel} $shortReference';
  }

  bool _looksTechnical(String value) {
    return RegExp(r'^[A-Za-z0-9_/\-]{10,}$').hasMatch(value);
  }

  String _extractTailReference(String value) {
    final parts = value.split('/');
    return parts.isEmpty ? value : parts.last;
  }
}
