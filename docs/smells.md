# Smell Log

Este ficheiro regista inconsistências, duplicações e riscos com backlog acionável.

| id | domínio | severidade | evidência | impacto | ação | estado |
| --- | --- | --- | --- | --- | --- | --- |
| SM-001 | Architecture Docs | alta | `docs/ARCHITECTURE_NOTES.md` e outros docs legados contradiziam implementação | Decisões técnicas com base em documentação obsoleta | Aplicada policy de deprecação + arquivo + redirecionamento para canónicos | resolvido |
| SM-002 | Domain Boundaries | alta | Providers Riverpod estavam em `lib/features/*/domain/providers` | Domínio acoplado a framework | Providers movidos para `lib/features/*/application/providers` | resolvido |
| SM-003 | Money Contract | alta | Existia coexistência de `money` e `*Cents` em fluxos críticos | Risco de inconsistência financeira | Fallbacks críticos removidos; callables e persistência ativa convergidos para `Money` | resolvido |
| SM-004 | Trip State Machine | alta | Regras de transição duplicadas em Dart e TS | Drift funcional entre app e backend | Criado contrato canónico JSON + script de paridade + gate CI | resolvido |
| SM-005 | Quality Gates | média | CI não cobria analyze/test/paridade/functions | Regressões entravam sem bloqueio | Criado workflow com gates obrigatórios para app e functions | resolvido |
| SM-006 | Dependencies | média | `flutter_bloc` em `pubspec.yaml` sem uso | Ruído técnico e confusão de stack | Dependência removida | resolvido |
| SM-007 | Docs Governance | média | Sem policy explícita de deprecação documental | Duplicação de fonte de verdade | ADR + policy aplicada e índice oficial atualizado | resolvido |
| SM-008 | Client Eligibility | média | Pré-check cliente e decisão backend não eram equivalentes | UX potencialmente inconsistente | Pré-check tornou-se informativo e UI passou a usar `LIMIT_EXCEEDED` do backend com details completos | resolvido |
| SM-009 | Testing Baseline | média | `flutter test` falhava por ausência de suíte | Gate CI incompleto | Adicionado smoke test mínimo em `test/smoke_test.dart` | resolvido |
| SM-010 | Legacy Scripts | baixa | Scripts de migração não necessários para app não-prod | Superfície de manutenção desnecessária | Scripts legados removidos | resolvido |
| SM-011 | Legacy Monetary Fields | média | `*Cents` ainda visível em validadores, reporting e snapshots ativos | Dificulta convergência total para contrato money | Paths ativos migrados para Money-only; fallback legado removido de runtime | resolvido |
| SM-012 | Lint Hardening Debt | baixa | Baseline tinha 35 waivers em `analysis_options.yaml` | Qualidade de estilo abaixo do target final | Onda atual removeu 14 waivers; remanescente: 21/35 (60%) | aberto |
| SM-013 | Active Trip Drift | alta | Critérios de "viagem ativa" divergiam entre query (`isActive`) e validação em UI/controller (`IsActiveTripState`) | Resets de UI e resubscribe thrash em transições adjacentes | Introduzido `TripPhase` canónico e adoção única em repository/controllers/UI | resolvido |
| SM-014 | Feature Flag Drift | média | Flags de produto duplicadas em ecrãs (`client_trip_current_screen`, `driver_home_screen`) com `const bool` locais | Risco de UX inconsistente entre papéis e ramos mortos | Criada origem única `AppFeatureFlags` + provider partilhado; branches locais removidos | resolvido |
| SM-015 | Audit ActionType Drift | média | Backend grava múltiplos `audit.actionType` (ex.: `trip_state_transition`, `trip_cancel`, `trip_extension_*`, `trip_payment_retry`) enquanto enum tipado da app cobre apenas `balance_adjustment`, `tariff_edit`, `trip_surcharge` | Classificação incorreta ou perda de semântica na leitura da auditoria administrativa | Convergir contrato: alinhar enum/app mapper com universo real de `actionType` do backend ou introduzir fallback explícito por categoria | aberto |
| SM-016 | Firestore Schema Compatibility Drift | alta | Runtime de leitura tolerava documentos legados (coerções bool/string e fallback monetário), contrariando `docs/source_of_truth/*` | Erros silenciosos e inconsistência de contrato entre app e backend | Validação de leitura tornou-se strict, parsing legado removido, fallback monetário legado removido e propagação explícita de erro de schema | resolvido |
