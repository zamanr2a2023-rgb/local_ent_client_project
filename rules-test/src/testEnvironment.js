import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';

const DEFAULT_EMULATOR_HOST = '127.0.0.1';
const DEFAULT_EMULATOR_PORT = 8080;
const DEFAULT_PROJECT_ID = 'rules-test-local-transport';

const currentDir = dirname(fileURLToPath(import.meta.url));
const rulesPath = resolve(currentDir, '../../firestore.rules');

export async function createTestEnvironment() {
  const projectId = process.env.FIREBASE_PROJECT_ID ?? DEFAULT_PROJECT_ID;
  const host = process.env.FIRESTORE_EMULATOR_HOST ?? DEFAULT_EMULATOR_HOST;
  const port = Number.parseInt(process.env.FIRESTORE_EMULATOR_PORT ?? `${DEFAULT_EMULATOR_PORT}`, 10);

  console.info('[rules-test] Initializing Firestore emulator test environment.', {
    projectId,
    host,
    port,
    rulesPath
  });

  return initializeTestEnvironment({
    projectId,
    firestore: {
      host,
      port,
      rules: readFileSync(rulesPath, 'utf8')
    }
  });
}

export function getAuthedFirestore(testEnv, { uid }) {
  return testEnv.authenticatedContext(uid).firestore();
}

export function getUnauthedFirestore(testEnv) {
  return testEnv.unauthenticatedContext().firestore();
}
