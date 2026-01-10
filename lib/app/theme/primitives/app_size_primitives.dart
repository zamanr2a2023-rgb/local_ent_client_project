class AppSizePrimitives {
  const AppSizePrimitives._();

  static const double iconSm = 16;
  static const double iconMd = 28;
  static const double iconLg = 32;

  static const double tapTargetHeight = 48;

  static const double sheetCollapsed = 0.12;
  // TODO: Migrate to Option B (dynamic calculation)
  // Peek should be derived from actual rendered content height in peek state
  // so that all content is visible without being cut off.
  // Current: Safe hardcoded value (0.30) maintains ordering and accommodates most content.
  static const double sheetPeek = 0.30;
  static const double sheetHalf = 0.50;
  static const double sheetFull = 0.85;
  static const double sheetFullScreen = 0.92;
}
