import 'package:flutter_test/flutter_test.dart';

import 'package:local_transport/features/billing/domain/rules/debt_limit_rule.dart';

void main() {
  group('DebtLimitRule', () {
    test('allows requests when balance is above default debt limit', () {
      const rule = DebtLimitRule();

      final canRequest = rule.canRequestTrip(
        balanceCents: -1500,
        debtLimitCents: null,
      );

      expect(canRequest, isTrue);
    });

    test('blocks requests when balance is below default debt limit', () {
      const rule = DebtLimitRule();

      final canRequest = rule.canRequestTrip(
        balanceCents: -2500,
        debtLimitCents: null,
      );

      expect(canRequest, isFalse);
    });
  });
}
