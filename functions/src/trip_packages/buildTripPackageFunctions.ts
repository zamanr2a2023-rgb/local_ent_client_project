import * as admin from "firebase-admin";
import { createHash } from "node:crypto";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import {
  assertManagerPermission,
} from "../shared/auth/managerPermissionClaims";
import {
  resolveCallerRole,
  requireAuthenticatedUid,
  type RbacRole,
} from "../shared/auth/rbacRoleResolver";
import { dispatchNotificationToTargets } from "../shared/notifications/fcmFanout";
import { CALLABLE_RUNTIME_OPTIONS } from "../shared/constants";
import {
  addDaysToLocalDayKey,
  buildLocalDayKey,
  parseLocalDayKey,
  resolveLocalDateTime,
} from "./tripPackageTime";

const OPERATION_CURRENCY_CODE = "EUR";
const TRIP_PACKAGE_HORIZON_DAYS = 90;
const JOB_BATCH_LIMIT = 50;
const STATUS_SCHEDULED = "scheduled";
const STATUS_CANCELLED = "cancelled";
const STATUS_COMPLETED = "completed";
const MEETING_POINT_PENDING = "pending";
const MEETING_POINT_PUBLISHED = "published";
const MEETING_POINT_FIXED = "fixed";
const BOOKING_STATUS_CONFIRMED = "confirmed";
const BOOKING_STATUS_CANCELLED = "cancelled";
const BOOKING_STATUS_COMPLETED = "completed";
const REFUND_STATUS_NONE = "none";
const REFUND_STATUS_FULL = "full";

type MoneyPayload = {
  amountMinor: number;
  currency: string;
};

type TripPackageSlotDefinition = {
  slotId: string;
  label: string;
  startMinutesLocal: number;
  endMinutesLocal: number;
};

type TripPackageMeetingPoint = {
  label: string;
  location?: {
    latitude: number;
    longitude: number;
    address: string;
  };
};

type TripPackageTemplateDocument = {
  id: string;
  name: string;
  photoUrl: string;
  destinationLabel: string;
  description: string;
  experience: string;
  activities: string;
  includesText: string;
  excludesText: string;
  recommendationsText: string;
  bookingAdvice: string;
  timeZone: string;
  operatingWeekdays: string[];
  slotDefinitions: TripPackageSlotDefinition[];
  pricePerSeat: MoneyPayload;
  defaultSeatsTotal: number;
  defaultMinimumConfirmedSeats: number;
  minimumConfirmedSeatsDeadlineOffsetMinutes: number;
  defaultReminderOffsetMinutes: number;
  meetingPointMode: string;
  fixedMeetingPoint: TripPackageMeetingPoint | null;
  isActive: boolean;
  snapshotVersion: number;
  archivedAt: admin.firestore.Timestamp | null;
  createdAt?: admin.firestore.Timestamp | null;
  updatedAt?: admin.firestore.Timestamp | null;
};

type TripPackageDepartureDocument = {
  packageId: string;
  templateSnapshotVersion: number;
  templateSnapshot: Record<string, unknown>;
  timeZone: string;
  localDayKey: string;
  slotId: string;
  slotLabel: string;
  startsAt: admin.firestore.Timestamp;
  endsAt: admin.firestore.Timestamp;
  bookingClosesAt: admin.firestore.Timestamp;
  minimumConfirmedSeatsDeadlineAt: admin.firestore.Timestamp;
  reminderAt: admin.firestore.Timestamp;
  status: string;
  seatsTotal: number;
  seatsBooked: number;
  seatsRemaining: number;
  minimumConfirmedSeats: number;
  meetingPointStatus: string;
  meetingPoint?: TripPackageMeetingPoint | null;
  cancellation?: Record<string, unknown> | null;
  serviceRunId?: string | null;
  reminderSentAt?: admin.firestore.Timestamp | null;
  minimumEvaluationProcessedAt?: admin.firestore.Timestamp | null;
  cancellationProcessedAt?: admin.firestore.Timestamp | null;
  completedAt?: admin.firestore.Timestamp | null;
  createdAt?: admin.firestore.Timestamp | null;
  updatedAt?: admin.firestore.Timestamp | null;
};

type TripPackageBookingDocument = {
  clientId: string;
  packageId: string;
  departureId: string;
  packageSnapshot: Record<string, unknown>;
  departureSnapshot: Record<string, unknown>;
  seatCount: number;
  pricePerSeat: MoneyPayload;
  status: string;
  refundStatus: string;
  chargedAmount: MoneyPayload;
  refundedAmount: MoneyPayload;
  cancellation?: Record<string, unknown> | null;
  createdAt?: admin.firestore.Timestamp | null;
  updatedAt?: admin.firestore.Timestamp | null;
};

type TripPackageBookingOperationDocument = {
  clientId: string;
  requestHash: string;
  status: "pending" | "succeeded" | "failed";
  bookingId: string;
  errorCode?: string | null;
  createdAt?: admin.firestore.Timestamp | null;
  updatedAt?: admin.firestore.Timestamp | null;
};

type BalanceDocument = {
  balance: MoneyPayload;
  debtLimit: MoneyPayload;
};

type TripPackageFunctions = {
  saveTripPackageTemplate: ReturnType<typeof onCall>;
  archiveTripPackageTemplate: ReturnType<typeof onCall>;
  deleteTripPackageTemplate: ReturnType<typeof onCall>;
  publishTripPackageDepartureMeetingPoint: ReturnType<typeof onCall>;
  cancelTripPackageDeparture: ReturnType<typeof onCall>;
  confirmTripPackageBooking: ReturnType<typeof onCall>;
  cancelTripPackageBooking: ReturnType<typeof onCall>;
  materializeTripPackageDeparturesJob: () => Promise<void>;
  sendTripPackageRemindersJob: () => Promise<void>;
  evaluateTripPackageMinimumsJob: () => Promise<void>;
  completeTripPackageDeparturesJob: () => Promise<void>;
};

