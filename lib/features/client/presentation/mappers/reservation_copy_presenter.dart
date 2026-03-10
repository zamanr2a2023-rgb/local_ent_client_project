import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/reservation_status.dart';

class ReservationCopyPresenter {
  const ReservationCopyPresenter();

  String statusLabel(
    AppLocalizations l10n,
    ReservationStatus status,
  ) {
    switch (status) {
      case ReservationStatus.scheduled:
        return l10n.reservationStatusScheduled;
      case ReservationStatus.pending:
        return l10n.reservationStatusPending;
      case ReservationStatus.confirmed:
        return l10n.reservationStatusConfirmed;
      case ReservationStatus.cancelled:
        return l10n.reservationStatusCancelled;
      case ReservationStatus.failed:
        return l10n.reservationStatusFailed;
      case ReservationStatus.completed:
        return l10n.reservationStatusCompleted;
    }
  }

  String weekdayShortLabel(AppLocalizations l10n, int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return l10n.weekdayMondayShort;
      case DateTime.tuesday:
        return l10n.weekdayTuesdayShort;
      case DateTime.wednesday:
        return l10n.weekdayWednesdayShort;
      case DateTime.thursday:
        return l10n.weekdayThursdayShort;
      case DateTime.friday:
        return l10n.weekdayFridayShort;
      case DateTime.saturday:
        return l10n.weekdaySaturdayShort;
      case DateTime.sunday:
        return l10n.weekdaySundayShort;
      default:
        return '';
    }
  }

  String weekdayLongLabel(AppLocalizations l10n, int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return l10n.weekdayMondayLong;
      case DateTime.tuesday:
        return l10n.weekdayTuesdayLong;
      case DateTime.wednesday:
        return l10n.weekdayWednesdayLong;
      case DateTime.thursday:
        return l10n.weekdayThursdayLong;
      case DateTime.friday:
        return l10n.weekdayFridayLong;
      case DateTime.saturday:
        return l10n.weekdaySaturdayLong;
      case DateTime.sunday:
        return l10n.weekdaySundayLong;
      default:
        return '';
    }
  }
}
