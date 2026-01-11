import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/home/models/home_map_model.dart';
import '../../../../app/home/models/map_state.dart';
import '../../../../app/home/models/ui_event.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../map/presentation/widgets/map_surface.dart';

class MapLayer extends StatefulWidget {
  const MapLayer({super.key, required this.model, this.onEvent});

  final HomeMapModel model;
  final ValueChanged<UiEvent>? onEvent;

  @override
  State<MapLayer> createState() => _MapLayerState();
}

class _MapLayerState extends State<MapLayer> {
  GoogleMapController? _controller;
  String? _consumedRouteIdentity;
  bool _isFollowModeActive = false;
  bool _isProgrammaticMove = false;
  bool _isUserInteraction = false;
  CameraPosition? _lastCameraPosition;

  @override
  Widget build(BuildContext context) {
    final mapState = widget.model.state;

    return IgnorePointer(
      ignoring: widget.model.isInteractionLocked,
      child: MapSurface(
        cameraPosition: mapState.cameraPosition,
        markers: mapState.pins,
        polylines: mapState.routes,
        mapAvailable: widget.model.isAvailable,
        maxOverlayHeightFactor: widget.model.maxOverlayHeightFactor,
        onMapCreated: _handleMapCreated,
        onCameraMoveStarted: _handleCameraMoveStarted,
        onCameraMove: _handleCameraMove,
        onCameraIdle: _handleCameraIdle,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant MapLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFollowMode(oldWidget.model.state, widget.model.state);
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
    final padding =
        MediaQuery.of(context).size.height *
        widget.model.maxOverlayHeightFactor;
    log(
      'MapLayer: fitting bounds for route=${state.fitBoundsRouteId}.',
      name: 'MapLayer',
    );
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
}
