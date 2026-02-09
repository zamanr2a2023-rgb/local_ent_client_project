import test from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp, doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';
import { createFirestoreTestEnvironment, getAuthedFirestore, getUnauthedFirestore } from '../src/firestoreTestEnvironment.js';
import { seedDocument } from '../src/firestoreSeeder.js';
import { cancellationPolicyFixture } from '../src/fixtures/configFixtures.js';
import { roleFixtures } from '../src/fixtures/roleFixtures.js';
import { balanceWriteFixtures } from '../src/fixtures/roleWriteFixtures.js';
import { buildTripFixture } from '../src/fixtures/tripFixtures.js';
import { tripCreateFixtures } from '../src/fixtures/tripCreateFixtures.js';

let testEnv;

test.before(async () => {
  testEnv = await createFirestoreTestEnvironment();
});

test.after(async () => {
  await testEnv.cleanup();
});

test.beforeEach(async () => {
  await testEnv.clearFirestore();
});

async function seedRole({ uid, role }) {
  await seedDocument(testEnv, ['users', uid], { role });
}

test('permite leitura de viagens para cliente, condutor e admin', async () => {
  const otherClient = { uid: 'client-2', role: 'client' };

  await Promise.all([
    seedRole(roleFixtures.client),
    seedRole(roleFixtures.driver),
    seedRole(roleFixtures.admin),
    seedRole(otherClient)
  ]);

  await seedDocument(
    testEnv,
    ['trips', 'trip-1'],
    buildTripFixture({
      clientId: roleFixtures.client.uid,
      assignedDriverId: roleFixtures.driver.uid,
      status: 'REQUESTED'
    })
  );

  const clientDb = getAuthedFirestore(testEnv, roleFixtures.client);
  const driverDb = getAuthedFirestore(testEnv, roleFixtures.driver);
  const adminDb = getAuthedFirestore(testEnv, roleFixtures.admin);
  const otherDb = getAuthedFirestore(testEnv, otherClient);

  await assertSucceeds(getDoc(doc(clientDb, 'trips', 'trip-1')));
  await assertSucceeds(getDoc(doc(driverDb, 'trips', 'trip-1')));
  await assertSucceeds(getDoc(doc(adminDb, 'trips', 'trip-1')));
  await assertFails(getDoc(doc(otherDb, 'trips', 'trip-1')));
});

test('valida criação de viagens por função', async () => {
  await Promise.all(tripCreateFixtures.map((fixture) => seedRole(fixture)));

  await Promise.all(
    tripCreateFixtures.map(async (fixture) => {
      const db = getAuthedFirestore(testEnv, fixture);
      const tripData = buildTripFixture({
        clientId: fixture.uid,
        assignedDriverId: roleFixtures.driver.uid,
        status: 'REQUESTED'
      });
      const action = setDoc(doc(db, 'trips', `trip-create-${fixture.uid}`), tripData);

      if (fixture.shouldAllow) {
        await assertSucceeds(action);
      } else {
        await assertFails(action);
      }
    })
  );
});

test('bloqueia updates diretos de cliente em trips, mesmo para campos de estado', async () => {
  await Promise.all([
    seedRole(roleFixtures.client),
    seedRole(roleFixtures.driver)
  ]);

  await seedDocument(
    testEnv,
    ['trips', 'trip-2'],
    buildTripFixture({
      clientId: roleFixtures.client.uid,
      assignedDriverId: roleFixtures.driver.uid,
      status: 'REQUESTED'
    })
  );

  const clientDb = getAuthedFirestore(testEnv, roleFixtures.client);

  await assertFails(
    updateDoc(doc(clientDb, 'trips', 'trip-2'), {
      status: 'CANCELLED_BY_CLIENT',
      cancelledAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z')),
      updatedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z'))
    })
  );
});

test('bloqueia updates diretos de condutor em trips e mantém admin autorizado', async () => {
  await Promise.all([
    seedRole(roleFixtures.client),
    seedRole(roleFixtures.driver),
    seedRole(roleFixtures.admin)
  ]);

  await seedDocument(
    testEnv,
    ['trips', 'trip-3'],
    buildTripFixture({
      clientId: roleFixtures.client.uid,
      assignedDriverId: roleFixtures.driver.uid,
      status: 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE'
    })
  );

  const driverDb = getAuthedFirestore(testEnv, roleFixtures.driver);
  const adminDb = getAuthedFirestore(testEnv, roleFixtures.admin);

  await assertFails(
    updateDoc(doc(driverDb, 'trips', 'trip-3'), {
      status: 'DRIVER_ACCEPTED',
      driverAcceptedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z')),
      updatedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z'))
    })
  );

  await assertSucceeds(
    updateDoc(doc(adminDb, 'trips', 'trip-3'), {
      status: 'DRIVER_ACCEPTED',
      driverAcceptedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z')),
      updatedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z'))
    })
  );
});

test('restringe ajustes de saldo apenas a admin', async () => {
  await Promise.all(balanceWriteFixtures.map((fixture) => seedRole(fixture)));

  await Promise.all(
    balanceWriteFixtures.map(async (fixture) => {
      const db = getAuthedFirestore(testEnv, fixture);
      const action = setDoc(doc(db, 'balances', fixture.uid), {
        balanceCents: 2500,
        debtLimitCents: -2000,
        createdAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z')),
        updatedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z'))
      });

      if (fixture.shouldAllow) {
        await assertSucceeds(action);
      } else {
        await assertFails(action);
      }
    })
  );
});

test('permite leitura de configuração de cancelamento para utilizadores autenticados', async () => {
  await seedRole(roleFixtures.client);
  await seedDocument(
    testEnv,
    ['config', 'cancellation_policy'],
    cancellationPolicyFixture
  );

  const authedDb = getAuthedFirestore(testEnv, roleFixtures.client);
  const unauthedDb = getUnauthedFirestore(testEnv);

  await assertSucceeds(getDoc(doc(authedDb, 'config', 'cancellation_policy')));
  await assertFails(getDoc(doc(unauthedDb, 'config', 'cancellation_policy')));
});


test('protege users de condutor e expõe apenas driversPublic', async () => {
  const otherClient = { uid: 'client-2', role: 'client' };

  await Promise.all([
    seedRole(roleFixtures.driver),
    seedRole(roleFixtures.client),
    seedRole(otherClient),
    seedRole(roleFixtures.admin)
  ]);

  await seedDocument(testEnv, ['users', roleFixtures.driver.uid], {
    role: 'driver',
    name: 'Condutor Privado',
    phone: '+351900000000',
    createdAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z')),
    updatedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z'))
  });

  await seedDocument(testEnv, ['driversPublic', roleFixtures.driver.uid], {
    initials: 'CP',
    displayName: 'CP',
    rating: 4.9,
    updatedAt: Timestamp.fromDate(new Date('2024-01-02T00:00:00Z'))
  });

  const clientDb = getAuthedFirestore(testEnv, roleFixtures.client);
  const otherDb = getAuthedFirestore(testEnv, otherClient);
  const adminDb = getAuthedFirestore(testEnv, roleFixtures.admin);

  await assertFails(getDoc(doc(clientDb, 'users', roleFixtures.driver.uid)));
  await assertFails(getDoc(doc(otherDb, 'users', roleFixtures.driver.uid)));
  await assertSucceeds(getDoc(doc(adminDb, 'users', roleFixtures.driver.uid)));

  await assertSucceeds(getDoc(doc(clientDb, 'driversPublic', roleFixtures.driver.uid)));
  await assertSucceeds(getDoc(doc(otherDb, 'driversPublic', roleFixtures.driver.uid)));
});
