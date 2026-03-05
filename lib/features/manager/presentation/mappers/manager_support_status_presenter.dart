import '../../../../l10n/app_localizations.dart';

enum ManagerSupportStatus {
  open,
  inAnalysis,
  waitingClient,
  resolved,
  escalated,
}

class ManagerSupportStatusOption {
  const ManagerSupportStatusOption({
    required this.code,
    required this.label,
    required this.status,
  });

  final String code;
  final String label;
  final ManagerSupportStatus status;
}

class ManagerSupportStatusPresenter {
  const ManagerSupportStatusPresenter();

  static const String openCode = 'open';
  static const String inAnalysisCode = 'in_analysis';
  static const String waitingClientCode = 'waiting_client';
  static const String resolvedCode = 'resolved';
  static const String escalatedCode = 'escalated';

  static const Set<String> allowedCodes = <String>{
    openCode,
    inAnalysisCode,
    waitingClientCode,
    resolvedCode,
    escalatedCode,
  };

  String? normalizeCode(String? rawCode) {
    final normalized = rawCode?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return allowedCodes.contains(normalized) ? normalized : null;
  }

  bool isAllowedCode(String? rawCode) {
    return normalizeCode(rawCode) != null;
  }

  List<ManagerSupportStatusOption> options(AppLocalizations l10n) {
    return <ManagerSupportStatusOption>[
      ManagerSupportStatusOption(
        code: openCode,
        label: l10n.managerSupportStatusOpen,
        status: ManagerSupportStatus.open,
      ),
      ManagerSupportStatusOption(
        code: inAnalysisCode,
        label: l10n.managerSupportStatusInAnalysis,
        status: ManagerSupportStatus.inAnalysis,
      ),
      ManagerSupportStatusOption(
        code: waitingClientCode,
        label: l10n.managerSupportStatusWaitingClient,
        status: ManagerSupportStatus.waitingClient,
      ),
      ManagerSupportStatusOption(
        code: resolvedCode,
        label: l10n.managerSupportStatusResolved,
        status: ManagerSupportStatus.resolved,
      ),
      ManagerSupportStatusOption(
        code: escalatedCode,
        label: l10n.managerSupportStatusEscalated,
        status: ManagerSupportStatus.escalated,
      ),
    ];
  }

  String labelForCode(
    AppLocalizations l10n,
    String? rawCode, {
    String? legacyRawValue,
  }) {
    final normalizedCode = normalizeCode(rawCode);
    if (normalizedCode == null) {
      final raw = legacyRawValue?.trim();
      if (raw == null || raw.isEmpty) {
        return l10n.managerSupportStatusNotDefined;
      }
      return l10n.managerSupportStatusLegacy(raw);
    }
    switch (normalizedCode) {
      case openCode:
        return l10n.managerSupportStatusOpen;
      case inAnalysisCode:
        return l10n.managerSupportStatusInAnalysis;
      case waitingClientCode:
        return l10n.managerSupportStatusWaitingClient;
      case resolvedCode:
        return l10n.managerSupportStatusResolved;
      case escalatedCode:
        return l10n.managerSupportStatusEscalated;
    }
    return l10n.managerSupportStatusNotDefined;
  }
}
