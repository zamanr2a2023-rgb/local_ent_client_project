export const cancellationPolicyPublicFixture = {
  gracePeriodMinutes: 2,
  cancellationFee: 1.5,
  currency: 'EUR'
};

export const cancellationPolicyAdminFixture = {
  gracePeriodMinutes: 2,
  lateWindowMinutes: 10,
  noShowWindowMinutes: 5,
  cancellationFee: 1.5,
  currency: 'EUR'
};

export const publicTariffFixture = {
  id: 'public_default',
  baseCents: 350,
  perKmCents: 120,
  perMinCents: 45,
  perWaitMinCents: 15
};

export const adminTariffFixture = {
  id: 'admin_default',
  baseCents: 350,
  perKmCents: 120,
  perMinCents: 45,
  perWaitMinCents: 15,
  debtLimitCents: -2000
};
