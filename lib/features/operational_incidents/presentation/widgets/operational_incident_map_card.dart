import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/operational_location_sample.dart';

class OperationalIncidentMapCard extends StatefulWidget {
  const OperationalIncidentMapCard({
    required this.expectedPolyline,
    required this.actualPathSamples,
    required this.origin,
    required this.latest,
    super.key,
  });

  final String? expectedPolyline;
  final List<OperationalLocationSample> actualPathSamples;
  final OperationalLocationSample origin;
  final OperationalLocationSample latest;

  @override
  State<OperationalIncidentMapCard> createState() =>
      _OperationalIncidentMapCardState();
}

class _OperationalIncidentMapCardState
    extends State<OperationalIncidentMapCard> {
  GoogleMapController? _controller;

  @override
  void didUpdateWidget(covariant OperationalIncidentMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expectedPolyline != widget.expectedPolyline ||
        oldWidget.actualPathSamples != widget.actualPathSamples) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
    }
  }

  @override
  Widget build(BuildContext context) {
    final expectedPoints = _decodePolyline(widget.expectedPolyline);
    final actualPoints = widget.actualPathSamples
        .map((sample) => LatLng(sample.latitude, sample.longitude))
        .toList(growable: false);
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('origin'),
        position: LatLng(widget.origin.latitude, widget.origin.longitude),
        infoWindow: InfoWindow(
          title: AppLocalizations.of(context).operationalIncidentMapStartMarker,
        ),
      ),
      Marker(
        markerId: const MarkerId('latest'),
        position: LatLng(widget.latest.latitude, widget.latest.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(
          title: AppLocalizations.of(
            context,
          ).operationalIncidentMapLatestMarker,
        ),
      ),
    };
    final polylines = <Polyline>{
      if (expectedPoints.isNotEmpty)
        Polyline(
          polylineId: const PolylineId('expected_route'),
          color: AppColors.brand,
          width: 5,
          points: expectedPoints,
        ),
      if (actualPoints.isNotEmpty)
        Polyline(
          polylineId: const PolylineId('actual_path'),
          color: AppColors.error,
          width: 5,
          points: actualPoints,
        ),
    };

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppLocalizations.of(context).operationalIncidentMapTitle,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  AppLocalizations.of(context).operationalIncidentMapSubtitle,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 240,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(AppSpacing.s12),
                bottomRight: Radius.circular(AppSpacing.s12),
              ),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    widget.latest.latitude,
                    widget.latest.longitude,
                  ),
                  zoom: 13,
                ),
                markers: markers,
                polylines: polylines,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                onMapCreated: (controller) {
                  _controller = controller;
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _fitBounds(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fitBounds() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    final points = <LatLng>[
      LatLng(widget.origin.latitude, widget.origin.longitude),
      LatLng(widget.latest.latitude, widget.latest.longitude),
      ..._decodePolyline(widget.expectedPolyline),
      ...widget.actualPathSamples.map(
        (sample) => LatLng(sample.latitude, sample.longitude),
      ),
    ];
    if (points.isEmpty) {
      return;
    }
    if (points.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 14),
      );
      return;
    }
    final bounds = _buildBounds(points);
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, AppSpacing.s32),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao ajustar bounds do mapa do incidente operacional.',
        name: 'OperationalIncidentMapCard',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  LatLngBounds _buildBounds(List<LatLng> points) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (final point in points.skip(1)) {
      if (point.latitude < minLat) {
        minLat = point.latitude;
      }
      if (point.latitude > maxLat) {
        maxLat = point.latitude;
      }
      if (point.longitude < minLng) {
        minLng = point.longitude;
      }
      if (point.longitude > maxLng) {
        maxLng = point.longitude;
      }
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  List<LatLng> _decodePolyline(String? encoded) {
    if (encoded == null || encoded.isEmpty) {
      return const <LatLng>[];
    }
    final points = <LatLng>[];
    var index = 0;
    var latitude = 0;
    var longitude = 0;

    while (index < encoded.length) {
      final latitudeResult = _decodePolylineValue(encoded, index);
      latitude += latitudeResult.value;
      index = latitudeResult.nextIndex;

      final longitudeResult = _decodePolylineValue(encoded, index);
      longitude += longitudeResult.value;
      index = longitudeResult.nextIndex;

      points.add(LatLng(latitude / 1e5, longitude / 1e5));
    }
    return points;
  }

  _DecodedValue _decodePolylineValue(String encoded, int startIndex) {
    var result = 0;
    var shift = 0;
    var index = startIndex;
    var value = 0;
    do {
      value = encoded.codeUnitAt(index) - 63;
      result |= (value & 0x1f) << shift;
      shift += 5;
      index += 1;
    } while (value >= 0x20 && index < encoded.length);
    final decoded = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    return _DecodedValue(value: decoded, nextIndex: index);
  }
}

class _DecodedValue {
  const _DecodedValue({required this.value, required this.nextIndex});

  final int value;
  final int nextIndex;
}
