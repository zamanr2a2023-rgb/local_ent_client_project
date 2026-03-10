import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/transport_type.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/usecases/get_default_transport_type.dart';
import '../../domain/usecases/get_transport_types.dart';

enum TransportStepFailure {
  loadFailed,
}

class TransportStepState {
  const TransportStepState({
    required this.isLoading,
    required this.types,
    required this.selectedType,
    required this.fallbackType,
    required this.shouldApplyFallback,
    required this.failure,
  });

  final bool isLoading;
  final List<TransportType> types;
  final TransportType? selectedType;
  final TransportType? fallbackType;
  final bool shouldApplyFallback;
  final TransportStepFailure? failure;

  TransportStepState copyWith({
    bool? isLoading,
    List<TransportType>? types,
    TransportType? selectedType,
    TransportType? fallbackType,
    bool? shouldApplyFallback,
    TransportStepFailure? failure,
  }) {
    return TransportStepState(
      isLoading: isLoading ?? this.isLoading,
      types: types ?? this.types,
      selectedType: selectedType ?? this.selectedType,
      fallbackType: fallbackType ?? this.fallbackType,
      shouldApplyFallback: shouldApplyFallback ?? this.shouldApplyFallback,
      failure: failure,
    );
  }
}

class TransportStepController extends StateNotifier<TransportStepState> {
  TransportStepController(
    this._getTransportTypes,
    this._getDefaultTransportType,
  ) : super(
        const TransportStepState(
          isLoading: false,
          types: <TransportType>[],
          selectedType: null,
          fallbackType: null,
          shouldApplyFallback: false,
          failure: null,
        ),
      );

  final GetTransportTypes _getTransportTypes;
  final GetDefaultTransportType _getDefaultTransportType;

  Future<void> loadTypes(TransportType? currentSelection) async {
    state = state.copyWith(
      isLoading: true,
      failure: null,
      shouldApplyFallback: false,
    );
    final defaultType = await _getDefaultTransportType();
    try {
      final types = await _getTransportTypes();
      final selection = _resolveSelection(types, currentSelection, defaultType);
      final shouldApplyFallback = types.isEmpty;
      state = state.copyWith(
        isLoading: false,
        types: types,
        selectedType: selection,
        fallbackType: shouldApplyFallback ? defaultType : null,
        shouldApplyFallback: shouldApplyFallback,
      );
      developer.log(
        'Tipos de transporte carregados (${types.length}).',
        name: 'TransportStepController',
      );
    } catch (error) {
      developer.log(
        'Erro ao carregar tipos de transporte: $error',
        name: 'TransportStepController',
      );
      state = state.copyWith(
        isLoading: false,
        types: <TransportType>[],
        selectedType: null,
        fallbackType: defaultType,
        shouldApplyFallback: true,
        failure: TransportStepFailure.loadFailed,
      );
    }
  }

  void selectType(TransportType type) {
    state = state.copyWith(selectedType: type);
    developer.log(
      'Tipo de transporte selecionado: ${type.name}.',
      name: 'TransportStepController',
    );
  }

  void markFallbackApplied() {
    state = state.copyWith(shouldApplyFallback: false);
  }

  TransportType? _resolveSelection(
    List<TransportType> types,
    TransportType? currentSelection,
    TransportType defaultType,
  ) {
    if (types.isEmpty) {
      return null;
    }
    if (currentSelection != null) {
      for (final type in types) {
        if (type.id == currentSelection.id) {
          return type;
        }
      }
    }
    if (types.any((type) => type.id == defaultType.id)) {
      return types.firstWhere((type) => type.id == defaultType.id);
    }
    return types.first;
  }
}

final transportStepProvider =
    StateNotifierProvider.autoDispose<
      TransportStepController,
      TransportStepState
    >((ref) {
      return TransportStepController(
        ref.watch(getTransportTypesProvider),
        ref.watch(getDefaultTransportTypeProvider),
      );
    });
