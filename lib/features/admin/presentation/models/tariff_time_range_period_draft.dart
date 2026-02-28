import 'package:flutter/widgets.dart';

class TariffTimeRangePeriodDraft {
  TariffTimeRangePeriodDraft({
    required this.localRowKey,
    required this.multiplierController,
    this.sourceRuleId,
    this.startMinutes,
    this.endMinutes,
  });

  final String localRowKey;
  final String? sourceRuleId;
  final TextEditingController multiplierController;
  int? startMinutes;
  int? endMinutes;

  void dispose() {
    multiplierController.dispose();
  }
}
