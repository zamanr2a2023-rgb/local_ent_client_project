import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/l10n/app_localizations.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/radius.dart';
import '../../../../app/theme/semantic/app_color_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_typography_semantics.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../location/domain/entities/saved_location.dart';
import '../../../trips/domain/entities/geo_point.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final displayName = state is SessionAuthenticated
            ? state.profile.displayName
            : l10n.dashboardGuestName;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(
                vertical: AppSpacingSemantics.insetPage,
              ),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacingSemantics.insetPage,
                  ),
                  child: _DashboardHeader(name: displayName),
                ),
                SizedBox(height: AppSpacingSemantics.gapSection),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacingSemantics.insetPage,
                  ),
                  child: _WhereToCard(
                    onTap: () => _openMap(context),
                  ),
                ),
                SizedBox(height: AppSpacingSemantics.gapSection),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacingSemantics.insetPage,
                  ),
                  child: _DashboardSectionTitle(
                    title: l10n.dashboardQuickActionsTitle,
                  ),
                ),
                SizedBox(height: AppSpacingSemantics.gapStack),
                _QuickActionsRow(
                  actions: _buildQuickActions(l10n),
                  onSelected: (destination) => _openMap(
                    context,
                    destination: destination,
                  ),
                ),
                SizedBox(height: AppSpacingSemantics.gapSection),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacingSemantics.insetPage,
                  ),
                  child: _DashboardSectionTitle(
                    title: l10n.clientHomeRecentDestinationsTitle,
                  ),
                ),
                SizedBox(height: AppSpacingSemantics.gapStack),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacingSemantics.insetPage,
                  ),
                  child: _RecentDestinationsList(
                    destinations: _buildRecentDestinations(l10n),
                    onSelected: (destination) => _openMap(
                      context,
                      destination: destination,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMap(BuildContext context, {SavedLocation? destination}) {
    log(
      'DashboardScreen: launching map '
      'destination=${destination?.label ?? "none"}.',
      name: 'DashboardScreen',
    );
    Navigator.of(context).pushNamed(
      AppRoutes.clientMap,
      arguments: destination,
    );
  }

  List<_DashboardQuickAction> _buildQuickActions(AppLocalizations l10n) {
    return [
      _DashboardQuickAction(
        icon: Icons.home_outlined,
        label: l10n.dashboardQuickHomeTitle,
        subtitle: l10n.dashboardQuickHomeSubtitle,
        destination: SavedLocation(
          id: 'quick-home',
          label: l10n.dashboardQuickHomeTitle,
          address: l10n.dashboardQuickHomeSubtitle,
          point: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
          type: SavedLocationType.favorite,
        ),
      ),
      _DashboardQuickAction(
        icon: Icons.work_outline,
        label: l10n.dashboardQuickWorkTitle,
        subtitle: l10n.dashboardQuickWorkSubtitle,
        destination: SavedLocation(
          id: 'quick-work',
          label: l10n.dashboardQuickWorkTitle,
          address: l10n.dashboardQuickWorkSubtitle,
          point: const GeoPoint(latitude: 38.7077, longitude: -9.1479),
          type: SavedLocationType.favorite,
        ),
      ),
      _DashboardQuickAction(
        icon: Icons.bookmark_border,
        label: l10n.dashboardQuickSavedTitle,
        subtitle: l10n.dashboardQuickSavedSubtitle,
        destination: SavedLocation(
          id: 'quick-saved',
          label: l10n.dashboardQuickSavedTitle,
          address: l10n.dashboardQuickSavedSubtitle,
          point: const GeoPoint(latitude: 38.7167, longitude: -9.1333),
          type: SavedLocationType.favorite,
        ),
      ),
      _DashboardQuickAction(
        icon: Icons.history,
        label: l10n.dashboardQuickRecentTitle,
        subtitle: l10n.dashboardQuickRecentSubtitle,
        destination: SavedLocation(
          id: 'quick-recent',
          label: l10n.dashboardQuickRecentTitle,
          address: l10n.dashboardQuickRecentSubtitle,
          point: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
          type: SavedLocationType.recent,
        ),
      ),
    ];
  }

  List<SavedLocation> _buildRecentDestinations(AppLocalizations l10n) {
    return [
      SavedLocation(
        id: 'recent-1',
        label: l10n.dashboardRecentDestinationOneTitle,
        address: l10n.dashboardRecentDestinationOneSubtitle,
        point: const GeoPoint(latitude: 38.7071, longitude: -9.1355),
        type: SavedLocationType.recent,
      ),
      SavedLocation(
        id: 'recent-2',
        label: l10n.dashboardRecentDestinationTwoTitle,
        address: l10n.dashboardRecentDestinationTwoSubtitle,
        point: const GeoPoint(latitude: 38.7138, longitude: -9.1400),
        type: SavedLocationType.recent,
      ),
      SavedLocation(
        id: 'recent-3',
        label: l10n.dashboardRecentDestinationThreeTitle,
        address: l10n.dashboardRecentDestinationThreeSubtitle,
        point: const GeoPoint(latitude: 38.7220, longitude: -9.1540),
        type: SavedLocationType.recent,
      ),
    ];
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dashboardGreeting(name),
          style: AppTypographySemantics.headline.small,
        ),
        SizedBox(height: AppSpacingSemantics.gapCompact),
        Text(
          l10n.dashboardSubtitle,
          style: AppTypographySemantics.body.medium.copyWith(
            color: AppColorSemantics.text.secondary,
          ),
        ),
      ],
    );
  }
}

