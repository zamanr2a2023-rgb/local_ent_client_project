import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';

class ClientTripNextStepScreen extends StatelessWidget {
  const ClientTripNextStepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedido de viagem'),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s24),
          child: Text(
            'Passo seguinte em preparação.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
