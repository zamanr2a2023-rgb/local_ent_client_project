import 'ui_event.dart';

class PrimaryCtaModel {
  const PrimaryCtaModel({
    required this.id,
    required this.label,
    required this.event,
    this.emphasis = PrimaryCtaEmphasis.primary,
    this.isEnabled = true,
    this.isLoading = false,
  });

  final String id;
  final String label;
  final UiEvent event;
  final PrimaryCtaEmphasis emphasis;
  final bool isEnabled;
  final bool isLoading;
}

enum PrimaryCtaEmphasis {
  primary,
  neutral,
  destructive,
}
