import * as admin from 'firebase-admin';

admin.initializeApp();

const firestore = admin.firestore();
const operationCurrency = 'EUR';

function toMoney(amountMinor: number, currency = operationCurrency) {
  return { amountMinor, currency };
}

async function migrateBalances(): Promise<void> {
  const snapshot = await firestore.collection('balances').get();
  for (const doc of snapshot.docs) {
    const data = doc.data();
    const updates: Record<string, unknown> = {};
    if (typeof data.balanceCents === 'number' && data.balance == null) {
      updates.balance = toMoney(data.balanceCents);
    }
    if (typeof data.debtLimitCents === 'number' && data.debtLimit == null) {
      updates.debtLimit = toMoney(data.debtLimitCents);
    }
    if (Object.keys(updates).length === 0) {
      continue;
    }
    updates.updatedAt = admin.firestore.FieldValue.serverTimestamp();
    await doc.ref.set(updates, { merge: true });
  }
}

async function migrateTariffs(): Promise<void> {
  const snapshot = await firestore.collection('tariffs').get();
  for (const doc of snapshot.docs) {
    const data = doc.data();
    const updates: Record<string, unknown> = {};
    if (typeof data.baseCents === 'number' && data.base == null) updates.base = toMoney(data.baseCents);
    if (typeof data.perKmCents === 'number' && data.perKm == null) updates.perKm = toMoney(data.perKmCents);
    if (typeof data.perMinCents === 'number' && data.perMinute == null) updates.perMinute = toMoney(data.perMinCents);
    if (typeof data.perWaitMinCents === 'number' && data.perWaitMinute == null) updates.perWaitMinute = toMoney(data.perWaitMinCents);
    if (data.penaltyFees && typeof data.penaltyFees === 'object') {
      const fees = data.penaltyFees as Record<string, unknown>;
      if (typeof fees.lateCancellationCents === 'number' && fees.lateCancellation == null) {
        updates['penaltyFees.lateCancellation'] = toMoney(fees.lateCancellationCents as number);
      }
      if (typeof fees.noShowCents === 'number' && fees.noShow == null) {
        updates['penaltyFees.noShow'] = toMoney(fees.noShowCents as number);
      }
    }
    if (Object.keys(updates).length === 0) continue;
    updates.updatedAt = admin.firestore.FieldValue.serverTimestamp();
    await doc.ref.set(updates, { merge: true });
  }
}

async function ensureGlobalCurrency(): Promise<void> {
  const ref = firestore.doc('settings/global');
  const before = await ref.get();
  const previousCurrency = before.data()?.operationCurrency;
  if (previousCurrency === operationCurrency) {
    return;
  }
  await ref.set(
    { operationCurrency, updatedAt: admin.firestore.FieldValue.serverTimestamp() },
    { merge: true },
  );
  await firestore.collection('audit').add({
    actionType: 'operation_currency_update',
    subject: 'settings/global',
    before: { operationCurrency: previousCurrency ?? null },
    after: { operationCurrency },
    reason: 'Migração para formato money',
    adminId: 'migration-script',
    adminName: 'migration-script',
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

async function main(): Promise<void> {
  await ensureGlobalCurrency();
  await migrateBalances();
  await migrateTariffs();
  console.log('Migração concluída.');
}

main().catch((error) => {
  console.error('Falha na migração:', error);
  process.exitCode = 1;
});