export function buildTripPackageFunctions(params: {
  firestore: admin.firestore.Firestore;
  messaging: admin.messaging.Messaging;
}): TripPackageFunctions {
  const { firestore, messaging } = params;

  const saveTripPackageTemplate = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertTripPackageManagerAccess({
        role: callerRole,
        authToken: request.auth?.token ?? null,
        context: "saveTripPackageTemplate",
      });

      const payload = parseTemplateWriteInput(request.data);
      const now = new Date();
      const templateId =
        payload.id ?? firestore.collection("tripPackages").doc().id;
      const templateRef = firestore.doc(`tripPackages/${templateId}`);
      const templateSnapshot = await templateRef.get();
      const existingTemplate = templateSnapshot.exists ?
        parseTemplateDocument(templateId, templateSnapshot.data()) :
        null;
      const snapshotVersion = existingTemplate == null ?
        1 :
        existingTemplate.snapshotVersion + 1;
      const timestampNow = admin.firestore.Timestamp.fromDate(now);

      const document: TripPackageTemplateDocument = {
        id: templateId,
        name: payload.name,
        photoUrl: payload.photoUrl,
        destinationLabel: payload.destinationLabel,
        description: payload.description,
        experience: payload.experience,
        activities: payload.activities,
        includesText: payload.includesText,
        excludesText: payload.excludesText,
        recommendationsText: payload.recommendationsText,
        bookingAdvice: payload.bookingAdvice,
        timeZone: payload.timeZone,
        operatingWeekdays: payload.operatingWeekdays,
        slotDefinitions: payload.slotDefinitions,
        pricePerSeat: payload.pricePerSeat,
        defaultSeatsTotal: payload.defaultSeatsTotal,
        defaultMinimumConfirmedSeats: payload.defaultMinimumConfirmedSeats,
        minimumConfirmedSeatsDeadlineOffsetMinutes:
          payload.minimumConfirmedSeatsDeadlineOffsetMinutes,
        defaultReminderOffsetMinutes: payload.defaultReminderOffsetMinutes,
        meetingPointMode: payload.meetingPointMode,
        fixedMeetingPoint: payload.fixedMeetingPoint,
        isActive: payload.isActive,
        snapshotVersion,
        archivedAt: existingTemplate?.archivedAt ?? null,
        createdAt: existingTemplate?.createdAt ?? timestampNow,
        updatedAt: timestampNow,
      };

      await templateRef.set(document, { merge: true });
      await reconcileTemplateDepartures({
        firestore,
        template: document,
        now,
      });

      logger.info("Trip package template saved.", {
        templateId,
        snapshotVersion,
        isActive: document.isActive,
      });

      return { packageId: templateId };
    },
  );

  const archiveTripPackageTemplate = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertTripPackageManagerAccess({
        role: callerRole,
        authToken: request.auth?.token ?? null,
        context: "archiveTripPackageTemplate",
      });

      const payload = asRecord(request.data);
      const templateId = requireNonEmptyString(payload.packageId, "packageId");
      const templateRef = firestore.doc(`tripPackages/${templateId}`);
      const snapshot = await templateRef.get();
      if (!snapshot.exists) {
        throw new HttpsError("not-found", "Pacote não encontrado.");
      }
      const template = parseTemplateDocument(templateId, snapshot.data());
      const now = new Date();
      const archivedAt = admin.firestore.Timestamp.fromDate(now);
      await templateRef.set(
        {
          isActive: false,
          archivedAt,
          updatedAt: archivedAt,
        },
        { merge: true },
      );
      await reconcileTemplateDepartures({
        firestore,
        template: {
          ...template,
          isActive: false,
          archivedAt,
          updatedAt: archivedAt,
        },
        now,
      });
      return { archived: true };
    },
  );

  const deleteTripPackageTemplate = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertTripPackageManagerAccess({
        role: callerRole,
        authToken: request.auth?.token ?? null,
        context: "deleteTripPackageTemplate",
      });

      const payload = asRecord(request.data);
      const templateId = requireNonEmptyString(payload.packageId, "packageId");
      const requesterId = requireAuthenticatedUid(request.auth);
      const templateRef = firestore.doc(`tripPackages/${templateId}`);
      const templateSnapshot = await templateRef.get();
      if (!templateSnapshot.exists) {
        throw new HttpsError("not-found", "Pacote não encontrado.");
      }

      const nowTimestamp = admin.firestore.Timestamp.fromDate(new Date());
      const futureDeparturesSnapshot = await firestore
        .collection("tripPackageDepartures")
        .where("packageId", "==", templateId)
        .where("startsAt", ">=", nowTimestamp)
        .get();

      let cancelledDeparturesCount = 0;
      let refundedBookingsCount = 0;

      for (const departureDoc of futureDeparturesSnapshot.docs) {
        const departure = parseDepartureDocument(
          departureDoc.id,
          departureDoc.data(),
        );
        if (departure.status !== STATUS_SCHEDULED) {
          continue;
        }
        const result = await cancelDepartureAndRefundBookings({
          firestore,
          messaging,
          departureId: departure.id,
          reasonCode: "package_deleted",
          cancelledBy: requesterId,
        });
        if (result.departureCancelled) {
          cancelledDeparturesCount += 1;
        }
        refundedBookingsCount += result.refundedBookingsCount;
      }

      await templateRef.delete();
      logger.info("Trip package template deleted with preserved history.", {
        packageId: templateId,
        cancelledDeparturesCount,
        refundedBookingsCount,
      });
      return {
        deleted: true,
        cancelledDeparturesCount,
        refundedBookingsCount,
      };
    },
  );

  const publishTripPackageDepartureMeetingPoint = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertTripPackageManagerAccess({
        role: callerRole,
        authToken: request.auth?.token ?? null,
        context: "publishTripPackageDepartureMeetingPoint",
      });

      const payload = asRecord(request.data);
      const departureId = requireNonEmptyString(
        payload.departureId,
        "departureId",
      );
      const label = requireNonEmptyString(payload.label, "label");
      const location = parseOptionalMeetingPointLocation(
        payload.latitude,
        payload.longitude,
        payload.label,
      );
      const nowTimestamp = admin.firestore.Timestamp.fromDate(new Date());
      await firestore.doc(`tripPackageDepartures/${departureId}`).set(
        {
          meetingPointStatus: MEETING_POINT_PUBLISHED,
          meetingPoint: {
            label,
            ...(location == null ? {} : { location }),
          },
          updatedAt: nowTimestamp,
        },
        { merge: true },
      );
      return { published: true };
    },
  );

  const cancelTripPackageDeparture = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertTripPackageManagerAccess({
        role: callerRole,
        authToken: request.auth?.token ?? null,
        context: "cancelTripPackageDeparture",
      });
      const departureId = requireNonEmptyString(
        asRecord(request.data).departureId,
        "departureId",
      );
      const requesterId = requireAuthenticatedUid(request.auth);
      await cancelDepartureAndRefundBookings({
        firestore,
        messaging,
        departureId,
        reasonCode: "manager_manual",
        cancelledBy: requesterId,
      });
      return { cancelled: true };
    },
  );

  const confirmTripPackageBooking = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      if (callerRole !== "client") {
        throw new HttpsError("permission-denied", "Permissões insuficientes.");
      }

      const clientId = requireAuthenticatedUid(request.auth);
      const payload = parseBookingRequest(request.data);
      const operationId = buildBookingOperationId(
        clientId,
        payload.idempotencyKey,
      );
      const requestHash = buildBookingRequestHash(payload);
      const operationRef = firestore.doc(
        `tripPackageBookingOperations/${operationId}`,
      );
      const bookingRef = firestore.doc(`tripPackageBookings/${operationId}`);
      const departureRef = firestore.doc(
        `tripPackageDepartures/${payload.departureId}`,
      );
      const balanceRef = firestore.doc(`balances/${clientId}`);
      const ledgerRef = firestore.doc(
        `balance_adjustments/${buildTripPackageChargeLedgerId(operationId)}`,
      );
      const now = new Date();
      const nowTimestamp = admin.firestore.Timestamp.fromDate(now);

      try {
        const result = await firestore.runTransaction(async (transaction) => {
          const [
            operationSnapshot,
            departureSnapshot,
            balanceSnapshot,
            ledgerSnapshot,
          ] = await Promise.all([
            transaction.get(operationRef),
            transaction.get(departureRef),
            transaction.get(balanceRef),
            transaction.get(ledgerRef),
          ]);

          if (operationSnapshot.exists) {
            const existingOperation = parseBookingOperationDocument(
              operationSnapshot.id,
              operationSnapshot.data(),
            );
            if (existingOperation.requestHash !== requestHash) {
              throw new HttpsError(
                "already-exists",
                "A chave de idempotência já foi usada noutro pedido.",
              );
            }
            if (existingOperation.status === "succeeded") {
              return { bookingId: existingOperation.bookingId };
            }
            throw new HttpsError(
              "failed-precondition",
              "O pedido anterior falhou e deve ser repetido com nova chave.",
            );
          }

          if (!departureSnapshot.exists) {
            throw new HttpsError("not-found", "Saída não encontrada.");
          }
          const departure = parseDepartureDocument(
            departureSnapshot.id,
            departureSnapshot.data(),
          );
          validateDepartureForBooking({
            departure,
            packageId: payload.packageId,
            requestedSeatCount: payload.seatCount,
            now,
          });

          const balance = parseBalanceDocument(balanceSnapshot.data());
          const chargedAmountMinor =
            parseMoneyPayload(
              departure.templateSnapshot.pricePerSeat,
              "templateSnapshot.pricePerSeat",
            ).amountMinor * payload.seatCount;
          assertBalanceLimit({
            balance,
            debitAmountMinor: chargedAmountMinor,
          });

          const updatedBalanceMinor =
            balance.balance.amountMinor - chargedAmountMinor;
          const updatedSeatsBooked = departure.seatsBooked + payload.seatCount;
          const updatedSeatsRemaining = departure.seatsRemaining - payload.seatCount;
          const chargedAmount = buildMoneyPayload(chargedAmountMinor);
          const bookingDocument = buildBookingDocument({
            clientId,
            packageId: payload.packageId,
            departure,
            seatCount: payload.seatCount,
            chargedAmount,
            nowTimestamp,
          });

          transaction.set(operationRef, {
            clientId,
            requestHash,
            status: "succeeded",
            bookingId: operationId,
            createdAt: nowTimestamp,
            updatedAt: nowTimestamp,
          } satisfies TripPackageBookingOperationDocument);
          transaction.set(bookingRef, bookingDocument);
          transaction.set(
            departureRef,
            {
              seatsBooked: updatedSeatsBooked,
              seatsRemaining: updatedSeatsRemaining,
              updatedAt: nowTimestamp,
            },
            { merge: true },
          );
          transaction.set(
            balanceRef,
            {
              balance: buildMoneyPayload(updatedBalanceMinor),
              debtLimit: balance.debtLimit,
              updatedAt: nowTimestamp,
            },
            { merge: true },
          );
          if (!ledgerSnapshot.exists) {
            transaction.set(ledgerRef, {
              clientId,
              delta: buildMoneyPayload(-chargedAmountMinor),
              createdAt: nowTimestamp,
              reason: "trip_package_booking_charge",
              packageId: payload.packageId,
              departureId: payload.departureId,
              bookingId: operationId,
            });
          }

          return { bookingId: operationId };
        });

        return result;
      } catch (error) {
        await markBookingOperationFailure({
          operationRef,
          clientId,
          requestHash,
          bookingId: operationId,
          error,
          nowTimestamp,
        });
        throw error;
      }
    },
  );

  const cancelTripPackageBooking = onCall(
    CALLABLE_RUNTIME_OPTIONS,
    async (request) => {
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      const callerId = requireAuthenticatedUid(request.auth);
      const bookingId = requireNonEmptyString(
        asRecord(request.data).bookingId,
        "bookingId",
      );
      const bookingRef = firestore.doc(`tripPackageBookings/${bookingId}`);
      const bookingSnapshot = await bookingRef.get();
      if (!bookingSnapshot.exists) {
        throw new HttpsError("not-found", "Reserva não encontrada.");
      }
      const booking = parseBookingDocument(bookingId, bookingSnapshot.data());
      if (callerRole !== "admin" && callerRole !== "manager" &&
          booking.clientId !== callerId) {
        throw new HttpsError("permission-denied", "Permissões insuficientes.");
      }
      if (callerRole === "manager") {
        assertManagerPermission({
          role: callerRole,
          authToken: request.auth?.token ?? null,
          permission: "tp",
          context: "cancelTripPackageBooking",
        });
      }

      await cancelBookingAndRefund({
        firestore,
        bookingId,
        reasonCode: callerRole === "client" ? "client_self_cancel" : "ops_manual",
        cancelledBy: callerId,
        requireClientCutoff: callerRole === "client",
      });
      return { cancelled: true };
    },
  );

  async function materializeTripPackageDeparturesJob(): Promise<void> {
    const snapshot = await firestore
      .collection("tripPackages")
      .where("isActive", "==", true)
      .where("archivedAt", "==", null)
      .limit(JOB_BATCH_LIMIT)
      .get();
    if (snapshot.empty) {
      logger.info("Trip package materialization skipped without templates.");
      return;
    }

    const now = new Date();
    for (const doc of snapshot.docs) {
      const template = parseTemplateDocument(doc.id, doc.data());
      await reconcileTemplateDepartures({
        firestore,
        template,
        now,
      });
    }
  }

  async function sendTripPackageRemindersJob(): Promise<void> {
    const nowTimestamp = admin.firestore.Timestamp.fromDate(new Date());
    const snapshot = await firestore
      .collection("tripPackageDepartures")
      .where("status", "==", STATUS_SCHEDULED)
      .where("reminderSentAt", "==", null)
      .where("reminderAt", "<=", nowTimestamp)
      .limit(JOB_BATCH_LIMIT)
      .get();
    if (snapshot.empty) {
      return;
    }

    for (const doc of snapshot.docs) {
      const departure = parseDepartureDocument(doc.id, doc.data());
      if (departure.status !== STATUS_SCHEDULED) {
        continue;
      }
      const bookingsSnapshot = await firestore
        .collection("tripPackageBookings")
        .where("departureId", "==", departure.id)
        .where("status", "==", BOOKING_STATUS_CONFIRMED)
        .get();
      await Promise.all(
        bookingsSnapshot.docs.map(async (bookingDoc) => {
          const booking = parseBookingDocument(bookingDoc.id, bookingDoc.data());
          await sendNotificationToUsers({
            userIds: [booking.clientId],
            title: "Lembrete da sua saída",
            body:
              `A sua saída para ${booking.packageSnapshot.name} ` +
              `começa às ${formatLocalHour(departure.startsAt.toDate(), departure.timeZone)}.`,
            data: {
              type: "client.package_departure_reminder",
              packageId: booking.packageId,
              departureId: booking.departureId,
              bookingId: bookingDoc.id,
            },
            context: "trip_package.reminder",
          });
        }),
      );
      await doc.ref.set(
        { reminderSentAt: nowTimestamp, updatedAt: nowTimestamp },
        { merge: true },
      );
    }
  }

  async function evaluateTripPackageMinimumsJob(): Promise<void> {
    const nowTimestamp = admin.firestore.Timestamp.fromDate(new Date());
    const snapshot = await firestore
      .collection("tripPackageDepartures")
      .where("status", "==", STATUS_SCHEDULED)
      .where("minimumEvaluationProcessedAt", "==", null)
      .where("minimumConfirmedSeatsDeadlineAt", "<=", nowTimestamp)
      .limit(JOB_BATCH_LIMIT)
      .get();
    if (snapshot.empty) {
      return;
    }

    for (const doc of snapshot.docs) {
      const departure = parseDepartureDocument(doc.id, doc.data());
      if (departure.seatsBooked < departure.minimumConfirmedSeats) {
        await cancelDepartureAndRefundBookings({
          firestore,
          messaging,
          departureId: departure.id,
          reasonCode: "minimum_not_met",
          cancelledBy: "system",
        });
        continue;
      }
      await doc.ref.set(
        {
          minimumEvaluationProcessedAt: nowTimestamp,
          updatedAt: nowTimestamp,
        },
        { merge: true },
      );
    }
  }

  async function completeTripPackageDeparturesJob(): Promise<void> {
    const nowTimestamp = admin.firestore.Timestamp.fromDate(new Date());
    const snapshot = await firestore
      .collection("tripPackageDepartures")
      .where("status", "==", STATUS_SCHEDULED)
      .where("completedAt", "==", null)
      .where("endsAt", "<=", nowTimestamp)
      .limit(JOB_BATCH_LIMIT)
      .get();
    if (snapshot.empty) {
      return;
    }

    for (const doc of snapshot.docs) {
      const bookingsSnapshot = await firestore
        .collection("tripPackageBookings")
        .where("departureId", "==", doc.id)
        .where("status", "==", BOOKING_STATUS_CONFIRMED)
        .get();
      const batch = firestore.batch();
      batch.set(
        doc.ref,
        {
          status: STATUS_COMPLETED,
          completedAt: nowTimestamp,
          updatedAt: nowTimestamp,
        },
        { merge: true },
      );
      for (const bookingDoc of bookingsSnapshot.docs) {
        batch.set(
          bookingDoc.ref,
          {
            status: BOOKING_STATUS_COMPLETED,
            updatedAt: nowTimestamp,
          },
          { merge: true },
        );
      }
      await batch.commit();
    }
  }

  async function reconcileTemplateDepartures(params: {
    firestore: admin.firestore.Firestore;
    template: TripPackageTemplateDocument;
    now: Date;
  }): Promise<void> {
    const { firestore: db, template, now } = params;
    const desiredDepartures = buildDesiredDepartureMap({
      template,
      now,
    });
    const existingSnapshot = await db
      .collection("tripPackageDepartures")
      .where("packageId", "==", template.id)
      .get();
    const existingDocs = new Map(existingSnapshot.docs.map((doc) => [doc.id, doc]));
    const batch = db.batch();

    for (const [departureId, departure] of desiredDepartures.entries()) {
      const existingDoc = existingDocs.get(departureId);
      if (!existingDoc) {
        batch.set(db.doc(`tripPackageDepartures/${departureId}`), departure);
        continue;
      }

      const existingDeparture = parseDepartureDocument(
        existingDoc.id,
        existingDoc.data(),
      );
      const hasBookings = await departureHasBookings({
        firestore: db,
        departureId,
      });
      if (hasBookings) {
        continue;
      }

      batch.set(existingDoc.ref, {
        ...departure,
        seatsBooked: existingDeparture.seatsBooked,
        seatsRemaining: existingDeparture.seatsRemaining,
        createdAt: existingDeparture.createdAt ?? departure.createdAt,
      }, { merge: false });
    }

    for (const existingDoc of existingSnapshot.docs) {
      if (desiredDepartures.has(existingDoc.id)) {
        continue;
      }
      const existingDeparture = parseDepartureDocument(
        existingDoc.id,
        existingDoc.data(),
      );
      const hasBookings = await departureHasBookings({
        firestore: db,
        departureId: existingDoc.id,
      });
      if (hasBookings || existingDeparture.startsAt.toDate() <= now) {
        continue;
      }
      batch.delete(existingDoc.ref);
    }

    await batch.commit();
  }

  async function cancelDepartureAndRefundBookings(params: {
    firestore: admin.firestore.Firestore;
    messaging: admin.messaging.Messaging;
    departureId: string;
    reasonCode: string;
    cancelledBy: string;
  }): Promise<{
    departureCancelled: boolean;
    refundedBookingsCount: number;
  }> {
    const { departureId, reasonCode, cancelledBy } = params;
    const departureRef = firestore.doc(`tripPackageDepartures/${departureId}`);
    const now = new Date();
    const nowTimestamp = admin.firestore.Timestamp.fromDate(now);
    let departureCancelled = false;
    const notificationTargets: Array<{
      clientId: string;
      bookingId: string;
      packageId: string;
      packageName: string;
    }> = [];

    await firestore.runTransaction(async (transaction) => {
      const departureSnapshot = await transaction.get(departureRef);
      if (!departureSnapshot.exists) {
        throw new HttpsError("not-found", "Saída não encontrada.");
      }
      const departure = parseDepartureDocument(
        departureSnapshot.id,
        departureSnapshot.data(),
      );
      if (departure.cancellationProcessedAt != null) {
        return;
      }

      const bookingsQuery = firestore
        .collection("tripPackageBookings")
        .where("departureId", "==", departureId)
        .where("status", "==", BOOKING_STATUS_CONFIRMED);
      const bookingsSnapshot = await transaction.get(bookingsQuery);
      let cancelledSeatCount = 0;

      for (const bookingDoc of bookingsSnapshot.docs) {
        const booking = parseBookingDocument(bookingDoc.id, bookingDoc.data());
        const refundLedgerId = buildTripPackageRefundLedgerId(bookingDoc.id);
        const refundLedgerRef = firestore.doc(
          `balance_adjustments/${refundLedgerId}`,
        );
        const balanceRef = firestore.doc(`balances/${booking.clientId}`);
        const [balanceSnapshot, refundLedgerSnapshot] = await Promise.all([
          transaction.get(balanceRef),
          transaction.get(refundLedgerRef),
        ]);
        if (!refundLedgerSnapshot.exists) {
          const balance = parseBalanceDocument(balanceSnapshot.data());
          transaction.set(
            balanceRef,
            {
              balance: buildMoneyPayload(
                balance.balance.amountMinor + booking.chargedAmount.amountMinor,
              ),
              debtLimit: balance.debtLimit,
              updatedAt: nowTimestamp,
            },
            { merge: true },
          );
          transaction.set(refundLedgerRef, {
            clientId: booking.clientId,
            delta: booking.chargedAmount,
            createdAt: nowTimestamp,
            reason: "trip_package_booking_refund_full",
            packageId: booking.packageId,
            departureId: booking.departureId,
            bookingId: bookingDoc.id,
          });
        }

        cancelledSeatCount += booking.seatCount;
        transaction.set(
          bookingDoc.ref,
          {
            status: BOOKING_STATUS_CANCELLED,
            refundStatus: REFUND_STATUS_FULL,
            refundedAmount: booking.chargedAmount,
            cancellation: {
              reasonCode,
              cancelledBy,
              cancelledAt: nowTimestamp,
            },
            updatedAt: nowTimestamp,
          },
          { merge: true },
        );
        notificationTargets.push({
          clientId: booking.clientId,
          bookingId: bookingDoc.id,
          packageId: booking.packageId,
          packageName: readString(booking.packageSnapshot.name),
        });
      }

      const updatedSeatsBooked = Math.max(0, departure.seatsBooked - cancelledSeatCount);
      transaction.set(
        departureRef,
        {
          status: STATUS_CANCELLED,
          seatsBooked: updatedSeatsBooked,
          seatsRemaining: Math.max(0, departure.seatsTotal - updatedSeatsBooked),
          cancellation: {
            reasonCode,
            cancelledBy,
            cancelledAt: nowTimestamp,
          },
          minimumEvaluationProcessedAt: nowTimestamp,
          cancellationProcessedAt: nowTimestamp,
          updatedAt: nowTimestamp,
        },
        { merge: true },
      );
      departureCancelled = true;
    });

    await Promise.all(
      notificationTargets.map((target) =>
        sendNotificationToUsers({
          userIds: [target.clientId],
          title: "Saída cancelada",
          body:
            `A saída do pacote ${target.packageName} foi cancelada ` +
            "e o reembolso foi processado.",
          data: {
            type: "client.package_departure_cancelled",
            packageId: target.packageId,
            departureId,
            bookingId: target.bookingId,
            reasonCode,
          },
          context: "trip_package.cancellation",
        }),
      ),
    );
    return {
      departureCancelled,
      refundedBookingsCount: notificationTargets.length,
    };
  }

  async function cancelBookingAndRefund(params: {
    firestore: admin.firestore.Firestore;
    bookingId: string;
    reasonCode: string;
    cancelledBy: string;
    requireClientCutoff: boolean;
  }): Promise<void> {
    const { bookingId, reasonCode, cancelledBy, requireClientCutoff } = params;
    const bookingRef = firestore.doc(`tripPackageBookings/${bookingId}`);
    const now = new Date();
    const nowTimestamp = admin.firestore.Timestamp.fromDate(now);

    await firestore.runTransaction(async (transaction) => {
      const bookingSnapshot = await transaction.get(bookingRef);
      if (!bookingSnapshot.exists) {
        throw new HttpsError("not-found", "Reserva não encontrada.");
      }
      const booking = parseBookingDocument(bookingSnapshot.id, bookingSnapshot.data());
      const minimumConfirmedSeatsDeadlineAt = requireTimestamp(
        booking.departureSnapshot.minimumConfirmedSeatsDeadlineAt,
        "departureSnapshot.minimumConfirmedSeatsDeadlineAt",
      );
      if (booking.status === BOOKING_STATUS_COMPLETED) {
        throw new HttpsError(
          "failed-precondition",
          "A reserva já foi concluída.",
        );
      }
      if (requireClientCutoff &&
          minimumConfirmedSeatsDeadlineAt.toDate() <= now) {
        throw new HttpsError(
          "failed-precondition",
          "Já não é possível cancelar esta reserva.",
        );
      }

      const refundLedgerId = buildTripPackageRefundLedgerId(bookingId);
      const refundLedgerRef = firestore.doc(`balance_adjustments/${refundLedgerId}`);
      const departureRef = firestore.doc(`tripPackageDepartures/${booking.departureId}`);
      const balanceRef = firestore.doc(`balances/${booking.clientId}`);
      const [refundLedgerSnapshot, departureSnapshot, balanceSnapshot] =
        await Promise.all([
          transaction.get(refundLedgerRef),
          transaction.get(departureRef),
          transaction.get(balanceRef),
        ]);
      const departure = departureSnapshot.exists ?
        parseDepartureDocument(departureSnapshot.id, departureSnapshot.data()) :
        null;
      if (refundLedgerSnapshot.exists) {
        return;
      }
      const balance = parseBalanceDocument(balanceSnapshot.data());
      transaction.set(
        balanceRef,
        {
          balance: buildMoneyPayload(
            balance.balance.amountMinor + booking.chargedAmount.amountMinor,
          ),
          debtLimit: balance.debtLimit,
          updatedAt: nowTimestamp,
        },
        { merge: true },
      );
      transaction.set(refundLedgerRef, {
        clientId: booking.clientId,
        delta: booking.chargedAmount,
        createdAt: nowTimestamp,
        reason: "trip_package_booking_refund_full",
        packageId: booking.packageId,
        departureId: booking.departureId,
        bookingId,
      });
      transaction.set(
        bookingRef,
        {
          status: BOOKING_STATUS_CANCELLED,
          refundStatus: REFUND_STATUS_FULL,
          refundedAmount: booking.chargedAmount,
          cancellation: {
            reasonCode,
            cancelledBy,
            cancelledAt: nowTimestamp,
          },
          updatedAt: nowTimestamp,
        },
        { merge: true },
      );
      if (departure != null && departure.status === STATUS_SCHEDULED) {
        transaction.set(
          departureRef,
          {
            seatsBooked: Math.max(0, departure.seatsBooked - booking.seatCount),
            seatsRemaining: Math.min(
              departure.seatsTotal,
              departure.seatsRemaining + booking.seatCount,
            ),
            updatedAt: nowTimestamp,
          },
          { merge: true },
        );
      }
    });
  }

  async function sendNotificationToUsers(params: {
    userIds: string[];
    title: string;
    body: string;
    data: Record<string, string>;
    context: string;
  }): Promise<void> {
    const targets = await Promise.all(
      Array.from(new Set(params.userIds)).map(async (userId) => ({
        userId,
        tokens: await fetchUserTokensForUser(userId),
      })),
    );
    const filteredTargets = targets.filter((target) => target.tokens.length > 0);
    if (filteredTargets.length === 0) {
      return;
    }
    await dispatchNotificationToTargets({
      firestore,
      messaging,
      targets: filteredTargets,
      message: {
        notification: {
          title: params.title,
          body: params.body,
        },
        data: params.data,
      },
      context: params.context,
    });
  }

  async function fetchUserTokensForUser(userId: string): Promise<string[]> {
    const snapshot = await firestore
      .collection(`users/${userId}/fcmTokens`)
      .where("enabled", "==", true)
      .get();
    return snapshot.docs
      .map((doc) => doc.data().token)
      .filter((value): value is string => typeof value === "string")
      .map((value) => value.trim())
      .filter((value) => value.length > 0);
  }

  return {
    saveTripPackageTemplate,
    archiveTripPackageTemplate,
    deleteTripPackageTemplate,
    publishTripPackageDepartureMeetingPoint,
    cancelTripPackageDeparture,
    confirmTripPackageBooking,
    cancelTripPackageBooking,
    materializeTripPackageDeparturesJob,
    sendTripPackageRemindersJob,
    evaluateTripPackageMinimumsJob,
    completeTripPackageDeparturesJob,
  };
}

