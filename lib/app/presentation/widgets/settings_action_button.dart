import 'package:flutter/material.dart';
import '../navigation/app_routes.dart';
import '../navigation/settings_shortcut_visibility.dart';

class SettingsActionButton extends StatelessWidget {
  const SettingsActionButton({super.key, required this.tooltip});

  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final routeName = ModalRoute.of(context)?.settings.name;
    final shouldShow = shouldShowSettingsShortcutForRoute(routeName);
    if (!shouldShow) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
    );
  }
}
