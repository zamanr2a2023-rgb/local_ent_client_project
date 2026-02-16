import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/trip_cancellation_settings.dart';
import '../../domain/repositories/trip_cancellation_settings_repository.dart';

class TripCancellationSettingsRepositoryImpl
    implements TripCancellationSettingsRepository {
  TripCancellationSettingsRepositoryImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  static const String _settingsPath = 'config/cancellation_policy_public';

  @override
  Future<TripCancellationSettings> fetchSettings() async {
    developer.log(
      'A obter política de cancelamento em $_settingsPath.',
      name: 'TripCancellationSettingsRepositoryImpl',
    );
    final settings = await _firestoreService.getDocument(
      path: _settingsPath,
      fromFirestore: _mapSettings,
    );
    if (settings == null) {
      developer.log(
        'Política de cancelamento ausente, a usar valores por defeito.',
        name: 'TripCancellationSettingsRepositoryImpl',
      );
      return const TripCancellationSettings.free();
    }
    return settings;
  }

  TripCancellationSettings _mapSettings(Map<String, dynamic> json) {
    return TripCancellationSettings(
      preArrivalFee: Money.fromJson(
        json['preArrivalFee'] ??
            {'amountMinor': 0, 'currency': CurrencyCode.eur.code},
        fieldName: 'preArrivalFee',
      ),
      postArrivalFee: Money.fromJson(
        json['postArrivalFee'] ??
            {'amountMinor': 0, 'currency': CurrencyCode.eur.code},
        fieldName: 'postArrivalFee',
      ),
      noShowFee: Money.fromJson(
        json['noShowFee'] ??
            {'amountMinor': 0, 'currency': CurrencyCode.eur.code},
        fieldName: 'noShowFee',
      ),
      noShowMinutes: json['noShowMinutes'] as int? ?? 10,
    );
  }
}
