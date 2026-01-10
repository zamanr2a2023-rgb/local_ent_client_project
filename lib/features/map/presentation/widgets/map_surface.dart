import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_card.dart';
import 'map_view.dart';

class MapSurface extends StatefulWidget {
  const MapSurface({
    super.key,
    required this.cameraPosition,
    this.markers = const {},
    this.polylines = const {},
    this.mapAvailable = true,
    this.overlay,
    this.maxOverlayHeightFactor = 0.35,
    this.routePreview,
    this.onMapCreated,
    this.onCameraMove,
    this.onCameraMoveStarted,
    this.onCameraIdle,
  });

  final CameraPosition cameraPosition;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final bool mapAvailable;
  final MapSurfaceRoutePreview? routePreview;
  final Widget? overlay;
  final double maxOverlayHeightFactor;
  final ValueChanged<GoogleMapController>? onMapCreated;
  final ValueChanged<CameraPosition>? onCameraMove;
  final VoidCallback? onCameraMoveStarted;
  final VoidCallback? onCameraIdle;

  @override
  State<MapSurface> createState() => _MapSurfaceState();
}

class _MapSurfaceState extends State<MapSurface> {
  @override
  Widget build(BuildContext context) {
    if (!widget.mapAvailable) {
      debugPrint('MapSurface: map unavailable, showing placeholder.');
    }
    final mapPadding = EdgeInsets.only(
      bottom: MediaQuery.of(context).size.height * widget.maxOverlayHeightFactor,
    );
    final preview = widget.routePreview;
    final disabledPlaceholder = preview == null
        ? const SizedBox.shrink()
        : _RoutePreviewSurface(preview: preview);

    return Stack(
      children: [
        Positioned.fill(
          child: widget.mapAvailable
              ? MapView(
                  markers: widget.markers,
                  cameraPosition: widget.cameraPosition,
                  polylines: widget.polylines,
                  myLocationEnabled: true,
                  padding: mapPadding,
                  disabledPlaceholder: disabledPlaceholder,
                  onMapCreated: widget.onMapCreated,
                  onCameraMove: widget.onCameraMove,
                  onCameraMoveStarted: widget.onCameraMoveStarted,
                  onCameraIdle: widget.onCameraIdle,
                )
              : disabledPlaceholder,
        ),
        if (widget.overlay != null)
          Positioned.fill(child: widget.overlay!),
      ],
    );
  }
}

class MapSurfaceRoutePreview {
  const MapSurfaceRoutePreview({
    required this.pickupTitle,
    required this.pickupValue,
    required this.destinationTitle,
    required this.destinationValue,
    required this.etaTitle,
    required this.etaValue,
    required this.pathPoints,
  });

  final String pickupTitle;
  final String pickupValue;
  final String destinationTitle;
  final String destinationValue;
  final String etaTitle;
  final String etaValue;
  final List<Offset> pathPoints;
}

class _RoutePreviewSurface extends StatelessWidget {
  const _RoutePreviewSurface({required this.preview});

  final MapSurfaceRoutePreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: EdgeInsets.all(AppSpacingSemantics.insetPage),
            child: AppCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.routePreviewTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: AppSpacingSemantics.gapCompact),
                    Text(
                      l10n.routePreviewMessage,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    SizedBox(height: AppSpacingSemantics.gapSection),
                    SizedBox(
                      height: 160,
                      child: CustomPaint(
                        painter: _RoutePreviewPainter(
                          pathPoints: preview.pathPoints,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacingSemantics.gapStack),
                    _RoutePreviewRow(
                      title: preview.pickupTitle,
                      value: preview.pickupValue,
                    ),
                    SizedBox(height: AppSpacingSemantics.gapInline),
                    _RoutePreviewRow(
                      title: preview.destinationTitle,
                      value: preview.destinationValue,
                    ),
                    SizedBox(height: AppSpacingSemantics.gapInline),
                    _RoutePreviewRow(
                      title: preview.etaTitle,
                      value: preview.etaValue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutePreviewRow extends StatelessWidget {
  const _RoutePreviewRow({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

class _RoutePreviewPainter extends CustomPainter {
  const _RoutePreviewPainter({
    required this.pathPoints,
    required this.color,
  });

  final List<Offset> pathPoints;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (pathPoints.isEmpty) {
      return;
    }

    final path = Path();
    for (var i = 0; i < pathPoints.length; i++) {
      final point = _scalePoint(pathPoints[i], size);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);

    final start = _scalePoint(pathPoints.first, size);
    final end = _scalePoint(pathPoints.last, size);
    final dotPaint = Paint()..color = color;
    canvas.drawCircle(start, 6, dotPaint);
    canvas.drawCircle(end, 6, dotPaint);
  }

  Offset _scalePoint(Offset point, Size size) {
    final clampedX = point.dx.clamp(0.0, 1.0);
    final clampedY = point.dy.clamp(0.0, 1.0);
    return Offset(
      clampedX * size.width,
      clampedY * size.height,
    );
  }

  @override
  bool shouldRepaint(covariant _RoutePreviewPainter oldDelegate) {
    return oldDelegate.pathPoints != pathPoints || oldDelegate.color != color;
  }
}
