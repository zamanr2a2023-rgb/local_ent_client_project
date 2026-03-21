import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';
import 'admin_tariff_money_codec.dart';

class AdminTariffDistanceTierDraftParser {
  const AdminTariffDistanceTierDraftParser({
    AdminTariffMoneyCodec moneyCodec = const AdminTariffMoneyCodec(),
  }) : _moneyCodec = moneyCodec;

  final AdminTariffMoneyCodec _moneyCodec;

  AdminTariffDistanceTierDraftEvaluation evaluate({
    required int tierCount,
    required List<String> endKmValues,
    required List<String> perKmValues,
    required CurrencyCode currency,
    required String locale,
  }) {
    final drafts = <AdminTariffDistanceTierDraftState>[];
    var expectedStartMeters = 0;
    var allPreviousTiersComplete = true;

    for (var index = 0; index < tierCount; index++) {
      final isLastTier = index == tierCount - 1;
      final completionIssues = <AdminTariffDistanceTierFieldIssue>[];

      final perKmMinor = _moneyCodec.parseToMinor(
        raw: perKmValues[index],
        currency: currency,
        locale: locale,
      );
      if (perKmMinor == null) {
        completionIssues.add(
          AdminTariffDistanceTierFieldIssue(
            field: AdminTariffDistanceTierField.perKm,
            type: _resolveIssueType(perKmValues[index]),
          ),
        );
      }

      int? endMetersExclusive;
      if (!isLastTier) {
        endMetersExclusive = _parseEndMetersExclusive(
          raw: endKmValues[index],
          startMetersInclusive: expectedStartMeters,
        );
        if (endMetersExclusive == null) {
          completionIssues.add(
            AdminTariffDistanceTierFieldIssue(
              field: AdminTariffDistanceTierField.endKm,
              type: _resolveIssueType(endKmValues[index]),
            ),
          );
        }
      }

      final isUnlocked = index == 0 || allPreviousTiersComplete;
      final blockingIssues = isUnlocked
          ? const <AdminTariffDistanceTierFieldIssue>[]
          : _resolveBlockingIssues(
              drafts: drafts,
              fallbackField: isLastTier
                  ? AdminTariffDistanceTierField.perKm
                  : AdminTariffDistanceTierField.endKm,
            );

      final draft = AdminTariffDistanceTierDraftState(
        index: index,
        startMetersInclusive: expectedStartMeters,
        endMetersExclusive: endMetersExclusive,
        perKmMinor: perKmMinor,
        isLastTier: isLastTier,
        isUnlocked: isUnlocked,
        completionIssues: completionIssues,
        blockingIssues: blockingIssues,
      );
      drafts.add(draft);

      if (endMetersExclusive != null) {
        expectedStartMeters = endMetersExclusive;
      }
      allPreviousTiersComplete = allPreviousTiersComplete && draft.isComplete;
    }

    return AdminTariffDistanceTierDraftEvaluation(drafts: drafts);
  }

  int? _parseEndMetersExclusive({
    required String raw,
    required int startMetersInclusive,
  }) {
    final endKm = _parseDouble(raw);
    if (endKm == null || endKm <= 0) {
      return null;
    }
    final endMetersExclusive = (endKm * 1000).round();
    if (endMetersExclusive <= startMetersInclusive) {
      return null;
    }
    return endMetersExclusive;
  }

  double? _parseDouble(String raw) {
    final normalized = AppValidators.normalizeDecimalInput(raw);
    if (normalized == null) {
      return null;
    }
    return double.tryParse(normalized);
  }

  AdminTariffDistanceTierFieldIssueType _resolveIssueType(String raw) {
    return raw.trim().isEmpty
        ? AdminTariffDistanceTierFieldIssueType.missing
        : AdminTariffDistanceTierFieldIssueType.invalid;
  }

  List<AdminTariffDistanceTierFieldIssue> _resolveBlockingIssues({
    required List<AdminTariffDistanceTierDraftState> drafts,
    required AdminTariffDistanceTierField fallbackField,
  }) {
    for (var index = drafts.length - 1; index >= 0; index--) {
      final draft = drafts[index];
      if (draft.isComplete) {
        continue;
      }
      return draft.completionIssues;
    }
    return <AdminTariffDistanceTierFieldIssue>[
      AdminTariffDistanceTierFieldIssue(
        field: fallbackField,
        type: AdminTariffDistanceTierFieldIssueType.missing,
      ),
    ];
  }
}

class AdminTariffDistanceTierDraftEvaluation {
  const AdminTariffDistanceTierDraftEvaluation({required this.drafts});

  final List<AdminTariffDistanceTierDraftState> drafts;

  bool get isComplete => drafts.every((draft) => draft.isComplete);

  List<TariffDistanceTier>? buildDistanceTiers({
    required CurrencyCode currency,
  }) {
    if (!isComplete) {
      return null;
    }
    return drafts
        .map(
          (draft) => TariffDistanceTier(
            startMetersInclusive: draft.startMetersInclusive,
            endMetersExclusive: draft.endMetersExclusive,
            perKm: Money(
              amountMinor: draft.perKmMinor!,
              currency: currency,
            ),
          ),
        )
        .toList(growable: false);
  }
}

class AdminTariffDistanceTierDraftState {
  const AdminTariffDistanceTierDraftState({
    required this.index,
    required this.startMetersInclusive,
    required this.endMetersExclusive,
    required this.perKmMinor,
    required this.isLastTier,
    required this.isUnlocked,
    required this.completionIssues,
    required this.blockingIssues,
  });

  final int index;
  final int startMetersInclusive;
  final int? endMetersExclusive;
  final int? perKmMinor;
  final bool isLastTier;
  final bool isUnlocked;
  final List<AdminTariffDistanceTierFieldIssue> completionIssues;
  final List<AdminTariffDistanceTierFieldIssue> blockingIssues;

  bool get isComplete => completionIssues.isEmpty;
}

class AdminTariffDistanceTierFieldIssue {
  const AdminTariffDistanceTierFieldIssue({
    required this.field,
    required this.type,
  });

  final AdminTariffDistanceTierField field;
  final AdminTariffDistanceTierFieldIssueType type;
}

enum AdminTariffDistanceTierField { endKm, perKm }

enum AdminTariffDistanceTierFieldIssueType { missing, invalid }
