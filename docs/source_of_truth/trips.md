# Source of Truth: Trips

## Objetivo do domínio
- Orquestrar ciclo de vida da viagem do pedido ao fecho financeiro.
- Garantir paridade de regras entre app e backend.

## Estados canónicos
- `requested`
- `driverAssignedWaitingAcceptance`
- `driverAccepted`
- `driverDeclined`
- `noDriversAvailable`
- `driverEnRoute`
- `driverArrived`
- `inTrip`
- `arrivedDestination`
- `extensionWindow`
- `completed`
- `chargeApplied`
- `cancelledByClient`
- `cancelledByDriver`
- `noShow`

## Contratos críticos (callables)
- `requestTrip`:
  - exige `tripData.pricingSnapshot.estimatedTotal: Money`.
- `cancelTrip`:
  - exige `fee: Money`.
  - `feeMinor` é rejeitado.
- `handleTripFinancialAction` com `action="propose_surcharge"`:
  - exige `amount: Money`.
  - `amountMinor` é rejeitado.
- `retryTripPayment` e `finalizeTripPayment`:
  - aplicam regra de limite com erro canónico `LIMIT_EXCEEDED`.

## Persistência financeira ativa
- `trips.finalCost` é `Money`.
- `trips.cancellation.fee` é `Money`.
- `trips.manualSurcharge.amount` é `Money`.
- `balance_adjustments.delta` é `Money`.

## Autoridade de decisão
- Backend é autoridade em elegibilidade e débito.
- Pre-check no cliente é apenas informativo.
- UI usa `failed-precondition` + `details.reason == "LIMIT_EXCEEDED"` para UX consistente.

## Invariantes
- Transições só são válidas se `from -> to` existir no contrato canónico.
- Moeda é obrigatória e validada em paths críticos.
- Operações entre moedas diferentes falham explicitamente.

## Referências de implementação
- `contracts/trip_state_machine/transitions.json`
- `scripts/check_trip_state_parity.dart`
- `functions/src/trips/tripStateMachineCallables.ts`
- `functions/src/trips/buildTripsFunctions.ts`
- `lib/features/trips/data/repositories/trip_repository_impl.dart`
