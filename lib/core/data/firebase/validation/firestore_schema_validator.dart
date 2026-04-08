import 'package:flutter/foundation.dart';

import 'firestore_collection_validator.dart';
import 'firestore_path_parser.dart';
import 'firestore_validation_result.dart';
import 'firestore_write_action.dart';
import 'validators/audit_entry_validator.dart';
import 'validators/balance_adjustment_validator.dart';
import 'validators/balance_validator.dart';
import 'validators/chat_message_validator.dart';
import 'validators/chat_thread_validator.dart';
import 'validators/cancellation_policy_validator.dart';
import 'validators/driver_status_validator.dart';
import 'validators/driver_vehicle_assignment_validator.dart';
import 'validators/drivers_public_validator.dart';
import 'validators/event_validator.dart';
import 'validators/driver_operational_state_validator.dart';
import 'validators/operational_incident_event_validator.dart';
import 'validators/operational_incident_validator.dart';
import 'validators/operational_monitoring_config_validator.dart';
import 'validators/operational_movement_approval_validator.dart';
import 'validators/pricing_schedule_validator.dart';
import 'validators/reservation_validator.dart';
import 'validators/special_day_validator.dart';
import 'validators/support_config_validator.dart';
import 'validators/support_request_validator.dart';
import 'validators/tariff_validator.dart';
import 'validators/transport_type_validator.dart';
import 'validators/trip_package_booking_operation_validator.dart';
import 'validators/trip_package_booking_validator.dart';
import 'validators/trip_package_validator.dart';
import 'validators/trip_driver_contact_snapshot_validator.dart';
import 'validators/trip_event_validator.dart';
import 'validators/trip_operational_metrics_validator.dart';
import 'validators/trip_path_point_validator.dart';
import 'validators/trip_validator.dart';
import 'validators/user_fcm_token_validator.dart';
import 'validators/user_validator.dart';
import 'validators/vehicle_validator.dart';

class FirestoreSchemaValidator {
  FirestoreSchemaValidator({List<FirestoreCollectionValidator>? validators})
    : _validators = _groupValidatorsByCollection(
        validators ?? _defaultValidators,
      );

  final Map<String, List<FirestoreCollectionValidator>> _validators;

  FirestoreValidationResult validateRead({
    required String path,
    required Map<String, dynamic> data,
  }) {
    final collectionKey = FirestorePathParser.collectionKeyFromPath(path);
    final validators = _validators[collectionKey];
    if (validators == null || validators.isEmpty) {
      debugPrint(
        'FirestoreSchemaValidator: sem validador para $collectionKey em $path.',
      );
      return FirestoreValidationResult.valid();
    }
    var result = const FirestoreValidationResult.valid();
    for (final validator in validators) {
      result = result.merge(validator.validateRead(path, data));
    }
    return result;
  }

  FirestoreValidationResult validateWrite({
    required String path,
    required Map<String, dynamic> data,
    required FirestoreWriteAction action,
  }) {
    final collectionKey = FirestorePathParser.collectionKeyFromPath(path);
    final validators = _validators[collectionKey];
    if (validators == null || validators.isEmpty) {
      debugPrint(
        'FirestoreSchemaValidator: sem validador para $collectionKey em $path.',
      );
      return FirestoreValidationResult.valid();
    }
    var result = const FirestoreValidationResult.valid();
    for (final validator in validators) {
      result = result.merge(validator.validateWrite(path, data, action));
    }
    return result;
  }

  static final List<FirestoreCollectionValidator> _defaultValidators =
      <FirestoreCollectionValidator>[
        UserValidator(),
        UserFcmTokenValidator(),
        DriverStatusValidator(),
        DriverVehicleAssignmentValidator(),
        DriversPublicValidator(),
        DriverOperationalStateValidator(),
        VehicleValidator(),
        TransportTypeValidator(),
        TariffValidator(),
        PricingScheduleValidator(),
        SpecialDayValidator(),
        BalanceValidator(),
        ChatThreadValidator(),
        ChatMessageValidator(),
        BalanceAdjustmentValidator(),
        TripPackageValidator(),
        TripPackageBookingValidator(),
        TripPackageBookingOperationValidator(),
        AuditEntryValidator(),
        EventValidator(),
        TripValidator(),
        TripEventValidator(),
        TripPathPointValidator(),
        ReservationValidator(),
        TripDriverContactSnapshotValidator(),
        CancellationPolicyValidator(),
        OperationalMonitoringConfigValidator(),
        TripOperationalMetricsValidator(),
        OperationalIncidentValidator(),
        OperationalIncidentEventValidator(),
        OperationalMovementApprovalValidator(),
        SupportConfigValidator(),
        SupportRequestValidator(),
      ];

  static Map<String, List<FirestoreCollectionValidator>>
  _groupValidatorsByCollection(List<FirestoreCollectionValidator> validators) {
    final grouped = <String, List<FirestoreCollectionValidator>>{};
    for (final validator in validators) {
      grouped
          .putIfAbsent(
            validator.collectionKey,
            () => <FirestoreCollectionValidator>[],
          )
          .add(validator);
    }
    return grouped;
  }
}