function assertTripPackageManagerAccess(params: {
  role: RbacRole;
  authToken: Record<string, unknown> | null | undefined;
  context: string;
}): void {
  const { role, authToken, context } = params;
  if (role === "admin") {
    return;
  }
  assertManagerPermission({
    role,
    authToken,
    permission: "tp",
    context,
  });
}

function parseTemplateWriteInput(value: unknown): {
  id?: string;
  name: string;
  photoUrl: string;
  destinationLabel: string;
  description: string;
  experience: string;
  activities: string;
  includesText: string;
  excludesText: string;
  recommendationsText: string;
  bookingAdvice: string;
  timeZone: string;
  operatingWeekdays: string[];
  slotDefinitions: TripPackageSlotDefinition[];
  pricePerSeat: MoneyPayload;
  defaultSeatsTotal: number;
  defaultMinimumConfirmedSeats: number;
  minimumConfirmedSeatsDeadlineOffsetMinutes: number;
  defaultReminderOffsetMinutes: number;
  meetingPointMode: string;
  fixedMeetingPoint: TripPackageMeetingPoint | null;
  isActive: boolean;
} {
  const payload = asRecord(value);
  const slotDefinitions = parseSlotDefinitions(payload.slotDefinitions);
  const operatingWeekdays = parseOperatingWeekdays(payload.operatingWeekdays);
  const defaultSeatsTotal = parsePositiveInteger(
    payload.defaultSeatsTotal,
    "defaultSeatsTotal",
  );
  const defaultMinimumConfirmedSeats = parsePositiveInteger(
    payload.defaultMinimumConfirmedSeats,
    "defaultMinimumConfirmedSeats",
  );
  const minimumConfirmedSeatsDeadlineOffsetMinutes = parsePositiveInteger(
    payload.minimumConfirmedSeatsDeadlineOffsetMinutes,
    "minimumConfirmedSeatsDeadlineOffsetMinutes",
  );
  const defaultReminderOffsetMinutes = parsePositiveInteger(
    payload.defaultReminderOffsetMinutes,
    "defaultReminderOffsetMinutes",
  );
  if (defaultMinimumConfirmedSeats > defaultSeatsTotal) {
    throw new HttpsError(
      "invalid-argument",
      "defaultMinimumConfirmedSeats não pode exceder defaultSeatsTotal.",
    );
  }
  if (
    defaultReminderOffsetMinutes >=
    minimumConfirmedSeatsDeadlineOffsetMinutes
  ) {
    throw new HttpsError(
      "invalid-argument",
      "defaultReminderOffsetMinutes deve ser inferior ao cutoff mínimo.",
    );
  }
  const meetingPointMode = parseMeetingPointMode(payload.meetingPointMode);
  const fixedMeetingPoint =
    meetingPointMode === MEETING_POINT_FIXED ?
      parseRequiredMeetingPoint(payload.fixedMeetingPoint) :
      null;

  return {
    id: optionalNonEmptyString(payload.id),
    name: requireNonEmptyString(payload.name, "name"),
    photoUrl: requireNonEmptyString(payload.photoUrl, "photoUrl"),
    destinationLabel: requireNonEmptyString(
      payload.destinationLabel,
      "destinationLabel",
    ),
    description: requireNonEmptyString(payload.description, "description"),
    experience: requireNonEmptyString(payload.experience, "experience"),
    activities: requireNonEmptyString(payload.activities, "activities"),
    includesText: requireNonEmptyString(payload.includesText, "includesText"),
    excludesText: requireNonEmptyString(payload.excludesText, "excludesText"),
    recommendationsText: requireNonEmptyString(
      payload.recommendationsText,
      "recommendationsText",
    ),
    bookingAdvice: requireNonEmptyString(payload.bookingAdvice, "bookingAdvice"),
    timeZone: requireNonEmptyString(payload.timeZone, "timeZone"),
    operatingWeekdays,
    slotDefinitions,
    pricePerSeat: parseMoneyPayload(payload.pricePerSeat, "pricePerSeat"),
    defaultSeatsTotal,
    defaultMinimumConfirmedSeats,
    minimumConfirmedSeatsDeadlineOffsetMinutes,
    defaultReminderOffsetMinutes,
    meetingPointMode,
    fixedMeetingPoint,
    isActive: payload.isActive === true,
  };
}

