# ADR 0009: Tiering de Runtime para Callables de Trips

- Data: 2026-02-16
- Estado: aceite

## Contexto
- `minInstances: 1` aplicado de forma ampla aumenta custo base 24/7 sem benefício uniforme.
- Nem todos os callables têm a mesma sensibilidade a cold start.

## Decisão
- Definir dois perfis de runtime para callables:
  - `CRITICAL_CALLABLE_RUNTIME_OPTIONS`: `minInstances: 1`, `concurrency: 40`.
  - `STANDARD_CALLABLE_RUNTIME_OPTIONS`: `minInstances: 0`, `concurrency: 40`.
- Aplicar perfil crítico apenas em endpoints de conversão/segurança:
  - `requestTrip`, `transitionTripState`, `cancelTrip`.
- Aplicar perfil standard nos restantes callables de trips:
  - `retryTripPayment`, `requestTripExtension`, `respondTripExtension`, `handleTripFinancialAction`.

## Consequências
- Redução do custo baseline por instâncias quentes desnecessárias.
- Preservação de latência mais estável nos endpoints críticos.
- Necessidade de monitorizar p95 pós-rollout para endpoints standard.
