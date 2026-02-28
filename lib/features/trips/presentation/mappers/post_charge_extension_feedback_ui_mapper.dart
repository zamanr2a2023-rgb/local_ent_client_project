import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_charge_extension_action_result.dart';
import '../../domain/entities/trip_post_charge_extension_closed_reason.dart';
import '../../domain/entities/trip_post_charge_extension_error_code.dart';
import '../models/post_charge_extension_feedback_ui_model.dart';

enum PostChargeExtensionFeedbackAudience {
  client,
  driver,
}

class PostChargeExtensionFeedbackUiMapper {
  const PostChargeExtensionFeedbackUiMapper();

  PostChargeExtensionFeedbackUiModel buildFromActionResult({
    required AppLocalizations l10n,
    required PostChargeExtensionFeedbackAudience audience,
    required PostChargeExtensionActionResult result,
  }) {
    return _build(
      l10n: l10n,
      audience: audience,
      closedReason: result.closedReason,
      errorCode: result.errorCode,
      rawReason: result.rawReason,
      rawStatus: result.rawStatus,
      fallbackMessage: _fallbackActionMessage(
        l10n: l10n,
        audience: audience,
        result: result,
      ),
    );
  }

  PostChargeExtensionFeedbackUiModel buildFromClosedFlow({
    required AppLocalizations l10n,
    required PostChargeExtensionFeedbackAudience audience,
    required TripPostChargeExtensionClosedReason? closedReason,
    required TripPostChargeExtensionErrorCode? errorCode,
  }) {
    return _build(
      l10n: l10n,
      audience: audience,
      closedReason: closedReason,
      errorCode: errorCode,
      fallbackMessage: audience == PostChargeExtensionFeedbackAudience.client
          ? l10n.clientPostChargeExtensionClosedFallback
          : l10n.driverPostChargeExtensionClosedFallback,
    );
  }

  PostChargeExtensionFeedbackUiModel _build({
    required AppLocalizations l10n,
    required PostChargeExtensionFeedbackAudience audience,
    required String fallbackMessage,
    TripPostChargeExtensionClosedReason? closedReason,
    TripPostChargeExtensionErrorCode? errorCode,
    String? rawReason,
    String? rawStatus,
  }) {
    if (closedReason == null && errorCode == null) {
      if (kDebugMode && (rawReason != null || rawStatus != null)) {
        developer.log(
          'Feedback pós-cobrança sem enum canónico '
          '(audience=${audience.name}, rawReason=$rawReason, rawStatus=$rawStatus).',
          name: 'PostChargeExtensionFeedbackUiMapper',
        );
      }
      return PostChargeExtensionFeedbackUiModel(
        message: fallbackMessage,
        tone: PostChargeExtensionFeedbackTone.info,
      );
    }

    final message = _messageForClosedReason(
      l10n: l10n,
      audience: audience,
      closedReason: closedReason,
    );
    final detail = _detailForErrorCode(l10n: l10n, errorCode: errorCode);
    final tone = _toneFor(closedReason: closedReason, errorCode: errorCode);
    return PostChargeExtensionFeedbackUiModel(
      message: message ?? fallbackMessage,
      detail: detail,
      tone: tone,
    );
  }

  String _fallbackActionMessage({
    required AppLocalizations l10n,
    required PostChargeExtensionFeedbackAudience audience,
    required PostChargeExtensionActionResult result,
  }) {
    switch (audience) {
      case PostChargeExtensionFeedbackAudience.client:
        switch (result.status) {
          case PostChargeExtensionActionResultStatus.driverPending:
            return l10n.clientPostChargeExtensionRequestSubmittedSnack;
          case PostChargeExtensionActionResultStatus.closed:
            return l10n.clientPostChargeExtensionClosedSnack;
          case PostChargeExtensionActionResultStatus.charged:
            return l10n.clientPostChargeExtensionEndEarlySubmittedSnack;
          case PostChargeExtensionActionResultStatus.noop:
            return l10n.clientPostChargeExtensionClosedFallback;
          case PostChargeExtensionActionResultStatus.active:
          case PostChargeExtensionActionResultStatus.submitted:
          case PostChargeExtensionActionResultStatus.unknown:
            return l10n.clientPostChargeExtensionClosedFallback;
        }
      case PostChargeExtensionFeedbackAudience.driver:
        switch (result.status) {
          case PostChargeExtensionActionResultStatus.active:
            return l10n.driverPostChargeExtensionAcceptedSnack;
          case PostChargeExtensionActionResultStatus.closed:
            return l10n.driverPostChargeExtensionDeclinedSnack;
          case PostChargeExtensionActionResultStatus.noop:
            return l10n.driverPostChargeExtensionClosedFallback;
          case PostChargeExtensionActionResultStatus.driverPending:
          case PostChargeExtensionActionResultStatus.charged:
          case PostChargeExtensionActionResultStatus.submitted:
          case PostChargeExtensionActionResultStatus.unknown:
            return l10n.driverPostChargeExtensionClosedFallback;
        }
    }
  }

