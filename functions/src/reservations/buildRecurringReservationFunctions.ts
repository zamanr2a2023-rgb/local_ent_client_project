import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import {
  CRITICAL_CALLABLE_RUNTIME_OPTIONS,
  DEFAULT_RESERVATION_REMINDER_OFFSET_MINUTES,
  MAX_REMINDER_OFFSET_LEGACY_READ_MINUTES,
  MAX_REMINDER_OFFSET_WRITE_MINUTES,
  MAX_REMINDER_OFFSETS_PER_ENTITY,
  MIN_REMINDER_OFFSET_MINUTES,
} from "../shared/constants";
import {
  requireAuthenticatedUid,
  resolveCallerRole,
} from "../shared/auth/rbacRoleResolver";

const DEFAULT_TIMEZONE = "Europe/Lisbon";
const MAX_SERIES_HORIZON_DAYS = 90;
const REMINDER_JOB_WINDOW_PAST_MINUTES = 2;
const REMINDER_JOB_WINDOW_FUTURE_MINUTES = 1;
const REMINDER_CLAIM_LEASE_MINUTES = 3;
const REMINDER_RETRY_BACKOFF_MINUTES = 2;
const LOCAL_TIME_SEARCH_WINDOW_MINUTES = 360;
const INVALID_LOCAL_TIME_MAX_ADVANCE_MINUTES = 180;
const ACTIVE_RESERVATION_STATUSES = ["scheduled", "pending", "confirmed"];
const RESERVATION_REMINDER_NOTIFICATION_TYPE = "client.reservation_reminder";

export type RecurringReservationFunctions = {
  createRecurringReservationSeries: ReturnType<typeof onCall>;
  updateRecurringReservationSeries: ReturnType<typeof onCall>;
  cancelRecurringReservationSeries: ReturnType<typeof onCall>;
  sendRecurringReservationRemindersJob: () => Promise<void>;
};

type NotifyUser = (params: {
  userId: string;
  message: {
    title: string;
    body: string;
    data?: Record<string, string>;
  };
  context: string;
}) => Promise<void>;

type TripLocationPayload = {
  latitude: number;
  longitude: number;
  address: string;
};

type TransportTypePayload = {
  id: string;
  name: string;
};

type ParsedSeriesPayload = {
  seriesName: string;
  timeZone: string;
  localTime: string;
  localHour: number;
  localMinute: number;
  startDateLocal: string;
  endDateLocal: string;
  startDate: LocalDate;
  endDate: LocalDate;
  daysOfWeek: number[];
  pickup: TripLocationPayload;
  destination: TripLocationPayload;
  transportType: TransportTypePayload;
  reminderOffsetsMinutes: number[];
  notifyAtStart: boolean;
  idempotencyKey: string;
};

type LocalDate = {
  year: number;
  month: number;
  day: number;
};

type GeneratedOccurrence = {
  reservationId: string;
  occurrenceKey: string;
  localDateKey: string;
  localTime: string;
  scheduledAt: Date;
};

type ReminderStage = "before" | "start";

type ReminderNextState = {
  stage: ReminderStage;
  at: Date;
  offsetMinutes: number | null;
};

type ReminderClaimResult = {
  reservationId: string;
  claimId: string;
  clientId: string;
  recurrenceSeriesId: string;
  stage: ReminderStage;
  offsetMinutes: number | null;
  recurrenceName: string | null;
};

type ReminderCompletionContext = {
  reservationId: string;
  claimId: string;
  stage: ReminderStage;
  offsetMinutes: number | null;
  now: Date;
};

type IdempotentExecutionParams = {
  firestore: admin.firestore.Firestore;
  docPath: string;
  operationName: string;
  execute: () => Promise<Record<string, unknown>>;
};

