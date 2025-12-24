import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_account.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_failure_reason.dart';
import '../bloc/auth_state.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../domain/use_cases/sign_in.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(signInUseCase: serviceLocator<SignInUseCase>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          final target = _routeForRole(state.account.role);
          final role = _appRoleForUserRole(state.account.role);
          debugPrint(
            'LoginScreen: navigating to $target as ${role.name}.',
          );
          Navigator.of(context).pushNamedAndRemoveUntil(
            target,
            (route) => false,
            arguments: role,
          );
        }
      },
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.appTitle,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    context.l10n.loginTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    context.l10n.loginSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            if (state is AuthFailure) {
                              final message =
                                  _authErrorMessage(context, state.reason);
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: AppBanner(
                                  title: context.l10n.authFailureTitle,
                                  message: message,
                                  variant: AppBannerVariant.error,
                                  action: TextButton(
                                    onPressed: () {
                                      context
                                          .read<AuthBloc>()
                                          .add(const AuthErrorCleared());
                                    },
                                    child: Text(context.l10n.dismissAction),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                        AppTextField(
                          controller: _emailController,
                          focusNode: _emailFocus,
                          labelText: context.l10n.emailLabel,
                          hintText: context.l10n.emailHint,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            _passwordFocus.requestFocus();
                          },
                          onChanged: (_) => _clearErrorIfNeeded(context),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          labelText: context.l10n.passwordLabel,
                          hintText: context.l10n.passwordHint,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(context),
                          onChanged: (_) => _clearErrorIfNeeded(context),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            final isLoading = state is AuthLoading;
                            return AppButton(
                              label: context.l10n.loginCta,
                              isFullWidth: true,
                              isLoading: isLoading,
                              onPressed:
                                  isLoading ? null : () => _submit(context),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    context.read<AuthBloc>().add(
          AuthSignInRequested(
            email: _emailController.text,
            password: _passwordController.text,
          ),
        );
  }

  void _clearErrorIfNeeded(BuildContext context) {
    final state = context.read<AuthBloc>().state;
    if (state is AuthFailure) {
      context.read<AuthBloc>().add(const AuthErrorCleared());
    }
  }

  String _authErrorMessage(BuildContext context, AuthFailureReason reason) {
    final l10n = context.l10n;
    switch (reason) {
      case AuthFailureReason.missingCredentials:
        return l10n.authMissingCredentials;
      case AuthFailureReason.invalidEmail:
        return l10n.authInvalidEmail;
      case AuthFailureReason.unsupportedRole:
        return l10n.authUnsupportedRole;
      case AuthFailureReason.unknown:
        return l10n.authGenericError;
    }
  }

  String _routeForRole(UserRole role) {
    switch (role) {
      case UserRole.client:
        return AppRoutes.clientHome;
      case UserRole.driver:
        return AppRoutes.driverHome;
      case UserRole.admin:
      case UserRole.superAdmin:
      case UserRole.dispatcher:
        return AppRoutes.clientHome;
    }
  }

  AppRole _appRoleForUserRole(UserRole role) {
    switch (role) {
      case UserRole.client:
        return AppRole.client;
      case UserRole.driver:
        return AppRole.driver;
      case UserRole.admin:
        return AppRole.admin;
      case UserRole.superAdmin:
        return AppRole.superAdmin;
      case UserRole.dispatcher:
        return AppRole.admin;
    }
  }
}
