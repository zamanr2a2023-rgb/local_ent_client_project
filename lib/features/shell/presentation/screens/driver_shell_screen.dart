import 'package:flutter/material.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../map/presentation/screens/driver_availability_screen.dart';
import '../../../map/presentation/screens/driver_trip_screen.dart';
import '../../../trips/presentation/screens/trips_list_screen.dart';
import '../../../profiles/presentation/screens/account_screen.dart';

class DriverShellScreen extends StatefulWidget {
  const DriverShellScreen({super.key});

  @override
  State<DriverShellScreen> createState() => _DriverShellScreenState();
}

class _DriverShellScreenState extends State<DriverShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final screens = const [
      DriverAvailabilityScreen(),
      DriverTripScreen(),
      TripsListScreen(scope: TripsListScope.driver),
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
              icon: const Icon(Icons.location_searching_outlined),
              label: l10n.driverTabAvailability,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.navigation_outlined),
              label: l10n.driverTabTrips,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history_outlined),
              label: l10n.driverTabHistory,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              label: l10n.driverTabAccount,
            ),
          ],
        ),
      ),
    );
  }
}
