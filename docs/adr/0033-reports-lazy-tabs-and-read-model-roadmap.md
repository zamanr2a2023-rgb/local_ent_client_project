# ADR 0033: Relatórios com tabs lazy, contratos ricos e roadmap para read model dedicado

## Estado
Aceite

## Contexto
- A área `/admin/reports` precisava de responder melhor a consultas operacionais cruzadas:
  - com que motoristas um cliente viajou;
  - que carros um motorista conduziu;
  - onde um carro andou e com quem;
  - extrato completo do cliente com reconciliação do período.
- Uma solução baseada em full-scan e pesquisa relacional em memória sobre todo o histórico degradaria precisamente na área que precisa de mais poder e escala.
- Ao mesmo tempo, a app ainda não tem read model dedicado nem infra de reporting externo pronta para substituir o Firestore operacional.

## Decisão
- Manter uma shell única `/admin/reports` com três tabs:
  - `Resumo`
  - `Explorador de Viagens`
  - `Extrato do Cliente`
- Cada tab carrega lazy na primeira abertura e preserva estado próprio:
  - filtros estruturados
  - texto de pesquisa
  - cursor
  - resultados carregados
  - scroll
- `Explorador` e `Extrato` são paginados explicitamente por cursor.
- Fase 1:
  - queries fonte usam apenas filtros estruturados sobre o Firestore operacional;
  - pesquisa global é `debounced` e aplicada apenas como pós-filtragem local sobre datasets já carregados;
  - cartões relacionais são explicitamente `baseados nos resultados carregados`;
  - export em `Explorador` e `Extrato` é explicitamente parcial: só inclui resultados já carregados.
- Fase 1 usa contratos de apresentação ricos e estáveis:
  - `TripExplorerRecord` com blocos `operational`, `financial`, `relational`, `audit`;
  - `ClientStatementEntry` com blocos `operational`, `financial`, `relational`, `audit`;
  - `ClientStatementReconciliation` para o topo do extrato.
- Fase 2:
  - Algolia para pesquisa textual/facetada e relações globais reais do explorador;
  - BigQuery para fact tables de viagens, ciclos de extensão, ledger do cliente e exports completos.
- Os widgets não dependem da shape Firestore; dependem apenas dos contratos de apresentação e de repositórios trocáveis.

## Consequências
- A Fase 1 entrega valor operacional sem full-scan destrutivo do histórico.
- A pesquisa global da Fase 1 não promete cobertura histórica completa; cobre apenas resultados já carregados da query estruturada atual.
- `Resumo` mantém export agregado completo.
- `Explorador` e `Extrato` mostram labeling explícito de export parcial na Fase 1.
- Cartões relacionais da Fase 1 não podem ser apresentados como verdade global.
- A transição para Algolia/BigQuery na Fase 2 não exige redesenhar a UI nem quebrar os contratos de apresentação.

## Read model mínimo da Fase 2
- Algolia:
  - índice `trip_explorer_index`
  - campos mínimos: `tripId`, `status`, `transportType`, `requestedAt`, `startedAt`, `completedAt`, `clientId`, `clientName`, `driverId`, `driverName`, `vehicleId`, `vehicleName`, `vehiclePlate`, `pickupAddress`, `destinationAddress`, `hasDebt`, `hasPostChargeExtension`
- BigQuery:
  - `fact_trips`
  - `fact_trip_extension_cycles`
  - `fact_client_ledger`
  - `dim_clients`
  - `dim_drivers`
  - `dim_vehicles`

## Alternativas rejeitadas
- Full-scan do histórico Firestore com pesquisa e relações calculadas integralmente em memória.
  - Rejeitado por custo, latência, limites de query e degradação previsível da UX.
- Criar desde já uma stack completa de reporting externo antes de entregar Fase 1.
  - Rejeitado por aumentar demasiado o escopo e atrasar o ganho operacional imediato.
