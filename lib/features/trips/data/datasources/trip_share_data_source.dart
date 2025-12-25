import 'dart:developer';

import 'package:share_plus/share_plus.dart';

class TripShareDataSource {
  Future<void> shareText({
    required String text,
    String? subject,
  }) async {
    log(
      'TripShareDataSource: invoking share sheet.',
      name: 'TripShareDataSource',
    );
    await Share.share(text, subject: subject);
  }
}
