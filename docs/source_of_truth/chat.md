# Source of Truth: Chat

## Objetivo do domínio
- Disponibilizar chat operacional simples entre cliente e operações.
- Disponibilizar chat contextual entre cliente e condutor durante a janela operacional da viagem.
- Manter o chat como suporte operacional leve, não como sistema de tickets/casos.

## Tipos canónicos de thread
- `support_client_ops`
  - uma thread por cliente;
  - sempre disponível;
  - participantes com escrita: cliente, `admin`, `manager` com permissão `ch`;
  - usada para suporte operacional geral.
- `trip_client_driver`
  - uma thread por viagem;
  - abre em `driverAccepted`;
  - fecha no primeiro estado terminal da viagem;
  - participantes com escrita: cliente e condutor atribuídos;
  - `admin` e `manager` com `ch` têm leitura apenas na v1.

## Modelo de dados canónico
- `chatThreads/{threadId}`
  - ids determinísticos:
    - `support_client_{clientId}`
    - `trip_{tripId}`
  - summary leve:
    - `type`
    - `status`
    - `clientId`
    - `tripId?`
    - `driverId?`
    - `createdAt`
    - `updatedAt`
    - `lastMessageAt`
    - `lastMessageText`
    - `lastSenderUserId`
    - `lastSenderRole`
    - `needsOpsAttention`
- `chatThreads/{threadId}/chatMessages/{messageId}`
  - `messageId` com auto ID aleatório;
  - campos:
    - `threadId`
    - `senderUserId`
    - `senderRole`
    - `senderDisplayName`
    - `body`
    - `createdAt`
    - `clientMessageId`
- `lastMessageAt` é obrigatório em todas as threads que entram em inbox.
- `lastMessageText` é truncado e sanitizado para display; nunca replica o corpo completo.
- Histórico mantém-se legível após fecho; a v1 não suporta delete cascata.

## Lifecycle canónico
- `support_client_ops`
  - é criada lazy no primeiro envio.
  - permanece `open` na v1.
- `trip_client_driver`
  - é criada lazy no primeiro envio elegível.
  - pode receber mensagens apenas em:
    - `driverAccepted`
    - `driverEnRoute`
    - `driverArrived`
    - `inTrip`
    - `arrivedDestination`
    - `extensionWindow`
  - ao entrar em:
    - `completed`
    - `chargeApplied`
    - `cancelledByClient`
    - `cancelledByDriver`
    - `noShow`
    - `noDriversAvailable`
    a thread passa a `closed`.

## Regras de leitura e escrita
- Leitura por SDK Firestore com listeners apenas em ecrãs abertos.
- Escrita apenas por callable.
- Callables canónicas:
  - `sendSupportChatMessage`
  - `sendTripChatMessage`
- Idempotência obrigatória:
  - `clientMessageId` por mensagem;
  - duplicados devolvem sucesso idempotente sem regravar payload.
- `needsOpsAttention`
  - é derivado no backend;
  - `true` quando a mensagem exige triagem operacional;
  - nunca é controlado pelo cliente.

## Inbox operacional
- Fonte única: `chatThreads`.
- Ordenação canónica: `lastMessageAt desc`.
- Filtros v1:
  - `type`
  - `needsOpsAttention`
- A v1 não inclui:
  - pesquisa global;
  - unread badges;
  - read receipts;
  - atribuição individual de operador.

## Push e observabilidade
- Cliente e condutor recebem push direto por tokens do utilizador.
- Operações recebem push via pool de tokens ativos.
- Tipos de notificação ativos:
  - `client.support_chat_message`
  - `client.trip_chat_message`
  - `driver.trip_chat_message`
  - `ops.chat_message`
- Falhas de push são best-effort e não bloqueiam a persistência da mensagem.

## Fora de escopo
- Anexos, imagens, áudio, editar, apagar, reações e pesquisa global.
- Collection group queries para mensagens.
- Escalamento para sistema de casos/tickets.
