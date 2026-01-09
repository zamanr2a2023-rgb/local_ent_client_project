import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_tones.dart';

class AppSnackBar extends SnackBar {
  AppSnackBar({
    super.key,
    required BuildContext context,
    required String message,
    Tone tone = Tone.neutral,
    SnackBarAction? action,
    Duration? duration,
  }) : super(
          content: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tone.colors().foreground,
                ),
          ),
          backgroundColor: tone.colors().background,
          action: action,
          actionTextColor: tone.colors().accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
          duration: duration ?? const Duration(seconds: 4),
        ) {
    debugPrint('AppSnackBar: showing ${tone.name} message');
  }
}
