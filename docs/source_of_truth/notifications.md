# Source of Truth: Notifications

## Objetivo do domínio
- Entregar notificações operacionais relevantes a cliente, motorista e operações sem depender de polling manual.

## Eventos ativos
- Viagem para motorista:
  - `driver.new_trip_assigned`
  - `driver.client_extension_requested`
- Viagem para cliente:
  - `client.driver_assigned`
  - `client.driver_arrived`
  - `client.trip_unfulfilled`
  - `client.trip_completed_charged`
- Reserva one-off:
  - `client.reservation_failed`
- Operações:
  - `ops.trip_unfulfilled`
  - `ops.password_help_request`
- Eventos administrativos agendados para motoristas continuam ativos.

## Reserva e copy
- Não existe reminder de reserva recorrente no produto ativo.
- Não existe notificação que implique criação self-service de reservas pelo cliente.
- Quando uma reserva one-off falha na ativação, o cliente recebe copy neutra:
  - a mensagem comunica que uma viagem agendada não pôde ser ativada;
  - a mensagem não sugere que o próprio cliente criou a reserva.

## Workflow canónico
1. A app inicializa FCM e regista/atualiza tokens em `users/{uid}/fcmTokens/{token}`.
2. O backend dispara notificações em eventos de negócio relevantes.
3. Tokens inválidos/expirados são limpos por rotina agendada.
4. Falhas de envio são registadas, mas não bloqueiam o workflow principal.

## Regras de entrega
- Tokens ativos usam o contrato canónico `enabled == true`.
- Cada utilizador só manipula os próprios tokens.
- Emissão multicast para múltiplos destinatários é backend-only.
- Falha individual de entrega não cancela a operação principal.

## Regras de autorização
- App:
  - cada utilizador lê/manipula apenas os próprios tokens
- Backend:
  - dispatch operacional e multicast são server-side
  - alertas para operações e motoristas são backend-only

## Fora de escopo
- Marketing/campanhas.
- Preferências avançadas de canal por tipo de notificação.
- Reminder pipeline de recorrência.

## Referências de implementação
- `lib/core/data/firebase/firebase_messaging_initializer.dart`
- `lib/features/notifications/domain/entities/notification_event_type.dart`
- `lib/features/notifications/data/mappers/notification_event_mapper.dart`
- `lib/features/notifications/presentation/widgets/notification_banner_listener.dart`
- `lib/features/notifications/data/repositories/notification_token_repository_impl.dart`
- `functions/src/trips/buildTripsFunctions.ts`
- `functions/src/notifications/buildNotificationsFunctions.ts`