function parseBookingRequest(value: unknown): {
  packageId: string;
  departureId: string;
  seatCount: number;
  idempotencyKey: string;
} {
  const payload = asRecord(value);
  return {
    packageId: requireNonEmptyString(payload.packageId, "packageId"),
    departureId: requireNonEmptyString(payload.departureId, "departureId"),
    seatCount: parsePositiveInteger(payload.seatCount, "seatCount"),
    idempotencyKey: requireNonEmptyString(
      payload.idempotencyKey,
      "idempotencyKey",
    ),
  };
}

function parseTemplateDocument(
  id: string,
  value: admin.firestore.DocumentData | undefined,
): TripPackageTemplateDocument {
  const data = asRecord(value);
  return {
    id,
    name: requireNonEmptyString(data.name, "name"),
    photoUrl: requireNonEmptyString(data.photoUrl, "photoUrl"),
    destinationLabel: requireNonEmptyString(
      data.destinationLabel,
      "destinationLabel",
    ),
    description: requireNonEmptyString(data.description, "description"),
    experience: requireNonEmptyString(data.experience, "experience"),
    activities: requireNonEmptyString(data.activities, "activities"),
    includesText: requireNonEmptyString(data.includesText, "includesText"),
    excludesText: requireNonEmptyString(data.excludesText, "excludesText"),
    recommendationsText: requireNonEmptyString(
      data.recommendationsText,
      "recommendationsText",
    ),
    bookingAdvice: requireNonEmptyString(data.bookingAdvice, "bookingAdvice"),
    timeZone: requireNonEmptyString(data.timeZone, "timeZone"),
    operatingWeekdays: parseOperatingWeekdays(data.operatingWeekdays),
    slotDefinitions: parseSlotDefinitions(data.slotDefinitions),
    pricePerSeat: parseMoneyPayload(data.pricePerSeat, "pricePerSeat"),
    defaultSeatsTotal: parsePositiveInteger(
      data.defaultSeatsTotal,
      "defaultSeatsTotal",
    ),
    defaultMinimumConfirmedSeats: parsePositiveInteger(
      data.defaultMinimumConfirmedSeats,
      "defaultMinimumConfirmedSeats",
    ),
    minimumConfirmedSeatsDeadlineOffsetMinutes: parsePositiveInteger(
      data.minimumConfirmedSeatsDeadlineOffsetMinutes,
      "minimumConfirmedSeatsDeadlineOffsetMinutes",
    ),
    defaultReminderOffsetMinutes: parsePositiveInteger(
      data.defaultReminderOffsetMinutes,
      "defaultReminderOffsetMinutes",
    ),
    meetingPointMode: parseMeetingPointMode(data.meetingPointMode),
    fixedMeetingPoint: optionalMeetingPoint(data.fixedMeetingPoint),
    isActive: data.isActive === true,
    snapshotVersion: parsePositiveInteger(
      data.snapshotVersion,
      "snapshotVersion",
    ),
    archivedAt: parseOptionalTimestamp(data.archivedAt),
    createdAt: parseOptionalTimestamp(data.createdAt),
    updatedAt: parseOptionalTimestamp(data.updatedAt),
  };
}

