# Source of Truth: Notifications

## Objetivo do domínio
- Entregar notificações operacionais relevantes a cliente e motorista em eventos críticos.

## Entidades e contratos
- Evento no app: `NotificationEvent` + `NotificationEventType`.
- Evento de reminder de reserva recorrente:
  - `data.type = "client.reservation_reminder"`
  - `data.reservationId = <reservationId>`
  - `data.recurrenceSeriesId = <seriesId>`
  - `data.stage = "before" | "start"`
  - `data.offsetMinutes` opcional quando `stage="before"`
  - envio com `notification + data`.
- Evento operacional para gestão de frota/trips sem motorista:
  - `data.type = "ops.trip_unfulfilled"`
  - `data.tripId = <tripId>`
  - `data.unfulfilledReason = <reason>`
  - `data.status = "NO_DRIVERS_AVAILABLE"`
  - `reason` deve refletir causa operacional explícita (ex.: `no_locations_within_100km`, `nearby_drivers_busy`).
- Evento operacional para recuperação de password:
  - `data.type = "ops.password_help_request"`
  - `data.requestId = <supportRequestId>`
  - `data.userId = <uid>`
  - `data.userRole = <role>`
  - destinatários: todos os utilizadores com papel `admin` e `manager`.
- Evento administrativo agendado em `events/{eventId}` inclui:
  - `targetType` (`broadcast` ou `driver`).
  - `targetIds` (`string[]`) para eventos `driver`.
  - `reminderOffsetsMinutes` (`number[]`) com offsets em minutos antes de `scheduledAt`.
  - `reminderSentAtByOffsetMinutes` (`map<string, timestamp>`) para deduplicação por offset enviado.
- Tokens FCM por utilizador em `users/{uid}/fcmTokens/{token}`.
- Token inclui estado de ativação e `tokenExpiresAt` para limpeza automática.

## Workflow canónico
1. App inicializa FCM e obtém token.
2. Token é registado/atualizado em Firestore.
3. Backend envia notificações em eventos de viagem e eventos administrativos.
4. Tokens expirados ou inválidos são limpos por rotina agendada.
5. Reminder job de reservas recorrentes despacha lembretes por `nextReminderAt`.

## Regras de entrega e elegibilidade
- Notificação depende de token ativo e não expirado.
- Notificações são disparadas por eventos de negócio (atribuição, unfulfilled, reserva falhada, eventos admin).
- Reminders de reservas recorrentes são elegíveis quando:
  - `status in ["scheduled","pending","confirmed"]`
  - `nextReminderAt` dentro da janela `now-2m .. now+1m`.
- Quando a viagem transita para `NO_DRIVERS_AVAILABLE`, o backend envia alerta para todos os utilizadores com papel `manager`.
- Falha de envio individual não deve interromper o fluxo operacional principal.
- No fluxo de recuperação de password, falha de notificação não altera a resposta do callable (`{ok:true}`), para manter anti-enumeração e previsibilidade operacional.
- Reminders de eventos administrativos para motoristas (`targetType=driver|broadcast`) usam offsets por evento.
- Em eventos `driver`, o backend notifica todos os IDs incluídos em `targetIds`.
- Contrato `targetId` (singular) foi removido do runtime.
- Normalização canónica de offsets:
  - faixa válida em escrita: `1..60` minutos
  - máximo: `5` offsets por evento
  - ordenação descendente e valores únicos
  - UI do Admin Events mostra offsets em ordem crescente apenas para apresentação
  - fallback: `[15]` quando ausente/inválido
  - leitura runtime tolera offsets legacy até `180` para não quebrar reminders existentes
- Cálculo por bandas:
  - para offsets `[60,30,15]`: `diff=50` envia `60`, `diff=20` envia `30`, `diff=10` envia `15`.
  - `diff<=0` não envia reminder.
  - offset já presente em `reminderSentAtByOffsetMinutes` não é reenviado.

## Regras de autorização
- Cada utilizador só manipula os próprios tokens.
- Emissão de notificações para múltiplos utilizadores é backend-only.

## Integrações e dependências
- Firebase Messaging no app.
- Firestore para persistência de tokens.
- Cloud Functions para dispatch e limpeza.

## Estados de erro e edge cases
- Token indisponível no dispositivo.
- Token inválido/removido pelo provider.
- Utilizador sem tokens ativos no momento do evento.
- Corrida entre dispatch e remoção TTL/manual de evento: updates de estado pós-envio devem tolerar `not-found`.
- Reprocessamento/retry de trigger: cálculo de lembrete deve usar snapshot fresco do documento antes do envio.
- Reexecução de scheduler/callable: dedupe é transacional por claim com lease/reclaim e marcações de envio no documento.
- Envio multicast usa lotes de até `500` tokens por chamada FCM.
- Evento `driver` sem `targetIds` válido é ignorado com log explícito.

## Fora de escopo
- Segmentação avançada por campanhas de marketing.
- Preferências avançadas de canal por tipo de notificação.

## Desvios do baseline MVP
- Nenhum desvio funcional intencional relevante identificado neste domínio.

## Referências de implementação
- `lib/core/data/firebase/firebase_messaging_initializer.dart`
- `lib/features/notifications/data/repositories/notification_token_repository_impl.dart`
- `lib/features/notifications/domain/entities/notification_event_type.dart`
- `lib/features/notifications/data/mappers/notification_event_mapper.dart`
- `lib/features/notifications/presentation/widgets/notification_banner_listener.dart`
- `functions/src/notifications/buildNotificationsFunctions.ts`
- `functions/src/notifications/eventReminderEvaluator.ts`
- `functions/src/reservations/buildRecurringReservationFunctions.ts`
- `functions/src/trips/buildTripsFunctions.ts` (dispatch partilhado)
- `functions/src/index.ts` (composition root/export surface)
