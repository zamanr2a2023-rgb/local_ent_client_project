import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/trip.dart';
import '../tokens/trip_status_presentation.dart';
import '../widgets/trip_status_timeline.dart';
import '../widgets/trip_tracking_card.dart';

class TripTimelineScreen extends StatelessWidget {
  const TripTimelineScreen({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final statusPresentation =
        const TripStatusPresentationTokens().resolve(trip.status);
    final timelineItems =
        const TripStatusPresentationTokens().timeline(trip.status);
    final fareCents = trip.actualFareCents ?? trip.estimatedFareCents;
    final dateText = MaterialLocalizations.of(context)
        .formatFullDate(trip.requestedAt);
    final timeText = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(trip.requestedAt));

    log('TripTimelineScreen: opened tripId=${trip.id}.',
        name: 'TripTimelineScreen');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tripTimelineTitle)),
      body: ListView(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        children: [
          TripTrackingCard(
            title: l10n.tripTimelineOverviewTitle,
            statusLabel: l10n.tripStatusLabel,
            statusValue: statusPresentation.localizedLabel(l10n),
            timeline: TripStatusTimeline(items: timelineItems),
            details: [
              TripTrackingDetail(
                label: l10n.tripDateFieldLabel,
                value: dateText,
              ),
              TripTrackingDetail(
                label: l10n.tripTimeFieldLabel,
                value: timeText,
              ),
              TripTrackingDetail(
                label: l10n.tripRouteLabel,
                value: l10n.tripRouteLabelsSummary(
                  _formatCoordinateLabel(context, trip.pickup),
                  _formatCoordinateLabel(context, trip.dropoff),
                ),
              ),
              if (fareCents != null)
                TripTrackingDetail(
                  label: l10n.tripFareLabel,
                  value: formatCurrency(context, fareCents / 100),
                ),
            ],
          ),
          if (_isMapRelevant(trip)) ...[
            SizedBox(height: AppSpacingSemantics.gapSection),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                    child: Text(
                      l10n.tripMapTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  SizedBox(
                    height: 220,
                  child: MapView(
                      markers: _mapMarkers(trip),
                      polylines: _mapPolylines(trip, theme.colorScheme.primary),
                      cameraPosition: _cameraPosition(trip),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _isMapRelevant(Trip trip) {
    return trip.routePoints.isNotEmpty || trip.tripDistanceMeters > 0;
  }

  String _formatCoordinateLabel(BuildContext context, GeoPoint point) {
    final latitude = formatDecimal(context, point.latitude, 4);
    final longitude = formatDecimal(context, point.longitude, 4);
    return '$latitude, $longitude';
  }

  CameraPosition _cameraPosition(Trip trip) {
    final target = _routeCenter(trip);
    return CameraPosition(
      target: LatLng(target.latitude, target.longitude),
      zoom: 13,
    );
  }

  GeoPoint _routeCenter(Trip trip) {
    if (trip.routePoints.isNotEmpty) {
      return trip.routePoints[trip.routePoints.length ~/ 2];
    }
    final centerLat = (trip.pickup.latitude + trip.dropoff.latitude) / 2;
    final centerLng = (trip.pickup.longitude + trip.dropoff.longitude) / 2;
    return GeoPoint(latitude: centerLat, longitude: centerLng);
  }

  Set<Marker> _mapMarkers(Trip trip) {
    return {
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(trip.pickup.latitude, trip.pickup.longitude),
      ),
      Marker(
        markerId: const MarkerId('dropoff'),
        position: LatLng(trip.dropoff.latitude, trip.dropoff.longitude),
      ),
    };
  }

  Set<Polyline> _mapPolylines(Trip trip, Color routeColor) {
    if (trip.routePoints.isEmpty) {
      return {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [
            LatLng(trip.pickup.latitude, trip.pickup.longitude),
            LatLng(trip.dropoff.latitude, trip.dropoff.longitude),
          ],
          color: routeColor,
          width: 4,
        ),
      };
    }
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: trip.routePoints
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList(growable: false),
        color: routeColor,
        width: 4,
      ),
    };
  }
}
