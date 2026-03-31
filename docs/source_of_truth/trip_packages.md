# Source of Truth: Trip Packages

## Objetivo do domínio
- Vender saídas partilhadas com horário fixo, lugares limitados, fotografia obrigatória e confirmação mínima de participantes.
- Separar claramente:
  - catálogo configurável (`tripPackages`);
  - ocorrência concreta vendável (`tripPackageDepartures`);
  - reserva comercial por lugares (`tripPackageBookings`).
- Manter inventário, cobrança, cancelamento, reembolso e notificações como workflows backend-only.

## Modelo canónico
- Template: `tripPackages/{packageId}`
  - `name`, `photoUrl`, `destinationLabel`
  - `description`, `experience`, `activities`
  - `includesText`, `excludesText`, `recommendationsText`, `bookingAdvice`
  - `timeZone`
  - `operatingWeekdays`
  - `slotDefinitions[{ slotId, label, startMinutesLocal, endMinutesLocal }]`
  - `pricePerSeat`
  - `defaultSeatsTotal`
  - `defaultMinimumConfirmedSeats`
  - `minimumConfirmedSeatsDeadlineOffsetMinutes`
  - `defaultReminderOffsetMinutes`
  - `meetingPointMode = fixed | definedLater`
  - `fixedMeetingPoint` quando `meetingPointMode = fixed`
  - `isActive`, `archivedAt`, `snapshotVersion`, `createdAt`, `updatedAt`
- Saída concreta: `tripPackageDepartures/{departureId}`
  - id determinístico: `${packageId}_${localDayKey}_${slotId}`
  - `packageId`, `templateSnapshotVersion`, `templateSnapshot`
  - `timeZone`, `localDayKey`, `slotId`, `slotLabel`
  - `startsAt`, `endsAt`, `bookingClosesAt`
  - `minimumConfirmedSeatsDeadlineAt`, `reminderAt`
  - `status = scheduled | cancelled | completed`
  - `seatsTotal`, `seatsBooked`, `seatsRemaining`, `minimumConfirmedSeats`
  - `meetingPointStatus = pending | published`
  - `meetingPoint`
  - `cancellation = { reasonCode, cancelledAt, cancelledBy }`
  - `serviceRunId` reservado para integração operacional futura
  - marcadores idempotentes: `reminderSentAt`, `minimumEvaluationProcessedAt`, `cancellationProcessedAt`, `completedAt`
  - `createdAt`, `updatedAt`
- Reserva comercial: `tripPackageBookings/{bookingId}`
  - `clientId`, `packageId`, `departureId`
  - `seatCount`
  - `pricePerSeat`, `chargedAmount`, `refundedAmount`
  - `status = confirmed | cancelled | completed`
  - `refundStatus = none | full`
  - `packageSnapshot`, `departureSnapshot`
  - `cancellation = { reasonCode, cancelledAt, cancelledBy }`
  - `createdAt`, `updatedAt`
- Operação idempotente de booking: `tripPackageBookingOperations/{operationId}`
  - `operationId = ${clientId}_${sha256(idempotencyKey)}`
  - `clientId`, `requestHash`
  - `status = pending | succeeded | failed`
  - `bookingId`, `errorCode`
  - `createdAt`, `updatedAt`

## Disponibilidade derivada
- `availability` não é persistida.
- Regras:
  - `open` quando `status = scheduled`, `now < bookingClosesAt` e `seatsRemaining > 0`
  - `soldOut` quando `status = scheduled`, `now < bookingClosesAt` e `seatsRemaining == 0`
  - `closed` em qualquer outro caso

## Workflow canónico
1. `admin` ou `manager` com permissão `tp` cria/edita um template em `tripPackages`.
   No backoffice v1, a configuração operacional usa um único campo `description` para todo o conteúdo editorial visível ao operador; os restantes campos textuais do modelo canónico continuam a ser preenchidos por compatibilidade técnica com o mesmo conteúdo.
   O timezone do template fica fixo em `Atlantic/Cape_Verde` e é apenas informativo na UI de gestão.
   A UI de gestão mostra explicações contextuais destes campos através de ícones `info` com bottom sheet, evitando helper text persistente debaixo dos inputs.
   Quando o template já existe, a folha de edição expõe também a ação destrutiva de eliminar. O delete remove o template vivo do catálogo, cancela saídas futuras ainda agendadas, reembolsa reservas futuras afetadas e preserva o histórico associado, incluindo viagens ligadas.
2. O backend materializa saídas futuras para um horizonte fixo de `90` dias.
3. O cliente vê apenas templates ativos no catálogo, com:
   - fotografia obrigatória;
   - preço por pessoa;
   - próxima saída;
   - ocupação `x/y lugares`;
   - barra de progresso;
   - badge `Saída sujeita a confirmação` enquanto `seatsBooked < minimumConfirmedSeats`.
4. O cliente escolhe uma saída concreta numa lista compacta e confirma a reserva num painel persistente com:
   - saída selecionada;
   - contador de lugares;
   - total em tempo real;
   - CTA de reserva sempre visível, sem obrigar a percorrer toda a lista.
5. `confirmTripPackageBooking` exige `idempotencyKey` e executa uma transação server-side sobre:
   - `tripPackageBookingOperations/{operationId}`
   - `tripPackageDepartures/{departureId}`
   - `tripPackageBookings/{bookingId}`
   - `balances/{clientId}`
   - `balance_adjustments/{ledgerId}`
