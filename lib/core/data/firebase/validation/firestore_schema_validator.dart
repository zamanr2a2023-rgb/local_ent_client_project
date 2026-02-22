import 'package:flutter/foundation.dart';

import 'firestore_collection_validator.dart';
import 'firestore_path_parser.dart';
import 'firestore_validation_result.dart';
import 'firestore_write_action.dart';
import 'validators/audit_entry_validator.dart';
import 'validators/balance_adjustment_validator.dart';
import 'validators/balance_validator.dart';
import 'validators/cancellation_policy_validator.dart';
import 'validators/driver_status_validator.dart';
import 'validators/driver_vehicle_assignment_validator.dart';
import 'validators/drivers_public_validator.dart';
import 'validators/event_validator.dart';
import 'validators/pricing_schedule_validator.dart';
import 'validators/reservation_validator.dart';
import 'validators/reservation_series_validator.dart';
import 'validators/special_day_validator.dart';
import 'validators/tariff_validator.dart';
import 'validators/transport_type_validator.dart';
import 'validators/trip_driver_contact_snapshot_validator.dart';
import 'validators/trip_event_validator.dart';
import 'validators/trip_path_point_validator.dart';
import 'validators/trip_validator.dart';
import 'validators/user_fcm_token_validator.dart';
import 'validators/user_validator.dart';
import 'validators/vehicle_validator.dart';

class FirestoreSchemaValidator {
  FirestoreSchemaValidator({List<FirestoreCollectionValidator>? validators})
    : _validators = {
        for (final validator in validators ?? _defaultValidators)
          validator.collectionKey: validator,
      };

  final Map<String, FirestoreCollectionValidator> _validators;

  FirestoreValidationResult validateRead({
    required String path,
    required Map<String, dynamic> data,
  }) {
    final collectionKey = FirestorePathParser.collectionKeyFromPath(path);
    final validator = _validators[collectionKey];
    if (validator == null) {
      debugPrint(
        'FirestoreSchemaValidator: sem validador para $collectionKey em $path.',
      );
      return FirestoreValidationResult.valid();
    }
    return validator.validateRead(path, data);
  }

  FirestoreValidationResult validateWrite({
    required String path,
    required Map<String, dynamic> data,
    required FirestoreWriteAction action,
  }) {
    final collectionKey = FirestorePathParser.collectionKeyFromPath(path);
    final validator = _validators[collectionKey];
    if (validator == null) {
      debugPrint(
        'FirestoreSchemaValidator: sem validador para $collectionKey em $path.',
      );
      return FirestoreValidationResult.valid();
    }
    return validator.validateWrite(path, data, action);
  }

  static final List<FirestoreCollectionValidator> _defaultValidators =
      <FirestoreCollectionValidator>[
        UserValidator(),
        UserFcmTokenValidator(),
        DriverStatusValidator(),
        DriverVehicleAssignmentValidator(),
        DriversPublicValidator(),
        VehicleValidator(),
        TransportTypeValidator(),
        TariffValidator(),
        PricingScheduleValidator(),
        SpecialDayValidator(),
        BalanceValidator(),
        BalanceAdjustmentValidator(),
        AuditEntryValidator(),
        EventValidator(),
        TripValidator(),
        TripEventValidator(),
        TripPathPointValidator(),
        ReservationValidator(),
        ReservationSeriesValidator(),
        TripDriverContactSnapshotValidator(),
        CancellationPolicyValidator(),
      ];
}
