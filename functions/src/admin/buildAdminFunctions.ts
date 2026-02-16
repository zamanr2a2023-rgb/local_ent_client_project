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

  return {
    adminDeleteUser,
  };
}
