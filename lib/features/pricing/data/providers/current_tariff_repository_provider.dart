import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/current_tariff_repository.dart';
import 'tariff_repository_provider.dart';
import '../repositories/current_tariff_repository_impl.dart';

final currentTariffRepositoryImplementationProvider =
    Provider<CurrentTariffRepository>((ref) {
      return CurrentTariffRepositoryImpl(
        ref.watch(tariffRepositoryImplementationProvider),
      );
    });
