import 'banner_model.dart';
import 'primary_cta_model.dart';
import 'sheet_action_model.dart';

class SheetModel {
  SheetModel({
    required this.id,
    required this.presentation,
    this.title,
    this.subtitle,
    this.body,
    this.primaryCta,
    List<SheetActionModel> actions = const [],
    this.banner,
    this.isDismissible = false,
  }) : actions = List.unmodifiable(actions);

  final String id;
  final SheetPresentation presentation;
  final String? title;
  final String? subtitle;
  final String? body;
  final PrimaryCtaModel? primaryCta;
  final List<SheetActionModel> actions;
  final BannerModel? banner;
  final bool isDismissible;
}

enum SheetPresentation {
  collapsed,
  peek,
  half,
  full,
}
