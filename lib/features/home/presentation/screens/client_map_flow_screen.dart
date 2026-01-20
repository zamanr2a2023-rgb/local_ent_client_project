import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../../app/theme/elevation.dart';
import '../../../../app/theme/semantic/app_color_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../location/domain/entities/saved_location.dart';
import 'home_map_screen.dart';

class ClientMapFlowScreen extends StatelessWidget {
  const ClientMapFlowScreen({super.key, this.initialDestination});

  final SavedLocation? initialDestination;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          HomeMapScreen(initialDestination: initialDestination),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(AppSpacingSemantics.insetPage),
                child: _MapBackButton(
                  onPressed: () {
                    log(
                      'ClientMapFlowScreen: back pressed, returning to dashboard.',
                      name: 'ClientMapFlowScreen',
                    );
                    Navigator.of(context).maybePop();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapBackButton extends StatelessWidget {
  const _MapBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 48,
      child: Material(
        color: AppColorSemantics.surface.containerHighest,
        elevation: AppElevation.raised,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppColorSemantics.text.primary,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.expand(),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
