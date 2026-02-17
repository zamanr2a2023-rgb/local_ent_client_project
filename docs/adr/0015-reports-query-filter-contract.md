# ADR 0015: Contrato de filtros de relatórios no domínio

- **Estado**: Aceite
- **Data**: 2026-02-17

## Contexto

Os relatórios administrativos tinham apenas filtros por tipo e intervalo temporal.
Os novos requisitos de operação exigem filtros adicionais (dívida, motorista e viatura) com consistência entre visualização e exportação CSV.

Sem um contrato de domínio explícito, os filtros poderiam ficar implícitos no UI ou duplicados entre componentes.

## Decisão

1. Tornar `ReportQuery` o contrato único de filtros para relatórios.
2. Incluir no domínio:
   - `debtFilter` com enum `ReportDebtFilter` (`all`, `withDebt`, `withoutDebt`);
   - `driverSearchText`;
   - `vehicleSearchText`.
3. Aplicar filtros no repositório (`Data`) antes da agregação.
4. Usar um mapper único (`Presentation`) de estado de filtros para `ReportQuery` para manter coerência entre tabela e CSV.

## Consequências

### Positivas

- Regras de filtragem centralizadas e auditáveis.
- Consistência entre resultado apresentado e exportado.
- Separação clara por camada (UI captura, domínio define contrato, data executa).

### Trade-offs

- Filtragem textual permanece em memória neste incremento, dependente do volume carregado.
- Regras contextuais de visibilidade exigem mapeamento explícito para evitar drift de estado.
