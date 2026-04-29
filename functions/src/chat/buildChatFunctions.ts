import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import {
  CRITICAL_CALLABLE_RUNTIME_OPTIONS,
  INACTIVE_TRIP_STATUSES,
} from "../shared/constants";
import {
  requireAuthenticatedUid,
  resolveCallerRole,
} from "../shared/auth/rbacRoleResolver";
import {
  assertManagerPermission,
} from "../shared/auth/managerPermissionClaims";
import {
  dispatchNotificationToTargets,
  fetchNotificationTargetsByRoles,
  fetchNotificationTargetsByUserIds,
} from "../shared/notifications/fcmFanout";

const MAX_CHAT_MESSAGE_LENGTH = 1000;
const TRIP_CHAT_OPEN_STATUSES = new Set<string>([
  "DRIVER_ACCEPTED",
  "DRIVER_EN_ROUTE",
  "DRIVER_ARRIVED",
  "IN_TRIP",
  "ARRIVED_DESTINATION",
  "EXTENSION_WINDOW",
]);

type ChatFunctions = {
  sendSupportChatMessage: ReturnType<typeof onCall>;
  sendTripChatMessage: ReturnType<typeof onCall>;
  closeTripChatOnTripUpdate: ReturnType<typeof onDocumentUpdated>;
};

type ChatThreadStatus = "open" | "closed";
type SenderRole = "client" | "driver" | "admin" | "manager" | "ops";

type SendMessageResult = {
  ok: true;
  threadId: string;
  messageId: string;
  duplicated: boolean;
};

