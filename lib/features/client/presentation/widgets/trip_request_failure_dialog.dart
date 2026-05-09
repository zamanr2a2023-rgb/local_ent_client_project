import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class TripRequestFailureDialog extends StatelessWidget {
  const TripRequestFailureDialog({
    required this.reason,
    required this.supportPhone,
    required this.onCallSupport,
    super.key,
  });

  final String reason;
  final String supportPhone;
  final VoidCallback onCallSupport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = supportPhone.trim();
    return AlertDialog(
      title: Text(l10n.tripRequestFailureDialogTitle),
      content: Text(
        phone.isEmpty
            ? l10n.tripRequestFailureDialogBody(reason)
            : l10n.tripRequestFailureDialogBodyWithPhone(reason, phone),
      ),
      actions: <Widget>[
        if (phone.isNotEmpty)
          TextButton(
            onPressed: onCallSupport,
            child: Text(l10n.tripRequestSupportCallAction),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.closeActionLabel),
        ),
      ],
    );
  }
}
