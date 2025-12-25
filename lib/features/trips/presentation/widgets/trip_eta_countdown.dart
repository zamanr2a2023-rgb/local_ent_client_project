import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../domain/entities/trip.dart';

class TripEtaCountdown extends StatefulWidget {
  const TripEtaCountdown({
    super.key,
    required this.trip,
  });

  final Trip trip;

  @override
  State<TripEtaCountdown> createState() => _TripEtaCountdownState();
}

class _TripEtaCountdownState extends State<TripEtaCountdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _refreshRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _refreshRemaining();
    });
  }

  @override
  void didUpdateWidget(covariant TripEtaCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip.id != widget.trip.id ||
        oldWidget.trip.durationMinutes != widget.trip.durationMinutes ||
        oldWidget.trip.createdAt != widget.trip.createdAt) {
      _refreshRemaining();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _refreshRemaining() {
    final endTime = widget.trip.createdAt.add(
      Duration(minutes: widget.trip.durationMinutes),
    );
    final remaining = endTime.difference(DateTime.now());
    final normalized = remaining.isNegative ? Duration.zero : remaining;
    if (normalized != _remaining) {
      setState(() {
        _remaining = normalized;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final minutes = _remaining.inMinutes;
    final seconds = _remaining.inSeconds.remainder(60);
    final value = l10n.etaCountdownValue(
      minutes.toString().padLeft(2, '0'),
      seconds.toString().padLeft(2, '0'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.etaCountdownLabel,
          style: textTheme.labelLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
