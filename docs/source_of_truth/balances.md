# Source of Truth: Balances

## Objetivo do domínio
- Controlar saldo e limite de dívida do cliente com regra financeira única.
- Garantir que o backend é autoridade final em elegibilidade e cobrança.

## Contrato monetário
- `balances/{clientId}`:
  - `balance: Money`
  - `debtLimit: Money`
- `balance_adjustments/{id}`:
  - `delta: Money`
- Contrato obrigatório: `{ amountMinor, currency }`.
- `currency` é obrigatória e operações exigem same-currency.
- Sem compat mode em runtime ativo.
- Leitura inválida de schema é erro explícito (não há normalização nem fallback de runtime).
- `createdAt` e `updatedAt` são obrigatórios e devem ser `timestamp`.

## Regra de limite
- Regra canónica: `balanceAfterMinor >= -creditLimitMinor`.
- `creditLimitMinor = abs(debtLimit.amountMinor)`.
- Violação gera `failed-precondition` com `details`:
  - `reason: "LIMIT_EXCEEDED"`
  - `operation`
  - `currency`
  - `balanceBeforeMinor`
  - `debitAmountMinor`
  - `balanceAfterMinor`
  - `creditLimitMinor`

## Autoridade backend
- Cliente pode fazer apenas pre-check informativo.
- Cliente não bloqueia decisão de negócio de saldo/limite.
- A decisão final vem sempre dos callables/backend.
- Backend e app assumem dados válidos após reset/seed; documentos inválidos são rejeitados.

## Referências de implementação
- `lib/features/client/domain/entities/balance.dart`
- `lib/features/client/domain/usecases/validate_trip_eligibility.dart`
- `lib/features/client/presentation/providers/trip_request_provider.dart`
- `functions/src/trips/buildTripsFunctions.ts`
- `docs/adr/0003-money-contract-and-minor-units.md`
- `docs/adr/0016-firestore-strict-read-validation.md`