function parseDepartureDocument(
  id: string,
  value: admin.firestore.DocumentData | undefined,
): TripPackageDepartureDocument & { id: string } {
  const data = asRecord(value);
  return {
    id,
    packageId: requireNonEmptyString(data.packageId, "packageId"),
    templateSnapshotVersion: parsePositiveInteger(
      data.templateSnapshotVersion,
      "templateSnapshotVersion",
    ),
    templateSnapshot: asRecord(data.templateSnapshot),
    timeZone: requireNonEmptyString(data.timeZone, "timeZone"),
    localDayKey: requireNonEmptyString(data.localDayKey, "localDayKey"),
    slotId: requireNonEmptyString(data.slotId, "slotId"),
    slotLabel: requireNonEmptyString(data.slotLabel, "slotLabel"),
    startsAt: requireTimestamp(data.startsAt, "startsAt"),
    endsAt: requireTimestamp(data.endsAt, "endsAt"),
    bookingClosesAt: requireTimestamp(data.bookingClosesAt, "bookingClosesAt"),
    minimumConfirmedSeatsDeadlineAt: requireTimestamp(
      data.minimumConfirmedSeatsDeadlineAt,
      "minimumConfirmedSeatsDeadlineAt",
    ),
    reminderAt: requireTimestamp(data.reminderAt, "reminderAt"),
    status: requireNonEmptyString(data.status, "status"),
    seatsTotal: parsePositiveInteger(data.seatsTotal, "seatsTotal"),
    seatsBooked: parseNonNegativeInteger(data.seatsBooked, "seatsBooked"),
    seatsRemaining: parseNonNegativeInteger(
      data.seatsRemaining,
      "seatsRemaining",
    ),
    minimumConfirmedSeats: parsePositiveInteger(
      data.minimumConfirmedSeats,
      "minimumConfirmedSeats",
    ),
    meetingPointStatus: requireNonEmptyString(
      data.meetingPointStatus,
      "meetingPointStatus",
    ),
    meetingPoint: optionalMeetingPoint(data.meetingPoint),
    cancellation: optionalRecord(data.cancellation),
    serviceRunId: optionalNonEmptyString(data.serviceRunId) ?? null,
    reminderSentAt: parseOptionalTimestamp(data.reminderSentAt),
    minimumEvaluationProcessedAt: parseOptionalTimestamp(
      data.minimumEvaluationProcessedAt,
    ),
    cancellationProcessedAt: parseOptionalTimestamp(
      data.cancellationProcessedAt,
    ),
    completedAt: parseOptionalTimestamp(data.completedAt),
    createdAt: parseOptionalTimestamp(data.createdAt),
    updatedAt: parseOptionalTimestamp(data.updatedAt),
  };
}

