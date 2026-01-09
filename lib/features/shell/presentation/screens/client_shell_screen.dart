import 'package:flutter/material.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../map/presentation/screens/client_request_ride_screen.dart';
import '../../../reservations/presentation/screens/reservations_screen.dart';
import '../../../trips/presentation/screens/trips_list_screen.dart';
import '../../../profiles/presentation/screens/account_screen.dart';

class ClientShellScreen extends StatefulWidget {
  const ClientShellScreen({super.key});

  @override
  State<ClientShellScreen> createState() => _ClientShellScreenState();
}

class _ClientShellScreenState extends State<ClientShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final screens = const [
      ClientRequestRideScreen(),
      ReservationsScreen(),
      TripsListScreen(scope: TripsListScope.client),
      AccountScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(top: AppSpacingSemantics.gap.compact),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.map_outlined),
              label: l10n.clientTabRequestRide,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.event_note_outlined),
              label: l10n.clientTabReservations,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.route_outlined),
              label: l10n.clientTabTrips,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              label: l10n.clientTabAccount,
            ),
          ],
        ),
      ),
    );
  }
}
