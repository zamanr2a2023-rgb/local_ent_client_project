import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/motion.dart';
import '../../../../app/theme/primitives/app_size_primitives.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/home/models/home_map_model.dart';
import '../../../../app/home/models/map_state.dart';
import '../../../../app/home/models/ui_event.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../map/presentation/widgets/map_surface.dart';

class MapLayer extends StatefulWidget {
  const MapLayer({
    super.key,
    required this.model,
    this.onEvent,
    this.sheetExtentForPadding,
    this.onMapTap,
    this.myLocationEnabled = true,
  });

  final HomeMapModel model;
  final ValueChanged<UiEvent>? onEvent;
  final double? sheetExtentForPadding;
  final VoidCallback? onMapTap;
  final bool myLocationEnabled;

  @override
  State<MapLayer> createState() => _MapLayerState();
}

class _MapLayerState extends State<MapLayer> {
  static const double _previewDeviationMarginFactor = 0.12;
  static const double _previewDeviationMinDegrees = 0.0006;

  GoogleMapController? _controller;
  String? _consumedRouteIdentity;
  bool _isFollowModeActive = false;
  bool _isProgrammaticMove = false;
  bool _isUserInteraction = false;
  CameraPosition? _lastCameraPosition;
  bool _hasPreviewDeviation = false;