export function buildRecurringReservationFunctions(params: {
  firestore: admin.firestore.Firestore;
  notifyUser: NotifyUser;
}): RecurringReservationFunctions {
  const { firestore, notifyUser } = params;

  const createRecurringReservationSeries = onCall(
    CRITICAL_CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerId = requireAuthenticatedUid(request.auth);
      await ensureClientRole({
        firestore,
        auth: request.auth,
      });
      const payload = parseSeriesPayload(request.data);
      const seriesId = payload.idempotencyKey
        ? buildDeterministicSeriesId(callerId, payload.idempotencyKey)
        : firestore.collection("reservationSeries").doc().id;

      const response = await runIdempotentExecution({
        firestore,
        docPath: buildSeriesIdempotencyPath({
          callerId,
          operation: "create",
          idempotencyKey: payload.idempotencyKey,
        }),
        operationName: "create_recurring_reservation_series",
        execute: async () => {
          const now = new Date();
          const generatedOccurrences = generateOccurrences({
            seriesId,
            payload,
            now,
            includePast: false,
          });

          const seriesRef = firestore.doc(`reservationSeries/${seriesId}`);
          const bulkWriter = buildBulkWriter(firestore);

          bulkWriter.set(seriesRef, {
            clientId: callerId,
            name: payload.seriesName,
            timeZone: payload.timeZone,
            localTime: payload.localTime,
            daysOfWeek: payload.daysOfWeek,
            startDateLocal: payload.startDateLocal,
            endDateLocal: payload.endDateLocal,
            reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
            notifyAtStart: payload.notifyAtStart,
            status: "active",
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          }, { merge: true });

          for (const occurrence of generatedOccurrences) {
            const reservationRef = firestore.doc(
              `reservations/${occurrence.reservationId}`,
            );
            const nextReminder = resolveNextReminderState({
              scheduledAt: occurrence.scheduledAt,
              reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
              notifyAtStart: payload.notifyAtStart,
              now,
            });
            bulkWriter.set(reservationRef, {
              clientId: callerId,
              scheduledAt: admin.firestore.Timestamp.fromDate(
                occurrence.scheduledAt,
              ),
              scheduledDayKey: buildScheduledDayKey(
                occurrence.scheduledAt,
                DEFAULT_TIMEZONE,
              ),
              scheduledMinutesLocal: buildScheduledMinutesLocal(
                occurrence.scheduledAt,
                DEFAULT_TIMEZONE,
              ),
              status: "scheduled",
              pickup: payload.pickup,
              destination: payload.destination,
              transportType: payload.transportType,
              isRecurring: true,
              recurrenceSeriesId: seriesId,
              recurrenceName: payload.seriesName,
              occurrenceKey: occurrence.occurrenceKey,
              recurrenceTimeZone: payload.timeZone,
              localDateKey: occurrence.localDateKey,
              localTime: occurrence.localTime,
              recurrenceDaysOfWeek: payload.daysOfWeek,
              recurrenceStartDateLocal: payload.startDateLocal,
              recurrenceEndDateLocal: payload.endDateLocal,
              reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
              notifyAtStart: payload.notifyAtStart,
              reminderSentAtByOffsetMinutes: {},
              ...(nextReminder
                ? {
                    nextReminderAt: admin.firestore.Timestamp.fromDate(
                      nextReminder.at,
                    ),
                    nextReminderStage: nextReminder.stage,
                    ...(nextReminder.offsetMinutes !== null
                      ? {
                          nextReminderOffsetMinutes: nextReminder.offsetMinutes,
                        }
                      : {}),
                  }
                : {}),
              createdAt: admin.firestore.FieldValue.serverTimestamp(),
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            }, { merge: true });
          }

          await bulkWriter.close();

          logger.info("Recurring reservation series created.", {
            seriesId,
            callerId,
            occurrences: generatedOccurrences.length,
            startDateLocal: payload.startDateLocal,
            endDateLocal: payload.endDateLocal,
            daysOfWeek: payload.daysOfWeek,
          });

          return {
            seriesId,
            occurrencesCreated: generatedOccurrences.length,
          };
        },
      });

      return response;
    },
  );

  const updateRecurringReservationSeries = onCall(
    CRITICAL_CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerId = requireAuthenticatedUid(request.auth);
      await ensureClientRole({
        firestore,
        auth: request.auth,
      });
      const payload = parseSeriesPayload(request.data);
      const seriesId = parseRequiredString(request.data, "seriesId");

      const response = await runIdempotentExecution({
        firestore,
        docPath: buildSeriesIdempotencyPath({
          callerId,
          operation: "update",
          idempotencyKey: payload.idempotencyKey,
          seriesId,
        }),
        operationName: "update_recurring_reservation_series",
        execute: async () => {
          const seriesRef = firestore.doc(`reservationSeries/${seriesId}`);
          const seriesSnapshot = await seriesRef.get();
          if (!seriesSnapshot.exists) {
            throw new HttpsError("not-found", "Série de reservas inexistente.");
          }
          const seriesData = toRecord(seriesSnapshot.data()) ?? {};
          const ownerId = toNonEmptyString(seriesData.clientId);
          if (!ownerId || ownerId !== callerId) {
            throw new HttpsError(
              "permission-denied",
              "Sem permissões para atualizar esta série.",
            );
          }
          const now = new Date();
          const generatedOccurrences = generateOccurrences({
            seriesId,
            payload,
            now,
            includePast: false,
          });
          const generatedByOccurrenceKey = new Map(
            generatedOccurrences.map((item) => [item.occurrenceKey, item]),
          );

          const existingSnapshot = await firestore
            .collection("reservations")
            .where("recurrenceSeriesId", "==", seriesId)
            .where(
              "scheduledAt",
              ">",
              admin.firestore.Timestamp.fromDate(now),
            )
            .orderBy("scheduledAt", "asc")
            .get();

          const bulkWriter = buildBulkWriter(firestore);

          bulkWriter.set(seriesRef, {
            name: payload.seriesName,
            timeZone: payload.timeZone,
            localTime: payload.localTime,
            daysOfWeek: payload.daysOfWeek,
            startDateLocal: payload.startDateLocal,
            endDateLocal: payload.endDateLocal,
            reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
            notifyAtStart: payload.notifyAtStart,
            status: "active",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            cancelledAt: admin.firestore.FieldValue.delete(),
          }, { merge: true });

          let createdCount = 0;
          let updatedCount = 0;
          let cancelledCount = 0;
          const processedOccurrenceKeys = new Set<string>();

          for (const doc of existingSnapshot.docs) {
            const data = toRecord(doc.data()) ?? {};
            const occurrenceKey = toNonEmptyString(data.occurrenceKey);
            const status = normalizeReservationStatus(data.status);
            if (!occurrenceKey) {
              continue;
            }
            const generated = generatedByOccurrenceKey.get(occurrenceKey);
            if (!generated) {
              if (status === "scheduled") {
                bulkWriter.set(doc.ref, {
                  status: "cancelled",
                  updatedAt: admin.firestore.FieldValue.serverTimestamp(),
                  nextReminderAt: admin.firestore.FieldValue.delete(),
                  nextReminderStage: admin.firestore.FieldValue.delete(),
                  nextReminderOffsetMinutes:
                    admin.firestore.FieldValue.delete(),
                  reminderClaim: admin.firestore.FieldValue.delete(),
                }, { merge: true });
                cancelledCount += 1;
              }
              continue;
            }
            processedOccurrenceKeys.add(occurrenceKey);
            if (status !== "scheduled") {
              continue;
            }
            const nextReminder = resolveNextReminderState({
              scheduledAt: generated.scheduledAt,
              reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
              notifyAtStart: payload.notifyAtStart,
              now,
            });
            bulkWriter.set(doc.ref, {
              scheduledAt: admin.firestore.Timestamp.fromDate(
                generated.scheduledAt,
              ),
              scheduledDayKey: buildScheduledDayKey(
                generated.scheduledAt,
                DEFAULT_TIMEZONE,
              ),
              scheduledMinutesLocal: buildScheduledMinutesLocal(
                generated.scheduledAt,
                DEFAULT_TIMEZONE,
              ),
              pickup: payload.pickup,
              destination: payload.destination,
              transportType: payload.transportType,
              recurrenceName: payload.seriesName,
              recurrenceTimeZone: payload.timeZone,
              localDateKey: generated.localDateKey,
              localTime: generated.localTime,
              recurrenceDaysOfWeek: payload.daysOfWeek,
              recurrenceStartDateLocal: payload.startDateLocal,
              recurrenceEndDateLocal: payload.endDateLocal,
              reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
              notifyAtStart: payload.notifyAtStart,
              reminderClaim: admin.firestore.FieldValue.delete(),
              ...(nextReminder
                ? {
                    nextReminderAt: admin.firestore.Timestamp.fromDate(
                      nextReminder.at,
                    ),
                    nextReminderStage: nextReminder.stage,
                    ...(nextReminder.offsetMinutes !== null
                      ? {
                          nextReminderOffsetMinutes: nextReminder.offsetMinutes,
                        }
                      : {
                          nextReminderOffsetMinutes:
                            admin.firestore.FieldValue.delete(),
                        }),
                  }
                : {
                    nextReminderAt: admin.firestore.FieldValue.delete(),
                    nextReminderStage: admin.firestore.FieldValue.delete(),
                    nextReminderOffsetMinutes:
                      admin.firestore.FieldValue.delete(),
                  }),
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            }, { merge: true });
            updatedCount += 1;
          }

          for (const occurrence of generatedOccurrences) {
            if (processedOccurrenceKeys.has(occurrence.occurrenceKey)) {
              continue;
            }
            const reservationRef = firestore.doc(
              `reservations/${occurrence.reservationId}`,
            );
            const nextReminder = resolveNextReminderState({
              scheduledAt: occurrence.scheduledAt,
              reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
              notifyAtStart: payload.notifyAtStart,
              now,
            });
            bulkWriter.set(reservationRef, {
              clientId: callerId,
              scheduledAt: admin.firestore.Timestamp.fromDate(
                occurrence.scheduledAt,
              ),
              scheduledDayKey: buildScheduledDayKey(
                occurrence.scheduledAt,
                DEFAULT_TIMEZONE,
              ),
              scheduledMinutesLocal: buildScheduledMinutesLocal(
                occurrence.scheduledAt,
                DEFAULT_TIMEZONE,
              ),
              status: "scheduled",
              pickup: payload.pickup,
              destination: payload.destination,
              transportType: payload.transportType,
              isRecurring: true,
              recurrenceSeriesId: seriesId,
              recurrenceName: payload.seriesName,
              occurrenceKey: occurrence.occurrenceKey,
              recurrenceTimeZone: payload.timeZone,
              localDateKey: occurrence.localDateKey,
              localTime: occurrence.localTime,
              recurrenceDaysOfWeek: payload.daysOfWeek,
              recurrenceStartDateLocal: payload.startDateLocal,
              recurrenceEndDateLocal: payload.endDateLocal,
              reminderOffsetsMinutes: payload.reminderOffsetsMinutes,
              notifyAtStart: payload.notifyAtStart,
              reminderSentAtByOffsetMinutes: {},
              ...(nextReminder
                ? {
                    nextReminderAt: admin.firestore.Timestamp.fromDate(
                      nextReminder.at,
                    ),
                    nextReminderStage: nextReminder.stage,
                    ...(nextReminder.offsetMinutes !== null
                      ? {
                          nextReminderOffsetMinutes: nextReminder.offsetMinutes,
                        }
                      : {}),
                  }
                : {}),
              createdAt: admin.firestore.FieldValue.serverTimestamp(),
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            }, { merge: true });
            createdCount += 1;
          }

          await bulkWriter.close();

          logger.info("Recurring reservation series updated.", {
            seriesId,
            callerId,
            createdCount,
            updatedCount,
            cancelledCount,
          });

          return {
            seriesId,
            occurrencesCreated: createdCount,
            occurrencesUpdated: updatedCount,
            occurrencesCancelled: cancelledCount,
          };
        },
      });

      return response;
    },
  );

  const cancelRecurringReservationSeries = onCall(
    CRITICAL_CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerId = requireAuthenticatedUid(request.auth);
      await ensureClientRole({
        firestore,
        auth: request.auth,
      });
      const seriesId = parseRequiredString(request.data, "seriesId");
      const idempotencyKey = parseRequiredString(request.data, "idempotencyKey");

      const response = await runIdempotentExecution({
        firestore,
        docPath: buildSeriesIdempotencyPath({
          callerId,
          operation: "cancel",
          idempotencyKey,
          seriesId,
        }),
        operationName: "cancel_recurring_reservation_series",
        execute: async () => {
          const seriesRef = firestore.doc(`reservationSeries/${seriesId}`);
          const seriesSnapshot = await seriesRef.get();
          if (!seriesSnapshot.exists) {
            throw new HttpsError("not-found", "Série de reservas inexistente.");
          }
          const seriesData = toRecord(seriesSnapshot.data()) ?? {};
          const ownerId = toNonEmptyString(seriesData.clientId);
          if (!ownerId || ownerId !== callerId) {
            throw new HttpsError(
              "permission-denied",
              "Sem permissões para cancelar esta série.",
            );
          }
          const now = new Date();
          const snapshot = await firestore
            .collection("reservations")
            .where("recurrenceSeriesId", "==", seriesId)
            .where(
              "scheduledAt",
              ">",
              admin.firestore.Timestamp.fromDate(now),
            )
            .orderBy("scheduledAt", "asc")
            .get();

          const bulkWriter = buildBulkWriter(firestore);
          bulkWriter.set(seriesRef, {
            status: "cancelled",
            cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          }, { merge: true });

          let cancelledCount = 0;
          for (const doc of snapshot.docs) {
            const status = normalizeReservationStatus(doc.data().status);
            if (!ACTIVE_RESERVATION_STATUSES.includes(status)) {
              continue;
            }
            bulkWriter.set(doc.ref, {
              status: "cancelled",
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
              nextReminderAt: admin.firestore.FieldValue.delete(),
              nextReminderStage: admin.firestore.FieldValue.delete(),
              nextReminderOffsetMinutes: admin.firestore.FieldValue.delete(),
              reminderClaim: admin.firestore.FieldValue.delete(),
            }, { merge: true });
            cancelledCount += 1;
          }

          await bulkWriter.close();

          logger.info("Recurring reservation series cancelled.", {
            seriesId,
            callerId,
            cancelledCount,
          });

          return {
            seriesId,
            occurrencesCancelled: cancelledCount,
          };
        },
      });

      return response;
    },
  );

  const sendRecurringReservationRemindersJob = async (): Promise<void> => {
    const now = new Date();
    const windowStart = new Date(
      now.getTime() - REMINDER_JOB_WINDOW_PAST_MINUTES * 60 * 1000,
    );
    const windowEnd = new Date(
      now.getTime() + REMINDER_JOB_WINDOW_FUTURE_MINUTES * 60 * 1000,
    );
    logger.info("Checking recurring reservations for reminders.", {
      now: now.toISOString(),
      windowStart: windowStart.toISOString(),
      windowEnd: windowEnd.toISOString(),
    });

    const snapshot = await firestore
      .collection("reservations")
      .where("status", "in", ACTIVE_RESERVATION_STATUSES)
      .where(
        "nextReminderAt",
        ">=",
        admin.firestore.Timestamp.fromDate(windowStart),
      )
      .where(
        "nextReminderAt",
        "<=",
        admin.firestore.Timestamp.fromDate(windowEnd),
      )
      .orderBy("nextReminderAt", "asc")
      .get();

    if (snapshot.empty) {
      logger.info("No recurring reservation reminders due in window.");
      return;
    }

    for (const doc of snapshot.docs) {
      const claimed = await claimReservationReminder({
        firestore,
        reservationId: doc.id,
        now,
      });
      if (!claimed) {
        continue;
      }

      const title = claimed.stage === "start"
        ? "Reserva agendada agora"
        : "Lembrete de reserva";
      const body = claimed.stage === "start"
        ? `A tua reserva ${claimed.recurrenceName ?? "agendada"} começa agora.`
        : `A tua reserva ${claimed.recurrenceName ?? "agendada"} ` +
          `começa em ${claimed.offsetMinutes} minutos.`;
      try {
        await notifyUser({
          userId: claimed.clientId,
          context: RESERVATION_REMINDER_NOTIFICATION_TYPE,
          message: {
            title,
            body,
            data: {
              type: RESERVATION_REMINDER_NOTIFICATION_TYPE,
              reservationId: claimed.reservationId,
              recurrenceSeriesId: claimed.recurrenceSeriesId,
              seriesName: claimed.recurrenceName ?? "",
              stage: claimed.stage,
              ...(claimed.offsetMinutes !== null
                ? { offsetMinutes: claimed.offsetMinutes.toString() }
                : {}),
            },
          },
        });

        await finalizeReservationReminderSuccess({
          firestore,
          context: {
            reservationId: claimed.reservationId,
            claimId: claimed.claimId,
            stage: claimed.stage,
            offsetMinutes: claimed.offsetMinutes,
            now,
          },
        });

        logger.info("Recurring reservation reminder sent.", {
          reservationId: claimed.reservationId,
          recurrenceSeriesId: claimed.recurrenceSeriesId,
          stage: claimed.stage,
          offsetMinutes: claimed.offsetMinutes,
        });
      } catch (error) {
        logger.error("Recurring reservation reminder failed.", {
          reservationId: claimed.reservationId,
          recurrenceSeriesId: claimed.recurrenceSeriesId,
          stage: claimed.stage,
          offsetMinutes: claimed.offsetMinutes,
          error,
        });
        await finalizeReservationReminderFailure({
          firestore,
          context: {
            reservationId: claimed.reservationId,
            claimId: claimed.claimId,
            stage: claimed.stage,
            offsetMinutes: claimed.offsetMinutes,
            now,
          },
          errorCode: extractErrorCode(error),
        });
      }
    }
  };

  return {
    createRecurringReservationSeries,
    updateRecurringReservationSeries,
    cancelRecurringReservationSeries,
    sendRecurringReservationRemindersJob,
  };
}

