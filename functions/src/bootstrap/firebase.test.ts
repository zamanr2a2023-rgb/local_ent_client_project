import * as admin from "firebase-admin";
import { FieldValue } from "firebase-admin/firestore";
import { ensureFirebaseAdminInitialized } from "./firebase";

type FirestoreNamespaceCompat = typeof admin.firestore & {
  FieldValue?: typeof FieldValue;
};

function assert(condition: boolean, message: string): void {
  if (!condition) {
    throw new Error(message);
  }
}

function testEnsureFirebaseAdminInitializedAddsFieldValueCompat(): void {
  ensureFirebaseAdminInitialized();

  const firestoreNamespace =
    admin.firestore as FirestoreNamespaceCompat;

  assert(
    firestoreNamespace.FieldValue === FieldValue,
    "Expected bootstrap to expose Firestore FieldValue compatibility.",
  );
  assert(
    typeof firestoreNamespace.FieldValue?.serverTimestamp === "function",
    "Expected FieldValue.serverTimestamp to be available after bootstrap.",
  );
}

function main(): void {
  testEnsureFirebaseAdminInitializedAddsFieldValueCompat();
  // eslint-disable-next-line no-console
  console.log("bootstrap firebase tests passed.");
}

main();
