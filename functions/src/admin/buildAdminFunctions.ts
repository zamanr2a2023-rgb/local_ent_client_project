import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";
import { createHash } from "node:crypto";
import {
  assertCallerIsAdmin,
  assertCallerIsOps,
  resolveCallerRole,
  requireAuthenticatedUid,
} from "../shared/auth/rbacRoleResolver";
import {
  assertManagerPermission,
  claimsByteSize,
  mergeClaimsWithManagerPermissions,
  normalizeManagerPermissionsInput,
} from "../shared/auth/managerPermissionClaims";
import {
  dispatchNotificationToTargets,
  fetchNotificationTargetsByRoles,
} from "../shared/notifications/fcmFanout";

export type AdminFunctions = {
  adminDeleteUser: ReturnType<typeof onCall>;
  setManagerPermissions: ReturnType<typeof onCall>;
  requestPasswordHelp: ReturnType<typeof onCall>;
  resolvePasswordHelpRequest: ReturnType<typeof onCall>;
  syncPublicTariffFromAdmin: ReturnType<typeof onDocumentWritten>;
};

export function buildAdminFunctions(params: {
  firestore: admin.firestore.Firestore;
  realtimeDb: admin.database.Database;
  auth: admin.auth.Auth;
  messaging: admin.messaging.Messaging;
}): AdminFunctions {
  const {firestore, realtimeDb, auth, messaging} = params;

  const adminDeleteUser = onCall(
    {
      region: "europe-southwest1",
    },
    async (request) => {
      const requesterId = requireAuthenticatedUid(request.auth);

      const data = request.data as Record<string, unknown> | null;
      const targetUserId = data?.userId;
      if (typeof targetUserId !== "string" || targetUserId.trim().length === 0) {
        throw new HttpsError("invalid-argument", "Utilizador inválido.");
      }

      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertCallerIsAdmin(callerRole);

      const trimmedUserId = targetUserId.trim();
      try {
        await auth.deleteUser(trimmedUserId);
      } catch (error) {
        const code = (error as { code?: string })?.code;
        if (code !== "auth/user-not-found") {
          logger.error("Failed to delete auth user.", {
            trimmedUserId,
            error,
          });
          throw new HttpsError("internal", "Falha ao apagar utilizador.");
        }
      }

      const batch = firestore.batch();
      batch.delete(firestore.doc(`users/${trimmedUserId}`));
      batch.delete(firestore.doc(`balances/${trimmedUserId}`));
      batch.delete(firestore.doc(`driverStatus/${trimmedUserId}`));
      batch.delete(firestore.doc(`driverVehicleAssignments/${trimmedUserId}`));
      batch.delete(firestore.doc(`driversPublic/${trimmedUserId}`));
      await batch.commit();

      try {
        await realtimeDb.ref(`driverLocations/${trimmedUserId}`).remove();
      } catch (error) {
        logger.warn("Failed to remove driver location.", {
          trimmedUserId,
          error,
        });
      }

      logger.info("Admin deleted user.", {
        trimmedUserId,
        requesterId,
      });

      return {userId: trimmedUserId};
    },
  );

  const setManagerPermissions = onCall(
    {
      region: "europe-southwest1",
    },
    async (request) => {
      const requesterId = requireAuthenticatedUid(request.auth);
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertCallerIsAdmin(callerRole);

      const payload = request.data as Record<string, unknown> | null;
      const userId = typeof payload?.userId === "string" ?
        payload.userId.trim() :
        "";
      if (!userId) {
        throw new HttpsError("invalid-argument", "Utilizador inválido.");
      }

      const userRef = firestore.doc(`users/${userId}`);
      const userSnapshot = await userRef.get();
      if (!userSnapshot.exists) {
        throw new HttpsError("not-found", "Utilizador não encontrado.");
      }
      const userData = userSnapshot.data() ?? {};
      const userRoleRaw = userData.role;
      const userRole = typeof userRoleRaw === "string" ?
        userRoleRaw.trim().toLowerCase() :
        "";
      if (userRole !== "manager") {
        throw new HttpsError(
          "failed-precondition",
          "Permissões de manager só podem ser aplicadas a utilizadores manager.",
        );
      }

      const permissions = normalizeManagerPermissionsInput(payload?.permissions);
      const authUser = await auth.getUser(userId);
      const mergedClaims = mergeClaimsWithManagerPermissions({
        existingClaims: authUser.customClaims ?? {},
        permissions,
      });
      const payloadSize = claimsByteSize(mergedClaims);
      if (payloadSize > 1000) {
        throw new HttpsError(
          "failed-precondition",
          "Payload de permissões excede o limite permitido.",
        );
      }

      await auth.setCustomUserClaims(userId, mergedClaims);
      await userRef.set(
        {
          managerPermissions: {
            ...permissions,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            updatedBy: requesterId,
          },
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      logger.info("Manager permissions updated.", {
        userId,
        requesterId,
        payloadSize,
        permissions,
      });
      return { ok: true };
    },
  );

  const requestPasswordHelp = onCall(
    {
      region: "europe-southwest1",
      enforceAppCheck: true,
    },
    async (request) => {
      const supportPhone = await fetchSupportPhone({
        firestore,
      });
      const normalizedIdentifier = normalizeEmailOrLogin(
        (request.data as Record<string, unknown> | null)?.emailOrLogin,
      );
      const identifierHash = hashIdentifier(normalizedIdentifier);
      logger.info("Processing password help request.", {
        appCheckValidated: request.app != null,
        identifierHash,
        supportPhoneConfigured: supportPhone != null,
      });
      if (!normalizedIdentifier) {
        logger.warn("Password help request ignored because identifier is empty.", {
          appCheckValidated: request.app != null,
          identifierHash,
        });
        return {
          ok: true,
          supportPhone,
        };
      }

      let requestCreated = false;
      let requestId: string | null = null;
      try {
        const authUser = await resolveAuthUserByEmail({
          auth,
          email: normalizedIdentifier,
        });
        if (authUser != null) {
          const supportRequest = await upsertPasswordHelpRequest({
            firestore,
            userId: authUser.uid,
            fallbackDisplayName: authUser.displayName ?? null,
            fallbackEmail: authUser.email ?? null,
          });
          requestCreated = supportRequest.created;
          requestId = supportRequest.requestId;
          await notifyOpsPasswordHelpRequest({
            firestore,
            messaging,
            requestId: supportRequest.requestId,
            userId: authUser.uid,
            displayName: supportRequest.displayName,
            email: supportRequest.email,
            role: supportRequest.role,
          });
        }
      } catch (error) {
        logger.error("Password help request processing failed.", {
          identifierHash,
          appCheckValidated: request.app != null,
          error,
        });
      }

      logger.info("Password help request processed.", {
        appCheckValidated: request.app != null,
        identifierHash,
        requestCreated,
        requestId,
      });
      return {
        ok: true,
        supportPhone,
      };
    },
  );

  const resolvePasswordHelpRequest = onCall(
    {
      region: "europe-southwest1",
    },
    async (request) => {
      const requesterId = requireAuthenticatedUid(request.auth);
      const callerRole = await resolveCallerRole({
        firestore,
        auth: request.auth,
      });
      assertCallerIsOps(callerRole);
      assertManagerPermission({
        role: callerRole,
        authToken: request.auth?.token ?? null,
        permission: "rp",
        context: "resolvePasswordHelpRequest",
      });

      const payload = request.data as Record<string, unknown> | null;
      const requestId = typeof payload?.requestId === "string" ?
        payload.requestId.trim() :
        "";
      if (!requestId) {
        throw new HttpsError("invalid-argument", "Pedido de suporte inválido.");
      }

      const supportRequestRef = firestore.doc(`supportRequests/${requestId}`);
      const snapshot = await supportRequestRef.get();
      if (!snapshot.exists) {
        throw new HttpsError("not-found", "Pedido de suporte não encontrado.");
      }
      const userIdRaw = snapshot.data()?.userId;
      const userId = typeof userIdRaw === "string" ? userIdRaw.trim() : "";

      await supportRequestRef.set(
        {
          status: "resolved",
          resolvedAt: admin.firestore.FieldValue.serverTimestamp(),
          resolvedBy: requesterId,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true },
      );

      if (userId) {
        const userRef = firestore.doc(`users/${userId}`);
        const userSnapshot = await userRef.get();
        if (userSnapshot.exists) {
          await userRef.set(
            {
              support: {
                passwordHelp: {
                  status: "resolved",
                  resolvedAt: admin.firestore.FieldValue.serverTimestamp(),
                  resolvedBy: requesterId,
                  updatedAt: admin.firestore.FieldValue.serverTimestamp(),
                },
              },
            },
            { merge: true },
          );
        }
      }

      logger.info("Password help request resolved.", {
        requestId,
        requesterId,
        resolveActor: callerRole,
        userId: userId || null,
      });
      return {
        ok: true,
      };
    },
  );

  const syncPublicTariffFromAdmin = onDocumentWritten(
    {
      document: "tariffs/admin_default",
      region: "europe-southwest1",
    },
    async (event) => {
      const snapshot = event.data?.after;
      if (!snapshot?.exists) {
        logger.error("Admin tariff ausente; sync de public_default cancelado.", {
          sourcePath: "tariffs/admin_default",
        });
        return;
      }
      const data = snapshot.data();
      if (!data || typeof data !== "object") {
        logger.error("Admin tariff payload inválido para sync.", {
          path: snapshot.ref.path,
        });
        return;
      }
      const normalizedPayload = normalizeValue(data);
      if (!isRecord(normalizedPayload)) {
        logger.error("Admin tariff payload não pôde ser normalizado.", {
          path: snapshot.ref.path,
        });
        return;
      }
      const publicTariffRef = firestore.doc("tariffs/public_default");
      const currentPublicSnapshot = await publicTariffRef.get();
      const currentPublicData = currentPublicSnapshot.data() ?? {};
      if (
        stableSerialize(currentPublicData) === stableSerialize(normalizedPayload)
      ) {
        logger.info("Public tariff já está sincronizado com admin_default.", {
          sourcePath: snapshot.ref.path,
          targetPath: publicTariffRef.path,
        });
        return;
      }
      await publicTariffRef.set(normalizedPayload);
      logger.info("Public tariff synced from admin_default.", {
        sourcePath: snapshot.ref.path,
        targetPath: publicTariffRef.path,
      });
    },
  );

  return {
    adminDeleteUser,
    setManagerPermissions,
    requestPasswordHelp,
    resolvePasswordHelpRequest,
    syncPublicTariffFromAdmin,
  };
}

function normalizeEmailOrLogin(value: unknown): string {
  if (typeof value !== "string") {
    return "";
  }
  return value.trim().toLowerCase();
}

function hashIdentifier(value: string): string {
  if (!value) {
    return "empty";
  }
  return createHash("sha256").update(value).digest("hex").slice(0, 16);
}

async function fetchSupportPhone(params: {
  firestore: admin.firestore.Firestore;
}): Promise<string | null> {
  const { firestore } = params;
  try {
    const snapshot = await firestore.doc("config/support").get();
    const supportPhone = snapshot.data()?.supportPhone;
    if (typeof supportPhone !== "string") {
      return null;
    }
    const normalized = supportPhone.trim();
    return normalized.length > 0 ? normalized : null;
  } catch (error) {
    logger.error("Failed to read support config while handling password help.", {
      error,
    });
    return null;
  }
}

async function resolveAuthUserByEmail(params: {
  auth: admin.auth.Auth;
  email: string;
}): Promise<admin.auth.UserRecord | null> {
  const { auth, email } = params;
  try {
    return await auth.getUserByEmail(email);
  } catch (error) {
    const code = (error as { code?: string } | null)?.code ?? "";
    if (code === "auth/user-not-found") {
      return null;
    }
    throw error;
  }
}

async function upsertPasswordHelpRequest(params: {
  firestore: admin.firestore.Firestore;
  userId: string;
  fallbackDisplayName: string | null;
  fallbackEmail: string | null;
}): Promise<{
  requestId: string;
  created: boolean;
  displayName: string | null;
  email: string | null;
  role: string | null;
}> {
  const { firestore, userId, fallbackDisplayName, fallbackEmail } = params;
  const userSnapshot = await firestore.doc(`users/${userId}`).get();
  const userData = userSnapshot.data() ?? {};
  const role = typeof userData.role === "string" ? userData.role.trim() : null;
  const displayName = resolveDisplayName({
    fromUserDoc: userData.name,
    fallbackDisplayName,
  });
  const email = resolveEmail({
    fromUserDoc: userData.email,
    fallbackEmail,
  });

  const existingOpenRequestQuery = await firestore
    .collection("supportRequests")
    .where("userId", "==", userId)
    .where("status", "==", "open")
    .limit(1)
    .get();
  const existingOpenRequest = existingOpenRequestQuery.docs[0] ?? null;

  const supportRequestRef = existingOpenRequest?.ref ??
    firestore.collection("supportRequests").doc();
  const created = existingOpenRequest == null;
  await supportRequestRef.set(
    {
      userId,
      role,
      displayName,
      email,
      status: "open",
      requestedAt: admin.firestore.FieldValue.serverTimestamp(),
      requestedBy: "forgot_password",
      resolvedAt: admin.firestore.FieldValue.delete(),
      resolvedBy: admin.firestore.FieldValue.delete(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );

  if (userSnapshot.exists) {
    await firestore.doc(`users/${userId}`).set(
      {
        support: {
          passwordHelp: {
            status: "open",
            requestedAt: admin.firestore.FieldValue.serverTimestamp(),
            requestedBy: "forgot_password",
            resolvedAt: admin.firestore.FieldValue.delete(),
            resolvedBy: admin.firestore.FieldValue.delete(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
        },
      },
      { merge: true },
    );
  } else {
    logger.warn("Skipping users password help note because users doc is missing.", {
      userId,
    });
  }

  return {
    requestId: supportRequestRef.id,
    created,
    displayName,
    email,
    role,
  };
}

async function notifyOpsPasswordHelpRequest(params: {
  firestore: admin.firestore.Firestore;
  messaging: admin.messaging.Messaging;
  requestId: string;
  userId: string;
  displayName: string | null;
  email: string | null;
  role: string | null;
}): Promise<void> {
  const {
    firestore,
    messaging,
    requestId,
    userId,
    displayName,
    email,
    role,
  } = params;
  const targets = await fetchNotificationTargetsByRoles({
    firestore,
    roles: ["admin", "manager"],
  });
  if (targets.length === 0) {
    logger.warn("Password help request notification skipped: no ops targets.", {
      requestId,
      userId,
    });
    return;
  }

  const label = displayName ?? email ?? userId;
  const dispatchStats = await dispatchNotificationToTargets({
    firestore,
    messaging,
    targets,
    message: {
      notification: {
        title: "Pedido de ajuda para palavra-passe",
        body: `Utilizador ${label} pediu ajuda para recuperar acesso.`,
      },
      data: {
        type: "ops.password_help_request",
        requestId,
        userId,
        userRole: role ?? "unknown",
      },
    },
    context: "password_help_request",
  });
  logger.info("Password help request notification dispatched.", {
    requestId,
    userId,
    notificationTargets: dispatchStats.targetUsers,
    tokenCount: dispatchStats.tokenCount,
    successCount: dispatchStats.successCount,
    failureCount: dispatchStats.failureCount,
    invalidTokenRemovals: dispatchStats.invalidTokenRemovals,
  });
}

function resolveDisplayName(params: {
  fromUserDoc: unknown;
  fallbackDisplayName: string | null;
}): string | null {
  const { fromUserDoc, fallbackDisplayName } = params;
  if (typeof fromUserDoc === "string" && fromUserDoc.trim().length > 0) {
    return fromUserDoc.trim();
  }
  if (typeof fallbackDisplayName === "string" &&
      fallbackDisplayName.trim().length > 0) {
    return fallbackDisplayName.trim();
  }
  return null;
}

function resolveEmail(params: {
  fromUserDoc: unknown;
  fallbackEmail: string | null;
}): string | null {
  const { fromUserDoc, fallbackEmail } = params;
  if (typeof fromUserDoc === "string" && fromUserDoc.trim().length > 0) {
    return fromUserDoc.trim().toLowerCase();
  }
  if (typeof fallbackEmail === "string" && fallbackEmail.trim().length > 0) {
    return fallbackEmail.trim().toLowerCase();
  }
  return null;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value != null && typeof value === "object" && !Array.isArray(value);
}

function isFirestoreTimestamp(value: unknown): value is admin.firestore.Timestamp {
  return value instanceof admin.firestore.Timestamp;
}

function isFirestoreGeoPoint(value: unknown): value is admin.firestore.GeoPoint {
  return value instanceof admin.firestore.GeoPoint;
}

function isPassthroughValue(value: unknown): boolean {
  return (
    value instanceof Date ||
    isFirestoreTimestamp(value) ||
    isFirestoreGeoPoint(value)
  );
}

function normalizeValue(value: unknown): unknown {
  if (isPassthroughValue(value)) {
    return value;
  }
  if (Array.isArray(value)) {
    return value.map((entry) => normalizeValue(entry));
  }
  if (!isRecord(value)) {
    return value;
  }
  return Object.entries(value).reduce(
    (acc, [key, entry]) => {
      if (entry === undefined) {
        return acc;
      }
      acc[key] = normalizeValue(entry);
      return acc;
    },
    {} as Record<string, unknown>,
  );
}

function stableSerialize(value: unknown): string {
  return JSON.stringify(sortValue(value));
}

function sortValue(value: unknown): unknown {
  if (value instanceof Date) {
    return {
      __type: "date",
      iso: value.toISOString(),
    };
  }
  if (isFirestoreTimestamp(value)) {
    return {
      __type: "timestamp",
      seconds: value.seconds,
      nanoseconds: value.nanoseconds,
    };
  }
  if (isFirestoreGeoPoint(value)) {
    return {
      __type: "geopoint",
      latitude: value.latitude,
      longitude: value.longitude,
    };
  }
  if (Array.isArray(value)) {
    return value.map((entry) => sortValue(entry));
  }
  if (!isRecord(value)) {
    return value;
  }
  const sortedEntries = Object.entries(value).sort(([left], [right]) =>
    left.localeCompare(right),
  );
  return sortedEntries.reduce(
    (acc, [key, entry]) => {
      acc[key] = sortValue(entry);
      return acc;
    },
    {} as Record<string, unknown>,
  );
}
