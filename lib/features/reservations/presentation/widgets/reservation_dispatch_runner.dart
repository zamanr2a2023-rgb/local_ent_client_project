import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../../app/di/injection.dart';
import '../../domain/use_cases/run_reservation_dispatcher.dart';

class ReservationDispatchRunner extends StatefulWidget {
  const ReservationDispatchRunner({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ReservationDispatchRunner> createState() =>
      _ReservationDispatchRunnerState();
}

class _ReservationDispatchRunnerState extends State<ReservationDispatchRunner> {
  static const Duration _tickInterval = Duration(minutes: 1);

  final RunReservationDispatcherUseCase _useCase =
      serviceLocator<RunReservationDispatcherUseCase>();
  Timer? _timer;
  bool _isDispatching = false;

  @override
  void initState() {
    super.initState();
    _runDispatch();
    _timer = Timer.periodic(_tickInterval, (_) => _runDispatch());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _runDispatch() async {
    if (_isDispatching) {
      return;
    }
    _isDispatching = true;
    try {
      await _useCase.execute();
    } catch (error, stackTrace) {
      log(
        'Reservation dispatch tick failed.',
        name: 'ReservationDispatchRunner',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isDispatching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
