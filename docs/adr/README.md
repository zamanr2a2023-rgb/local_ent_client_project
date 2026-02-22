# ADR Index

- `docs/adr/0001-project-structure.md` - Estrutura feature-first e ownership por camada.
- `docs/adr/0002-state-and-di-boundaries.md` - Fronteiras de state management e DI.
- `docs/adr/0003-money-contract-and-minor-units.md` - Contrato monetário canónico e expoentes por moeda.
- `docs/adr/0004-trip-state-machine-single-source.md` - Matriz canónica de transições e paridade.
- `docs/adr/0005-documentation-deprecation-policy.md` - Política de deprecação e arquivo documental.
- `docs/adr/0006-functions-modular-composition.md` - Composition root para Functions e factories por domínio.
- `docs/adr/0007-trip-phase-single-source.md` - Single source de interpretação "ativo vs não ativo" com `TripPhase`.
- `docs/adr/0008-trip-write-minimization-policy.md` - Política para reduzir writes/read churn no doc principal `trips/{tripId}`.
- `docs/adr/0009-functions-runtime-tiering.md` - Tiering de runtime para reduzir custo baseline e preservar latência crítica.
- `docs/adr/0010-callable-idempotency-policy.md` - Política canónica de idempotência para callables críticas de transição e financeiro.
- `docs/adr/0011-unified-app-logging-layer.md` - Camada única de logging com níveis por ambiente, sampling e campos de correlação.
- `docs/adr/0012-centralized-typed-routes.md` - Catálogo único de rotas, helpers tipados para detalhes de viagem e check anti-literais.
- `docs/adr/0013-centralized-feature-flags-source.md` - Origem única para flags de produto com DI partilhada e remoção de flags locais por ecrã.
- `docs/adr/0014-configurable-event-reminder-offsets.md` - Reminders de eventos administrativos configuráveis por offsets canónicos.
- `docs/adr/0015-reports-query-filter-contract.md` - Contrato de filtros de relatórios no domínio para consistência entre tabela e CSV.
- `docs/adr/0016-firestore-strict-read-validation.md` - Política de validação estrita em leitura Firestore sem compatibilidade legada de schema.
- `docs/adr/0017-tiered-distance-pricing-integer-metering.md` - Faixas de distância com cálculo inteiro em metros e espelho admin/public.
- `docs/adr/0018-recurring-reservations-server-side-reminder-queue.md` - Recorrência semanal server-side com contrato temporal DST-safe, `BulkWriter` e reminder queue com claim transacional.
