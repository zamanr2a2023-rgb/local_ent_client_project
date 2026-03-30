import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/application/providers/pricing_domain_providers.dart';

final adminTransportTypeBaseFareMapProvider =
    FutureProvider<Map<String, Money>>((ref) async {
      final repository = ref.watch(tariffRepositoryProvider);
      final tariff = await repository.fetchTariff('admin_default');
      return tariff?.baseByTransportType ?? const <String, Money>{};
    });