export function buildChatFunctions(params: {
  firestore: admin.firestore.Firestore;
  messaging: admin.messaging.Messaging;
}): ChatFunctions {
  const { firestore, messaging } = params;

  const sendSupportChatMessage = onCall(
    {
      ...CRITICAL_CALLABLE_RUNTIME_OPTIONS,
    },
    async (request) => {
      const requestData = toRecord(request.data);
      const requestBody = requestData?.body;
      logger.info("Support chat send requested.", {
        authUid: request.auth?.uid ?? null,
        authRole: request.auth?.token?.role ?? null,
        appId: request.app?.appId ?? null,
        hasAppCheck: request.app != null,
        clientMessageId: requestData?.clientMessageId ?? null,
        targetClientId: requestData?.clientId ?? null,
        bodyLength: typeof requestBody === "string"
          ? requestBody.trim().length
          : null,
      });
      try {
        const requesterId = requireAuthenticatedUid(request.auth);
        const callerRole = await resolveCallerRole({
          firestore,
          auth: request.auth,
        });
        if (callerRole !== "client" && callerRole !== "admin" && callerRole !== "manager") {
          throw new HttpsError("permission-denied", "Permissões insuficientes.");
        }
        if (callerRole === "manager") {
          assertManagerPermission({
            role: callerRole,
            authToken: request.auth?.token ?? null,
            permission: "ch",
            context: "sendSupportChatMessage",
          });
        }

        const payload = parseMessagePayload(request.data);
        const clientId = callerRole === "client" ? requesterId : resolveTargetClientId(payload);
        const threadId = buildSupportThreadId(clientId);
        const senderProfile = await resolveSenderProfile({
          firestore,
          userId: requesterId,
          callerRole,
        });
        const result = await runChatMessageIdempotent({
          firestore,
          threadId,
          clientMessageId: payload.clientMessageId,
          execute: async (transaction) => {
            const threadRef = firestore.doc(`chatThreads/${threadId}`);
            const messageRef = threadRef.collection("chatMessages").doc();
            const threadSnapshot = await transaction.get(threadRef);
            const createdAtValue = admin.firestore.FieldValue.serverTimestamp();
            const summaryText = summarizeMessage(payload.body);
            const createdAt = threadSnapshot.data()?.createdAt ?? createdAtValue;
            transaction.set(
              messageRef,
              {
                threadId,
                senderUserId: requesterId,
                senderRole: senderProfile.senderRole,
                senderDisplayName: senderProfile.displayName,
                body: payload.body,
                createdAt: createdAtValue,
                clientMessageId: payload.clientMessageId,
              },
            );
            transaction.set(
              threadRef,
              {
                type: "support_client_ops",
                status: "open",
                clientId,
                createdAt,
                updatedAt: createdAtValue,
                lastMessageAt: createdAtValue,
                lastMessageText: summaryText,
                lastSenderUserId: requesterId,
                lastSenderRole: senderProfile.senderRole,
                needsOpsAttention: senderProfile.senderRole === "client",
              },
              { merge: true },
            );
            return {
              ok: true,
              threadId,
              messageId: messageRef.id,
            };
          },
        });

        if (!result.duplicated) {
          await notifySupportThreadParticipants({
            firestore,
            messaging,
            actorId: requesterId,
            body: payload.body,
            threadId,
            clientId,
          });
        }
        logger.info("Support chat message stored.", {
          requesterId,
          callerRole,
          threadId,
          clientId,
          duplicated: result.duplicated,
          messageId: result.response.messageId,
        });
        return result.response;
      } catch (error) {
        logger.error("Support chat send failed.", {
          authUid: request.auth?.uid ?? null,
          authRole: request.auth?.token?.role ?? null,
          appId: request.app?.appId ?? null,
          hasAppCheck: request.app != null,
          errorMessage: error instanceof Error ? error.message : String(error),
          errorCode: error instanceof HttpsError ? error.code : null,
        });
        throw error;
      }
    },
  );

  const sendTripChatMessage = onCall(
    {
      ...CRITICAL_CALLABLE_RUNTIME_OPTIONS,
    },
    async (request) => {
      const requesterId = requireAuthenticatedUid(request.auth);
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      if (callerRole !== "client" && callerRole !== "driver") {
        throw new HttpsError("permission-denied", "Permissões insuficientes.");
      }
      const payload = parseTripMessagePayload(request.data);
      const tripRef = firestore.doc(`trips/${payload.tripId}`);
      const tripSnapshot = await tripRef.get();
      if (!tripSnapshot.exists) {
        throw new HttpsError("not-found", "Viagem não encontrada.");
      }
      const trip = tripSnapshot.data() ?? {};
      const tripStatus = normalizeTripStatus(trip.status);
      if (!TRIP_CHAT_OPEN_STATUSES.has(tripStatus)) {
        throw new HttpsError("failed-precondition", "Chat da viagem indisponível.");
      }
      const clientId = readNonEmptyString(trip.clientId, "clientId");
      const driverId = readNonEmptyString(trip.assignedDriverId, "assignedDriverId");
      if (callerRole === "client" && clientId !== requesterId) {
        throw new HttpsError("permission-denied", "Permissões insuficientes.");
      }
      if (callerRole === "driver" && driverId !== requesterId) {
        throw new HttpsError("permission-denied", "Permissões insuficientes.");
      }

      const threadId = buildTripThreadId(payload.tripId);
      const senderProfile = await resolveSenderProfile({
        firestore,
        userId: requesterId,
        callerRole,
      });
      const result = await runChatMessageIdempotent({
        firestore,
        threadId,
        clientMessageId: payload.clientMessageId,
        execute: async (transaction) => {
          const threadRef = firestore.doc(`chatThreads/${threadId}`);
          const threadSnapshot = await transaction.get(threadRef);
          const existingStatus = normalizeThreadStatus(threadSnapshot.data()?.status);
          if (existingStatus === "closed") {
            throw new HttpsError("failed-precondition", "Chat da viagem fechado.");
          }
          const messageRef = threadRef.collection("chatMessages").doc();
          const createdAtValue = admin.firestore.FieldValue.serverTimestamp();
          const summaryText = summarizeMessage(payload.body);
          const createdAt = threadSnapshot.data()?.createdAt ?? createdAtValue;
          transaction.set(
            messageRef,
            {
              threadId,
              senderUserId: requesterId,
              senderRole: senderProfile.senderRole,
              senderDisplayName: senderProfile.displayName,
              body: payload.body,
              createdAt: createdAtValue,
              clientMessageId: payload.clientMessageId,
            },
          );
          transaction.set(
            threadRef,
            {
              type: "trip_client_driver",
              status: "open",
              clientId,
              tripId: payload.tripId,
              driverId,
              createdAt,
              updatedAt: createdAtValue,
              lastMessageAt: createdAtValue,
              lastMessageText: summaryText,
              lastSenderUserId: requesterId,
              lastSenderRole: senderProfile.senderRole,
              needsOpsAttention: true,
            },
            { merge: true },
          );
          return {
            ok: true,
            threadId,
            messageId: messageRef.id,
          };
        },
      });

      if (!result.duplicated) {
        await notifyTripThreadParticipants({
          firestore,
          messaging,
          actorId: requesterId,
          body: payload.body,
          threadId,
          tripId: payload.tripId,
          clientId,
          driverId,
        });
      }
      return result.response;
    },
  );

  const closeTripChatOnTripUpdate = onDocumentUpdated(
    {
      region: "europe-southwest1",
      document: "trips/{tripId}",
    },
    async (event) => {
      const before = event.data?.before.data();
      const after = event.data?.after.data();
      if (!after) {
        return;
      }
      const beforeStatus = normalizeTripStatus(before?.status);
      const tripStatus = normalizeTripStatus(after.status);
      if (beforeStatus === tripStatus) {
        logger.info("cost_profile", {
          functionName: "closeTripChatOnTripUpdate",
          operation: "trigger_skipped_diff_guard",
          tripId: event.params.tripId,
        });
        return;
      }
      if (!INACTIVE_TRIP_STATUSES.has(tripStatus)) {
        return;
      }
      const tripId = event.params.tripId;
      const threadRef = firestore.doc(`chatThreads/${buildTripThreadId(tripId)}`);
      const snapshot = await threadRef.get();
      if (!snapshot.exists) {
        return;
      }
      const currentStatus = normalizeThreadStatus(snapshot.data()?.status);
      if (currentStatus === "closed") {
        return;
      }
      logger.info("Closing trip chat thread after trip finalization.", {
        tripId,
        tripStatus,
      });
      await threadRef.set(
        {
          status: "closed",
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          needsOpsAttention: false,
        },
        { merge: true },
      );
    },
  );

  return {
    sendSupportChatMessage,
    sendTripChatMessage,
    closeTripChatOnTripUpdate,
  };
}

