import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/balance_adjustment.dart';
import '../../domain/providers/admin_balances_domain_providers.dart';

final adminBalanceAdjustmentsProvider =
    StreamProvider<List<BalanceAdjustment>>((ref) {
      return ref.watch(watchBalanceAdjustmentsProvider)();
    });
