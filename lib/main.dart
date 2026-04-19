import 'app/application/bootstrap/local_transport_app_bootstrap.dart';

void main() async {
  final bootstrap = const LocalTransportAppBootstrap();
  await bootstrap.run();
}
