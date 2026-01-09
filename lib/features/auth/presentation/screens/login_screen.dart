import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_failure_reason.dart';
import '../bloc/auth_state.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../domain/use_cases/sign_in_session.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AuthBloc(signInSessionUseCase: serviceLocator<SignInSessionUseCase>()),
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
  AuthFailureReason? _validationFailure;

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
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacingSemantics.inset.page),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.appTitle,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: AppSpacingSemantics.gap.stack),
                Text(
                  context.l10n.loginTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacingSemantics.gap.section),
                Text(
                  context.l10n.loginSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacingSemantics.gap.section),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final failureReason = state is AuthFailure
                              ? state.reason
                              : _validationFailure;
                          if (failureReason != null) {
                            final message =
                                _authErrorMessage(context, failureReason);
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacingSemantics.gap.stack,
                              ),
                              child: AppBanner(
                                title: context.l10n.authFailureTitle,
                                message: message,
                                tone: Tone.error,
                                action: TextButton(
                                  onPressed: () => _clearErrorIfNeeded(
                                    context,
                                  ),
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
                        errorText: _fieldErrorText(
                          context,
                          _emailController.text,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) {
                          _passwordFocus.requestFocus();
                        },
                        onChanged: (_) => _clearErrorIfNeeded(context),
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.stack),
                      AppTextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        labelText: context.l10n.passwordLabel,
                        hintText: context.l10n.passwordHint,
                        errorText: _fieldErrorText(
                          context,
                          _passwordController.text,
                        ),
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(context),
                        onChanged: (_) => _clearErrorIfNeeded(context),
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.section),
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
    );
  }

  void _submit(BuildContext context) {
    final email = _emailController.text;
    final password = _passwordController.text;
    if (email.trim().isEmpty || password.isEmpty) {
      debugPrint('LoginScreen: missing credentials on submit.');
      setState(() {
        _validationFailure = AuthFailureReason.missingCredentials;
      });
      return;
    }
    context.read<AuthBloc>().add(
          AuthSignInRequested(
            email: email,
            password: password,
          ),
        );
  }

  void _clearErrorIfNeeded(BuildContext context) {
    final state = context.read<AuthBloc>().state;
    if (state is AuthFailure) {
      context.read<AuthBloc>().add(const AuthErrorCleared());
    }
    if (_validationFailure != null) {
      setState(() {
        _validationFailure = null;
      });
    }
  }

  String _authErrorMessage(BuildContext context, AuthFailureReason reason) {
    final l10n = context.l10n;
    switch (reason) {
      case AuthFailureReason.missingCredentials:
        return l10n.authMissingCredentials;
      case AuthFailureReason.invalidEmail:
        return l10n.authInvalidEmail;
      case AuthFailureReason.invalidCredentials:
        return l10n.authInvalidCredentials;
      case AuthFailureReason.unsupportedRole:
        return l10n.authUnsupportedRole;
      case AuthFailureReason.unknown:
        return l10n.authGenericError;
    }
  }

  String? _fieldErrorText(BuildContext context, String value) {
    if (_validationFailure != AuthFailureReason.missingCredentials) {
      return null;
    }
    if (value.trim().isEmpty) {
      return context.l10n.fieldRequiredError;
    }
    return null;
  }

  
}