6. A transação:
   - rejeita idempotency key reutilizada com payload diferente;
   - devolve o booking já criado quando a operação já foi concluída;
   - valida `status = scheduled`;
   - valida disponibilidade derivada `open`;
   - valida `seatsRemaining >= seatCount`;
   - debita saldo;
   - cria movimento determinístico em `balance_adjustments`;
   - cria booking com snapshots imutáveis;
   - decrementa lugares na saída.
7. O cliente pode cancelar a própria reserva até `minimumConfirmedSeatsDeadlineAt`.
8. No cutoff mínimo:
   - se `seatsBooked < minimumConfirmedSeats`, o backend cancela a saída, reembolsa todas as reservas e envia push de cancelamento;
   - caso contrário, marca a avaliação mínima como processada e a saída mantém-se ativa.
9. O reminder é enviado por job dedicado em `reminderAt`, depois da decisão go/no-go.
10. Após `endsAt`, a saída transita para `completed` e os bookings confirmados transitam para `completed`.

## Política de snapshots e edições
- O template pode ser editado livremente enquanto não existirem bookings associados às saídas futuras afetadas.
- Se uma saída já tiver bookings:
  - o snapshot do template e da saída é imutável para essa ocorrência;
  - o backend só reconcilia saídas futuras sem bookings.
- Em saídas já reservadas, só são permitidas alterações live a:
  - publicação do ponto de encontro;
  - metadados de cancelamento, exclusivamente via fluxo de cancelamento.
- Em saídas já reservadas, são proibidas alterações a:
  - preço;
  - lugares totais;
  - horário;
  - timezone;
  - cutoff mínimo;
  - offset de reminder;
  - texto descritivo do snapshot.

## Política de meeting point
- `meetingPointMode = fixed`
  - o template exige `fixedMeetingPoint`;
  - cada saída nasce com `meetingPointStatus = published`.
- `meetingPointMode = definedLater`
  - cada saída nasce com `meetingPointStatus = pending`;
  - `admin`/`manager(tp)` pode publicar o ponto de encontro depois.
- Em v1 não existe push dedicado para publicação do ponto de encontro; o cliente vê a atualização na app.

## Regras financeiras
- O débito é imediato na confirmação da reserva.
- A regra de saldo é a mesma do produto principal:
  - `balanceAfterMinor >= -creditLimitMinor`
- IDs de ledger são determinísticos:
  - débito: `trip_package_booking_${bookingId}_charge`
  - reembolso full: `trip_package_booking_${bookingId}_refund_full`
- Repetições de callables e jobs não podem gerar débito ou reembolso duplicado.

## Regras de notificação
- Eventos ativos:
  - `client.package_departure_reminder`
  - `client.package_departure_cancelled`
- Jobs agendados são idempotentes e usam marcadores persistidos por saída/booking.
- FCM é best-effort:
  - falha de push não reverte booking, cancelamento ou refund;
  - tokens inválidos/stale são limpos pelo pipeline canónico de higiene de tokens.

## Lifecycle do template
- `isActive = false`
  - esconde o template do catálogo do cliente;
  - impede nova materialização de saídas futuras.
- `archivedAt`
  - serve apenas para limpeza administrativa;
  - o template deixa de pertencer ao catálogo ativo.
- Hard delete remove apenas o template vivo em `tripPackages`.
- Durante hard delete, o backend:
  - cancela saídas futuras ainda agendadas;
  - reembolsa e cancela reservas confirmadas dessas saídas;
  - preserva bookings históricos, saídas canceladas/concluídas e qualquer histórico operacional/financeiro associado, incluindo viagens ligadas.
- O asset de fotografia do template não é apagado automaticamente em v1 para não quebrar snapshots históricos que continuam a referenciar `photoUrl`.

## Permissões e superfícies
- `admin`
  - cria, edita, desativa, arquiva e apaga templates elegíveis;
  - vê ocupação e estado de saídas;
  - cancela saídas;
  - publica pontos de encontro.
  - a UI de gestão mostra apenas um resumo inline das próximas saídas; a gestão completa de saídas abre numa superfície dedicada para evitar listas extensas e excesso de ações visíveis em simultâneo.
- `manager` com claim `tp`
  - usa o mesmo módulo operacional/comercial de packages.
- `client`
  - lê templates ativos;
  - lê saídas;
  - cria bookings próprios via callable;
  - cancela bookings próprios dentro do cutoff;
  - vê ocupação, estado e ponto de encontro da própria reserva.
- Firebase Storage
  - fotografias de templates usam `tripPackages/{packageId}/{fileName}`;
  - leitura exige utilizador autenticado;
  - escrita é exclusiva de `admin` ou `manager` com claim `tp`.

## Fora de escopo
- Legs `outbound/return`.
- Reutilização do core `reservations` para pacotes.
- Criação de `Trip` operacional por cada saída em v1.
- Captura de identidade nominal de convidados por lugar.
- Override de capacidade por saída.
- Push dedicado para publicação do ponto de encontro.

## Referências de implementação
- `lib/features/trip_packages/`
- `functions/src/trip_packages/buildTripPackageFunctions.ts`
- `functions/src/trip_packages/tripPackageTime.ts`
- `firestore.rules`
- `storage.rules`
- `firestore.indexes.json`
