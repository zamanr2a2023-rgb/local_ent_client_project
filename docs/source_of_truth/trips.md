# Source of Truth: Trips

## Objetivo do domínio
- Orquestrar o ciclo de vida operacional da viagem desde pedido até fecho financeiro.
- Garantir consistência entre app e backend para estados, eventos e ações críticas.

## Entidades e contratos
- Entidade central: `Trip` (`lib/features/trips/domain/entities/trip.dart`).
- Estados canónicos: `TripState` (`requested`, `driverAssignedWaitingAcceptance`, `driverAccepted`, `driverDeclined`, `noDriversAvailable`, `driverEnRoute`, `driverArrived`, `inTrip`, `arrivedDestination`, `extensionWindow`, `cancelledByClient`, `cancelledByDriver`, `noShow`, `completed`, `chargeApplied`).
- Contrato canónico de transições: `contracts/trip_state_machine/transitions.json`.
- Pagamento: `TripPaymentStatus` (`none`, `pending`, `paid`, `failed`).
- Extensão: `TripExtensionStatus` (`none`, `requested`, `accepted`, `declined`).
- Sobretaxa manual: `TripSurchargeStatus` (`none`, `requested`, `approved`, `rejected`).
- Cancelamento: `TripCancellationActor` e `TripCancellationType`.

## Workflow canónico
1. Cliente cria pedido por `requestTrip`.
2. Backend persiste `trips/{tripId}` em `REQUESTED`.
3. Trigger atribui motorista/viatura e avança para `DRIVER_ASSIGNED_WAITING_ACCEPTANCE`.
4. Ações críticas usam callables (`transitionTripState`, `cancelTrip`, `requestTripExtension`, `respondTripExtension`, `handleTripFinancialAction`).
5. Viagem progride até `COMPLETED`.
6. Finalização financeira atualiza recibo/saldo e fecha em `CHARGE_APPLIED`.

## Invariantes de negócio
- Transições só são válidas se `from -> to` existir na matriz canónica.
- Self-transition é inválida.
- Estados terminais não aceitam novas transições.
- Paridade entre Dart e TypeScript é obrigatória e validada por `scripts/check_trip_state_parity.dart`.

## Regras de autorização
- Operações críticas são executadas por callables autenticadas.
- Firestore Rules limitam leitura/escrita por papel e participação na viagem.
- `admin` e `manager` têm operações adicionais de suporte (com limites por regra/callable).

## Integrações e dependências
- Firestore: `trips`, `tripEvents`, `audit`, `balances`.
- RTDB: `driverLocations` para tracking operacional durante estados ativos.
- Functions: orquestração e validações transacionais.
- Notifications: dispatch de eventos de viagem para cliente/motorista.

## Estados de erro e edge cases
- `NO_DRIVERS_AVAILABLE` quando não há candidato válido.
- `NO_SHOW` em fluxos de ausência do cliente.
- `LIMIT_EXCEEDED` pode bloquear pedido/finalização financeira.
- Falhas de cobrança mantêm histórico de falha e fluxo de retry controlado.

## Fora de escopo
- Otimização avançada de despacho multi-objetivo.
- Algoritmos de ETA preditivo dedicados.

## Desvios do baseline MVP
- `manager` mantém capacidade operacional de suporte em subset de ações críticas.

## Referências de implementação
- `contracts/trip_state_machine/transitions.json`
- `scripts/check_trip_state_parity.dart`
- `lib/features/trips/domain/services/trip_state_machine.dart`
- `functions/src/trips/tripStateMachineCallables.ts`
- `functions/src/trips/buildTripsFunctions.ts`
- `functions/src/index.ts` (composition root/export surface)
