import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/auth/presentation/providers/auth_status_provider.dart';
import '../navigation/app_navigator_key.dart';
import '../navigation/app_routes.dart';

class AuthStateRedirector extends ConsumerStatefulWidget {
  const AuthStateRedirector({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AuthStateRedirector> createState() =>
      _AuthStateRedirectorState();
}

class _AuthStateRedirectorState extends ConsumerState<AuthStateRedirector> {
  bool _hasRedirected = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(authStatusProvider, (previous, next) {
      final status = next.asData?.value;
      if (status == null || status.isAvailable) {
        _hasRedirected = false;
        return;
      }
      if (_hasRedirected) {
        return;
      }
      _hasRedirected = true;
      developer.log(
        'Sessão terminada. A redirecionar para router de autenticação.',
        name: 'AuthStateRedirector',
      );
      if (!mounted) {
        return;
      }
      final navigator = AppNavigatorKey.root.currentState;
      if (navigator == null) {
        developer.log(
          'Navegador raiz indisponível. A navegação foi ignorada.',
          name: 'AuthStateRedirector',
        );
        return;
      }
      navigator.pushNamedAndRemoveUntil(AppRoutes.roleRouter, (route) => false);
    });
    return widget.child;
  }
}
