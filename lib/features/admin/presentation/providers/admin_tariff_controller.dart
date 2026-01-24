import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/providers/pricing_domain_providers.dart';
import '../../../pricing/domain/usecases/get_current_tariff.dart';
import '../../../pricing/domain/usecases/save_tariff.dart';
import 'admin_tariff_state.dart';

final adminTariffControllerProvider =
    StateNotifierProvider<AdminTariffController, AdminTariffState>((ref) {
  return AdminTariffController(
    getCurrentTariff: ref.watch(getCurrentTariffProvider),
    saveTariff: ref.watch(saveTariffProvider),
  );
});

class AdminTariffController extends StateNotifier<AdminTariffState> {
  AdminTariffController({
    required GetCurrentTariff getCurrentTariff,
    required SaveTariff saveTariff,
  })  : _getCurrentTariff = getCurrentTariff,
        _saveTariff = saveTariff,
        super(const AdminTariffState.idle()) {
    loadTariff();
  }

  final GetCurrentTariff _getCurrentTariff;
  final SaveTariff _saveTariff;

  Future<void> loadTariff() async {
    state = state.copyWith(status: AdminTariffStatus.loading);
    developer.log('A carregar tarifário.', name: 'AdminTariffController');
    try {
      final tariff = await _getCurrentTariff();
      state = state.copyWith(
        status: AdminTariffStatus.idle,
        tariff: tariff,
      );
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
      await _saveTariff(tariff);
      state = state.copyWith(
        status: AdminTariffStatus.success,
        tariff: tariff,
      );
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