function buildBulkWriter(
  firestore: admin.firestore.Firestore,
): admin.firestore.BulkWriter {
  const bulkWriter = firestore.bulkWriter();
  bulkWriter.onWriteError((error) => {
    logger.warn("BulkWriter write failed.", {
      documentPath: error.documentRef.path,
      failedAttempts: error.failedAttempts,
      code: error.code,
      message: error.message,
    });
    return error.failedAttempts < 3;
  });
  return bulkWriter;
}

async function ensureClientRole(params: {
  firestore: admin.firestore.Firestore;
  auth: Parameters<typeof requireAuthenticatedUid>[0];
}): Promise<void> {
  const { firestore, auth } = params;
  const role = await resolveCallerRole({
    firestore,
    auth,
  });
  if (role !== "client") {
    throw new HttpsError(
      "permission-denied",
      "Apenas clientes podem gerir séries de reserva.",
    );
  }
}

function parseSeriesPayload(rawData: unknown): ParsedSeriesPayload {
  const data = toRecord(rawData);
  if (!data) {
    throw new HttpsError("invalid-argument", "Payload inválido.");
  }
  const timeZone = parseOptionalString(data, "timeZone") ?? DEFAULT_TIMEZONE;
  validateTimeZone(timeZone);
  if (timeZone !== DEFAULT_TIMEZONE) {
    throw new HttpsError(
      "failed-precondition",
      `timeZone inválido: ${timeZone}.`,
    );
  }

  const seriesName = parseRequiredString(data, "seriesName");
  const localTime = parseRequiredString(data, "localTime");
  const [localHour, localMinute] = parseLocalTime(localTime);
  const startDateLocal = parseRequiredString(data, "startDateLocal");
  const endDateLocal = parseRequiredString(data, "endDateLocal");
  const startDate = parseLocalDate(startDateLocal, "startDateLocal");
  const endDate = parseLocalDate(endDateLocal, "endDateLocal");

  const startUtc = Date.UTC(startDate.year, startDate.month - 1, startDate.day);
  const endUtc = Date.UTC(endDate.year, endDate.month - 1, endDate.day);
  if (endUtc < startUtc) {
    throw new HttpsError(
      "invalid-argument",
      "endDateLocal deve ser posterior a startDateLocal.",
    );
  }
  const horizonDays = Math.floor((endUtc - startUtc) / (24 * 60 * 60 * 1000)) + 1;
  if (horizonDays > MAX_SERIES_HORIZON_DAYS) {
    throw new HttpsError(
      "invalid-argument",
      `Período máximo excedido (${MAX_SERIES_HORIZON_DAYS} dias).`,
    );
  }

  const daysOfWeek = parseDaysOfWeek(data.daysOfWeek);
  const pickup = parseTripLocation(data.pickup, "pickup");
  const destination = parseTripLocation(data.destination, "destination");
  const transportType = parseTransportType(data.transportType, "transportType");
  const reminderOffsetsMinutes = normalizeReminderOffsetsForWrite(
    data.reminderOffsetsMinutes,
  );
  const notifyAtStart = parseOptionalBool(data, "notifyAtStart") ?? true;
  const idempotencyKey = parseRequiredString(data, "idempotencyKey");

  return {
    seriesName,
    timeZone,
    localTime,
    localHour,
    localMinute,
    startDateLocal,
    endDateLocal,
    startDate,
    endDate,
    daysOfWeek,
    pickup,
    destination,
    transportType,
    reminderOffsetsMinutes,
    notifyAtStart,
    idempotencyKey,
  };
}

