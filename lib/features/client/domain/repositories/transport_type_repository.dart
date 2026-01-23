import '../entities/transport_type.dart';

abstract class TransportTypeRepository {
  Future<List<TransportType>> fetchTransportTypes();

  Future<TransportType> getDefaultTransportType();
}