class _WhereToCard extends StatelessWidget {
  const _WhereToCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.dashboardWhereToPlaceholder,
      child: Material(
        color: AppColorSemantics.surface.containerHigh,
        borderRadius: AppRadius.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.card,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: AppSpacingSemantics.controlMinHeight,
            ),
            child: Padding(
              padding: AppSpacingSemantics.controlPaddingRegular,
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: AppColorSemantics.text.secondary,
                  ),
                  SizedBox(width: AppSpacingSemantics.gapInline),
                  Expanded(
                    child: Text(
                      l10n.dashboardWhereToPlaceholder,
                      style: AppTypographySemantics.body.large,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardSectionTitle extends StatelessWidget {
  const _DashboardSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypographySemantics.title.medium,
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.actions,
    required this.onSelected,
  });

  final List<_DashboardQuickAction> actions;
  final ValueChanged<SavedLocation> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacingSemantics.insetPage,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) =>
            SizedBox(width: AppSpacingSemantics.gapInline),
        itemBuilder: (context, index) {
          final action = actions[index];
          return SizedBox(
            width: 200,
            child: AppCard(
              onTap: () => onSelected(action.destination),
              padding: EdgeInsets.all(AppSpacingSemantics.insetCard),
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(action.icon, color: AppColorSemantics.accent.primary),
                  SizedBox(height: AppSpacingSemantics.gapInline),
                  Text(
                    action.label,
                    style: AppTypographySemantics.title.small,
                  ),
                  SizedBox(height: AppSpacingSemantics.gapCompact),
                  Text(
                    action.subtitle,
                    style: AppTypographySemantics.caption.standard,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RecentDestinationsList extends StatelessWidget {
  const _RecentDestinationsList({
    required this.destinations,
    required this.onSelected,
  });

  final List<SavedLocation> destinations;
  final ValueChanged<SavedLocation> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: destinations
          .map(
            (destination) => AppCard(
              onTap: () => onSelected(destination),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacingSemantics.insetCard,
                vertical: AppSpacingSemantics.gapStack,
              ),
              margin: EdgeInsets.only(
                bottom: AppSpacingSemantics.gapInline,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    color: AppColorSemantics.text.secondary,
                  ),
                  SizedBox(width: AppSpacingSemantics.gapInline),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.label,
                          style: AppTypographySemantics.bodyStrong.medium,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapCompact),
                        Text(
                          destination.address,
                          style: AppTypographySemantics.caption.standard,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _DashboardQuickAction {
  const _DashboardQuickAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.destination,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final SavedLocation destination;
}
