import * as admin from "firebase-admin";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";

const TIMESTAMP_FIELDS = [
  "createdAt",
  "requestedAt",
  "acceptedAt",
  "arrivedAt",
  "startedAt",
  "arrivedDestinationAt",
  "extensionWindowAt",
  "completedAt",
  "cancelledAt",
  "updatedAt",
];

const BATCH_LIMIT = 400;
const PAGE_LIMIT = 250;

function ensureFirebaseApp(): void {
  if (admin.apps.length === 0) {
    admin.initializeApp();
  }
}

function buildTripUpdates(
  data: FirebaseFirestore.DocumentData,
): Record<string, unknown> {
  const updates: Record<string, unknown> = {};
  const timestamps = data.timestamps;
  if (!data.status && data.state) {
    updates.status = data.state;
  }
  if (data.state) {
    updates.state = admin.firestore.FieldValue.delete();
  }
  if (timestamps && typeof timestamps === "object") {
    for (const field of TIMESTAMP_FIELDS) {
      if (data[field] == null && timestamps[field] != null) {
        updates[field] = timestamps[field];
      }
    }
    updates.timestamps = admin.firestore.FieldValue.delete();
  }
  return updates;
}

export const backfillTripCanonicalFields = onCall(
  {
    region: "europe-southwest1",
  },
  async (request) => {
    ensureFirebaseApp();
    if (!request.auth?.token?.admin) {
      logger.warn("Canonical trip backfill rejected: missing admin claim.", {
        uid: request.auth?.uid ?? null,
      });
      throw new HttpsError(
        "permission-denied",
        "Permissões insuficientes.",
      );
    }

    const firestore = admin.firestore();
    let lastDoc: FirebaseFirestore.QueryDocumentSnapshot | null = null;
    let scanned = 0;
    let updated = 0;
    logger.info("Starting trip canonical field backfill.");

    while (true) {
      let query = firestore
        .collection("trips")
        .orderBy(admin.firestore.FieldPath.documentId())
        .limit(PAGE_LIMIT);
      if (lastDoc) {
        query = query.startAfter(lastDoc);
      }
      const snapshot = await query.get();
      if (snapshot.empty) {
        break;
      }
      lastDoc = snapshot.docs[snapshot.docs.length - 1];
      scanned += snapshot.docs.length;

      let batch = firestore.batch();
      let batchCount = 0;
      for (const doc of snapshot.docs) {
        const updates = buildTripUpdates(doc.data());
        if (Object.keys(updates).length === 0) {
          continue;
        }
        batch.update(doc.ref, updates);
        batchCount += 1;
        updated += 1;
        if (batchCount >= BATCH_LIMIT) {
          await batch.commit();
          batch = firestore.batch();
          batchCount = 0;
        }
      }
      if (batchCount > 0) {
        await batch.commit();
      }
      logger.info("Trip canonical backfill batch completed.", {
        scanned,
        updated,
      });
    }

    logger.info("Trip canonical backfill finished.", {
      scanned,
      updated,
    });
    return { scanned, updated };
  },
);
