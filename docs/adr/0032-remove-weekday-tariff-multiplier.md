# ADR 0032: Remove Weekday Tariff Multiplier

## Status
Accepted

## Context
- O contrato de tarifário ainda suportava três tipos de multiplicador: semanal, `time_range` e `holiday`.
- O produto já não precisa de multiplicador semanal e pretende simplificar o contrato ativo sem compatibilidade legacy.

## Decision
- Remover o multiplicador semanal do domínio de pricing, do contrato Firestore e da UI administrativa de tarifário.
- Manter apenas:
  - `time_range`
  - `holiday`
- A precedência de resolução do multiplicador fica:
  1. `holiday`
  2. `time_range`
  3. multiplicador base do transporte

## Consequences
- `TariffMultiplierRule` deixa de transportar o campo semanal legado.
- `TariffValidator` passa a rejeitar o tipo semanal legado e o respetivo campo de dias no contrato ativo de tarifário.
- O ecrã de tarifário deixa de renderizar controlos semanais e a auditoria deixa de persistir payload semanal.
