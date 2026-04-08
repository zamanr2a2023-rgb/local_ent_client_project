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
      packagePriceMultiplierBasisPoints: 10000,
    ),
    TransportType(
      id: 'xl_van',
      name: 'XL/Van',
      description: '',
      packagePriceMultiplierBasisPoints: 10000,
    ),
    TransportType(
      id: 'premium',
      name: 'Premium',
      description: '',
      packagePriceMultiplierBasisPoints: 10000,
    ),
  ],
);
