# ADR 0042: Trip Packages Comerciais Fixos com Booking, Reservation e Ativação Separadas

## Contexto
- O modelo ativo por saídas partilhadas (`tripPackageDepartures`) já não corresponde à decisão final de produto.
- O requisito aprovado é vender um package como produto comercial fixo para um destino fixo.
- O cliente escolhe apenas:
  - `pickup`
  - `scheduledAt`
  - `transportType`
- O produto não recolhe `seatCount`, não tem ocupação partilhada, não tem mínimo de participantes e não usa legs `outbound/return`.
- A equipa quer manter coerência com o core operacional:
  - a venda só confirma após validação backend de viabilidade mínima;
  - a atribuição final de `driver` e `vehicle` pode acontecer mais perto da operação.

## Decisão
1. Substituir integralmente o modelo ativo de package partilhado por:
   - `tripPackages/{packageId}` como template comercial;
   - `tripPackageBookings/{bookingId}` como estado comercial;
   - `reservations/{reservationId}` como compromisso operacional;
   - `trips/{tripId}` como execução operacional posterior.
2. Remover do produto ativo:
   - `tripPackageDepartures`
   - lugares, ocupação e mínimos
   - slots, dias fixos, reminders próprios e meeting point tardio
   - legs `outbound/return`
3. Tornar `allowedTransportTypes` obrigatório e não vazio em cada template.
4. Confirmar compra apenas depois de:
   - validação de `scheduledAt >= now + 15min`
   - validação de `transportType` permitido
   - validação backend de viabilidade operacional mínima conservadora
5. Cobrar o package uma única vez no checkout, com idempotência forte.
6. Criar `reservation` logo na compra com:
   - `source = package`
   - `assignedDriverId = null`
   - `vehicleId = null`
7. Ativar a operação em `scheduledAt - 15min`, ou imediatamente quando esse threshold já tiver sido atingido, usando o mesmo guard idempotente.
8. Se a ativação falhar antes da execução, aplicar outcome canónico único:
   - booking `cancelled`
   - reservation `cancelled`
   - refund `full`
   - `reasonCode = operational_pre_execution_failed`
9. Manter separação estrita:
   - booking = estado comercial
   - reservation/trip = estado operacional
10. Tratar snapshots persistidos em booking/reservation/trip como autoritativos para histórico, suporte e reporting, mesmo que o template mude depois.
11. Fixar o timezone operacional canónico de ponta a ponta em `Europe/Lisbon`.

## Consequências
- O package volta a ser um produto comercial simples e explícito para o cliente.
- O checkout deixa de depender de departures, seat inventory e reconciliação de lotação.
- O backend continua prudente: valida viabilidade mínima antes de vender, mas sem prometer dispatch final.
- `reservations` volta a ser a seam operacional única para planeamento/ativação, sem misturar isso com o estado comercial do booking.
- Cancelamentos e refunds pré-execução passam a ter um resultado terminal único, mais legível para suporte e auditoria.
- Archive/delete do template deixam de mexer implicitamente em bookings já confirmados; bloqueiam apenas novas vendas.

## Estado
- Este ADR substitui o ADR 0040 para o produto ativo.
