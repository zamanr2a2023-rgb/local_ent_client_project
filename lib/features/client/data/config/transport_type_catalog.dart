import '../../domain/entities/transport_type.dart';

class TransportTypeCatalog {
  const TransportTypeCatalog(this.types);

  final List<TransportType> types;

  TransportType defaultType() {
    return types.first;
  }
}

const TransportTypeCatalog transportTypeCatalog = TransportTypeCatalog(
  <TransportType>[
    TransportType(
      id: 'standard',
      name: 'Standard',
      description: 'Viagens do dia a dia com conforto.',
      multiplier: 1.0,
    ),
    TransportType(
      id: 'xl_van',
      name: 'XL/Van',
      description: 'Mais espaço para grupos ou bagagem.',
      multiplier: 1.35,
    ),
    TransportType(
      id: 'premium',
      name: 'Premium',
      description: 'Conforto extra e prioridade no serviço.',
      multiplier: 1.6,
    ),
  ],
);
