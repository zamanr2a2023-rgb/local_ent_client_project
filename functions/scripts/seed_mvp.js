const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

const DEFAULT_PROJECT_ID = 'local-transport-482015';

const users = {
  admin: {
    email: 'admin.qa@localtransport.test',
    password: 'Admin123!@#',
    role: 'admin',
    name: 'Admin QA',
    phone: '+351910000001',
    isActive: true,
  },
  driverOne: {
    email: 'driver1.qa@localtransport.test',
    password: 'Driver123!@#',
    role: 'driver',
    name: 'Motorista QA 1',
    phone: '+351910000011',
    isActive: true,
    availability: true,
  },
  driverTwo: {
    email: 'driver2.qa@localtransport.test',
    password: 'Driver123!@#',
    role: 'driver',
    name: 'Motorista QA 2',
    phone: '+351910000022',
    isActive: true,
    availability: true,
  },
  clientOne: {
    email: 'cliente1.qa@localtransport.test',
    password: 'Cliente123!@#',
    role: 'client',
    name: 'Cliente QA 1',
    phone: '+351910000101',
    isActive: true,
  },
  clientTwo: {
    email: 'cliente2.qa@localtransport.test',
    password: 'Cliente123!@#',
    role: 'client',
    name: 'Cliente QA 2',
    phone: '+351910000202',
    isActive: true,
  },
};

const driverLocations = {
  driverOne: {
    lat: 38.7223,
    lng: -9.1393,
  },
  driverTwo: {
    lat: 38.7369,
    lng: -9.1427,
  },
};

const balances = {
  clientOne: {
    balanceCents: 5000,
    debtLimitCents: -2000,
  },
  clientTwo: {
    balanceCents: -1900,
    debtLimitCents: -2000,
  },
};

const vehicle = {
  id: 'vehicle_mvp_1',
  plate: 'AA-00-BB',
  model: 'Dacia Sandero',
  capacity: 4,
  isActive: true,
  notes: 'Veículo MVP QA',
  defaultTransportType: {
    id: 'economy',
    name: 'Economy',
  },
};

const cancellationPolicy = {
  preArrivalFeeCents: 150,
  postArrivalFeeCents: 300,
  noShowFeeCents: 500,
  noShowMinutes: 8,
};

function resolveProjectId() {
  const envProjectId =
    process.env.FIREBASE_PROJECT_ID ||
    process.env.GCLOUD_PROJECT ||
    process.env.GOOGLE_CLOUD_PROJECT;
  if (envProjectId) {
    return envProjectId;
  }

  const config = process.env.FIREBASE_CONFIG;
  if (config) {
    try {
      const parsed = JSON.parse(config);
      if (parsed.projectId) {
        return parsed.projectId;
      }
    } catch (error) {
      console.warn('Seed MVP: FIREBASE_CONFIG inválido.', error);
    }
  }

  const firebasercPath = path.resolve(__dirname, '..', '..', '.firebaserc');
  if (fs.existsSync(firebasercPath)) {
    try {
      const content = fs.readFileSync(firebasercPath, 'utf8');
      const parsed = JSON.parse(content);
      const defaultProject = parsed?.projects?.default;
      if (defaultProject) {
        return defaultProject;
      }
    } catch (error) {
      console.warn('Seed MVP: falha a ler .firebaserc.', error);
    }
  }

  return DEFAULT_PROJECT_ID;
}

function resolveDatabaseUrl(projectId) {
  if (process.env.FIREBASE_DATABASE_URL) {
    return process.env.FIREBASE_DATABASE_URL;
  }
  if (process.env.FIREBASE_DATABASE_EMULATOR_HOST) {
    return `http://${process.env.FIREBASE_DATABASE_EMULATOR_HOST}?ns=${projectId}`;
  }
  return undefined;
}

function formatDate(date) {
  const year = date.getUTCFullYear().toString().padStart(4, '0');
  const month = (date.getUTCMonth() + 1).toString().padStart(2, '0');
  const day = date.getUTCDate().toString().padStart(2, '0');
  return `${year}-${month}-${day}`;
}

async function ensureUser(profile) {
  let userRecord;
  try {
    userRecord = await admin.auth().getUserByEmail(profile.email);
    console.log(`Seed MVP: utilizador encontrado ${profile.email}.`);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') {
      throw error;
    }
  }

  if (!userRecord) {
    userRecord = await admin.auth().createUser({
      email: profile.email,
      password: profile.password,
      displayName: profile.name,
    });
    console.log(`Seed MVP: utilizador criado ${profile.email}.`);
  } else {
    await admin.auth().updateUser(userRecord.uid, {
      password: profile.password,
      displayName: profile.name,
    });
    console.log(`Seed MVP: utilizador atualizado ${profile.email}.`);
  }

  await admin.auth().setCustomUserClaims(userRecord.uid, {
    role: profile.role,
  });

  return userRecord.uid;
}

