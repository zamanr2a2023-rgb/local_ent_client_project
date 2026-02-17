# Source of Truth: Reservations

## Objetivo do domínio
- Permitir planeamento antecipado de viagens e ativação operacional no dia/hora agendados.

## Entidades e contratos
- Entidade: `Reservation` com `clientId`, `scheduledAt`, `pickup`, `destination`, `transportType`, `status`.
- Estados: `scheduled`, `pending`, `confirmed`, `cancelled`, `failed`, `completed`.

## Workflow canónico
1. Cliente cria/edita reserva.
2. Scheduler `activateReservationsForDay` procura reservas elegíveis na janela do dia.
3. Sistema tenta converter reserva em viagem operacional.
4. Reserva é marcada como `confirmed` quando ativada com sucesso.
5. Em falha operacional, reserva é marcada como `failed` e pode gerar notificação ao cliente.

## UX de seleção de destino (reserva)
- O ecrã de destino da reserva reutiliza o mesmo fluxo de pesquisa manual do pedido imediato.
- Antes de escrever, o cliente vê até `3` destinos recentes provenientes de viagens `completed`.
- A lista não repete destinos com a mesma morada normalizada.
- Ao escrever no campo, as sugestões recentes são ocultadas e a UI usa autocomplete de Places.

## Invariantes de negócio
- Reserva exige `clientId`, `scheduledAt` e localizações válidas.
- Ativação respeita janela temporal e disponibilidade de motorista/veículo.
- Reserva não deve gerar viagens duplicadas para o mesmo agendamento.

## Regras de autorização
- Cliente gere as próprias reservas.
- Operações de ativação/falha são server-side (scheduler/functions).
- Admin tem capacidade de leitura/gestão operacional.

## Integrações e dependências
- Firestore: `reservations`, `trips`, `tripEvents`, `audit`.
- Functions scheduler: `activateReservationsForDay`.
- Notificações para falhas de ativação.

## Estados de erro e edge cases
- Sem localização válida de motoristas na janela de ativação.
- Sem motorista/viatura elegível para a reserva.
- Dados de reserva incompletos (`clientId`, `scheduledAt`, pickup/destination).

## Fora de escopo
- Reagendamento automático inteligente em massa.
- Gestão de recorrência complexa (semanal/mensal com exceções avançadas).

## Desvios do baseline MVP
- Nenhum desvio funcional intencional relevante identificado neste domínio.

## Referências de implementação
- `lib/features/trips/domain/entities/reservation.dart`
- `lib/features/trips/domain/entities/reservation_status.dart`
- `lib/features/trips/data/repositories/reservation_repository_impl.dart`
- `lib/features/client/presentation/providers/destination_step_provider.dart`
- `functions/src/trips/buildTripsFunctions.ts` (job de ativação/falha)
- `functions/src/reservations/buildReservationsJobs.ts`
- `functions/src/schedules/buildSchedules.ts`
- `functions/src/index.ts` (composition root/export surface)
