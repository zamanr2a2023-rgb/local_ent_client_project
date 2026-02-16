# Smell Log

Este ficheiro regista inconsistências, duplicações e riscos com backlog acionável.

| id | domínio | severidade | evidência | impacto | ação | estado |
| --- | --- | --- | --- | --- | --- | --- |
| SM-001 | Architecture Docs | alta | `docs/ARCHITECTURE_NOTES.md` e outros docs legados contradiziam implementação | Decisões técnicas com base em documentação obsoleta | Aplicada policy de deprecação + arquivo + redirecionamento para canónicos | resolvido |
| SM-002 | Domain Boundaries | alta | Providers Riverpod estavam em `lib/features/*/domain/providers` | Domínio acoplado a framework | Providers movidos para `lib/features/*/application/providers` | resolvido |
| SM-003 | Money Contract | alta | Existia coexistência de `money` e `*Cents` em fluxos críticos | Risco de inconsistência financeira | Contrato `Money` endurecido com same-currency e currency obrigatória; migração crítica feita | parcial |
| SM-004 | Trip State Machine | alta | Regras de transição duplicadas em Dart e TS | Drift funcional entre app e backend | Criado contrato canónico JSON + script de paridade + gate CI | resolvido |
| SM-005 | Quality Gates | média | CI não cobria analyze/test/paridade/functions | Regressões entravam sem bloqueio | Criado workflow com gates obrigatórios para app e functions | resolvido |
| SM-006 | Dependencies | média | `flutter_bloc` em `pubspec.yaml` sem uso | Ruído técnico e confusão de stack | Dependência removida | resolvido |
| SM-007 | Docs Governance | média | Sem policy explícita de deprecação documental | Duplicação de fonte de verdade | ADR + policy aplicada e índice oficial atualizado | resolvido |
| SM-008 | Client Eligibility | média | Pré-check cliente e decisão backend não são equivalentes em todos os cenários | UX potencialmente inconsistente | Manter backend como autoridade e reduzir divergência em revisão dedicada | aberto |
| SM-009 | Testing Baseline | média | `flutter test` falhava por ausência de suíte | Gate CI incompleto | Adicionado smoke test mínimo em `test/smoke_test.dart` | resolvido |
| SM-010 | Legacy Scripts | baixa | Scripts de migração não necessários para app não-prod | Superfície de manutenção desnecessária | Scripts legados removidos | resolvido |
| SM-011 | Legacy Monetary Fields | média | `*Cents` ainda visível em validadores, reporting e partes de snapshots (`lib/core/data/firebase/validation/**`, `lib/features/reports/**`, `functions/src/trips/buildTripsFunctions.ts`) | Dificulta convergência total para contrato money | Planejar cleanup incremental de campos legados não críticos em PR dedicada | aberto |
| SM-012 | Lint Hardening Debt | baixa | Várias regras `very_good_analysis` estão em waiver faseado no `analysis_options.yaml` | Qualidade de estilo abaixo do target final | Remover waivers em ondas por módulo após estabilização funcional | aberto |