function parseMessagePayload(data: unknown): {
  body: string;
  clientMessageId: string;
  clientId?: string;
} {
  const record = toRecord(data);
  const body = requireMessageBody(record?.body);
  const clientMessageId = requireClientMessageId(record?.clientMessageId);
  const clientId = typeof record?.clientId === "string" && record.clientId.trim() ?
    record.clientId.trim() :
    undefined;
  return {
    body,
    clientMessageId,
    clientId,
  };
}

function parseTripMessagePayload(data: unknown): {
  tripId: string;
  body: string;
  clientMessageId: string;
} {
  const record = toRecord(data);
  const tripId = readNonEmptyString(record?.tripId, "tripId");
  const body = requireMessageBody(record?.body);
  const clientMessageId = requireClientMessageId(record?.clientMessageId);
  return {
    tripId,
    body,
    clientMessageId,
  };
}

async function notifySupportThreadParticipants(params: {
  firestore: admin.firestore.Firestore;
  messaging: admin.messaging.Messaging;
  actorId: string;
  body: string;
  threadId: string;
  clientId: string;
}): Promise<void> {
  const { firestore, messaging, actorId, body, threadId, clientId } = params;
  const targetUserIds = clientId === actorId ? [] : [clientId];
  const directTargets = await fetchNotificationTargetsByUserIds({
    firestore,
    userIds: targetUserIds,
  });
  if (directTargets.length > 0) {
    await dispatchNotificationToTargets({
      firestore,
      messaging,
      targets: directTargets,
      context: "client.support_chat_message",
      message: {
        notification: {
          title: "Nova mensagem de suporte",
          body: summarizeMessage(body),
        },
        data: {
          type: "client.support_chat_message",
          threadId,
        },
      },
    });
  }

  const opsTargets = await fetchOpsChatTargets({ firestore });
  if (opsTargets.length > 0) {
    await dispatchNotificationToTargets({
      firestore,
      messaging,
      targets: opsTargets,
      context: "ops.chat_message",
      message: {
        notification: {
          title: "Nova mensagem no suporte",
          body: summarizeMessage(body),
        },
        data: {
          type: "ops.chat_message",
          threadId,
        },
      },
    });
  }
}

async function notifyTripThreadParticipants(params: {
  firestore: admin.firestore.Firestore;
  messaging: admin.messaging.Messaging;
  actorId: string;
  body: string;
  threadId: string;
  tripId: string;
  clientId: string;
  driverId: string;
}): Promise<void> {
  const { firestore, messaging, actorId, body, threadId, tripId, clientId, driverId } = params;
  const participantTargets = await fetchNotificationTargetsByUserIds({
    firestore,
    userIds: [clientId, driverId].filter((userId) => userId !== actorId),
  });
  if (participantTargets.length > 0) {
    const eventType = actorId === clientId ?
      "driver.trip_chat_message" :
      "client.trip_chat_message";
    await dispatchNotificationToTargets({
      firestore,
      messaging,
      targets: participantTargets,
      context: eventType,
      message: {
        notification: {
          title: "Nova mensagem da viagem",
          body: summarizeMessage(body),
        },
        data: {
          type: eventType,
          threadId,
          tripId,
        },
      },
    });
  }

  const opsTargets = await fetchOpsChatTargets({ firestore });
  if (opsTargets.length > 0) {
    await dispatchNotificationToTargets({
      firestore,
      messaging,
      targets: opsTargets,
      context: "ops.chat_message",
      message: {
        notification: {
          title: "Nova mensagem numa viagem",
          body: summarizeMessage(body),
        },
        data: {
          type: "ops.chat_message",
          threadId,
          tripId,
        },
      },
    });
  }
}