function parseBookingDocument(
  id: string,
  value: admin.firestore.DocumentData | undefined,
): TripPackageBookingDocument & { id: string } {
  const data = asRecord(value);
  return {
    id,
    clientId: requireNonEmptyString(data.clientId, "clientId"),
    packageId: requireNonEmptyString(data.packageId, "packageId"),
    departureId: requireNonEmptyString(data.departureId, "departureId"),
    packageSnapshot: asRecord(data.packageSnapshot),
    departureSnapshot: asRecord(data.departureSnapshot),
    seatCount: parsePositiveInteger(data.seatCount, "seatCount"),
    pricePerSeat: parseMoneyPayload(data.pricePerSeat, "pricePerSeat"),
    status: requireNonEmptyString(data.status, "status"),
    refundStatus: requireNonEmptyString(data.refundStatus, "refundStatus"),
    chargedAmount: parseMoneyPayload(data.chargedAmount, "chargedAmount"),
    refundedAmount: parseMoneyPayload(data.refundedAmount, "refundedAmount"),
    cancellation: optionalRecord(data.cancellation),
    createdAt: parseOptionalTimestamp(data.createdAt),
    updatedAt: parseOptionalTimestamp(data.updatedAt),
  };
}

function parseBookingOperationDocument(
  id: string,
  value: admin.firestore.DocumentData | undefined,
): TripPackageBookingOperationDocument & { id: string } {
  const data = asRecord(value);
  return {
    id,
    clientId: requireNonEmptyString(data.clientId, "clientId"),
    requestHash: requireNonEmptyString(data.requestHash, "requestHash"),
    status: parseOperationStatus(data.status),
    bookingId: requireNonEmptyString(data.bookingId, "bookingId"),
    errorCode: optionalNonEmptyString(data.errorCode),
    createdAt: parseOptionalTimestamp(data.createdAt),
    updatedAt: parseOptionalTimestamp(data.updatedAt),
  };
}

function parseBalanceDocument(
  value: admin.firestore.DocumentData | undefined,
): BalanceDocument {
  const data = asRecord(value);
  return {
    balance: parseMoneyPayload(data.balance, "balance"),
    debtLimit: parseMoneyPayload(data.debtLimit, "debtLimit"),
  };
}