async function upsertUserProfile(uid, profile) {
  const userRef = admin.firestore().doc(`users/${uid}`);
  const snapshot = await userRef.get();
  const existing = snapshot.data();
  const createdAt = existing?.createdAt || admin.firestore.FieldValue.serverTimestamp();

  const payload = {
    role: profile.role,
    name: profile.name,
    phone: profile.phone,
    isActive: profile.isActive,
    availability: profile.availability,
    createdAt,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  await userRef.set(payload, { merge: true });
  console.log(`Seed MVP: perfil gravado para ${uid}.`);
}

async function upsertDriverStatus(driverId) {
  await admin
    .firestore()
    .doc(`drivers/${driverId}/status`)
    .set({ isAvailable: true }, { merge: true });
  console.log(`Seed MVP: estado do motorista ${driverId} atualizado.`);
}

async function upsertBalance(clientId, balance) {
  await admin.firestore().doc(`balances/${clientId}`).set(
    {
      balanceCents: balance.balanceCents,
      debtLimitCents: balance.debtLimitCents,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  console.log(`Seed MVP: saldo atualizado para ${clientId}.`);
}

async function upsertVehicle(driverId) {
  await admin.firestore().doc(`vehicles/${vehicle.id}`).set(
    {
      driverId,
      plate: vehicle.plate,
      model: vehicle.model,
      capacity: vehicle.capacity,
      isActive: vehicle.isActive,
      notes: vehicle.notes,
      defaultTransportType: vehicle.defaultTransportType,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  console.log(`Seed MVP: veículo ${vehicle.id} gravado.`);
}

async function upsertTariff() {
  const holidayDate = formatDate(new Date());
  await admin.firestore().doc('tariffs/default').set(
    {
      baseCents: 250,
      perKmCents: 120,
      perMinCents: 30,
      perWaitMinCents: 10,
      penaltyFees: {
        lateCancellationCents: 250,
        noShowCents: 500,
      },
      multiplierRules: [
        {
          id: 'holiday',
          type: 'holiday',
          multiplier: 1.5,
          holidayDates: [holidayDate],
        },
      ],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  console.log(`Seed MVP: tarifa default com feriado ${holidayDate} gravada.`);
}

async function upsertCancellationPolicy() {
  await admin
    .firestore()
    .doc('config/cancellation_policy')
    .set(
      {
        ...cancellationPolicy,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  console.log('Seed MVP: política de cancelamento gravada.');
}

async function upsertDriverLocations(driverIds) {
  const databaseUrl = resolveDatabaseUrl(resolveProjectId());
  let realtimeDb;
  if (databaseUrl) {
    realtimeDb = admin.database();
  } else {
    console.warn(
      'Seed MVP: FIREBASE_DATABASE_URL não definido, a ignorar Realtime Database.',
    );
  }

  await Promise.all(
    Object.entries(driverIds).map(async ([key, driverId]) => {
      const location = driverLocations[key];
      if (!location) {
        return;
      }
      await admin
        .firestore()
        .doc(`driverLocations/${driverId}`)
        .set(
          {
            latitude: location.lat,
            longitude: location.lng,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true },
        );

      if (realtimeDb) {
        await realtimeDb.ref(`driverLocations/${driverId}`).set({
          lat: location.lat,
          lng: location.lng,
          updatedAt: Date.now(),
        });
      }
      console.log(`Seed MVP: localização gravada para ${driverId}.`);
    }),
  );
}

async function run() {
  const projectId = resolveProjectId();
  const databaseURL = resolveDatabaseUrl(projectId);

  if (admin.apps.length === 0) {
    admin.initializeApp({
      projectId,
      databaseURL,
    });
  }

  console.log(`Seed MVP: projeto ${projectId}.`);

  const adminId = await ensureUser(users.admin);
  const driverOneId = await ensureUser(users.driverOne);
  const driverTwoId = await ensureUser(users.driverTwo);
  const clientOneId = await ensureUser(users.clientOne);
  const clientTwoId = await ensureUser(users.clientTwo);

  await upsertUserProfile(adminId, users.admin);
  await upsertUserProfile(driverOneId, users.driverOne);
  await upsertUserProfile(driverTwoId, users.driverTwo);
  await upsertUserProfile(clientOneId, users.clientOne);
  await upsertUserProfile(clientTwoId, users.clientTwo);

  await upsertDriverStatus(driverOneId);
  await upsertDriverStatus(driverTwoId);

  await upsertBalance(clientOneId, balances.clientOne);
  await upsertBalance(clientTwoId, balances.clientTwo);

  await upsertVehicle(driverOneId);
  await upsertTariff();
  await upsertCancellationPolicy();

  await upsertDriverLocations({
    driverOne: driverOneId,
    driverTwo: driverTwoId,
  });

  console.log('Seed MVP: concluído com sucesso.');
}

run().catch((error) => {
  console.error('Seed MVP: falha na execução.', error);
  process.exitCode = 1;
});
