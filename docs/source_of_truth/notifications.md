# Source of Truth: Notifications

## Objetivo do domínio
- Entregar notificações relevantes de viagem, reserva comercial e operações sem depender de polling manual.
- Garantir que push é um efeito secundário observável, nunca a fonte de verdade do workflow.

## Eventos ativos
- Viagem para motorista:
  - `driver.new_trip_assigned`
  - `driver.client_extension_requested`
- Viagem para cliente:
  - `client.driver_assigned`
  - `client.driver_arrived`
  - `client.trip_unfulfilled`
  - `client.trip_completed_charged`
- Pacotes partilhados para cliente:
  - `client.package_departure_reminder`
  - `client.package_departure_cancelled`
- Reserva one-off:
  - `client.reservation_failed`
- Operações:
  - `ops.trip_unfulfilled`
  - `ops.password_help_request`
- Eventos administrativos agendados para motoristas continuam ativos.

## Workflow canónico
1. A app inicializa FCM e regista/atualiza tokens em `users/{uid}/fcmTokens/{token}`.
2. O backend dispara notificações em eventos de negócio relevantes.
3. Jobs de pacote usam timestamps persistidos (`reminderAt`, `minimumConfirmedSeatsDeadlineAt`) e marcadores idempotentes para evitar duplicados.
4. Tokens inválidos/stale são limpos por rotina agendada.
5. Falhas de envio são registadas, mas não bloqueiam cobrança, refund, cancelamento ou conclusão.

## Pacotes partilhados
- Reminder de pacote:
  - é enviado apenas para bookings confirmados;
  - ocorre em `reminderAt`;
  - o offset configurado tem de ser inferior ao cutoff mínimo da saída.
- Cancelamento de pacote:
  - é enviado quando a saída é cancelada manualmente por operações ou automaticamente por falta de participantes;
  - cada booking recebe no máximo uma notificação de cancelamento por ocorrência.
- Em v1 não existe push dedicado para publicação do ponto de encontro.

## Regras de entrega
- Tokens ativos usam o contrato canónico `enabled == true`.
- Cada utilizador só manipula os próprios tokens.
- Dispatch multicast e fanout são backend-only.
- Jobs e handlers de notificações têm de ser idempotentes.
- Falha individual de entrega não cancela a operação principal.

## Higiene de tokens
- Cada token deve manter timestamp de frescura/última atualização.
- Tokens inválidos, expirados ou claramente stale são removidos do store canónico.
- A higiene de tokens aplica-se igualmente a reminders e cancelamentos de packages.

## Regras de autorização
- App:
  - cada utilizador lê/manipula apenas os próprios tokens.
- Backend:
  - dispatch operacional, reminder de package e cancelamento de package são server-side.

## Fora de escopo
- Marketing/campanhas.
- Preferências avançadas de canal por tipo de notificação.
- Push dedicado para publicação do ponto de encontro de packages.

## Referências de implementação
- `lib/core/data/firebase/firebase_messaging_initializer.dart`
- `lib/features/notifications/domain/entities/notification_event_type.dart`
- `lib/features/notifications/data/mappers/notification_event_mapper.dart`
- `lib/features/notifications/presentation/widgets/notification_banner_listener.dart`
- `lib/features/notifications/data/repositories/notification_token_repository_impl.dart`
- `functions/src/trip_packages/buildTripPackageFunctions.ts`
- `functions/src/notifications/buildNotificationsFunctions.ts`
