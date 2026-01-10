import 'banner_model.dart';
import 'sheet_model.dart';

class MapOverlayModel {
  const MapOverlayModel({
    required this.mode,
    this.sheet,
    this.banner,
    this.isMapInteractionLocked = false,
  });

  final MapOverlayMode mode;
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
