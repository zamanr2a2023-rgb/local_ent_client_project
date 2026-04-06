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
  - `client.support_chat_message`
  - `client.trip_chat_message`
- Viagem para motorista:
  - `driver.trip_chat_message`
- Packages para cliente:
  - `client.package_booking_confirmed`
  - `client.package_booking_cancelled`
  - `client.package_booking_refunded_pre_execution_failure`
  - `client.package_operational_update`
- Packages para motorista:
  - `driver.package_booking_assigned`
- Reserva one-off:
  - `client.reservation_failed`
- Operações:
  - `ops.trip_unfulfilled`
  - `ops.password_help_request`
  - `ops.chat_message`
- Eventos administrativos agendados para motoristas continuam ativos.

## Workflow canónico
1. A app inicializa FCM e regista/atualiza tokens em `users/{uid}/fcmTokens/{token}`.
2. O backend dispara notificações em eventos de negócio relevantes.
3. Handlers de package usam os timestamps canónicos persistidos (`scheduledAt`, `clientCancellationClosesAt`, início da janela de atribuição, retry de atribuição e threshold de ativação final) e guardas idempotentes para evitar duplicados.
4. Tokens inválidos/stale são limpos por rotina agendada.
5. Falhas de envio são registadas, mas não bloqueiam cobrança, refund, cancelamento ou conclusão.

## Packages comerciais
- Compra confirmada:
  - enviada após checkout e persistência de booking + reservation.
- Atribuição de motorista:
  - enviada ao motorista quando a reserva do package passa a ter `assignedDriverId` e `vehicleId`;
  - não deve duplicar em retries posteriores nem em reprocessamento idempotente.
- Cancelamento pelo cliente:
  - enviada quando o cancelamento é aceite dentro da janela permitida.
- Falha operacional pré-execução com refund:
  - enviada quando o package chega à hora sem motorista atribuído, ou quando a ativação falha antes da execução, e o refund full é aplicado.
- Atualização operacional relevante:
  - enviada quando a ativação conclui a criação do `Trip` e a atribuição final fica disponível para o cliente.
- Notificações de package são best-effort e nunca bloqueiam a transição canónica de negócio.

## Regras de entrega
- Tokens ativos usam o contrato canónico `enabled == true`.
- Cada utilizador só manipula os próprios tokens.
- Dispatch multicast e fanout são backend-only.
- Jobs e handlers de notificações têm de ser idempotentes.
- Falha individual de entrega não cancela a operação principal.

## Higiene de tokens
- Cada token deve manter timestamp de frescura/última atualização.
- Tokens inválidos, expirados ou claramente stale são removidos do store canónico.
- A higiene de tokens aplica-se igualmente aos eventos de package comercial.

## Regras de autorização
- App:
  - cada utilizador lê/manipula apenas os próprios tokens.
- Backend:
  - dispatch operacional e notificações de package são server-side.

## Fora de escopo
- Marketing/campanhas.
- Preferências avançadas de canal por tipo de notificação.
- Qualquer reminder próprio de package.
- Push dedicado para meeting point, porque esse conceito não existe no produto ativo.

## Referências de implementação
- `lib/core/data/firebase/firebase_messaging_initializer.dart`
- `lib/features/notifications/domain/entities/notification_event_type.dart`
- `lib/features/notifications/data/mappers/notification_event_mapper.dart`
- `lib/features/notifications/presentation/widgets/notification_banner_listener.dart`
- `lib/features/notifications/data/repositories/notification_token_repository_impl.dart`
- `functions/src/trip_packages/buildTripPackageFunctions.ts`
- `functions/src/notifications/buildNotificationsFunctions.ts`
