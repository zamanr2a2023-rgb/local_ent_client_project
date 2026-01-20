import 'banner_model.dart';
import 'map_state.dart';
import 'sheet_model.dart';

class MapOverlayModel {
  const MapOverlayModel({
    required this.mode,
    required this.cameraIntent,
    required this.pinEditingMode,
    required this.showDrivers,
    required this.showPickupPin,
    required this.showDestinationPin,
    required this.showRoute,
    required this.isFollowModeEnabled,
    required this.followModeRevision,
    this.sheet,
    this.banner,
    this.isMapInteractionLocked = false,
  });

  final MapOverlayMode mode;
  final MapCameraIntent cameraIntent;
  final MapPinEditingMode pinEditingMode;
  final bool showDrivers;
  final bool showPickupPin;
  final bool showDestinationPin;
  final bool showRoute;
  final bool isFollowModeEnabled;
  final int followModeRevision;
  final SheetModel? sheet;
  final BannerModel? banner;
  final bool isMapInteractionLocked;
}

enum MapOverlayMode {
  hidden,
  sheetOnly,
  bannerOnly,
  combined,
}
