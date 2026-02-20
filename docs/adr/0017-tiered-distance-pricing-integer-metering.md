# ADR 0017: Tarifário por faixas de distância com cálculo inteiro em metros

- **Estado**: Aceite
- **Data**: 2026-02-20

## Contexto

O pricing de distância era baseado num único `perKm` e cálculo com `double/Number`.
Isto aumentava risco de drift entre app (Dart) e backend (TypeScript), sobretudo em valores fracionários.
Também existia risco operacional de divergência entre a tarifa editada no admin e a tarifa pública consumida na estimativa/cobrança.

## Decisão

1. Introduzir `distanceTiers` em `Tariff` e `TripPricingSnapshot`.
2. Definir semântica canónica das faixas:
   - `startMetersInclusive` (inclusivo)
   - `endMetersExclusive` (exclusivo)
   - última faixa aberta (sem `endMetersExclusive`)
3. Calcular custo de distância com inteiros (`totalMeters`) e `round half up` por faixa:
   - `roundHalfUp(metersInTier * perKmMinor / 1000)`
4. Cobrança final usa sempre `trips.pricingSnapshot` persistido na criação da viagem.
5. `tariffs/admin_default` é a única fonte editável; `tariffs/public_default` é espelhado por trigger idempotente.
6. `perKm` mantém-se temporariamente por compatibilidade de leitura/escrita durante transição.

## Consequências

### Positivas

- Redução de drift financeiro entre app e backend.
- Maior previsibilidade em limites de faixa e arredondamentos.
- Menor risco de divergência entre tarifário administrativo e tarifário público.
- Melhor auditabilidade com `distanceTiers`, `tariffId` e `tariffUpdatedAt` no snapshot.

### Trade-offs

- Contrato de pricing fica mais rico e exige validação adicional em UI, app e backend.
- Há duplicação controlada da lógica de cálculo em Dart e TS, mitigada por dataset comum de paridade.
