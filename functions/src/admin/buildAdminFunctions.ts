import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";
import {
  assertCallerIsAdmin,
  resolveCallerRole,
  requireAuthenticatedUid,
} from "../shared/auth/rbacRoleResolver";

export type AdminFunctions = {
  adminDeleteUser: ReturnType<typeof onCall>;
  syncPublicTariffFromAdmin: ReturnType<typeof onDocumentWritten>;
};

export function buildAdminFunctions(params: {
  firestore: admin.firestore.Firestore;
  realtimeDb: admin.database.Database;
  auth: admin.auth.Auth;
}): AdminFunctions {
  const {firestore, realtimeDb, auth} = params;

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
      await publicTariffRef.set(normalizedPayload, { merge: true });
      logger.info("Public tariff synced from admin_default.", {
        sourcePath: snapshot.ref.path,
        targetPath: publicTariffRef.path,
      });
    },
  );

  return {
    adminDeleteUser,
    syncPublicTariffFromAdmin,
  };
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value != null && typeof value === "object" && !Array.isArray(value);
}

function normalizeValue(value: unknown): unknown {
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
