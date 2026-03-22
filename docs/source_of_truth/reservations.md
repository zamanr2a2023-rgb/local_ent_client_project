# Source of Truth: Reservations

## Objetivo do domínio
- Permitir planeamento antecipado de viagens, incluindo séries recorrentes semanais, e ativação operacional no dia/hora agendados.

## Entidades e contratos
- Entidade: `Reservation` (ocorrência) com `clientId`, `scheduledAt`, `pickup`, `destination`, `transportType`, `status`.
- Origem operacional da reserva:
  - fluxo normal/agendado;
  - `source = package` para legs de `tripPackageBookings`.
- Reserva de package (`reservations/pkg_${bookingId}_${legType}`):
  - mantém o mesmo contrato operacional de janela/conflito;
  - acrescenta `source`, `packageBookingId`, `packageId`, `packageLegType`, `assignedDriverId`, `vehicleId`.
- Estados: `scheduled`, `pending`, `confirmed`, `cancelled`, `failed`, `completed`.
- Série recorrente: `reservationSeries/{seriesId}` com `clientId`, `name`, `timeZone`, `localTime`, `daysOfWeek`, `startDateLocal`, `endDateLocal`, `reminderOffsetsMinutes`, `notifyAtStart`, `status`.
- Ocorrência recorrente em `reservations/{reservationId}`:
  - `isRecurring`, `recurrenceSeriesId`, `recurrenceName`, `occurrenceKey`
  - `recurrenceTimeZone`, `localDateKey`, `localTime`
  - `recurrenceDaysOfWeek`, `recurrenceStartDateLocal`, `recurrenceEndDateLocal`
  - `nextReminderAt`, `nextReminderStage`, `nextReminderOffsetMinutes`
  - `reminderSentAtByOffsetMinutes`, `startReminderSentAt`
  - `reminderClaim`, `lastReminderFailureAt`, `lastReminderFailureCode`
- IDs determinísticos:
  - `reservationId = ${seriesId}_${YYYYMMDD}`
  - `occurrenceKey = YYYY-MM-DD` na timezone da série.

## Contrato temporal e DST
- Timezone canónica da v2: `Europe/Lisbon`.
- Contrato temporal da série é local-first (`localTime`, `startDateLocal`, `endDateLocal`, `daysOfWeek`) com materialização UTC em `scheduledAt`.
- Política DST:
  - hora local inválida (salto da primavera): avança para o próximo minuto válido.
  - hora local ambígua (outono): usa a primeira ocorrência local.

## Workflow canónico
1. Cliente cria série recorrente via callable `createRecurringReservationSeries`.
2. Backend valida contrato semanal, gera ocorrências (até 90 dias) e grava em volume com `BulkWriter`.
3. Cliente pode gerir a série via:
   - `updateRecurringReservationSeries` (future-only)
   - `cancelRecurringReservationSeries` (future-only em estados não finais).
4. Reminder job minutely processa apenas ocorrências elegíveis por `nextReminderAt` em janela curta `now-2m .. now+1m`.
5. Scheduler diário `activateReservationsForDay` mantém ativação operacional às `05:00` em `Europe/Lisbon`.
6. Na criação da viagem a partir da reserva, o pricing lock é resolvido a partir de `scheduledAt` projetado para `Europe/Lisbon`.
7. Fluxo de viagem após ativação mantém o comportamento canónico existente, sem reavaliar o multiplicador temporal depois do lock inicial.
8. Package bookings reutilizam o mesmo core de reservas:
   - cada leg cria de imediato uma `Reservation` autoritativa com capacidade reservada;
   - a ativação do leg é feita por `activateTripPackageLeg` via Cloud Tasks;
   - o job diário ignora reservas com `source = package`.

## Reminder pipeline (recorrência)
- Orquestração por `nextReminderAt` (sem varrimento amplo por horas).
- Claim atómico em transação:
  - `reminderClaim = { claimId, claimedAt, leaseExpiresAt }`
  - lease default: `3 minutos`, com reclaim após expiração (stale-claim recovery).
- Envio ocorre fora da transação (idempotência garantida no documento).
- Finalização:
  - sucesso: marca `sentAt`, recalcula próximo reminder e limpa claim.
  - falha: grava `lastReminderFailureAt`/`lastReminderFailureCode`, limpa claim e agenda retry com backoff controlado.

## UX de seleção de destino (reserva)
- O ecrã de destino da reserva reutiliza o mesmo fluxo de pesquisa manual do pedido imediato.
- Antes de escrever, o cliente vê até `3` destinos recentes provenientes de viagens `completed`.
- A lista não repete destinos com a mesma morada normalizada.
- Ao escrever no campo, as sugestões recentes são ocultadas e a UI usa autocomplete de Places.
- O autocomplete textual usa o endpoint legacy de Places Autocomplete.
- Em `prod`, restringe a pesquisa a `Cabo Verde`.
- Em builds `debug` e no flavor `dev`, restringe a pesquisa a `Cabo Verde` e `Portugal` sem aplicar bias de localização.
- Em `prod`, quando a app já tem localização autorizada/disponível, usa essas coordenadas apenas como bias de ranking dentro dos países permitidos no ambiente ativo.
- O fluxo de autocomplete da reserva não pede nova permissão de localização; sem localização disponível, mantém apenas a restrição por país do ambiente ativo.
- O painel de seleção permite alternar entre `Recentes` e `Favoritos` (favoritos locais marcados na sessão).

