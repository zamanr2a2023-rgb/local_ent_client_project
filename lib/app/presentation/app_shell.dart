import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../ui/components/app_bottom_sheet.dart';
import '../ui/components/app_button.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  void _showWelcomeSheet(BuildContext context) {
    debugPrint('A abrir bottom sheet de boas-vindas.');
    AppBottomSheet.show(
      context: context,
      title: 'Bem-vindo à Local Transport',
      description:
          'Planeie viagens com confiança e acompanhe tudo num só lugar.',
      primaryActionLabel: 'Continuar',
      onPrimaryAction: () {
        debugPrint('Utilizador confirmou o bottom sheet de boas-vindas.');
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Local Transport',
                style: AppTypography.display,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                'O seu centro de mobilidade, simples e previsível.',
                style: AppTypography.body,
              ),
              const Spacer(),
              AppPrimaryButton(
                label: 'Abrir resumo',
                onPressed: () => _showWelcomeSheet(context),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Sempre que precisar, use o resumo para seguir a próxima viagem.',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