function buildDesiredDepartureMap(params: {
  template: TripPackageTemplateDocument;
  now: Date;
}): Map<string, TripPackageDepartureDocument> {
  const { template, now } = params;
  const departures = new Map<string, TripPackageDepartureDocument>();
  if (!template.isActive || template.archivedAt != null) {
    return departures;
  }
  const todayLocalDayKey = buildLocalDayKey(now, template.timeZone);

  for (let dayOffset = 0; dayOffset < TRIP_PACKAGE_HORIZON_DAYS; dayOffset += 1) {
    const localDayKey = addDaysToLocalDayKey(todayLocalDayKey, dayOffset);
    const dayParts = parseLocalDayKey(localDayKey);
    const weekdayCode = weekdayCodeFromParts(dayParts);
    if (!template.operatingWeekdays.includes(weekdayCode)) {
      continue;
    }

    for (const slot of template.slotDefinitions) {
      const startsAt = resolveLocalDateTime({
        localDayKey,
        minutesLocal: slot.startMinutesLocal,
        timeZone: template.timeZone,
      });
      const endsAt = resolveLocalDateTime({
        localDayKey,
        minutesLocal: slot.endMinutesLocal,
        timeZone: template.timeZone,
      });
      if (endsAt <= now) {
        continue;
      }
      const bookingClosesAt = new Date(
        startsAt.getTime() -
          template.minimumConfirmedSeatsDeadlineOffsetMinutes * 60 * 1000,
      );
      const reminderAt = new Date(
        startsAt.getTime() - template.defaultReminderOffsetMinutes * 60 * 1000,
      );
      const timestampNow = admin.firestore.Timestamp.fromDate(now);
      const departureId = buildTripPackageDepartureId(
        template.id,
        localDayKey,
        slot.slotId,
      );
      const meetingPoint =
        template.meetingPointMode === MEETING_POINT_FIXED ?
          template.fixedMeetingPoint :
          null;
      const meetingPointStatus =
        meetingPoint == null ? MEETING_POINT_PENDING : MEETING_POINT_PUBLISHED;
      const templateSnapshot = buildTemplateSnapshot(template);
      departures.set(departureId, {
        packageId: template.id,
        templateSnapshotVersion: template.snapshotVersion,
        templateSnapshot,
        timeZone: template.timeZone,
        localDayKey,
        slotId: slot.slotId,
        slotLabel: slot.label,
        startsAt: admin.firestore.Timestamp.fromDate(startsAt),
        endsAt: admin.firestore.Timestamp.fromDate(endsAt),
        bookingClosesAt: admin.firestore.Timestamp.fromDate(bookingClosesAt),
        minimumConfirmedSeatsDeadlineAt: admin.firestore.Timestamp.fromDate(
          bookingClosesAt,
        ),
        reminderAt: admin.firestore.Timestamp.fromDate(reminderAt),
        status: STATUS_SCHEDULED,
        seatsTotal: template.defaultSeatsTotal,
        seatsBooked: 0,
        seatsRemaining: template.defaultSeatsTotal,
        minimumConfirmedSeats: template.defaultMinimumConfirmedSeats,
        meetingPointStatus,
        ...(meetingPoint == null ? {} : { meetingPoint }),
        serviceRunId: null,
        reminderSentAt: null,
        minimumEvaluationProcessedAt: null,
        cancellationProcessedAt: null,
        completedAt: null,
        createdAt: timestampNow,
        updatedAt: timestampNow,
      });
    }
  }

  return departures;
}

function buildTemplateSnapshot(
  template: TripPackageTemplateDocument,
): Record<string, unknown> {
  return {
    packageId: template.id,
    snapshotVersion: template.snapshotVersion,
    name: template.name,
    photoUrl: template.photoUrl,
    destinationLabel: template.destinationLabel,
    description: template.description,
    experience: template.experience,
    activities: template.activities,
    includesText: template.includesText,
    excludesText: template.excludesText,
    recommendationsText: template.recommendationsText,
    bookingAdvice: template.bookingAdvice,
    timeZone: template.timeZone,
    operatingWeekdays: template.operatingWeekdays,
    slotDefinitions: template.slotDefinitions,
    pricePerSeat: template.pricePerSeat,
    defaultSeatsTotal: template.defaultSeatsTotal,
    defaultMinimumConfirmedSeats: template.defaultMinimumConfirmedSeats,
    minimumConfirmedSeatsDeadlineOffsetMinutes:
      template.minimumConfirmedSeatsDeadlineOffsetMinutes,
    defaultReminderOffsetMinutes: template.defaultReminderOffsetMinutes,
    meetingPointMode: template.meetingPointMode,
    ...(template.fixedMeetingPoint == null ?
      {} :
      { fixedMeetingPoint: template.fixedMeetingPoint }),
  };
}

function buildDepartureSnapshot(
  departure: TripPackageDepartureDocument,
): Record<string, unknown> {
  return {
    departureId: buildTripPackageDepartureId(
      departure.packageId,
      departure.localDayKey,
      departure.slotId,
    ),
    timeZone: departure.timeZone,
    localDayKey: departure.localDayKey,
    slotId: departure.slotId,
    slotLabel: departure.slotLabel,
    startsAt: departure.startsAt,
    endsAt: departure.endsAt,
    bookingClosesAt: departure.bookingClosesAt,
    minimumConfirmedSeatsDeadlineAt: departure.minimumConfirmedSeatsDeadlineAt,
    reminderAt: departure.reminderAt,
    seatsTotal: departure.seatsTotal,
    minimumConfirmedSeats: departure.minimumConfirmedSeats,
    meetingPointStatus: departure.meetingPointStatus,
    ...(departure.meetingPoint == null ? {} : { meetingPoint: departure.meetingPoint }),
    ...(departure.cancellation == null ? {} : { cancellation: departure.cancellation }),
  };
}

function buildBookingDocument(params: {
  clientId: string;
  packageId: string;
  departure: TripPackageDepartureDocument;
  seatCount: number;
  chargedAmount: MoneyPayload;
  nowTimestamp: admin.firestore.Timestamp;
}): TripPackageBookingDocument {
  const { clientId, packageId, departure, seatCount, chargedAmount, nowTimestamp } =
    params;
  return {
    clientId,
    packageId,
    departureId: buildTripPackageDepartureId(
      departure.packageId,
      departure.localDayKey,
      departure.slotId,
    ),
    packageSnapshot: departure.templateSnapshot,
    departureSnapshot: buildDepartureSnapshot(departure),
    seatCount,
    pricePerSeat: parseMoneyPayload(
      departure.templateSnapshot.pricePerSeat,
      "templateSnapshot.pricePerSeat",
    ),
    status: BOOKING_STATUS_CONFIRMED,
    refundStatus: REFUND_STATUS_NONE,
    chargedAmount,
    refundedAmount: buildMoneyPayload(0),
    createdAt: nowTimestamp,
    updatedAt: nowTimestamp,
  };
}

function validateDepartureForBooking(params: {
  departure: TripPackageDepartureDocument;
  packageId: string;
  requestedSeatCount: number;
  now: Date;
}): void {
  const { departure, packageId, requestedSeatCount, now } = params;
  if (departure.packageId !== packageId) {
    throw new HttpsError("invalid-argument", "Saída incompatível com o pacote.");
  }
  if (departure.status !== STATUS_SCHEDULED) {
    throw new HttpsError(
      "failed-precondition",
      "A saída já não está disponível.",
    );
  }
  if (departure.bookingClosesAt.toDate() <= now) {
    throw new HttpsError(
      "failed-precondition",
      "As reservas para esta saída já fecharam.",
    );
  }
  if (departure.seatsRemaining <= 0) {
    throw new HttpsError("failed-precondition", "A saída está esgotada.");
  }
  if (requestedSeatCount > departure.seatsRemaining) {
    throw new HttpsError(
      "failed-precondition",
      "Não existem lugares suficientes disponíveis.",
    );
  }
}

function assertBalanceLimit(params: {
  balance: BalanceDocument;
  debitAmountMinor: number;
}): void {
  const { balance, debitAmountMinor } = params;
  if (balance.balance.currency !== OPERATION_CURRENCY_CODE ||
      balance.debtLimit.currency !== OPERATION_CURRENCY_CODE) {
    throw new HttpsError("failed-precondition", "Saldo inválido.");
  }
  const creditLimitMinor = Math.abs(balance.debtLimit.amountMinor);
  const balanceAfterMinor = balance.balance.amountMinor - debitAmountMinor;
  if (balanceAfterMinor < -creditLimitMinor) {
    throw new HttpsError("failed-precondition", "Saldo insuficiente.");
  }
}

async function markBookingOperationFailure(params: {
  operationRef: admin.firestore.DocumentReference;
  clientId: string;
  requestHash: string;
  bookingId: string;
  error: unknown;
  nowTimestamp: admin.firestore.Timestamp;
}): Promise<void> {
  const { operationRef, clientId, requestHash, bookingId, error, nowTimestamp } =
    params;
  if (!(error instanceof HttpsError) || error.code === "aborted") {
    return;
  }
  await operationRef.set(
    {
      clientId,
      requestHash,
      status: "failed",
      bookingId,
      errorCode: error.code,
      createdAt: nowTimestamp,
      updatedAt: nowTimestamp,
    } satisfies TripPackageBookingOperationDocument,
    { merge: true },
  );
}

