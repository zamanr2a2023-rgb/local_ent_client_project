import 'banner_model.dart';
import 'primary_cta_model.dart';
import 'sheet_action_model.dart';
import 'sheet_behavior_policy.dart';
import '../../../features/home/domain/entities/trip_preview.dart';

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
    this.allowedSnapPoints,
    this.defaultSnap,
    this.allowsDragging = true,
    this.scrimBehavior = SheetScrimBehavior.onFull,
    this.expandsOnKeyboard = false,
    this.backBehavior = SheetBackBehavior.collapse,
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

  /// The allowed snap points for this sheet state
  /// If null, defaults will be derived from presentation
  final List<double>? allowedSnapPoints;

  /// The default snap point for this sheet state
  /// If null, defaults will be derived from presentation
  final double? defaultSnap;

  /// Whether the sheet can be dragged by the user
  /// Set to false to lock the sheet at current position
  final bool allowsDragging;

  /// When the scrim should be visible
  final SheetScrimBehavior scrimBehavior;

  /// Whether keyboard focus should expand sheet to full
  /// Only applies to search input fields
  final bool expandsOnKeyboard;

  /// How the back button should behave for this sheet state
  final SheetBackBehavior backBehavior;

  SheetModel copyWith({
    String? id,
    SheetPresentation? presentation,
    String? title,
    String? subtitle,
    String? body,
    PrimaryCtaModel? primaryCta,
    List<SheetActionModel>? actions,
    BannerModel? banner,
    bool? isDismissible,
    List<double>? allowedSnapPoints,
    double? defaultSnap,
    bool? allowsDragging,
    SheetScrimBehavior? scrimBehavior,
    bool? expandsOnKeyboard,
    SheetBackBehavior? backBehavior,
    bool clearBanner = false,
  }) {
    return SheetModel(
      id: id ?? this.id,
      presentation: presentation ?? this.presentation,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      body: body ?? this.body,
      primaryCta: primaryCta ?? this.primaryCta,
      actions: actions ?? this.actions,
      banner: clearBanner ? null : (banner ?? this.banner),
      isDismissible: isDismissible ?? this.isDismissible,
      allowedSnapPoints: allowedSnapPoints ?? this.allowedSnapPoints,
      defaultSnap: defaultSnap ?? this.defaultSnap,
      allowsDragging: allowsDragging ?? this.allowsDragging,
      scrimBehavior: scrimBehavior ?? this.scrimBehavior,
      expandsOnKeyboard: expandsOnKeyboard ?? this.expandsOnKeyboard,
      backBehavior: backBehavior ?? this.backBehavior,
    );
  }
}

enum SheetPresentation { collapsed, peek, half, full }

/// Data specific to trip preview sheet display
class TripPreviewSheetData {
  const TripPreviewSheetData({
    required this.pickupLabel,
    required this.destinationLabel,
    this.estimate,
    this.cancellationPolicy,
    this.availableDriversCount = 0,
    this.isMockData = false,
    this.isEstimating = false,
    this.previewEstimateFailed = false,
    this.isOnline = true,
  });

  final String pickupLabel;
  final String destinationLabel;
  final HomeTripEstimate? estimate;
  final HomeTripCancellationPolicy? cancellationPolicy;
  final int availableDriversCount;
  final bool isMockData;
  final bool isEstimating;
  final bool previewEstimateFailed;
  final bool isOnline;
}
