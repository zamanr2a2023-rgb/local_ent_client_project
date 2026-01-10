import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../map/presentation/screens/client_request_ride_screen.dart';
import '../bloc/trip_ui_cubit.dart';

class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripUiCubit(),
      child: const ClientRequestRideScreen(),
    );
  }
}
