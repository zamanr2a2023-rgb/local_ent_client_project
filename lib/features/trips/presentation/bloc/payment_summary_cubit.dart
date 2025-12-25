import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/payment_method.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/fetch_payment_details.dart';
import '../../domain/usecases/select_payment_method.dart';
import 'payment_summary_state.dart';

class PaymentSummaryCubit extends Cubit<PaymentSummaryState> {
  PaymentSummaryCubit({
    required FetchPaymentDetailsUseCase fetchPaymentDetailsUseCase,
    required SelectPaymentMethodUseCase selectPaymentMethodUseCase,
  })  : _fetchPaymentDetailsUseCase = fetchPaymentDetailsUseCase,
        _selectPaymentMethodUseCase = selectPaymentMethodUseCase,
        super(const PaymentSummaryState.initial());

  final FetchPaymentDetailsUseCase _fetchPaymentDetailsUseCase;
  final SelectPaymentMethodUseCase _selectPaymentMethodUseCase;

  Future<void> load(Trip trip) async {
    log(
      'PaymentSummaryCubit: loading payment details for tripId=${trip.id}.',
      name: 'PaymentSummaryCubit',
    );
    emit(
      state.copyWith(
        status: PaymentSummaryStatus.loading,
        clearFailure: true,
      ),
    );
    try {
      final details = await _fetchPaymentDetailsUseCase.execute(trip);
      emit(
        state.copyWith(
          status: PaymentSummaryStatus.ready,
          details: details,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'PaymentSummaryCubit: failed to load payment details.',
        name: 'PaymentSummaryCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: PaymentSummaryStatus.failure,
          failureReason: PaymentSummaryFailureReason.loadFailed,
        ),
      );
    }
  }

  Future<void> selectMethod(PaymentMethod method) async {
    final details = state.details;
    if (details == null) {
      return;
    }
    log(
      'PaymentSummaryCubit: selecting method=${method.id} for tripId=${details.tripId}.',
      name: 'PaymentSummaryCubit',
    );
    emit(
      state.copyWith(
        status: PaymentSummaryStatus.updating,
        clearFailure: true,
      ),
    );
    try {
      final updated = await _selectPaymentMethodUseCase.execute(
        tripId: details.tripId,
        method: method,
      );
      emit(
        state.copyWith(
          status: PaymentSummaryStatus.ready,
          details: updated,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'PaymentSummaryCubit: failed to update payment method.',
        name: 'PaymentSummaryCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: PaymentSummaryStatus.failure,
          failureReason: PaymentSummaryFailureReason.updateFailed,
        ),
      );
    }
  }
}
