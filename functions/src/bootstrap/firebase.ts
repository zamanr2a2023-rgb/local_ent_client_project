import * as admin from "firebase-admin";

let isInitialized = false;

export function ensureFirebaseAdminInitialized(): void {
  if (admin.apps.length === 0) {
    admin.initializeApp();
  }
  isInitialized = true;
}

function ensureInitialized(): void {
  if (!isInitialized) {
    ensureFirebaseAdminInitialized();
  }
}

export function getFirestore(): admin.firestore.Firestore {
  ensureInitialized();
  return admin.firestore();
}

export function getRealtimeDb(): admin.database.Database {
  ensureInitialized();
  return admin.database();
}

export function getMessaging(): admin.messaging.Messaging {
  ensureInitialized();
  return admin.messaging();
}

export function getAuth(): admin.auth.Auth {
  ensureInitialized();
  return admin.auth();
}

export { admin };