function parseTripLocation(value: unknown, field: string): TripLocationPayload {
  const map = toRecord(value);
  if (!map) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  const latitude = toNumber(map.latitude);
  const longitude = toNumber(map.longitude);
  const address = toNonEmptyString(map.address);
  if (latitude === null || longitude === null || !address) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  return {
    latitude,
    longitude,
    address,
  };
}

function parseTransportType(value: unknown, field: string): TransportTypePayload {
  const map = toRecord(value);
  if (!map) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  const id = toNonEmptyString(map.id);
  const name = toNonEmptyString(map.name);
  if (!id || !name) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  return {
    id,
    name,
  };
}

function parseDaysOfWeek(value: unknown): number[] {
  if (!Array.isArray(value)) {
    throw new HttpsError("invalid-argument", "daysOfWeek inválido.");
  }
  const parsedDays = value
    .map((item) => {
      if (typeof item === "number") {
        return Math.trunc(item);
      }
      if (typeof item === "string") {
        const parsed = Number.parseInt(item, 10);
        return Number.isNaN(parsed) ? null : parsed;
      }
      return null;
    })
    .filter((item): item is number => item !== null)
    .filter((item) => item >= 1 && item <= 7);

  const normalized = [...new Set(parsedDays)].sort((a, b) => a - b);
  if (normalized.length === 0) {
    throw new HttpsError("invalid-argument", "daysOfWeek inválido.");
  }
  return normalized;
}

