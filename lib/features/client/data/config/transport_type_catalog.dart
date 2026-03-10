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
      description: '',
      multiplier: 1,
    ),
    TransportType(
      id: 'xl_van',
      name: 'XL/Van',
      description: '',
      multiplier: 1.35,
    ),
    TransportType(
      id: 'premium',
      name: 'Premium',
      description: '',
      multiplier: 1.6,
    ),
  ],
);
