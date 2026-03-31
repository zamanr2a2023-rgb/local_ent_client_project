# Source of Truth: Trip Packages

## Objetivo do domínio
- Vender um produto comercial fixo para um destino fixo.
- Permitir compra com `pickup`, `scheduledAt` e `transportType`, com cobrança única no checkout.
- Separar estado comercial (`tripPackageBookings`) de execução operacional (`reservations` e `trips`).

## Modelo canónico
- Template comercial: `tripPackages/{packageId}`
  - `name`
  - `photoUrl`
  - `description`
  - `destination: TripLocation`
  - `price: Money`
  - `allowedTransportTypes[{ id, name }]`
  - `isActive`, `archivedAt`, `snapshotVersion`, `createdAt`, `updatedAt`
- Booking comercial: `tripPackageBookings/{bookingId}`
  - `clientId`, `packageId`, `reservationId`, `tripId?`
  - `packageSnapshot`
  - `pickup`
  - `destinationSnapshot`
  - `scheduledAt`
  - `transportType`
  - `price`
  - `chargedAmount`
  - `refundedAmount`
  - `clientCancellationClosesAt`
  - `status = confirmed | cancelled | completed`
  - `refundStatus = none | full`
  - `cancellation = { reasonCode, reasonLabel?, cancelledAt, cancelledBy }`
  - `createdAt`, `updatedAt`
- Operação idempotente de checkout: `tripPackageBookingOperations/{operationId}`
  - `clientId`, `idempotencyKey`, `requestHash`
  - `status = pending | succeeded | failed`
  - `bookingId?`, `errorCode?`
  - `createdAt`, `updatedAt`

## Campos e conceitos removidos do produto ativo
- Não existe `tripPackageDepartures`.
- Não existe `seatCount`.
- Não existe ocupação partilhada.
- Não existe número mínimo de participantes.
- Não existem `operatingWeekdays`, `slotDefinitions`, horários fixos, reminders próprios, meeting point tardio nem legs `outbound/return`.
- `allowedTransportTypes` é obrigatório e não pode estar vazio.

## Workflow canónico
1. `admin` ou `manager` com claim `tp` cria/edita um template comercial simples em `tripPackages`.
2. O cliente vê apenas templates ativos e não arquivados no catálogo.
3. No detalhe do package, o cliente escolhe:
   - `pickup`
   - `scheduledAt`
   - `transportType` dentro de `allowedTransportTypes`
4. `confirmTripPackageBooking` valida:
   - package ativo e não arquivado;
   - `allowedTransportTypes` não vazio;
   - `scheduledAt >= now + 15min`;
   - viabilidade operacional mínima conservadora para `scheduledAt` e `transportType`.
5. A validação de viabilidade mínima é prudente e conservadora de planeamento:
   - exige pelo menos um candidato operacional compatível;
   - exclui conflitos conhecidos em `reservations` e `trips`;
   - não é promessa absoluta de dispatch final;
   - não usa heurísticas excessivamente restritivas que bloqueiem vendas válidas.
6. Se a validação passar, o backend executa numa operação idempotente:
   - débito imediato do package;
   - criação do `tripPackageBooking`;
   - criação da `reservation` com `source = package`;
   - registo de ativação operacional para `scheduledAt - 15min`.
7. Se `scheduledAt - 15min <= now` no momento da compra, a ativação corre imediatamente com o mesmo guard idempotente.
8. A ativação operacional:
   - seleciona `driver` e `vehicle`;
   - atualiza a `reservation`;
   - cria `Trip` package-covered sem nova cobrança;
   - persiste o linkage `booking -> reservation -> trip`.
9. Se a ativação falhar antes da execução, o outcome canónico é sempre:
   - booking `cancelled`
   - reservation `cancelled`
   - refund `full`
   - `reasonCode = operational_pre_execution_failed`
10. Quando a execução termina com sucesso, o booking transita para `completed`.

## Política de cancelamento
- Compra permitida apenas para `scheduledAt >= now + 15min`.
- `clientCancellationClosesAt = scheduledAt - 1h`.
- O cliente pode cancelar apenas enquanto `now < clientCancellationClosesAt`.
- Entre `15` e `60` minutos antes da viagem:
  - a compra continua permitida;
  - a UI mostra explicitamente que já não haverá cancelamento pelo cliente.
- Dentro da última hora o cliente não pode cancelar.
- Cancelamento administrativo explícito de booking futuro segue o mesmo outcome canónico pré-execução:
  - booking `cancelled`
  - reservation `cancelled`
  - refund `full`
  - `reasonCode` canónico

## Política de snapshots
- `tripPackageBookings` guarda snapshots autoritativos após a compra:
  - `packageSnapshot`
  - `destinationSnapshot`
  - `transportType`
  - `price`
- `reservations` guardam snapshots operacionais suficientes na criação.
- `trips` guardam snapshots suficientes na ativação.
- Alterações posteriores ao template do package ou aos metadados do transporte não reescrevem histórico, suporte nem reporting desses registos já comprados/ativados.

## Tempo canónico
- O timezone operacional canónico é `Europe/Lisbon`.
- `scheduledAt`, `clientCancellationClosesAt`, `scheduledDayKey`, `scheduledMinutesLocal` e o threshold de ativação `scheduledAt - 15min` são calculados e apresentados com a mesma base temporal canónica.
- A UI do cliente e do backoffice não deve depender de `toLocal()` implícito para lógica de negócio de packages.

## Regras financeiras
- O package é cobrado uma única vez no checkout.
- O `Trip` criado na ativação não gera novo débito.
- IDs de ledger são determinísticos:
  - débito: `trip_package_booking_${bookingId}_charge`
  - refund full: `trip_package_booking_${bookingId}_refund_full`
- `TripPackageCoverage` ou mecanismo equivalente existe apenas para impedir nova cobrança operacional.

## Notificações
- Eventos mínimos em scope:
  - `client.package_booking_confirmed`
  - `client.package_booking_cancelled`
  - `client.package_booking_refunded_pre_execution_failure`
  - `client.package_operational_update`
- Notificações são best-effort:
  - falha de envio não reverte compra, cancelamento, refund nem ativação.

## Lifecycle do template
- `isActive = false` bloqueia novas vendas.
- `archivedAt` remove o package do catálogo ativo e bloqueia novas vendas.
- `archive` e `delete` não invalidam bookings já confirmados por defeito.
- Hard delete remove apenas o template vivo em `tripPackages`; histórico comercial e operacional mantém-se.

## Permissões e superfícies
- `admin` e `manager(tp)`
  - criam, editam, ativam/desativam, arquivam e eliminam templates;
  - podem cancelar bookings futuros explicitamente.
- `client`
  - lê catálogo ativo;
  - confirma bookings próprios;
  - cancela os próprios bookings dentro da janela permitida;
  - consulta histórico e estado comercial/operacional do próprio booking.
- Firebase Storage
  - fotografias de templates usam `tripPackages/{packageId}/{fileName}`;
  - escrita é exclusiva de `admin` ou `manager(tp)`.

## Fora de escopo
- Qualquer conceito de package partilhado por departures.
- Ocupação, lugares, acompanhantes nominalizados ou capacidade persistida.
- Meeting point tardio.
- Legs `outbound/return`.
- Compatibilidade runtime com o modelo antigo.

## Referências de implementação
- `lib/features/trip_packages/`
- `functions/src/trip_packages/buildTripPackageFunctions.ts`
- `functions/src/trip_packages/tripPackagePolicy.ts`
- `functions/src/trip_packages/tripPackageTime.ts`
- `firestore.rules`
- `storage.rules`
- `firestore.indexes.json`
