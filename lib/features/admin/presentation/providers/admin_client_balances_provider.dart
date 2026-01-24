import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/client_balance_summary.dart';
import '../../domain/providers/admin_balances_domain_providers.dart';

final adminClientBalancesProvider =
    StreamProvider<List<ClientBalanceSummary>>((ref) {
      return ref.watch(watchClientBalancesProvider)();
    });