async function fetchOpsChatTargets(params: {
  firestore: admin.firestore.Firestore;
}) {
  const baseTargets = await fetchNotificationTargetsByRoles({
    firestore: params.firestore,
    roles: ["admin", "manager"],
  });
  const snapshots = await Promise.all(
    baseTargets.map((target) => params.firestore.doc(`users/${target.userId}`).get()),
  );
  return baseTargets.filter((target, index) => {
    const data = snapshots[index].data() ?? {};
    const role = typeof data.role === "string" ? data.role.trim().toLowerCase() : "";
    if (role === "admin") {
      return true;
    }
    const managerPermissions = data.managerPermissions;
    if (!managerPermissions || typeof managerPermissions !== "object") {
      return false;
    }
    return (managerPermissions as Record<string, unknown>).ch === true;
  });
}

async function resolveSenderProfile(params: {
  firestore: admin.firestore.Firestore;
  userId: string;
  callerRole: string;
}): Promise<{ displayName: string; senderRole: SenderRole }> {
  const snapshot = await params.firestore.doc(`users/${params.userId}`).get();
  const data = snapshot.data() ?? {};
  const displayName = typeof data.name === "string" && data.name.trim() ?
    data.name.trim() :
    "Operação";
  const senderRole = normalizeSenderRole(params.callerRole);
  return {
    displayName,
    senderRole,
  };
}

function normalizeSenderRole(role: string): SenderRole {
  switch (role) {
    case "client":
      return "client";
    case "driver":
      return "driver";
    case "admin":
      return "admin";
    case "manager":
      return "manager";
    default:
      return "ops";
  }
}

async function runChatMessageIdempotent(params: {
  firestore: admin.firestore.Firestore;
  threadId: string;
  clientMessageId: string;
  execute: (
    transaction: admin.firestore.Transaction,
  ) => Promise<Omit<SendMessageResult, "duplicated">>;
}): Promise<{ response: SendMessageResult; duplicated: boolean }> {
  const idempotencyRef = params.firestore.doc(
    `chatThreads/${params.threadId}/messageIdempotency/${sanitizeSegment(params.clientMessageId)}`,
  );
  return params.firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(idempotencyRef);
    if (snapshot.exists) {
      const existing = snapshot.data() ?? {};
      return {
        response: {
          ok: true,
          threadId: typeof existing.threadId === "string" ?
            existing.threadId :
            params.threadId,
          messageId: typeof existing.messageId === "string" ?
            existing.messageId :
            "",
          duplicated: true,
        },
        duplicated: true,
      };
    }

    const response = await params.execute(transaction);
    transaction.set(idempotencyRef, {
      threadId: response.threadId,
      messageId: response.messageId,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {
      response: {
        ...response,
        duplicated: false,
      },
      duplicated: false,
    };
  });
}

function buildSupportThreadId(clientId: string): string {
  return `support_client_${sanitizeSegment(clientId)}`;
}

function buildTripThreadId(tripId: string): string {
  return `trip_${sanitizeSegment(tripId)}`;
}

function sanitizeSegment(value: string): string {
  return value.trim().replace(/[^a-zA-Z0-9:_-]/g, "_");
}

function summarizeMessage(body: string): string {
  const sanitized = body.replace(/\s+/g, " ").trim();
  if (sanitized.length <= 120) {
    return sanitized;
  }
  return `${sanitized.slice(0, 117)}...`;
}

function requireMessageBody(value: unknown): string {
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", "Mensagem inválida.");
  }
  const normalized = value.trim();
  if (!normalized) {
    throw new HttpsError("invalid-argument", "Mensagem obrigatória.");
  }
  if (normalized.length > MAX_CHAT_MESSAGE_LENGTH) {
    throw new HttpsError("invalid-argument", "Mensagem demasiado longa.");
  }
  return normalized;
}

function requireClientMessageId(value: unknown): string {
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", "clientMessageId inválido.");
  }
  const normalized = value.trim();
  if (!normalized) {
    throw new HttpsError("invalid-argument", "clientMessageId obrigatório.");
  }
  return normalized;
}

function resolveTargetClientId(data: Record<string, unknown>): string {
  return readNonEmptyString(data.clientId, "clientId");
}

function readNonEmptyString(value: unknown, key: string): string {
  if (typeof value !== "string" || !value.trim()) {
    throw new HttpsError("invalid-argument", `${key} inválido.`);
  }
  return value.trim();
}

function normalizeTripStatus(value: unknown): string {
  if (typeof value !== "string") {
    return "";
  }
  return value.trim().toUpperCase();
}

function normalizeThreadStatus(value: unknown): ChatThreadStatus {
  return value === "closed" ? "closed" : "open";
}

function toRecord(value: unknown): Record<string, unknown> {
  if (!value || typeof value !== "object") {
    return {};
  }
  return value as Record<string, unknown>;
}
