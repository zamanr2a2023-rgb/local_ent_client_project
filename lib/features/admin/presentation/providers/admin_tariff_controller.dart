import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/validation/firestore_schema_validation_exception.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/repositories/tariff_repository.dart';
import '../../../pricing/application/providers/pricing_domain_providers.dart';
import '../../application/providers/admin_tariff_domain_providers.dart';
import '../../domain/usecases/save_tariff_with_audit.dart';
import 'admin_tariff_state.dart';

final adminTariffControllerProvider =
    StateNotifierProvider<AdminTariffController, AdminTariffState>((ref) {
      return AdminTariffController(
        tariffRepository: ref.watch(tariffRepositoryProvider),
        saveTariff: ref.watch(saveTariffWithAuditProvider),
        getCurrentUserId: ref.watch(getCurrentUserIdProvider).call,
        getCurrentUserEmail: ref.watch(getCurrentUserEmailProvider).call,
      );
    });

class AdminTariffController extends StateNotifier<AdminTariffState> {
  static const _loadFailed = 'load_failed';
  static const _loadInvalidSchema = 'load_invalid_schema';
  static const _missingAdmin = 'missing_admin';
  static const _saveFailed = 'save_failed';
  AdminTariffController({
    required TariffRepository tariffRepository,
    required SaveTariffWithAudit saveTariff,
    required String? Function() getCurrentUserId,
    required String? Function() getCurrentUserEmail,
  }) : _tariffRepository = tariffRepository,
       _saveTariff = saveTariff,
       _getCurrentUserId = getCurrentUserId,
       _getCurrentUserEmail = getCurrentUserEmail,
       super(const AdminTariffState.idle()) {
    loadTariff();
  }

  static const _adminTariffId = 'admin_default';

  final TariffRepository _tariffRepository;
  final SaveTariffWithAudit _saveTariff;
  final String? Function() _getCurrentUserId;
  final String? Function() _getCurrentUserEmail;

  Future<void> loadTariff() async {
    state = state.copyWith(status: AdminTariffStatus.loading);
    developer.log('A carregar tarifário.', name: 'AdminTariffController');
    try {
      final tariff = await _tariffRepository.fetchTariff(_adminTariffId);
      if (tariff == null) {
        developer.log(
          'Tarifário $_adminTariffId ausente.',
          name: 'AdminTariffController',
          level: 1000,
        );
        throw StateError('Tarifário $_adminTariffId ausente.');
      }
      state = state.copyWith(status: AdminTariffStatus.idle, tariff: tariff);
    } on FirestoreSchemaValidationException catch (error, stackTrace) {
      final isAdminTariffSchemaFailure =
          error.path == 'tariffs/$_adminTariffId' &&
          error.issues.any((issue) => issue.contains('baseByTransportType'));
      developer.log(
        'Schema inválido ao carregar tarifário $_adminTariffId. '
        'Issues=${error.issues.join(' | ')}. '
        'Remediação: executar `cd functions && npm run migrate:tariff:base-by-transport-type -- --apply` '
        'após garantir que o projeto Firebase apontado contém o documento legado correto.',
        name: 'AdminTariffController',
        level: 1000,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTariffStatus.error,
        errorMessage: isAdminTariffSchemaFailure
            ? _loadInvalidSchema
            : _loadFailed,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar tarifário: $error',
        name: 'AdminTariffController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTariffStatus.error,
        errorMessage: _loadFailed,
      );
    }
  }

  Future<void> saveTariff(Tariff tariff) async {
    state = state.copyWith(status: AdminTariffStatus.saving);
    developer.log('A guardar tarifário.', name: 'AdminTariffController');
    try {
      final adminId = _getCurrentUserId();
      if (adminId == null || adminId.trim().isEmpty) {
        developer.log(
          'Admin não autenticado para guardar tarifário.',
          name: 'AdminTariffController',
        );
        state = state.copyWith(
          status: AdminTariffStatus.error,
          errorMessage: _missingAdmin,
        );
        return;
      }
      await _saveTariff(
        tariff: tariff,
        adminId: adminId,
        adminEmail: _getCurrentUserEmail(),
      );
      state = state.copyWith(status: AdminTariffStatus.success, tariff: tariff);
      developer.log('Tarifário guardado.', name: 'AdminTariffController');
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao guardar tarifário: $error',
        name: 'AdminTariffController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTariffStatus.error,
        errorMessage: _saveFailed,
      );
    }
  }

  void resetStatus() {
    if (state.status == AdminTariffStatus.idle) {
      return;
    }
    developer.log(
      'A resetar estado do tarifário.',
      name: 'AdminTariffController',
    );
    state = state.copyWith(status: AdminTariffStatus.idle, errorMessage: null);
  }
}
