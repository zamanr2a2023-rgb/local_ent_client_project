import '../../../features/trips/domain/entities/geo_point.dart';

sealed class UiEvent {
  const UiEvent();
}

class PrimaryCtaTriggered extends UiEvent {
  const PrimaryCtaTriggered({required this.ctaId});

  final String ctaId;
}

class SheetActionTriggered extends UiEvent {
  const SheetActionTriggered({required this.actionId, this.metadata});

  final String actionId;
  final Map<String, dynamic>? metadata;
}

class BannerActionTriggered extends UiEvent {
  const BannerActionTriggered({required this.bannerId});

  final String bannerId;
}

class BannerDismissed extends UiEvent {
  const BannerDismissed({required this.bannerId});

  final String bannerId;
}

class SheetDismissed extends UiEvent {
  const SheetDismissed({required this.sheetId});

  final String sheetId;
}

class MapOverlayDismissed extends UiEvent {
  const MapOverlayDismissed();
}

class MapRetryTriggered extends UiEvent {
  const MapRetryTriggered();
}

class MapPickupMoved extends UiEvent {
  const MapPickupMoved(this.point);

  final GeoPoint point;
}

class MapDestinationMoved extends UiEvent {
  const MapDestinationMoved(this.point);

  final GeoPoint point;
}

class MapFollowModeRequested extends UiEvent {
  const MapFollowModeRequested();
}

class MapRecenterRequested extends UiEvent {
  const MapRecenterRequested();
}

class CancelRequestPressed extends UiEvent {
  const CancelRequestPressed();
}

class CancelTripConfirmed extends UiEvent {
  const CancelTripConfirmed();
}
