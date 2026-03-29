import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:local_transport/app/config/app_config.dart';
import 'package:local_transport/app/presentation/navigation/app_routes.dart';
import 'package:local_transport/features/auth/presentation/screens/welcome_screen.dart';

import '../../test/test_support/harness/app_flow_test_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('emulator bootstrap routes unauthenticated users to welcome', (
    tester,
  ) async {
    final harness = AppFlowTestHarness();
    addTearDown(harness.dispose);

    final container = await harness.pumpApp(
      tester,
      initialRoute: AppRoutes.roleRouter,
      appConfig: AppConfig.emulatorTest(),
    );
    addTearDown(container.dispose);

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
