import 'package:flutter/material.dart';

class SettingsActionButton extends StatelessWidget {
  const SettingsActionButton({super.key, required this.tooltip});

  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => Navigator.of(context).pushNamed('/settings'),
    );
  }
}