  String? _messageForClosedReason({
    required AppLocalizations l10n,
    required PostChargeExtensionFeedbackAudience audience,
    required TripPostChargeExtensionClosedReason? closedReason,
  }) {
    if (closedReason == null) {
      return null;
    }
    switch (audience) {
      case PostChargeExtensionFeedbackAudience.client:
        switch (closedReason) {
          case TripPostChargeExtensionClosedReason.clientClosed:
            return l10n.clientPostChargeExtensionClosedReasonClientClosed;
          case TripPostChargeExtensionClosedReason.declinedByDriver:
            return l10n.clientPostChargeExtensionClosedReasonDeclinedByDriver;
          case TripPostChargeExtensionClosedReason.driverUnavailable:
            return l10n.clientPostChargeExtensionClosedReasonDriverUnavailable;
          case TripPostChargeExtensionClosedReason.driverNoResponseTimeout:
            return l10n
                .clientPostChargeExtensionClosedReasonDriverNoResponseTimeout;
          case TripPostChargeExtensionClosedReason.chargeFailed:
            return l10n.clientPostChargeExtensionClosedReasonChargeFailed;
          case TripPostChargeExtensionClosedReason.maxCycles:
            return l10n.clientPostChargeExtensionClosedReasonMaxCycles;
        }
      case PostChargeExtensionFeedbackAudience.driver:
        switch (closedReason) {
          case TripPostChargeExtensionClosedReason.clientClosed:
            return l10n.driverPostChargeExtensionClosedReasonClientClosed;
          case TripPostChargeExtensionClosedReason.declinedByDriver:
            return l10n.driverPostChargeExtensionClosedReasonDeclinedByDriver;
          case TripPostChargeExtensionClosedReason.driverUnavailable:
            return l10n.driverPostChargeExtensionClosedReasonDriverUnavailable;
          case TripPostChargeExtensionClosedReason.driverNoResponseTimeout:
            return l10n
                .driverPostChargeExtensionClosedReasonDriverNoResponseTimeout;
          case TripPostChargeExtensionClosedReason.chargeFailed:
            return l10n.driverPostChargeExtensionClosedReasonChargeFailed;
          case TripPostChargeExtensionClosedReason.maxCycles:
            return l10n.driverPostChargeExtensionClosedReasonMaxCycles;
        }
    }
  }

  String? _detailForErrorCode({
    required AppLocalizations l10n,
    required TripPostChargeExtensionErrorCode? errorCode,
  }) {
    if (errorCode == null) {
      return null;
    }
    switch (errorCode) {
      case TripPostChargeExtensionErrorCode.creditLimit:
        return l10n.postChargeExtensionErrorCodeCreditLimit;
      case TripPostChargeExtensionErrorCode.invalidState:
        return l10n.postChargeExtensionErrorCodeInvalidState;
      case TripPostChargeExtensionErrorCode.notOwner:
        return l10n.postChargeExtensionErrorCodeNotOwner;
      case TripPostChargeExtensionErrorCode.roleMismatch:
        return l10n.postChargeExtensionErrorCodeRoleMismatch;
      case TripPostChargeExtensionErrorCode.alreadyProcessed:
        return l10n.postChargeExtensionErrorCodeAlreadyProcessed;
      case TripPostChargeExtensionErrorCode.durationOutOfRange:
        return l10n.postChargeExtensionErrorCodeDurationOutOfRange;
      case TripPostChargeExtensionErrorCode.driverUnavailable:
        return l10n.postChargeExtensionErrorCodeDriverUnavailable;
      case TripPostChargeExtensionErrorCode.driverNoResponseTimeout:
        return l10n.postChargeExtensionErrorCodeDriverNoResponseTimeout;
      case TripPostChargeExtensionErrorCode.paymentInternal:
        return l10n.postChargeExtensionErrorCodePaymentInternal;
      case TripPostChargeExtensionErrorCode.validationFailed:
        return l10n.postChargeExtensionErrorCodeValidationFailed;
    }
  }

  PostChargeExtensionFeedbackTone _toneFor({
    required TripPostChargeExtensionClosedReason? closedReason,
    required TripPostChargeExtensionErrorCode? errorCode,
  }) {
    if (closedReason == TripPostChargeExtensionClosedReason.chargeFailed ||
        errorCode == TripPostChargeExtensionErrorCode.creditLimit ||
        errorCode == TripPostChargeExtensionErrorCode.paymentInternal) {
      return PostChargeExtensionFeedbackTone.error;
    }
    if (closedReason == TripPostChargeExtensionClosedReason.declinedByDriver ||
        closedReason ==
            TripPostChargeExtensionClosedReason.driverNoResponseTimeout ||
        closedReason == TripPostChargeExtensionClosedReason.driverUnavailable) {
      return PostChargeExtensionFeedbackTone.warning;
    }
    return PostChargeExtensionFeedbackTone.info;
  }
}
