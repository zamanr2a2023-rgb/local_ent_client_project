# Source of Truth: Notifications

## Objetivo do domínio
- Entregar notificações operacionais relevantes a cliente e motorista em eventos críticos.

## Entidades e contratos
- Evento no app: `NotificationEvent` + `NotificationEventType`.
- Tokens FCM por utilizador em `users/{uid}/fcmTokens/{token}`.
- Token inclui estado de ativação e `tokenExpiresAt` para limpeza automática.

## Workflow canónico
1. App inicializa FCM e obtém token.
2. Token é registado/atualizado em Firestore.
3. Backend envia notificações em eventos de viagem e eventos administrativos.
4. Tokens expirados ou inválidos são limpos por rotina agendada.

## Regras de entrega e elegibilidade
- Notificação depende de token ativo e não expirado.
- Notificações são disparadas por eventos de negócio (atribuição, unfulfilled, reserva falhada, eventos admin).
- Falha de envio individual não deve interromper o fluxo operacional principal.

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

## Fora de escopo
- Segmentação avançada por campanhas de marketing.
- Preferências avançadas de canal por tipo de notificação.

## Desvios do baseline MVP
- Nenhum desvio funcional intencional relevante identificado neste domínio.

## Referências de implementação
- `lib/core/data/firebase/firebase_messaging_initializer.dart`
- `lib/features/notifications/data/repositories/notification_token_repository_impl.dart`
- `lib/features/notifications/domain/entities/notification_event_type.dart`
- `functions/src/notifications/buildNotificationsFunctions.ts`
- `functions/src/notifications/eventReminderEvaluator.ts`
- `functions/src/trips/buildTripsFunctions.ts` (dispatch partilhado)
- `functions/src/index.ts` (composition root/export surface)
