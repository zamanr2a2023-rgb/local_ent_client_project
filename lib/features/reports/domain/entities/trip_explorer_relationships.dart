import 'report_relationship_scope.dart';

class TripExplorerRelationships {
  const TripExplorerRelationships({
    required this.scope,
    required this.clients,
    required this.drivers,
    required this.vehicles,
    required this.routes,
  });

  const TripExplorerRelationships.empty()
    : scope = ReportRelationshipScope.loadedResults,
      clients = const <TripExplorerRelationshipCount>[],
      drivers = const <TripExplorerRelationshipCount>[],
      vehicles = const <TripExplorerRelationshipCount>[],
      routes = const <TripExplorerRelationshipCount>[];

  final ReportRelationshipScope scope;
  final List<TripExplorerRelationshipCount> clients;
  final List<TripExplorerRelationshipCount> drivers;
  final List<TripExplorerRelationshipCount> vehicles;
  final List<TripExplorerRelationshipCount> routes;
}

class TripExplorerRelationshipCount {
  const TripExplorerRelationshipCount({
    required this.label,
    required this.tripCount,
  });

  final String label;
  final int tripCount;
}
