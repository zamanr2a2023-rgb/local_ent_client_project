# Source of Truth: Reservations

## Objetivo do domínio
- Permitir planeamento antecipado de viagens one-off com ativação operacional posterior.
- Reutilizar o mesmo core de reserva para duas origens ativas:
  - `internal_staff`
  - `package`

## Modelo canónico
- Coleção ativa: `reservations/{reservationId}`.
- Não existe `reservationSeries` no produto ativo.
- Não existe recorrência no contrato ativo.
- Estados ativos: `scheduled`, `pending`, `confirmed`, `cancelled`, `failed`, `completed`.

## Contrato partilhado
- Campos obrigatórios para as origens ativas:
  - `source`
  - `clientId`
  - `assignedDriverId`
  - `scheduledAt`
  - `scheduledDayKey`
  - `scheduledMinutesLocal`
  - `pickup`
  - `destination`
  - `transportType`
  - `status`
  - `createdAt`
  - `updatedAt`
- `pickup` e `destination` usam o contrato `TripLocation`.
- `transportType` usa snapshot leve `{ id, name }`.
- `assignedDriverId` é o motorista planeado/preferido da reserva.

## Campos por origem
- `internal_staff` exige adicionalmente:
  - `createdByUserId`
  - `createdByRole`
- `package` mantém os campos específicos do booking:
  - `vehicleId`
  - `packageId`
  - `packageBookingId`
  - `packageLegType`

## Ownership e UX
- `client` não cria, não lê, não edita e não cancela reservas.
- `admin` e `manager` com `vt + vd + vc` gerem reservas `internal_staff` no backoffice.
- O workspace operacional mostra apenas reservas futuras `internal_staff`.
- O formulário operacional exige:
  - cliente
  - motorista
  - data/hora
  - recolha
  - destino
  - tipo de transporte
- O `driver` continua a consumir reservas atribuídas no fluxo já existente de eventos do dia.
- Reservas `package` não são editadas no workspace operacional; continuam backend-managed.

## Workflow canónico
1. Um utilizador `admin` ou `manager` elegível cria uma reserva `internal_staff`.
2. O sistema valida disponibilidade do motorista selecionado reutilizando as regras existentes de conflitos de motorista/viatura/janela temporal.
3. A reserva fica persistida com `source = internal_staff` e com os metadados do criador.
4. O motorista atribuído vê a reserva como compromisso futuro no fluxo existente.
5. O job diário `activateReservationsForDay` tenta ativar reservas `internal_staff` one-off.
6. Na ativação:
   - tenta primeiro o `assignedDriverId` planeado;
   - se esse motorista/viatura já não estiver utilizável, faz fallback para o algoritmo atual de auto-seleção;
   - `package` continua fora deste job e usa o fluxo dedicado de ativação por leg.

## Invariantes de negócio
- Cada reserva ativa tem sempre `clientId`, `assignedDriverId`, `scheduledAt`, localizações válidas e `transportType`.
- `internal_staff` tem sempre identidade explícita de quem criou a reserva.
- `package` não é forçado a carregar `createdBy*`.
- A reserva não pode ser criada com conflito de disponibilidade conhecido para o motorista/viatura escolhidos.
- A ativação não deve criar viagens duplicadas para o mesmo `reservationId`.
- O fallback na ativação não transforma `assignedDriverId` em hard assignment; é apenas preferência operacional.

## Regras de autorização
- `client`: sem acesso a `reservations` e sem acesso a `reservationSeries`.
- `driver`: pode ler apenas reservas onde `assignedDriverId == request.auth.uid`.
- `admin`: pode ler reservas e gerir reservas `internal_staff`.
- `manager`: pode ler/criar/editar reservas `internal_staff` apenas com `vt + vd + vc`.
- `package` permanece backend-managed.

## Integrações e dependências
- Firestore:
  - `reservations`
  - `trips`
  - `tripEvents`
  - `audit`
- Functions:
  - `activateReservationsForDay`
  - `activateTripPackageLeg`
- Notificações:
  - falha de ativação de reserva one-off
  - notificações operacionais normais de package

## Fora de escopo
- Reservas recorrentes.
- Reatribuição manual avançada.
- Substituição automática complexa fora do fallback já existente de ativação.
- Gestão self-service de reservas pelo cliente.

## Referências de implementação
- `lib/features/trips/domain/entities/reservation.dart`
- `lib/features/trips/domain/entities/reservation_source.dart`
- `lib/features/trips/data/mappers/reservation_firestore_mapper.dart`
- `lib/features/trips/data/repositories/reservation_repository_impl.dart`
- `lib/features/admin/presentation/screens/operational_reservations_screen.dart`
- `lib/features/admin/presentation/screens/operational_reservation_form_screen.dart`
- `functions/src/trips/buildTripsFunctions.ts`
- `firestore.rules`