async function departureHasBookings(params: {
  firestore: admin.firestore.Firestore;
  departureId: string;
}): Promise<boolean> {
  const snapshot = await params.firestore
    .collection("tripPackageBookings")
    .where("departureId", "==", params.departureId)
    .limit(1)
    .get();
  return !snapshot.empty;
}

function buildTripPackageDepartureId(
  packageId: string,
  localDayKey: string,
  slotId: string,
): string {
  return sanitizeIdSegment(`${packageId}_${localDayKey}_${slotId}`);
}

function buildBookingOperationId(clientId: string, idempotencyKey: string): string {
  return `${sanitizeIdSegment(clientId)}_${createHash("sha256")
    .update(idempotencyKey.trim())
    .digest("hex")}`;
}

function buildBookingRequestHash(params: {
  packageId: string;
  departureId: string;
  seatCount: number;
}): string {
  return createHash("sha256")
    .update(
      JSON.stringify({
        packageId: params.packageId,
        departureId: params.departureId,
        seatCount: params.seatCount,
      }),
    )
    .digest("hex");
}

function buildTripPackageChargeLedgerId(bookingId: string): string {
  return `trip_package_booking_${bookingId}_charge`;
}

function buildTripPackageRefundLedgerId(bookingId: string): string {
  return `trip_package_booking_${bookingId}_refund_full`;
}

function sanitizeIdSegment(value: string): string {
  return value.trim().replace(/[^a-zA-Z0-9:_-]/g, "_");
}

function parseMoneyPayload(value: unknown, fieldName: string): MoneyPayload {
  const record = asRecord(value);
  const amountMinor = record.amountMinor;
  const currency = record.currency;
  if (!Number.isSafeInteger(amountMinor) || typeof currency !== "string") {
    throw new HttpsError("invalid-argument", `${fieldName} inválido.`);
  }
  return {
    amountMinor: amountMinor as number,
    currency: currency.trim().toUpperCase(),
  };
}

function buildMoneyPayload(amountMinor: number): MoneyPayload {
  return {
    amountMinor,
    currency: OPERATION_CURRENCY_CODE,
  };
}

function parseSlotDefinitions(value: unknown): TripPackageSlotDefinition[] {
  if (!Array.isArray(value) || value.length === 0) {
    throw new HttpsError("invalid-argument", "slotDefinitions inválido.");
  }
  return value.map((entry, index) => {
    const record = asRecord(entry);
    const startMinutesLocal = parseNonNegativeInteger(
      record.startMinutesLocal,
      `slotDefinitions[${index}].startMinutesLocal`,
    );
    const endMinutesLocal = parsePositiveInteger(
      record.endMinutesLocal,
      `slotDefinitions[${index}].endMinutesLocal`,
    );
    if (endMinutesLocal <= startMinutesLocal) {
      throw new HttpsError(
        "invalid-argument",
        `slotDefinitions[${index}] inválido.`,
      );
    }
    return {
      slotId: requireNonEmptyString(record.slotId, `slotDefinitions[${index}].slotId`),
      label: requireNonEmptyString(record.label, `slotDefinitions[${index}].label`),
      startMinutesLocal,
      endMinutesLocal,
    };
  });
}

function parseOperatingWeekdays(value: unknown): string[] {
  if (!Array.isArray(value) || value.length === 0) {
    throw new HttpsError("invalid-argument", "operatingWeekdays inválido.");
  }
  const allowed = new Set(["mon", "tue", "wed", "thu", "fri", "sat", "sun"]);
  const weekdays = value
    .filter((entry): entry is string => typeof entry === "string")
    .map((entry) => entry.trim().toLowerCase())
    .filter((entry) => allowed.has(entry));
  if (weekdays.length === 0) {
    throw new HttpsError("invalid-argument", "operatingWeekdays inválido.");
  }
  return Array.from(new Set(weekdays));
}

function parseMeetingPointMode(value: unknown): string {
  const normalized = `${value ?? ""}`.trim();
  if (normalized === MEETING_POINT_FIXED || normalized === "definedLater") {
    return normalized;
  }
  throw new HttpsError("invalid-argument", "meetingPointMode inválido.");
}

function parseRequiredMeetingPoint(value: unknown): TripPackageMeetingPoint {
  const meetingPoint = optionalMeetingPoint(value);
  if (meetingPoint == null) {
    throw new HttpsError("invalid-argument", "fixedMeetingPoint inválido.");
  }
  return meetingPoint;
}

function optionalMeetingPoint(value: unknown): TripPackageMeetingPoint | null {
  const record = optionalRecord(value);
  if (record == null) {
    return null;
  }
  const label = optionalNonEmptyString(record.label);
  if (label == null) {
    return null;
  }
  const locationRecord = optionalRecord(record.location);
  const latitude = locationRecord?.latitude;
  const longitude = locationRecord?.longitude;
  const address = optionalNonEmptyString(locationRecord?.address);
  const location =
    typeof latitude === "number" &&
    typeof longitude === "number" &&
    address != null ?
      { latitude, longitude, address } :
      undefined;
  return {
    label,
    ...(location == null ? {} : { location }),
  };
}

function parseOptionalMeetingPointLocation(
  latitudeValue: unknown,
  longitudeValue: unknown,
  labelValue: unknown,
): { latitude: number; longitude: number; address: string } | undefined {
  if (typeof latitudeValue !== "number" || typeof longitudeValue !== "number") {
    return undefined;
  }
  const address = typeof labelValue === "string" ? labelValue.trim() : "";
  if (!address) {
    return undefined;
  }
  return {
    latitude: latitudeValue,
    longitude: longitudeValue,
    address,
  };
}

function parsePositiveInteger(value: unknown, fieldName: string): number {
  if (!Number.isSafeInteger(value) || (value as number) <= 0) {
    throw new HttpsError("invalid-argument", `${fieldName} inválido.`);
  }
  return value as number;
}

function parseNonNegativeInteger(value: unknown, fieldName: string): number {
  if (!Number.isSafeInteger(value) || (value as number) < 0) {
    throw new HttpsError("invalid-argument", `${fieldName} inválido.`);
  }
  return value as number;
}

function requireNonEmptyString(value: unknown, fieldName: string): string {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new HttpsError("invalid-argument", `${fieldName} inválido.`);
  }
  return value.trim();
}

function optionalNonEmptyString(value: unknown): string | undefined {
  if (typeof value !== "string") {
    return undefined;
  }
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : undefined;
}

function requireTimestamp(
  value: unknown,
  fieldName: string,
): admin.firestore.Timestamp {
  if (!(value instanceof admin.firestore.Timestamp)) {
    throw new HttpsError("failed-precondition", `${fieldName} inválido.`);
  }
  return value;
}

function parseOptionalTimestamp(
  value: unknown,
): admin.firestore.Timestamp | null {
  return value instanceof admin.firestore.Timestamp ? value : null;
}

function optionalRecord(value: unknown): Record<string, unknown> | null {
  if (!value || typeof value !== "object") {
    return null;
  }
  return value as Record<string, unknown>;
}

function asRecord(value: unknown): Record<string, unknown> {
  return optionalRecord(value) ?? {};
}

function parseOperationStatus(
  value: unknown,
): "pending" | "succeeded" | "failed" {
  if (value === "pending" || value === "succeeded" || value === "failed") {
    return value;
  }
  throw new HttpsError("failed-precondition", "operation.status inválido.");
}

function readString(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}

function weekdayCodeFromParts(parts: {
  year: number;
  month: number;
  day: number;
}): string {
  const resolved = new Date(Date.UTC(parts.year, parts.month - 1, parts.day)).getUTCDay();
  switch (resolved) {
    case 1:
      return "mon";
    case 2:
      return "tue";
    case 3:
      return "wed";
    case 4:
      return "thu";
    case 5:
      return "fri";
    case 6:
      return "sat";
    default:
      return "sun";
  }
}

function formatLocalHour(date: Date, timeZone: string): string {
  return new Intl.DateTimeFormat("pt-PT", {
    timeZone,
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(date);
}
