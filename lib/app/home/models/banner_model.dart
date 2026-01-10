import 'sheet_action_model.dart';
import 'ui_event.dart';

class BannerModel {
  const BannerModel({
    required this.id,
    required this.title,
    required this.message,
    this.tone = BannerTone.informative,
    this.action,
    this.dismissEvent,
  });

  final String id;
  final String title;
  final String message;
  final BannerTone tone;
  final SheetActionModel? action;
  final UiEvent? dismissEvent;
}

enum BannerTone {
  informative,
  success,
  warning,
  critical,
}
