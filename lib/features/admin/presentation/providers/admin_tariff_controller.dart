import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../pricing/domain/entities/tariff_penalty_fees.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';
import '../../../pricing/domain/repositories/tariff_repository.dart';
import '../../../pricing/application/providers/pricing_domain_providers.dart';
import '../../../../core/domain/value_objects/money.dart';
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
      final tariff =
          await _tariffRepository.fetchTariff(_adminTariffId) ??
          const Tariff(
            id: _adminTariffId,
            baseByTransportType: {
              'premium': Money(amountMinor: 250, currency: CurrencyCode.eur),
              'standard': Money(amountMinor: 250, currency: CurrencyCode.eur),
              'xl_van': Money(amountMinor: 250, currency: CurrencyCode.eur),
            },
            perKm: Money(amountMinor: 120, currency: CurrencyCode.eur),
            perWaitMinute: Money(amountMinor: 10, currency: CurrencyCode.eur),
            distanceTiers: [
              TariffDistanceTier(
                startMetersInclusive: 0,
                endMetersExclusive: null,
                perKm: Money(amountMinor: 120, currency: CurrencyCode.eur),
              ),
            ],
            penaltyFees: TariffPenaltyFees.empty(),
            multiplierRules: [],
          );
      state = state.copyWith(status: AdminTariffStatus.idle, tariff: tariff);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar tarifário: $error',
        name: 'AdminTariffController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTariffStatus.error,
        errorMessage: 'load_failed',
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
          errorMessage: 'missing_admin',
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
        errorMessage: 'save_failed',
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
