import 'package:flutter/material.dart';

import '../../../../app/home/models/ui_event.dart';

class SheetSuggestion {
  const SheetSuggestion({
    required this.title,
    required this.event,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final UiEvent event;
}
