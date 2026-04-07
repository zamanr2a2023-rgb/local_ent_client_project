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
  - `allowedTransportTypes[{ id, name, packagePriceMultiplierBasisPoints }]`
  - `isActive`, `archivedAt`, `snapshotVersion`, `createdAt`, `updatedAt`
- Booking comercial: `tripPackageBookings/{bookingId}`
  - `clientId`, `packageId`, `reservationId`, `tripId?`
  - `assignedDriverId?`, `assignedVehicleId?`
  - `packageSnapshot`
  - `pickup`
  - `destinationSnapshot`
  - `scheduledAt`
  - `transportType`
  - `price`
  - `priceAdjustmentMinor`
  - `chargedAmount`
  - `refundedAmount`
  - `clientCancellationClosesAt`
  - `status = confirmed | cancelled | completed`
  - `refundStatus = none | full`
  - `assignmentStatus = pending | assigned | failed`
  - `assignmentWindowStartsAt`
  - `nextAssignmentAttemptAt?`
  - `lastAssignmentAttemptAt?`
  - `assignmentAttemptsCount`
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
- `packagePriceMultiplierBasisPoints` é obrigatório em cada transporte permitido.
- `packagePriceMultiplierBasisPoints` usa semântica `10000 = 1.0000x`, com intervalo canónico `5000..30000`.

## Workflow canónico
1. `admin` ou `manager` com claim `tp` cria/edita um template comercial simples em `tripPackages`.
2. O cliente vê apenas templates ativos e não arquivados no catálogo.
3. No detalhe do package, o cliente escolhe:
   - `pickup` (`Recolha` na UI)
   - `scheduledAt`
   - `transportType` dentro de `allowedTransportTypes`
4. `confirmTripPackageBooking` valida:
   - package ativo e não arquivado;
   - `allowedTransportTypes` não vazio;
   - `scheduledAt >= now + 15min`;
   - `transportType` permitido;
   - `transportType.packagePriceMultiplierBasisPoints` presente e no intervalo canónico;
   - se `scheduledAt - now <= 60min`, disponibilidade imediata de motorista/viatura para confirmar a compra tardia.
5. Se a compra acontecer com mais de `60` minutos de antecedência, o backend executa numa operação idempotente:
   - recálculo server-side de `chargedAmount = roundHalfUp(price.amountMinor * packagePriceMultiplierBasisPoints / 10000)`;
   - débito imediato do package pelo `chargedAmount`;
   - criação do `tripPackageBooking`;
   - criação da `reservation` com `source = package` e sem `assignedDriverId`;
   - registo do início da janela operacional em `scheduledAt - 60min`.
6. Se a compra acontecer entre `15` e `60` minutos antes da viagem:
   - o backend tenta atribuição imediata de `driver` e `vehicle`;
   - se não encontrar candidato, a compra falha sem booking, reserva nem cobrança;
   - se encontrar candidato, confirma a compra e deixa a reserva já atribuída ao motorista.
7. A partir de `scheduledAt - 60min`, o job operacional tenta atribuição de `15 em 15` minutos enquanto:
   - o booking estiver `confirmed`;
   - a reserva continuar `scheduled`;
   - ainda não existir `assignedDriverId`;
   - `now < scheduledAt`.
8. Quando a atribuição acontece:
   - a `reservation` passa a ter `assignedDriverId` e `vehicleId`;
   - o booking reflete a atribuição em campos próprios;
   - o motorista recebe notificação best-effort;
   - a `Trip` ainda não é criada nesse momento.
9. A ativação operacional final continua separada da atribuição:
   - usa a reserva já atribuída;
   - cria `Trip` package-covered sem nova cobrança;
   - persiste o linkage `booking -> reservation -> trip`.
10. Se chegar ao `scheduledAt` sem atribuição, ou se a ativação falhar antes da execução, o outcome canónico é sempre:
   - booking `cancelled`
   - reservation `cancelled`
   - refund `full`
   - `reasonCode = operational_pre_execution_failed`
11. Quando a execução termina com sucesso, o booking transita para `completed`.

## Política de cancelamento
- Compra permitida apenas para `scheduledAt >= now + 15min`.
- `clientCancellationClosesAt = scheduledAt - 1h`.
- O cliente pode cancelar apenas enquanto `now < clientCancellationClosesAt`.
- Entre `15` e `60` minutos antes da viagem:
  - a compra continua permitida;
  - exige motorista disponível no momento do checkout;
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
  - `priceAdjustmentMinor`
  - `chargedAmount`
- Depois da compra, refunds, reporting, suporte e leitura operacional dependem apenas destes snapshots persistidos; alterações posteriores em `transport_types` não reavaliam bookings já confirmados.
- `reservations` guardam snapshots operacionais suficientes na criação.
- `trips` guardam snapshots suficientes na ativação.
- Alterações posteriores ao template do package ou aos metadados do transporte não reescrevem histórico, suporte nem reporting desses registos já comprados/ativados.

## Tempo canónico
- O timezone operacional canónico é `Europe/Lisbon`.
- `scheduledAt`, `clientCancellationClosesAt`, `scheduledDayKey`, `scheduledMinutesLocal`, o início da janela de atribuição `scheduledAt - 60min` e a ativação final `scheduledAt - 15min` são calculados e apresentados com a mesma base temporal canónica.
- A UI do cliente e do backoffice não deve depender de `toLocal()` implícito para lógica de negócio de packages.

## Regras financeiras
- O package é cobrado uma única vez no checkout.
- `price` é o preço base comercial do template.
- `priceAdjustmentMinor = chargedAmount.amountMinor - price.amountMinor`.
- `chargedAmount` é o valor final canónico cobrado no checkout.
- O cliente pode ver uma estimativa na app, mas o valor final é sempre recalculado no backend a partir do package e do transporte válidos.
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
  - `driver.package_booking_assigned`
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
