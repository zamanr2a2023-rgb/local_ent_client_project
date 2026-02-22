import { onSchedule } from "firebase-functions/v2/scheduler";
import { RESERVATION_ACTIVATION_TIMEZONE } from "../shared/constants";

export type Schedules = {
  activateReservationsForDay: ReturnType<typeof onSchedule>;
  sendScheduledEventNotifications: ReturnType<typeof onSchedule>;
  sendRecurringReservationReminders: ReturnType<typeof onSchedule>;
  monitorDriverHeartbeat: ReturnType<typeof onSchedule>;
  pruneStaleFcmTokens: ReturnType<typeof onSchedule>;
  sweepDriverAcceptanceTimeouts: ReturnType<typeof onSchedule>;
  sweepPostChargeTripExtensions: ReturnType<typeof onSchedule>;
};

export function buildSchedules(params: {
  activateReservationsForDayJob: () => Promise<void>;
  sendScheduledEventNotificationsJob: () => Promise<void>;
  sendRecurringReservationRemindersJob: () => Promise<void>;
  monitorDriverHeartbeatJob: () => Promise<void>;
  pruneStaleFcmTokensJob: () => Promise<void>;
  sweepDriverAcceptanceTimeoutsJob: () => Promise<void>;
  sweepPostChargeTripExtensionsJob: () => Promise<void>;
}): Schedules {
  const {
    activateReservationsForDayJob,
    sendScheduledEventNotificationsJob,
    sendRecurringReservationRemindersJob,
    monitorDriverHeartbeatJob,
    pruneStaleFcmTokensJob,
    sweepDriverAcceptanceTimeoutsJob,
    sweepPostChargeTripExtensionsJob,
  } = params;

  const activateReservationsForDay = onSchedule(
    {
      schedule: "0 5 * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    activateReservationsForDayJob,
  );

  const sendScheduledEventNotifications = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
    },
    sendScheduledEventNotificationsJob,
  );

  const sendRecurringReservationReminders = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
    },
    sendRecurringReservationRemindersJob,
  );

  const monitorDriverHeartbeat = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
    },
    monitorDriverHeartbeatJob,
  );

  const pruneStaleFcmTokens = onSchedule(
    {
      schedule: "0 */6 * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
    },
    pruneStaleFcmTokensJob,
  );

  const sweepDriverAcceptanceTimeouts = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
    },
    sweepDriverAcceptanceTimeoutsJob,
  );

  const sweepPostChargeTripExtensions = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 2,
    },
    sweepPostChargeTripExtensionsJob,
  );

  return {
    activateReservationsForDay,
    sendScheduledEventNotifications,
    sendRecurringReservationReminders,
    monitorDriverHeartbeat,
    pruneStaleFcmTokens,
    sweepDriverAcceptanceTimeouts,
    sweepPostChargeTripExtensions,
  };
}