## Entry points da reserva
- No dashboard do cliente, o atalho primário `Reservar viagem` abre diretamente `Nova reserva`.
- A lista de reservas continua acessível a partir do próprio fluxo de reserva através da ação `Ver reservas` no topo do formulário.

## Validação de inputs (UI)
- Formulário de reserva usa validação inline e submit bloqueado quando inválido.
- Em recorrência ativa, `name` da série é obrigatório (`trim`) com limites práticos de comprimento.
- No submit, o foco desloca para o primeiro campo inválido.

## Lista de reservas do cliente (Fase 1)
- Padrão UX de filtros:
  - barra superior com pesquisa textual, chips rápidos (`Todas`, `Próximas`, `Passadas`) e ordenação;
  - filtros avançados em bottom sheet (`status`, `dia da semana`, `intervalo de datas`).
  - quando existirem filtros ativos, a barra expõe `Repor filtros` sem obrigar a reabrir o bottom sheet.
- Estratégia híbrida:
  - Firestore aplica `clientId`, `status`, `scheduledAt range` e ordenação `scheduledAt asc|desc`.
  - pesquisa textual e filtro por `weekday` são aplicados localmente.
- Persistência local do estado de filtros ativa para `clientReservations`.
- O ecrã mantém sempre a barra de filtros visível, mesmo quando a lista fica vazia.
- Em vazio causado por filtros ativos, a recuperação canónica é:
  - ação inline `Repor filtros` na barra;
  - CTA complementar `Ajustar filtros` no empty state.

## Invariantes de negócio
- Reserva exige `clientId`, `scheduledAt` e localizações válidas.
- Ativação respeita janela temporal e disponibilidade de motorista/veículo.
- Packages não podem contornar a matriz de disponibilidade:
  - o mesmo `assignedDriverId` não pode sobrepor outra reserva ativa;
  - o mesmo `vehicleId` não pode sobrepor outra reserva ativa.
- Reserva não deve gerar viagens duplicadas para o mesmo agendamento.
- A reserva não usa a hora de execução do job para pricing:
  - `scheduledAt` é a fonte autoritativa;
  - `time_range` e `holiday` são avaliados em `Europe/Lisbon` a partir do instante absoluto persistido em `scheduledAt`;
  - o snapshot resultante fica congelado para toda a vida da viagem.
- Série recorrente:
  - frequência inicial suportada: semanal;
  - limite máximo de horizonte: `90 dias`;
  - `daysOfWeek` dentro de `1..7`;
  - offsets de reminder canónicos em escrita: `1..60`, únicos, descendentes, máximo `5`, fallback `[30]`;
  - dados legacy com offsets `>60` continuam legíveis para runtime, mas bloqueiam nova gravação até correção.

## Regras de autorização
- Cliente gere as próprias reservas.
- Cliente não escreve diretamente reservas de package; esses documentos são backend-only.
- Criação/edição/cancelamento de série recorrente é backend-only (callables).
- Campos operacionais de reminder são backend-only.
- Operações de ativação/falha continuam server-side (scheduler/functions).
- Admin tem capacidade de leitura/gestão operacional.

## Integrações e dependências
- Firestore: `reservationSeries`, `reservations`, `trips`, `tripEvents`, `audit`.
- Functions scheduler: `activateReservationsForDay`.
- Functions scheduler minutely: `sendRecurringReservationReminders`.
- Functions task queue: `activateTripPackageLeg`.
- Notificações para reminders e falhas de ativação.

## Estados de erro e edge cases
- Sem localização válida de motoristas na janela de ativação.
- Sem motorista/viatura elegível para a reserva.
- Dados de reserva incompletos (`clientId`, `scheduledAt`, pickup/destination).
- Falha de envio FCM não pode bloquear reminders futuros (claim com lease + retry).
- Execução duplicada/paralela de scheduler/callables deve manter deduplicação atómica.

## Fora de escopo
- Reagendamento automático inteligente em massa.
- Recorrência mensal/anual e exceções avançadas de calendário.

## Desvios do baseline MVP
- Introdução de recorrência semanal server-side com série separada e ocorrências materializadas.

## Referências de implementação
- `lib/features/trips/domain/entities/reservation.dart`
- `lib/features/trips/domain/entities/reservation_recurrence_metadata.dart`
- `lib/features/trips/domain/entities/reservation_recurring_series_draft.dart`
- `lib/features/trips/domain/entities/reservation_status.dart`
- `lib/features/trips/data/repositories/reservation_repository_impl.dart`
- `lib/features/client/presentation/providers/destination_step_provider.dart`
- `functions/src/reservations/buildRecurringReservationFunctions.ts`
- `functions/src/trips/buildTripsFunctions.ts` (ativação diária + composition)
- `functions/src/reservations/buildReservationsJobs.ts`
- `functions/src/schedules/buildSchedules.ts`
- `functions/src/index.ts` (composition root/export surface)
