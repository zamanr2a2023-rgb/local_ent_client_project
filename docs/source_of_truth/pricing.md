# Source of Truth: Pricing

## Objetivo do domínio
- Definir cálculo de preço previsível para estimativa e fecho final.
- Garantir contrato monetário consistente em toda a stack.

## Entidades e contratos
- `Tariff` com componentes monetários: `base`, `perKm`, `perMinute`, `perWaitMinute`.
- `TariffPenaltyFees` para taxas de cancelamento/no-show.
- `TariffMultiplierRule` para regras por dia da semana, faixa horária e feriados.
- `TripPricingSnapshot` persistido no momento da criação da viagem.

## Regras de cálculo
- Estimativa no app usa tarifa + distância + duração + multiplicador.
- Backend calcula valor final no fecho com metering real (ou fallback temporal quando necessário).
- Multiplicadores aplicáveis: agenda, dia especial e transporte.
- Descontos do cliente são aplicados no backend durante a cobrança final.

## Guardrails monetários
- Contrato canónico: `{ amountMinor, currency }`.
- `currency` é obrigatório.
- `CurrencyCode` define expoente por moeda (ex.: `EUR=2`, `JPY=0`, `BHD=3`).
- Operações aritméticas de `Money` exigem same-currency.
- Formatação monetária é feita no edge (`CurrencyFormatter`), não no value object.

## Regras de autorização
- Escrita de tarifa, agenda e dias especiais é administrativa.
- Cliente/motorista apenas consome preços para estimativa e leitura de recibo.

## Integrações e dependências
- Firestore: `tariffs`, `pricingSchedules`, `specialDays`, snapshots em `trips`.
- Functions: cálculo final, desconto e composição de recibo.
- UI: consumo de estimativa e apresentação de custos.

## Estados de erro e edge cases
- Fallback para multiplicador 1.0 quando não há regra aplicável.
- Fallback para cálculo temporal quando metering não está completo.
- Divergência de moeda em operações monetárias gera erro de argumento.

## Fora de escopo
- Promoções complexas com regras cumulativas por campanha.
- Multi-moeda por viagem no mesmo pedido.

## Desvios do baseline MVP
- Persistem nomenclaturas `*Cents` em alguns cálculos internos e snapshots legados, apesar do contrato canónico ser `Money`.

## Referências de implementação
- `lib/core/domain/value_objects/money.dart`
- `lib/core/domain/value_objects/currency_metadata.dart`
- `lib/core/services/currency_formatter.dart`
- `lib/features/pricing/domain/usecases/estimate_trip_price.dart`
- `lib/features/pricing/domain/usecases/resolve_pricing_multiplier.dart`
- `functions/src/trips/buildTripsFunctions.ts` (snapshot tarifário e cálculo final)
- `functions/src/index.ts` (composition root/export surface)
- `docs/adr/0003-money-contract-and-minor-units.md`
