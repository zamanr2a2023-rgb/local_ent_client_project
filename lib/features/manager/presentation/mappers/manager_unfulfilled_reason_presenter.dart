class ManagerUnfulfilledReasonPresentation {
  const ManagerUnfulfilledReasonPresentation({
    required this.label,
    required this.technicalCode,
  });

  final String label;
  final String? technicalCode;

  bool get hasTechnicalCode =>
      technicalCode != null && technicalCode!.trim().isNotEmpty;
}

class ManagerUnfulfilledReasonPresenter {
  const ManagerUnfulfilledReasonPresenter();

  static final RegExp _noLocationsWithinPattern = RegExp(
    r'^no_locations_within_(\d+)km$',
  );
  static final RegExp _noAvailableNearPickupWithinPattern = RegExp(
    r'^no_available_drivers_near_pickup_within_(\d+)km$',
  );

  ManagerUnfulfilledReasonPresentation present(String? reasonCode) {
    final normalizedCode = reasonCode?.trim();
    if (normalizedCode == null || normalizedCode.isEmpty) {
      return const ManagerUnfulfilledReasonPresentation(
        label: 'Indisponível.',
        technicalCode: null,
      );
    }

    final noLocationsMatch = _noLocationsWithinPattern.firstMatch(
      normalizedCode,
    );
    if (noLocationsMatch != null) {
      final km = noLocationsMatch.group(1);
      return ManagerUnfulfilledReasonPresentation(
        label: 'Sem localizações de motoristas num raio de $km km.',
        technicalCode: normalizedCode,
      );
    }

    final noAvailableNearPickupMatch = _noAvailableNearPickupWithinPattern
        .firstMatch(normalizedCode);
    if (noAvailableNearPickupMatch != null) {
      final km = noAvailableNearPickupMatch.group(1);
      return ManagerUnfulfilledReasonPresentation(
        label:
            'Sem motoristas disponíveis perto da recolha num raio de $km km.',
        technicalCode: normalizedCode,
      );
    }

    final mappedLabel = switch (normalizedCode) {
      'pickup_missing' => 'Ponto de recolha inválido ou em falta.',
      'destination_missing' => 'Destino inválido ou em falta.',
      'no_available_drivers_status' =>
        'Não existem motoristas disponíveis neste momento.',
      'no_vehicle_assignment_for_nearby_drivers' =>
        'Os motoristas próximos não têm viatura atribuída.',
      'nearby_drivers_busy' => 'Os motoristas próximos estão ocupados.',
      'nearby_drivers_with_reservation_conflict' =>
        'Os motoristas próximos têm conflito com reservas.',
      'nearby_drivers_reserved_in_batch' =>
        'Os motoristas próximos ficaram reservados noutra atribuição.',
      'no_assignable_driver_vehicle_candidate' =>
        'Não foi possível atribuir motorista e viatura elegíveis.',
      'no_eligible_driver_candidates' =>
        'Não foram encontrados candidatos elegíveis para atribuição.',
      'driver_timeout' =>
        'O motorista atribuído não aceitou dentro do tempo limite.',
      _ => 'Sem motorista disponível (motivo operacional não mapeado).',
    };

    return ManagerUnfulfilledReasonPresentation(
      label: mappedLabel,
      technicalCode: normalizedCode,
    );
  }
}
