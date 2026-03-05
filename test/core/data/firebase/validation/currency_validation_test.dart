import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/data/firebase/validation/firestore_write_action.dart';
import 'package:local_transport/core/data/firebase/validation/validators/cancellation_policy_validator.dart';
import 'package:local_transport/core/data/firebase/validation/validators/user_validator.dart';

void main() {
  group('UserValidator uiCurrency', () {
    final validator = UserValidator();

    test('accepts allowed uiCurrency values on update', () {
      final result = validator.validateWrite(
        'users/user_1',
        {
          'role': 'client',
          'uiCurrency': 'USD',
          'updatedAt': DateTime(2026, 3, 5),
        },
        FirestoreWriteAction.update,
      );

      expect(result.isValid, isTrue);
    });

    test('rejects unsupported uiCurrency', () {
      final result = validator.validateWrite(
        'users/user_1',
        {
          'role': 'client',
          'uiCurrency': 'BRL',
          'updatedAt': DateTime(2026, 3, 5),
        },
        FirestoreWriteAction.update,
      );

      expect(result.isValid, isFalse);
      expect(
        result.criticalIssues.any((issue) => issue.contains('uiCurrency')),
        isTrue,
      );
    });
  });

  group('CancellationPolicyValidator currency config', () {
    final validator = CancellationPolicyValidator();

    test('accepts valid config/currency create payload', () {
      final result = validator.validateWrite(
        'config/currency',
        {
          'cveToEur': '0.00907',
          'cveToUsd': '0.0101',
          'updatedAt': DateTime(2026, 3, 5),
          'updatedBy': 'admin_1',
          'version': 1,
        },
        FirestoreWriteAction.create,
      );

      expect(result.isValid, isTrue);
    });

    test('rejects config/currency create payload missing required fields', () {
      final result = validator.validateWrite(
        'config/currency',
        {
          'cveToEur': '0.00907',
          'updatedAt': DateTime(2026, 3, 5),
          'updatedBy': 'admin_1',
        },
        FirestoreWriteAction.create,
      );

      expect(result.isValid, isFalse);
      expect(result.criticalIssues.isNotEmpty, isTrue);
    });
  });
}