  @override
  void initState() {
    super.initState();
    _isFollowModeActive = widget.model.state.isFollowModeEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final mapState = widget.model.state;
    final shouldShowFollowModeControl = _shouldShowFollowModeControl(mapState);
    final shouldShowRecenterControl =
        _shouldShowPreviewRecenterControl(mapState);
    final shouldShowMapControl =
        shouldShowFollowModeControl || shouldShowRecenterControl;
    final mapControlIcon = shouldShowFollowModeControl
        ? Icons.my_location_rounded
        : Icons.center_focus_strong_rounded;
    final mapControlAction =
        shouldShowFollowModeControl ? _handleFollowModeRestore : _handleRecenter;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            ignoring: widget.model.isInteractionLocked,
            child: MapSurface(
              cameraPosition: mapState.cameraPosition,
              markers: mapState.pins,
              polylines: mapState.routes,
              mapAvailable: widget.model.isAvailable,
              maxOverlayHeightFactor: widget.model.maxOverlayHeightFactor,
              overlay: switch (mapState.pinEditingMode) {
                MapPinEditingMode.pickup => const _PickupPinOverlay(),
                MapPinEditingMode.destination =>
                  const _DestinationPinOverlay(),
                MapPinEditingMode.none => null,
              },
              myLocationEnabled: widget.myLocationEnabled,
              onMapCreated: _handleMapCreated,
              onCameraMoveStarted: _handleCameraMoveStarted,
              onCameraMove: _handleCameraMove,
              onCameraIdle: _handleCameraIdle,
              onTap: widget.onMapTap,
            ),
          ),
        ),
        Positioned(
          top: AppSpacingSemantics.gapSection,
          right: AppSpacingSemantics.gapSection,
          child: SafeArea(
            child: AnimatedOpacity(
              opacity: shouldShowMapControl ? 1 : 0,
              duration: AppMotion.base,
              curve: AppMotion.standard,
              child: IgnorePointer(
                ignoring: !shouldShowMapControl,
                child: _MapControlButton(
                  label: context.l10n.clientHomeRecenterAction,
                  icon: mapControlIcon,
                  onPressed: mapControlAction,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void didUpdateWidget(covariant MapLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _logDestinationOverlayActivation(
      previous: oldWidget.model.state.pinEditingMode,
      current: widget.model.state.pinEditingMode,
    );
    _syncFollowMode(oldWidget.model.state, widget.model.state);
    _syncPreviewDeviation(oldWidget.model, widget.model);
    _scheduleCameraUpdate(oldWidget.model.state, widget.model.state);
  }

  void _handleMapCreated(GoogleMapController controller) {
    _controller = controller;
    _scheduleCameraUpdate(widget.model.state, widget.model.state);
  }

  void _handleCameraMoveStarted() {
    if (_isProgrammaticMove) {
      return;
    }
    _isUserInteraction = true;
    if (_isFollowModeActive && widget.model.state.isFollowModeEnabled) {
      _isFollowModeActive = false;
      log(
        'MapLayer: follow mode disabled by user interaction.',
        name: 'MapLayer',
      );
    }
  }

  void _handleCameraMove(CameraPosition position) {
    _lastCameraPosition = position;
  }

  void _handleCameraIdle() {
    if (!_isUserInteraction) {
      return;
    }
    final position = _lastCameraPosition;
    _isUserInteraction = false;
    if (position == null) {
      return;
    }
    if (widget.model.isTripPreview) {
      _updatePreviewDeviation(position);
    }
    final editingMode = widget.model.state.pinEditingMode;
    if (editingMode == MapPinEditingMode.none) {
      return;
    }
    final point = GeoPoint(
      latitude: position.target.latitude,
      longitude: position.target.longitude,
    );
    switch (editingMode) {
      case MapPinEditingMode.pickup:
        widget.onEvent?.call(MapPickupMoved(point));
      case MapPinEditingMode.destination:
        widget.onEvent?.call(MapDestinationMoved(point));
      case MapPinEditingMode.none:
        break;
    }
  }

  void _syncFollowMode(MapState previous, MapState current) {
    if (!current.isFollowModeEnabled) {
      _isFollowModeActive = false;
      return;
    }
    if (!previous.isFollowModeEnabled && current.isFollowModeEnabled) {
      _isFollowModeActive = true;
      log('MapLayer: follow mode enabled.', name: 'MapLayer');
      return;
    }
    if (previous.followModeRevision != current.followModeRevision) {
      _isFollowModeActive = true;
      log('MapLayer: follow mode restored by user.', name: 'MapLayer');
    }
  }

  void _scheduleCameraUpdate(MapState previous, MapState current) {
    if (_controller == null) {
      return;
    }
    if (_shouldFitBounds(current)) {
      unawaited(_fitBounds(current));
      return;
    }
    if (_shouldMoveCamera(previous, current)) {
      unawaited(_moveCamera(current.cameraPosition));
    }
  }

  bool _shouldFitBounds(MapState state) {
    final routeId = state.fitBoundsRouteId;
    if (routeId == null || routeId == _consumedRouteIdentity) {
      return false;
    }
    // Trigger bounds fitting if we have either polylines or markers (pins)
    return state.routes.isNotEmpty || state.pins.isNotEmpty;
  }

  bool _shouldMoveCamera(MapState previous, MapState current) {
    if (_isFollowModeActive && current.isFollowModeEnabled) {
      return true;
    }
    if (previous.cameraIntent != current.cameraIntent) {
      return true;
    }
    return previous.cameraPosition != current.cameraPosition;
  }

  Future<void> _fitBounds(MapState state) async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    final bounds = _boundsForPolylines(
      polylines: state.routes,
      markers: state.pins,
    );
    if (bounds == null) {
      return;
    }
    _consumedRouteIdentity = state.fitBoundsRouteId;
    final overlayHeightFactor =
        (widget.sheetExtentForPadding ?? widget.model.maxOverlayHeightFactor)
            .clamp(0.0, 1.0);
    final padding = MediaQuery.of(context).size.height * overlayHeightFactor;
    log(
      'MapLayer: fitting bounds for route=${state.fitBoundsRouteId}.',
      name: 'MapLayer',
    );
    _setPreviewDeviation(false, reason: 'bounds-fit');
    await _runProgrammaticMove(
      controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, padding)),
    );
  }

  Future<void> _moveCamera(CameraPosition position) async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _runProgrammaticMove(
      controller.animateCamera(CameraUpdate.newCameraPosition(position)),
    );
  }

  Future<void> _runProgrammaticMove(Future<void> action) async {
    _isProgrammaticMove = true;
    try {
      await action;
    } finally {
      _isProgrammaticMove = false;
    }
  }

  LatLngBounds? _boundsForPolylines({
    required Set<Polyline> polylines,
    required Set<Marker> markers,
  }) {
    // Collect all points from polylines first
    final polylinePoints = polylines
        .expand((polyline) => polyline.points)
        .toList(growable: false);

    // Use polyline points if available, otherwise fallback to marker positions
    final points = polylinePoints.isNotEmpty
        ? polylinePoints
        : markers.map((marker) => marker.position).toList(growable: false);

    if (points.isEmpty) {
      return null;
    }

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;

    for (final point in points.skip(1)) {
      minLat = point.latitude < minLat ? point.latitude : minLat;
      maxLat = point.latitude > maxLat ? point.latitude : maxLat;
      minLng = point.longitude < minLng ? point.longitude : minLng;
      maxLng = point.longitude > maxLng ? point.longitude : maxLng;
    }

    if (minLat == maxLat && minLng == maxLng) {
      return null;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void _handleFollowModeRestore() {
    log('MapLayer: follow mode restore tapped.', name: 'MapLayer');
    widget.onEvent?.call(const MapFollowModeRequested());
  }

  void _handleRecenter() {
    log('MapLayer: recenter preview tapped.', name: 'MapLayer');
    widget.onEvent?.call(const MapRecenterRequested());
  }

  void _logDestinationOverlayActivation({
    required MapPinEditingMode previous,
    required MapPinEditingMode current,
  }) {
    if (current == MapPinEditingMode.destination &&
        previous != MapPinEditingMode.destination) {
      log('MapLayer: destination edit overlay active.', name: 'MapLayer');
    }
  }

  bool _shouldShowFollowModeControl(MapState mapState) {
    return widget.model.isAvailable &&
        mapState.isFollowModeEnabled &&
        !_isFollowModeActive;
  }

  bool _shouldShowPreviewRecenterControl(MapState mapState) {
    if (!widget.model.isTripPreview) {
      return false;
    }
    if (!widget.model.isAvailable) {
      return false;
    }
    if (mapState.routes.isEmpty && mapState.pins.isEmpty) {
      return false;
    }
    return _hasPreviewDeviation;
  }

  void _syncPreviewDeviation(HomeMapModel previous, HomeMapModel current) {
    if (!current.isTripPreview) {
      _setPreviewDeviation(false, reason: 'state-change');
      return;
    }
    if (!previous.isTripPreview ||
        previous.state.fitBoundsRouteId != current.state.fitBoundsRouteId) {
      _setPreviewDeviation(false, reason: 'route-change');
    }
  }

  void _updatePreviewDeviation(CameraPosition position) {
    final bounds = _boundsForPolylines(
      polylines: widget.model.state.routes,
      markers: widget.model.state.pins,
    );
    if (bounds == null) {
      _setPreviewDeviation(false, reason: 'bounds-missing');
      return;
    }
    final hasDeviation = _isOutsidePreviewBounds(position.target, bounds);
    _setPreviewDeviation(hasDeviation, reason: 'camera-idle');
  }

  bool _isOutsidePreviewBounds(LatLng target, LatLngBounds bounds) {
    final latSpan =
        (bounds.northeast.latitude - bounds.southwest.latitude).abs();
    final lngSpan =
        (bounds.northeast.longitude - bounds.southwest.longitude).abs();
    final latMargin =
        (latSpan * _previewDeviationMarginFactor).clamp(
          _previewDeviationMinDegrees,
          double.infinity,
        );
    final lngMargin =
        (lngSpan * _previewDeviationMarginFactor).clamp(
          _previewDeviationMinDegrees,
          double.infinity,
        );
    final minLat = bounds.southwest.latitude - latMargin;
    final maxLat = bounds.northeast.latitude + latMargin;
    final minLng = bounds.southwest.longitude - lngMargin;
    final maxLng = bounds.northeast.longitude + lngMargin;
    return target.latitude < minLat ||
        target.latitude > maxLat ||
        target.longitude < minLng ||
        target.longitude > maxLng;
  }

  void _setPreviewDeviation(bool hasDeviation, {required String reason}) {
    if (_hasPreviewDeviation == hasDeviation) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _hasPreviewDeviation = hasDeviation;
    });
    log(
      'MapLayer: preview deviation=${hasDeviation ? "detected" : "cleared"} '
      'reason=$reason.',
      name: 'MapLayer',
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.label,
    required this.onPressed,
    required this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      size: AppButtonSize.sm,
      variant: AppButtonVariant.secondary,
      leading: Icon(icon, size: 18),
    );
  }
}

class _PickupPinOverlay extends StatelessWidget {
  const _PickupPinOverlay();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Transform.translate(
          offset: Offset(0, -AppSizePrimitives.iconLg / 2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.location_on_rounded,
              size: AppSizePrimitives.iconLg,
              color: scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DestinationPinOverlay extends StatelessWidget {
  const _DestinationPinOverlay();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Transform.translate(
          offset: Offset(0, -AppSizePrimitives.iconLg / 2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.location_on_rounded,
              size: AppSizePrimitives.iconLg,
              color: scheme.error,
            ),
          ),
        ),
      ),
    );
  }
}