export function normalizeReminderOffsetsForWrite(value: unknown): number[] {
  if (!Array.isArray(value)) {
    return [DEFAULT_RESERVATION_REMINDER_OFFSET_MINUTES];
  }

  const parsedOffsets = value.map((item) => {
    if (typeof item === "number") {
      return Math.trunc(item);
    }
    if (typeof item === "string") {
      const parsed = Number.parseInt(item, 10);
      return Number.isNaN(parsed) ? null : parsed;
    }
    return null;
  });

  const hasInvalidItem = parsedOffsets.some((item) => item === null);
  if (hasInvalidItem) {
    throw new HttpsError(
      "invalid-argument",
      "reminderOffsetsMinutes deve conter apenas inteiros.",
    );
  }

  const hasOutOfPolicyOffset = parsedOffsets.some((item) =>
    item !== null &&
    (
      item < MIN_REMINDER_OFFSET_MINUTES ||
      item > MAX_REMINDER_OFFSET_WRITE_MINUTES
    ),
  );
  if (hasOutOfPolicyOffset) {
    throw new HttpsError(
      "invalid-argument",
      "reminderOffsetsMinutes deve estar entre " +
        `${MIN_REMINDER_OFFSET_MINUTES} e ${MAX_REMINDER_OFFSET_WRITE_MINUTES}.`,
    );
  }

  const normalizedOffsets = parsedOffsets.filter(
    (item): item is number => item !== null,
  );
  const normalized = [...new Set(normalizedOffsets)].sort((a, b) => b - a);
  if (normalized.length > MAX_REMINDER_OFFSETS_PER_ENTITY) {
    throw new HttpsError(
      "invalid-argument",
      `reminderOffsetsMinutes excede o máximo de ${MAX_REMINDER_OFFSETS_PER_ENTITY}.`,
    );
  }
  if (normalized.length === 0) {
    return [DEFAULT_RESERVATION_REMINDER_OFFSET_MINUTES];
  }
  return normalized;
}

function normalizeReminderOffsetsForRuntime(value: unknown): number[] {
  return normalizeReminderOffsetsWithMax(
    value,
    MAX_REMINDER_OFFSET_LEGACY_READ_MINUTES,
  );
}

function normalizeReminderOffsetsWithMax(
  value: unknown,
  maxOffsetMinutes: number,
): number[] {
  if (!Array.isArray(value)) {
    return [DEFAULT_RESERVATION_REMINDER_OFFSET_MINUTES];
  }
  const offsets = value
    .map((item) => {
      if (typeof item === "number") {
        return Math.trunc(item);
      }
      if (typeof item === "string") {
        const parsed = Number.parseInt(item, 10);
        return Number.isNaN(parsed) ? null : parsed;
      }
      return null;
    })
    .filter((item): item is number => item !== null)
    .filter(
      (item) =>
        item >= MIN_REMINDER_OFFSET_MINUTES &&
        item <= maxOffsetMinutes,
    );

  const normalized = [...new Set(offsets)]
    .sort((a, b) => b - a)
    .slice(0, MAX_REMINDER_OFFSETS_PER_ENTITY);
  if (normalized.length === 0) {
    return [DEFAULT_RESERVATION_REMINDER_OFFSET_MINUTES];
  }
  return normalized;
}

function parseLocalDate(value: string, field: string): LocalDate {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value);
  if (!match) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  const year = Number.parseInt(match[1], 10);
  const month = Number.parseInt(match[2], 10);
  const day = Number.parseInt(match[3], 10);
  const date = new Date(Date.UTC(year, month - 1, day));
  if (
    date.getUTCFullYear() !== year ||
    date.getUTCMonth() + 1 !== month ||
    date.getUTCDate() !== day
  ) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  return { year, month, day };
}

function parseLocalTime(value: string): [number, number] {
  const match = /^(\d{2}):(\d{2})$/.exec(value);
  if (!match) {
    throw new HttpsError("invalid-argument", "localTime inválido.");
  }
  const hour = Number.parseInt(match[1], 10);
  const minute = Number.parseInt(match[2], 10);
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
    throw new HttpsError("invalid-argument", "localTime inválido.");
  }
  return [hour, minute];
}

function validateTimeZone(timeZone: string): void {
  try {
    new Intl.DateTimeFormat("en-US", { timeZone }).format(new Date());
  } catch (error) {
    logger.warn("Invalid timeZone provided for recurring reservation.", {
      timeZone,
      error,
    });
    throw new HttpsError("invalid-argument", "timeZone inválido.");
  }
}

function buildDeterministicSeriesId(callerId: string, idempotencyKey: string): string {
  const callerSegment = toSafeIdSegment(callerId, 32);
  const keySegment = toSafeIdSegment(idempotencyKey, 80);
  return `series_${callerSegment}_${keySegment}`;
}

function toSafeIdSegment(value: string, maxLength: number): string {
  const normalized = value.trim().replace(/\s+/g, "_");
  const sanitized = normalized.replace(/[^a-zA-Z0-9_-]/g, "_");
  if (!sanitized) {
    return "empty";
  }
  if (sanitized.length <= maxLength) {
    return sanitized;
  }
  return sanitized.slice(0, maxLength);
}

