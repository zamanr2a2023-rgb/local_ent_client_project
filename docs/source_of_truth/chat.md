# Source of Truth: Chat

## Objetivo do domínio
- Disponibilizar chat contextual entre cliente e condutor durante a janela operacional da viagem.
- Encaminhar suporte geral por `supportRequests` como tickets finitos e permitir resposta direta numa conversa `support_client_ops` associada ao cliente.

## Tipos canónicos de thread
- `trip_client_driver`
  - uma thread por viagem;
  - abre em `driverAccepted`;
  - fecha no primeiro estado terminal da viagem;
  - participantes com escrita: cliente e condutor atribuídos;
  - `admin` e `manager` com `ch` têm leitura apenas na v1.
- `support_client_ops`
  - uma thread por cliente;
  - abre lazy na primeira mensagem de suporte do cliente ou da operação;
  - participantes com escrita: cliente, `admin` e `manager` com `ch`;
  - tickets `supportRequests` preservam o contexto finito do pedido e podem abrir a conversa do cliente.

## Modelo de dados canónico
- `chatThreads/{threadId}`
  - ids determinísticos:
    - `trip_{tripId}`
    - `support_client_{clientId}`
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
- `support_client_ops`
  - é criada lazy no primeiro envio elegível.
  - permanece `open` enquanto existir atendimento ativo do cliente.
  - o ticket pode ser marcado como resolvido sem apagar o histórico da conversa.

## Regras de leitura e escrita
- Leitura por SDK Firestore com listeners apenas em ecrãs abertos.
- Escrita apenas por callable.
- Callables canónicas:
  - `sendTripChatMessage`
  - `sendSupportChatMessage`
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
  - `needsOpsAttention`
- A inbox operacional mostra `trip_client_driver` e `support_client_ops`.
- Tickets de suporte continuam a ser triados em `supportRequests`; o cartão do ticket abre a conversa `support_client_ops` para resposta direta.
- A v1 não inclui:
  - pesquisa global;
  - unread badges;
  - read receipts;
  - atribuição individual de operador.

## Push e observabilidade
- Cliente e condutor recebem push direto por tokens do utilizador.
- Operações recebem push via pool de tokens ativos.
- Tipos de notificação ativos:
  - `client.trip_chat_message`
  - `driver.trip_chat_message`
  - `client.support_chat_message`
  - `ops.chat_message`
  - `ops.support_ticket`
- Falhas de push são best-effort e não bloqueiam a persistência da mensagem.

## Fora de escopo
- Anexos, imagens, áudio, editar, apagar, reações e pesquisa global.
- Collection group queries para mensagens.
- Conversas separadas por ticket; a v1 usa uma thread de suporte por cliente e preserva o contexto do ticket no ecrã de resposta.
