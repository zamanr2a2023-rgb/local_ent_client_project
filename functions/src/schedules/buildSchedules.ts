import { onSchedule } from "firebase-functions/v2/scheduler";
import { RESERVATION_ACTIVATION_TIMEZONE } from "../shared/constants";

export type Schedules = {
  activateReservationsForDay: ReturnType<typeof onSchedule>;
  sendScheduledEventNotifications: ReturnType<typeof onSchedule>;
  materializeTripPackageDepartures: ReturnType<typeof onSchedule>;
  sendTripPackageReminders: ReturnType<typeof onSchedule>;
  evaluateTripPackageMinimums: ReturnType<typeof onSchedule>;
  completeTripPackageDepartures: ReturnType<typeof onSchedule>;
  monitorDriverHeartbeat: ReturnType<typeof onSchedule>;
  pruneStaleFcmTokens: ReturnType<typeof onSchedule>;
  sweepDriverAcceptanceTimeouts: ReturnType<typeof onSchedule>;
  sweepPostChargeTripExtensions: ReturnType<typeof onSchedule>;
  evaluateOperationalMonitoring: ReturnType<typeof onSchedule>;
  cleanupOperationalMonitoringRetention: ReturnType<typeof onSchedule>;
};

export function buildSchedules(params: {
  activateReservationsForDayJob: () => Promise<void>;
  sendScheduledEventNotificationsJob: () => Promise<void>;
  materializeTripPackageDeparturesJob: () => Promise<void>;
  sendTripPackageRemindersJob: () => Promise<void>;
  evaluateTripPackageMinimumsJob: () => Promise<void>;
  completeTripPackageDeparturesJob: () => Promise<void>;
  monitorDriverHeartbeatJob: () => Promise<void>;
  pruneStaleFcmTokensJob: () => Promise<void>;
  sweepDriverAcceptanceTimeoutsJob: () => Promise<void>;
  sweepPostChargeTripExtensionsJob: () => Promise<void>;
  evaluateOperationalMonitoringJob: () => Promise<void>;
  cleanupOperationalMonitoringRetentionJob: () => Promise<void>;
}): Schedules {
  const {
    activateReservationsForDayJob,
    sendScheduledEventNotificationsJob,
    materializeTripPackageDeparturesJob,
    sendTripPackageRemindersJob,
    evaluateTripPackageMinimumsJob,
    completeTripPackageDeparturesJob,
    monitorDriverHeartbeatJob,
    pruneStaleFcmTokensJob,
    sweepDriverAcceptanceTimeoutsJob,
    sweepPostChargeTripExtensionsJob,
    evaluateOperationalMonitoringJob,
    cleanupOperationalMonitoringRetentionJob,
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

  const materializeTripPackageDepartures = onSchedule(
    {
      schedule: "0 */6 * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    materializeTripPackageDeparturesJob,
  );

  const sendTripPackageReminders = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    sendTripPackageRemindersJob,
  );

  const evaluateTripPackageMinimums = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    evaluateTripPackageMinimumsJob,
  );

  const completeTripPackageDepartures = onSchedule(
    {
      schedule: "*/5 * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    completeTripPackageDeparturesJob,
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

  const evaluateOperationalMonitoring = onSchedule(
    {
      schedule: "* * * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    evaluateOperationalMonitoringJob,
  );

  const cleanupOperationalMonitoringRetention = onSchedule(
    {
      schedule: "0 3 * * *",
      timeZone: RESERVATION_ACTIVATION_TIMEZONE,
      region: "europe-west1",
      maxInstances: 1,
    },
    cleanupOperationalMonitoringRetentionJob,
  );

  return {
    activateReservationsForDay,
    sendScheduledEventNotifications,
    materializeTripPackageDepartures,
    sendTripPackageReminders,
    evaluateTripPackageMinimums,
    completeTripPackageDepartures,
    monitorDriverHeartbeat,
    pruneStaleFcmTokens,
    sweepDriverAcceptanceTimeouts,
    sweepPostChargeTripExtensions,
    evaluateOperationalMonitoring,
    cleanupOperationalMonitoringRetention,
  };
}