function buildSeriesIdempotencyPath(params: {
  callerId: string;
  operation: "create" | "update" | "cancel";
  idempotencyKey: string;
  seriesId?: string;
}): string {
  const { callerId, operation, idempotencyKey, seriesId } = params;
  const operationSegment = toSafeIdSegment(operation, 32);
  const keySegment = toSafeIdSegment(idempotencyKey, 96);
  const scope = seriesId
    ? `reservationSeries/${seriesId}`
    : `users/${callerId}`;
  return `${scope}/callableIdempotency/${operationSegment}_${keySegment}`;
}

async function runIdempotentExecution(
  params: IdempotentExecutionParams,
): Promise<Record<string, unknown>> {
  const { firestore, docPath, operationName, execute } = params;
  const idempotencyRef = firestore.doc(docPath);
  const now = new Date();
  const claimResult = await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(idempotencyRef);
    const data = toRecord(snapshot.data()) ?? {};
    const response = toRecord(data.response);
    if (response) {
      return {
        mode: "replay" as const,
        response,
      };
    }

    const leaseExpiresAt = toTimestamp(data.leaseExpiresAt);
    if (leaseExpiresAt && leaseExpiresAt.toDate().getTime() > now.getTime()) {
      throw new HttpsError(
        "aborted",
        "Pedido igual já está em processamento.",
      );
    }

    transaction.set(idempotencyRef, {
      operationName,
      status: "running",
      leaseExpiresAt: admin.firestore.Timestamp.fromDate(
        new Date(now.getTime() + REMINDER_CLAIM_LEASE_MINUTES * 60 * 1000),
      ),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      createdAt: snapshot.exists
        ? data.createdAt ?? admin.firestore.FieldValue.serverTimestamp()
        : admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });

    return {
      mode: "execute" as const,
    };
  });

  if (claimResult.mode === "replay") {
    return claimResult.response;
  }

  try {
    const response = await execute();
    await idempotencyRef.set({
      status: "completed",
      response,
      leaseExpiresAt: admin.firestore.FieldValue.delete(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });
    return response;
  } catch (error) {
    await idempotencyRef.set({
      status: "failed",
      errorMessage: extractErrorCode(error),
      leaseExpiresAt: admin.firestore.FieldValue.delete(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });
    throw error;
  }
}

function generateOccurrences(params: {
  seriesId: string;
  payload: ParsedSeriesPayload;
  now: Date;
  includePast: boolean;
}): GeneratedOccurrence[] {
  const { seriesId, payload, now, includePast } = params;
  const occurrences: GeneratedOccurrence[] = [];
  const daysOfWeekSet = new Set(payload.daysOfWeek);
  const cursor = new Date(
    Date.UTC(
      payload.startDate.year,
      payload.startDate.month - 1,
      payload.startDate.day,
    ),
  );
  const end = Date.UTC(
    payload.endDate.year,
    payload.endDate.month - 1,
    payload.endDate.day,
  );

  while (cursor.getTime() <= end) {
    const weekday = cursor.getUTCDay() === 0 ? 7 : cursor.getUTCDay();
    if (daysOfWeekSet.has(weekday)) {
      const localDate: LocalDate = {
        year: cursor.getUTCFullYear(),
        month: cursor.getUTCMonth() + 1,
        day: cursor.getUTCDate(),
      };
      const localDateKey = formatLocalDate(localDate);
      const resolved = resolveLocalDateTimeToUtc({
        localDate,
        localHour: payload.localHour,
        localMinute: payload.localMinute,
        timeZone: payload.timeZone,
      });

      if (!includePast && resolved.scheduledAt.getTime() <= now.getTime()) {
        cursor.setUTCDate(cursor.getUTCDate() + 1);
        continue;
      }

      const occurrenceKey = localDateKey;
      const reservationId = `${seriesId}_${occurrenceKey.replace(/-/g, "")}`;

      occurrences.push({
        reservationId,
        occurrenceKey,
        localDateKey,
        localTime: formatLocalTime({
          hour: resolved.localHour,
          minute: resolved.localMinute,
        }),
        scheduledAt: resolved.scheduledAt,
      });
    }
    cursor.setUTCDate(cursor.getUTCDate() + 1);
  }

  return occurrences;
}

function resolveLocalDateTimeToUtc(params: {
  localDate: LocalDate;
  localHour: number;
  localMinute: number;
  timeZone: string;
}): {
  scheduledAt: Date;
  localHour: number;
  localMinute: number;
} {
  const { localDate, localHour, localMinute, timeZone } = params;
  const exactMatches = findUtcMatchesForLocalDateTime({
    localDate,
    localHour,
    localMinute,
    timeZone,
  });
  if (exactMatches.length > 0) {
    return {
      scheduledAt: exactMatches[0],
      localHour,
      localMinute,
    };
  }

  const baseLocal = new Date(
    Date.UTC(localDate.year, localDate.month - 1, localDate.day, localHour, localMinute),
  );
  for (let delta = 1; delta <= INVALID_LOCAL_TIME_MAX_ADVANCE_MINUTES; delta++) {
    const shiftedLocal = new Date(baseLocal.getTime() + delta * 60 * 1000);
    const shiftedDate: LocalDate = {
      year: shiftedLocal.getUTCFullYear(),
      month: shiftedLocal.getUTCMonth() + 1,
      day: shiftedLocal.getUTCDate(),
    };
    const shiftedHour = shiftedLocal.getUTCHours();
    const shiftedMinute = shiftedLocal.getUTCMinutes();
    const matches = findUtcMatchesForLocalDateTime({
      localDate: shiftedDate,
      localHour: shiftedHour,
      localMinute: shiftedMinute,
      timeZone,
    });
    if (matches.length > 0) {
      return {
        scheduledAt: matches[0],
        localHour: shiftedHour,
        localMinute: shiftedMinute,
      };
    }
  }

  throw new HttpsError(
    "failed-precondition",
    "Não foi possível resolver horário local para UTC.",
  );
}

function findUtcMatchesForLocalDateTime(params: {
  localDate: LocalDate;
  localHour: number;
  localMinute: number;
  timeZone: string;
}): Date[] {
  const { localDate, localHour, localMinute, timeZone } = params;
  const naiveMs = Date.UTC(
    localDate.year,
    localDate.month - 1,
    localDate.day,
    localHour,
    localMinute,
  );
  const matches: Date[] = [];
  for (
    let delta = -LOCAL_TIME_SEARCH_WINDOW_MINUTES;
    delta <= LOCAL_TIME_SEARCH_WINDOW_MINUTES;
    delta++
  ) {
    const candidate = new Date(naiveMs + delta * 60 * 1000);
    const candidateLocal = getLocalDateParts(candidate, timeZone);
    if (
      candidateLocal.year === localDate.year &&
      candidateLocal.month === localDate.month &&
      candidateLocal.day === localDate.day &&
      candidateLocal.hour === localHour &&
      candidateLocal.minute === localMinute
    ) {
      matches.push(candidate);
    }
  }
  matches.sort((a, b) => a.getTime() - b.getTime());
  return matches;
}

function formatLocalDate(value: LocalDate): string {
  const year = value.year.toString().padStart(4, "0");
  const month = value.month.toString().padStart(2, "0");
  const day = value.day.toString().padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function formatLocalTime(value: { hour: number; minute: number }): string {
  const hour = value.hour.toString().padStart(2, "0");
  const minute = value.minute.toString().padStart(2, "0");
  return `${hour}:${minute}`;
}

function resolveNextReminderState(params: {
  scheduledAt: Date;
  reminderOffsetsMinutes: number[];
  notifyAtStart: boolean;
  sentByOffset?: Record<string, unknown>;
  startReminderSentAt?: admin.firestore.Timestamp | Date | null;
  now: Date;
}): ReminderNextState | null {
  const {
    scheduledAt,
    reminderOffsetsMinutes,
    notifyAtStart,
    sentByOffset,
    startReminderSentAt,
    now,
  } = params;

  for (const offset of reminderOffsetsMinutes) {
    if (sentByOffset && sentByOffset[offset.toString()]) {
      continue;
    }
    const scheduledReminderAt = new Date(
      scheduledAt.getTime() - offset * 60 * 1000,
    );
    return {
      stage: "before",
      at: scheduledReminderAt.getTime() < now.getTime() ? now : scheduledReminderAt,
      offsetMinutes: offset,
    };
  }

  if (notifyAtStart && !startReminderSentAt) {
    return {
      stage: "start",
      at: scheduledAt.getTime() < now.getTime() ? now : scheduledAt,
      offsetMinutes: null,
    };
  }

  return null;
}

async function claimReservationReminder(params: {
  firestore: admin.firestore.Firestore;
  reservationId: string;
  now: Date;
}): Promise<ReminderClaimResult | null> {
  const { firestore, reservationId, now } = params;
  const reservationRef = firestore.doc(`reservations/${reservationId}`);
  const claimId = firestore.collection("jobs").doc().id;
  return firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(reservationRef);
    if (!snapshot.exists) {
      return null;
    }
    const data = toRecord(snapshot.data()) ?? {};
    const status = normalizeReservationStatus(data.status);
    if (!ACTIVE_RESERVATION_STATUSES.includes(status)) {
      return null;
    }

    const nextReminderAt = toTimestamp(data.nextReminderAt)?.toDate();
    if (!nextReminderAt) {
      return null;
    }

    const windowStart = new Date(
      now.getTime() - REMINDER_JOB_WINDOW_PAST_MINUTES * 60 * 1000,
    );
    const windowEnd = new Date(
      now.getTime() + REMINDER_JOB_WINDOW_FUTURE_MINUTES * 60 * 1000,
    );
    if (
      nextReminderAt.getTime() < windowStart.getTime() ||
      nextReminderAt.getTime() > windowEnd.getTime()
    ) {
      return null;
    }

    const stage = toReminderStage(data.nextReminderStage);
    if (!stage) {
      return null;
    }
    const offsetMinutes = toNumber(data.nextReminderOffsetMinutes);
    const clientId = toNonEmptyString(data.clientId);
    const recurrenceSeriesId = toNonEmptyString(data.recurrenceSeriesId);
    if (!clientId || !recurrenceSeriesId) {
      return null;
    }

    const claim = toRecord(data.reminderClaim);
    const leaseExpiresAt = claim ? toTimestamp(claim.leaseExpiresAt) : null;
    if (
      leaseExpiresAt &&
      leaseExpiresAt.toDate().getTime() > now.getTime()
    ) {
      return null;
    }

    transaction.update(reservationRef, {
      reminderClaim: {
        claimId,
        claimedAt: admin.firestore.FieldValue.serverTimestamp(),
        leaseExpiresAt: admin.firestore.Timestamp.fromDate(
          new Date(now.getTime() + REMINDER_CLAIM_LEASE_MINUTES * 60 * 1000),
        ),
      },
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {
      reservationId,
      claimId,
      clientId,
      recurrenceSeriesId,
      stage,
      offsetMinutes: stage === "before" ? offsetMinutes : null,
      recurrenceName: toNonEmptyString(data.recurrenceName),
    };
  });
}

async function finalizeReservationReminderSuccess(params: {
  firestore: admin.firestore.Firestore;
  context: ReminderCompletionContext;
}): Promise<void> {
  const { firestore, context } = params;
  const reservationRef = firestore.doc(`reservations/${context.reservationId}`);

  await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(reservationRef);
    if (!snapshot.exists) {
      return;
    }
    const data = toRecord(snapshot.data()) ?? {};
    const claim = toRecord(data.reminderClaim);
    if (!claim || toNonEmptyString(claim.claimId) !== context.claimId) {
      return;
    }

    const reminderOffsets = normalizeReminderOffsetsForRuntime(
      data.reminderOffsetsMinutes,
    );
    const scheduledAt = toTimestamp(data.scheduledAt)?.toDate();
    if (!scheduledAt) {
      transaction.update(reservationRef, {
        reminderClaim: admin.firestore.FieldValue.delete(),
        nextReminderAt: admin.firestore.FieldValue.delete(),
        nextReminderStage: admin.firestore.FieldValue.delete(),
        nextReminderOffsetMinutes: admin.firestore.FieldValue.delete(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return;
    }

    const sentByOffset = toRecord(data.reminderSentAtByOffsetMinutes) ?? {};
    if (context.stage === "before" && context.offsetMinutes !== null) {
      sentByOffset[context.offsetMinutes.toString()] = true;
    }
    const startReminderSentAt =
      context.stage === "start" ? new Date() : toTimestamp(data.startReminderSentAt);

    const nextReminder = resolveNextReminderState({
      scheduledAt,
      reminderOffsetsMinutes: reminderOffsets,
      notifyAtStart: toBool(data.notifyAtStart) ?? true,
      sentByOffset,
      startReminderSentAt: startReminderSentAt ?? null,
      now: context.now,
    });

    const updates: Record<string, unknown> = {
      reminderClaim: admin.firestore.FieldValue.delete(),
      lastReminderFailureAt: admin.firestore.FieldValue.delete(),
      lastReminderFailureCode: admin.firestore.FieldValue.delete(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    if (context.stage === "before" && context.offsetMinutes !== null) {
      updates[
        `reminderSentAtByOffsetMinutes.${context.offsetMinutes.toString()}`
      ] = admin.firestore.FieldValue.serverTimestamp();
    }

    if (context.stage === "start") {
      updates.startReminderSentAt = admin.firestore.FieldValue.serverTimestamp();
    }

    if (nextReminder) {
      updates.nextReminderAt = admin.firestore.Timestamp.fromDate(nextReminder.at);
      updates.nextReminderStage = nextReminder.stage;
      if (nextReminder.offsetMinutes !== null) {
        updates.nextReminderOffsetMinutes = nextReminder.offsetMinutes;
      } else {
        updates.nextReminderOffsetMinutes = admin.firestore.FieldValue.delete();
      }
    } else {
      updates.nextReminderAt = admin.firestore.FieldValue.delete();
      updates.nextReminderStage = admin.firestore.FieldValue.delete();
      updates.nextReminderOffsetMinutes = admin.firestore.FieldValue.delete();
    }

    transaction.update(reservationRef, updates);
  });
}

async function finalizeReservationReminderFailure(params: {
  firestore: admin.firestore.Firestore;
  context: ReminderCompletionContext;
  errorCode: string;
}): Promise<void> {
  const { firestore, context, errorCode } = params;
  const reservationRef = firestore.doc(`reservations/${context.reservationId}`);

  await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(reservationRef);
    if (!snapshot.exists) {
      return;
    }
    const data = toRecord(snapshot.data()) ?? {};
    const claim = toRecord(data.reminderClaim);
    if (!claim || toNonEmptyString(claim.claimId) !== context.claimId) {
      return;
    }

    const updates: Record<string, unknown> = {
      reminderClaim: admin.firestore.FieldValue.delete(),
      lastReminderFailureAt: admin.firestore.FieldValue.serverTimestamp(),
      lastReminderFailureCode: errorCode,
      nextReminderAt: admin.firestore.Timestamp.fromDate(
        new Date(
          context.now.getTime() + REMINDER_RETRY_BACKOFF_MINUTES * 60 * 1000,
        ),
      ),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    transaction.update(reservationRef, updates);
  });
}

function getLocalDateParts(
  date: Date,
  timeZone: string,
): {
  year: number;
  month: number;
  day: number;
  hour: number;
  minute: number;
  second: number;
} {
  const formatter = new Intl.DateTimeFormat("en-CA", {
    timeZone,
    hour12: false,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
  });
  const parts = formatter.formatToParts(date);
  const values = parts.reduce<Record<string, number>>((acc, part) => {
    if (part.type === "literal") {
      return acc;
    }
    acc[part.type] = Number.parseInt(part.value, 10);
    return acc;
  }, {});

  return {
    year: values.year ?? date.getUTCFullYear(),
    month: values.month ?? date.getUTCMonth() + 1,
    day: values.day ?? date.getUTCDate(),
    hour: values.hour ?? date.getUTCHours(),
    minute: values.minute ?? date.getUTCMinutes(),
    second: values.second ?? date.getUTCSeconds(),
  };
}

function buildScheduledDayKey(date: Date, timeZone: string): string {
  const parts = getLocalDateParts(date, timeZone);
  const year = parts.year.toString().padStart(4, "0");
  const month = parts.month.toString().padStart(2, "0");
  const day = parts.day.toString().padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function buildScheduledMinutesLocal(date: Date, timeZone: string): number {
  const parts = getLocalDateParts(date, timeZone);
  return parts.hour * 60 + parts.minute;
}

function normalizeReservationStatus(value: unknown): string {
  const normalized = toNonEmptyString(value)?.toLowerCase() ?? "";
  return normalized;
}

function toReminderStage(value: unknown): ReminderStage | null {
  const normalized = toNonEmptyString(value)?.toLowerCase();
  if (normalized === "before" || normalized === "start") {
    return normalized;
  }
  return null;
}

function parseRequiredString(rawData: unknown, field: string): string {
  const data = toRecord(rawData);
  const value = data ? toNonEmptyString(data[field]) : null;
  if (!value) {
    throw new HttpsError("invalid-argument", `${field} inválido.`);
  }
  return value;
}

function parseOptionalString(rawData: unknown, field: string): string | null {
  const data = toRecord(rawData);
  if (!data) {
    return null;
  }
  return toNonEmptyString(data[field]);
}

function parseOptionalBool(rawData: unknown, field: string): boolean | null {
  const data = toRecord(rawData);
  if (!data) {
    return null;
  }
  return toBool(data[field]);
}

function toRecord(value: unknown): Record<string, unknown> | null {
  if (!value || typeof value !== "object") {
    return null;
  }
  return value as Record<string, unknown>;
}

function toNonEmptyString(value: unknown): string | null {
  if (typeof value !== "string") {
    return null;
  }
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}

function toNumber(value: unknown): number | null {
  if (typeof value === "number" && Number.isFinite(value)) {
    return value;
  }
  if (typeof value === "string") {
    const parsed = Number.parseFloat(value);
    if (!Number.isNaN(parsed) && Number.isFinite(parsed)) {
      return parsed;
    }
  }
  return null;
}

function toBool(value: unknown): boolean | null {
  if (typeof value === "boolean") {
    return value;
  }
  return null;
}

function toTimestamp(
  value: unknown,
): admin.firestore.Timestamp | null {
  if (value instanceof admin.firestore.Timestamp) {
    return value;
  }
  if (value instanceof Date) {
    return admin.firestore.Timestamp.fromDate(value);
  }
  return null;
}

function extractErrorCode(error: unknown): string {
  const code = (error as { code?: unknown } | null)?.code;
  if (typeof code === "string" && code.trim().length > 0) {
    return code;
  }
  const message = (error as { message?: unknown } | null)?.message;
  if (typeof message === "string" && message.trim().length > 0) {
    return message;
  }
  return "unknown";
}
