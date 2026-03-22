# Source of Truth: Trip Packages

## Objetivo do domínio
- Vender pacotes pré-pagos com preço fixo e destino fixo sem criar um motor paralelo de reserva/dispatch.
- Manter o booking como agregado comercial e reutilizar o núcleo operacional existente de `reservations` e `trips`.

## Entidades e contratos
- Catálogo: `tripPackages/{packageId}`
  - `name`, `description`, `photoUrl`
  - `destination`
  - `transportType`
  - `oneWayPrice`, `roundTripPrice`
  - `minimumLeadTimeMinutes`, `minimumReturnGapMinutes`, `activationLeadTimeMinutes`
  - `snapshotVersion`, `checkoutCopy`, `isActive`
  - `createdAt`, `createdBy`, `updatedAt`, `updatedBy`
- Booking comercial: `tripPackageBookings/{bookingId}`
  - `clientId`, `packageId`, `packageSnapshot`
  - `pickup`, `outboundPickupAt`, `returnPickupAt`
  - `mode`, `status`, `refundStatus`
  - `chargedAmount`, `refundedAmount`
  - `createdAt`, `updatedAt`
- Legs espelhados no booking: `tripPackageBookings/{bookingId}/legs/{legId}`
  - `legId`: `outbound` ou `return`
  - `status`, `pickupAt`, `pickup`, `dropoff`
  - `transportType`
  - `reservationId`, `assignedDriverId`, `vehicleId`
  - `activationAt`, `tripId`
  - `createdAt`, `updatedAt`
- Hold operacional autoritativo:
  - `reservations/pkg_${bookingId}_${legType}`
  - `source = package`
  - `packageBookingId`, `packageId`, `packageLegType`
  - `assignedDriverId`, `vehicleId`

## Snapshot comercial
- O booking guarda snapshot imutável do pacote no momento da compra.
- O snapshot inclui:
  - `packageId`, `packageSnapshotVersion`
  - `name`, `description`, `photoUrl`
  - `destination`, `transportType`
  - `oneWayPrice`, `roundTripPrice`
  - `minimumLeadTimeMinutes`, `minimumReturnGapMinutes`, `activationLeadTimeMinutes`
  - `refundPolicy`
  - `checkoutCopy`
- Edições futuras do catálogo não alteram bookings já confirmados.

## Workflow canónico
1. `admin` ou `manager` com permissão `tp` cria/edita um pacote em `tripPackages`.
2. O cliente abre `Pacotes` a partir do dashboard, escolhe um pacote e define recolha + horário(s).
3. `confirmTripPackageBooking` valida:
   - pacote ativo;
   - antecedência mínima;
   - ida e volta no mesmo dia;
   - volta pelo menos `30` minutos após a ida;
   - saldo projetado dentro da regra financeira canónica;
   - capacidade para todos os legs.
4. A confirmação cria numa única transação:
   - `tripPackageBookings/{bookingId}`;
   - `tripPackageBookings/{bookingId}/legs/{legId}`;
   - `reservations/pkg_${bookingId}_${legType}`;
   - débito imediato em `balances/{clientId}`;
   - movimento determinístico em `balance_adjustments`.
5. Cada leg agenda uma Cloud Task para `activateTripPackageLeg` em `pickupAt - activationLeadTimeMinutes`.
6. Na ativação:
   - reutiliza a reserva autoritativa;
   - tenta exatamente uma reatribuição controlada se o par reservado ficar indisponível;
   - cria o `Trip` canónico com id determinístico `pkg_${bookingId}_${legType}`.
7. O estado do `Trip` sincroniza o leg e, por derivação, o estado do booking.

## Regras de capacidade e dispatch
- Package legs reutilizam as mesmas invariantes de `reservations`:
  - `buildReservationWindow(...)`
  - `windowsOverlap(...)`
  - `ACTIVE_RESERVATION_STATUSES`
  - conflito por `assignedDriverId` ou `vehicleId`
- Um pacote só pode ser vendido se todos os legs conseguirem reservar um par real `driver + vehicle`.
- O job diário `activateReservationsForDay` não ativa reservas `source=package`; esses legs são ativados apenas pela Task dedicada.

## Regras financeiras
- O pacote é cobrado integralmente na confirmação.
- O checkout usa a mesma regra de saldo das viagens:
  - `balanceAfterMinor >= -creditLimitMinor`
- Não existe bypass específico para packages.
- Se não existir `balances/{clientId}` válido, a compra falha.
- IDs de ledger são determinísticos:
  - débito: `trip_package_booking_${bookingId}_charge`
  - reembolso total: `trip_package_booking_${bookingId}_refund_full`
  - reembolso da volta: `trip_package_booking_${bookingId}_refund_return`
- Trips cobertas por pacote nunca criam uma segunda cobrança ao cliente.

## Política de cancelamento e refund
- Cancelamento total self-service:
  - permitido apenas enquanto o leg `outbound` estiver `reserved`
  - efeito: booking `cancelled`, refund `full`
- Cancelamento self-service da volta:
  - permitido apenas em bookings `partiallyUsed`
  - exige `outbound = completed` e `return = reserved`
  - refund parcial = `roundTripPrice - oneWayPrice`
- Depois de um leg entrar em ativação ou opsException, não existe cancelamento self-service desse leg em v1.

## Contrato de estados
- Booking:
  - `confirmed`: legs ativos reservados, sem refund
  - `partiallyUsed`: ida concluída e volta ainda ativa
  - `partiallyCancelled`: volta cancelada com refund parcial
  - `completed`: todos os legs não cancelados concluídos
  - `cancelled`: cancelamento total antes da ativação da ida
  - `opsException`: leg com falha operacional pendente de resolução
- Refund status:
  - `none`
  - `partial`
  - `full`
- Leg:
  - `reserved`
  - `activating`
  - `tripCreated`
  - `cancelled`
  - `completed`
  - `opsException`

## OpsException
- Um leg entra em `opsException` quando:
  - falha o agendamento da task;
  - a reatribuição controlada falha;
  - a criação do `Trip` falha;
  - o `Trip` gerado termina em estado operacional inválido para o contrato do pacote (`NO_DRIVERS_AVAILABLE`, cancelamentos, `NO_SHOW`).
- Efeitos:
  - `tripPackageBookings.status = opsException`
  - `tripPackageBookings/{bookingId}/legs/{legId}.status = opsException`
  - `reservations/pkg_${bookingId}_${legType}.status = failed`
  - emissão de alerta operacional para managers
- A resolução é operacional e não automática.

## Permissões e superfícies
- `admin`: gere catálogo de packages.
- `manager`: gere catálogo de packages apenas com claim `tp`.
- `client`: lê packages ativos, confirma bookings próprios, cancela booking completo elegível e cancela a volta elegível.
- Dashboard do cliente:
  - mantém os atalhos principais existentes;
  - adiciona entrada secundária `Pacotes`.

## Fora de escopo
- Reagendamento de package confirmado.
- Edição de booking após confirmação.
- Refund automático em `opsException`.

## Referências de implementação
- `lib/features/trip_packages/`
- `functions/src/trips/buildTripsFunctions.ts`
- `firestore.rules`
- `firestore.indexes.json`
