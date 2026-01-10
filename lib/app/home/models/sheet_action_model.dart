import 'ui_event.dart';

class SheetActionModel {
  const SheetActionModel({
    required this.id,
    required this.label,
    required this.event,
    this.tone = SheetActionTone.secondary,
    this.isEnabled = true,
  });

  final String id;
  final String label;
  final UiEvent event;
  final SheetActionTone tone;
  final bool isEnabled;
}

enum SheetActionTone {
  primary,
  secondary,
  destructive,
}
