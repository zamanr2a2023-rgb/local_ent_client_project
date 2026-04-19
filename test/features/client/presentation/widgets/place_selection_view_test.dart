import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/client/domain/entities/place_details.dart';
import 'package:local_transport/features/client/presentation/widgets/place_selection_view.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  testWidgets('removes a recent destination from the recent list', (
    tester,
  ) async {
    const recentDestination = PlaceDetails(
      latitude: 38.7223,
      longitude: -9.1393,
      formattedAddress: 'Lisboa',
    );
    PlaceDetails? removedDestination;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PlaceSearchPanel(
            controller: TextEditingController(),
            focusNode: FocusNode(),
            searchLabel: 'Destino',
            searchHint: 'Pesquisar',
            emptyMessage: 'Sem destinos',
            isLoadingSuggestions: false,
            isLoadingDetails: false,
            suggestions: const [],
            showRecentDestinations: true,
            recentDestinations: const [recentDestination],
            recentDestinationsLabel: 'Destinos recentes',
            onQueryChanged: (_) {},
            onSuggestionSelected: (_) {},
            onRecentDestinationSelected: (_) {},
            onRecentDestinationRemoved: (destination) {
              removedDestination = destination;
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(
      removedDestination?.formattedAddress,
      recentDestination.formattedAddress,
    );
  });
}
