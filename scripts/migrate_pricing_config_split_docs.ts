import * as admin from 'firebase-admin';

if (admin.apps.length === 0) {
  admin.initializeApp();
}

const firestore = admin.firestore();
const DEFAULT_CURRENCY = 'EUR';

type FirestoreDoc = FirebaseFirestore.DocumentData | undefined;

function toMoney(amountMinor: number) {
  return {
    amountMinor,
    currency: DEFAULT_CURRENCY,
  };
}

function resolveMoney(
  nestedMoney: unknown,
  legacyMinor: unknown,
  fallbackMinor: number,
) {
  if (
    nestedMoney &&
    typeof nestedMoney === 'object' &&
    typeof (nestedMoney as Record<string, unknown>).amountMinor === 'number'
  ) {
    return nestedMoney as Record<string, unknown>;
  }
  if (typeof legacyMinor === 'number') {
    return toMoney(legacyMinor);
  }
  return toMoney(fallbackMinor);
}

async function readFirstExisting(paths: string[]): Promise<FirestoreDoc> {
  for (const path of paths) {
    const snapshot = await firestore.doc(path).get();
    if (snapshot.exists) {
      console.log(`Documento de origem encontrado: ${path}`);
      return snapshot.data();
    }
  }
  return undefined;
}

async function migrateTariffSplitDocs(): Promise<void> {
  const source = await readFirstExisting([
    'tariffs/default',
    'tariffs/public_default',
    'tariffs/admin_default',
  ]);

  const tariffPayload: Record<string, unknown> = {
    base: resolveMoney(source?.base, source?.baseCents, 250),
    perKm: resolveMoney(source?.perKm, source?.perKmCents, 120),
    perMinute: resolveMoney(source?.perMinute, source?.perMinCents, 30),
    perWaitMinute: resolveMoney(source?.perWaitMinute, source?.perWaitMinCents, 10),
    penaltyFees: {
      lateCancellation: resolveMoney(
        source?.penaltyFees?.lateCancellation,
        source?.penaltyFees?.lateCancellationCents,
        0,
      ),
      noShow: resolveMoney(
        source?.penaltyFees?.noShow,
        source?.penaltyFees?.noShowCents,
        0,
      ),
    },
    multiplierRules: Array.isArray(source?.multiplierRules)
      ? source?.multiplierRules
      : [],
    ...(source?.multipliers && typeof source.multipliers === 'object'
      ? { multipliers: source.multipliers }
      : {}),
    createdAt: source?.createdAt ?? admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  await firestore.doc('tariffs/public_default').set(tariffPayload, { merge: true });
  await firestore.doc('tariffs/admin_default').set(tariffPayload, { merge: true });
  console.log('Migração de tarifas concluída para public_default/admin_default.');
}

async function migrateCancellationPolicySplitDocs(): Promise<void> {
  const source = await readFirstExisting([
    'config/cancellation_policy',
    'config/cancellation_policy_public',
    'config/cancellation_policy_admin',
  ]);

  const legacyCancellationFeeCents =
    typeof source?.cancellationFee === 'number'
      ? Math.round(source.cancellationFee * 100)
      : 0;
  const payload: Record<string, unknown> = {
    preArrivalFee: resolveMoney(source?.preArrivalFee, source?.preArrivalFeeCents, 0),
    postArrivalFee: resolveMoney(
      source?.postArrivalFee,
      source?.postArrivalFeeCents,
      legacyCancellationFeeCents,
    ),
    noShowFee: resolveMoney(source?.noShowFee, source?.noShowFeeCents, 0),
    noShowMinutes:
      typeof source?.noShowMinutes === 'number'
        ? source.noShowMinutes
        : (typeof source?.gracePeriodMinutes === 'number'
            ? source.gracePeriodMinutes
            : 10),
    createdAt: source?.createdAt ?? admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  await firestore.doc('config/cancellation_policy_public').set(payload, { merge: true });
  await firestore.doc('config/cancellation_policy_admin').set(payload, { merge: true });
  console.log(
    'Migração de política de cancelamento concluída para cancellation_policy_public/admin.',
  );
}

async function main(): Promise<void> {
  await migrateTariffSplitDocs();
  await migrateCancellationPolicySplitDocs();
  console.log('Migração de split docs concluída com sucesso.');
}

main().catch((error) => {
  console.error('Falha na migração de split docs:', error);
  process.exitCode = 1;
});
