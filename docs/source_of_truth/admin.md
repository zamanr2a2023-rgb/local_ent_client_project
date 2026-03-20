# Source of Truth: Admin

## Objetivo do domínio
- Centralizar operações administrativas e operacionais com controlo de permissões por papel.

## Entidades e contratos
- Entidades principais: utilizadores, motoristas, viaturas, tipos de transporte, tarifas, saldos, auditoria, eventos e relatórios.
- Ações administrativas críticas são executadas por callables/backend com validação de papel.

## Capacidades administrativas
- Gestão de utilizadores (`admin` completo; `manager` restrito a operação).
- Gestão de frota e associação motorista-viatura.
  - picker de atribuição apresenta thumbnail da viatura (ou placeholder), matrícula, modelo e estado.
- Gestão de pricing/tarifário e dias especiais.
- Gestão de câmbio de apresentação (`config/currency`) com taxas definidas manualmente pelo admin:
  - `1 CVE = X EUR` (`cveToEur`, string decimal);
  - `1 CVE = Y USD` (`cveToUsd`, string decimal);
  - metadados `updatedAt`, `updatedBy` e `version` opcional.
- Ecrã administrativo de FX com guardrails:
  - helpers inversos somente leitura (`1 EUR ≈ ... CVE`, `1 USD ≈ ... CVE`);
  - aviso não bloqueante quando configuração está em falta/inválida (renderização da app cai para EUR).
- Gestão de contacto operacional de recuperação de password em `config/support`:
  - campo `supportPhone` definido por admin;
  - metadados `updatedAt`, `updatedBy`, `version` opcional.
- Pedidos operacionais de recuperação de password:
  - criados por callable público `requestPasswordHelp` (resposta invariável);
  - visíveis em `supportRequests/{id}` para `admin|manager`;
  - resolução via callable autenticado `resolvePasswordHelpRequest`.
- Experiência administrativa partilha o seletor global de idioma da app (`EN`, `PT-PT`, `ES`) em tempo real:
  - override manual em Definições;
  - ação explícita para repor “idioma do dispositivo”;
  - fallback para `pt_PT` quando idioma do dispositivo não é suportado.
- Ajustes de saldo e consulta operacional.
- Gestão de tipos de transporte:
  - criação e edição de `transport_types/{id}` no backoffice admin;
  - `id` imutável em edição;
  - atualização de `name`, `description` e `multiplier` via callable autenticado `updateTransportType`;
  - backfill automático de `vehicles.defaultTransportType.name` para viaturas que referenciam esse tipo;
  - viagens e reservas históricas não são regravadas.
- Consulta de auditoria e exportação de relatórios.
  - Em Android/iOS, `Exportar CSV` abre a share sheet nativa do sistema.
  - Em plataformas sem partilha nativa de ficheiros, o fallback é preview/cópia manual do CSV.
- Configuração de permissões por manager:
  - ecrã dedicado `Permissões de managers` no home admin;
  - presets rápidos (`Leitura`, `Operacional`) e aplicação em lote para managers não configurados;
  - gravação via callable `setManagerPermissions` com merge seguro de claims e validação de payload `<= 1000 bytes`;
  - espelho no perfil (`users/{uid}.managerPermissions`) com `updatedAt`/`updatedBy`.
- Consulta de avaliações de motorista com contexto operacional:
  - header com avatar/foto do motorista;
  - linhas com cliente legível, data+hora e feedback quando existir;
  - cards não expõem referência curta da viagem;
  - tocar numa avaliação abre o detalhe operacional da viagem.
- Consulta operacional de recusas de motorista no detalhe da viagem (fonte `tripEvents`), acessível a `admin` e `manager`.
- Consulta operacional de viagens sem motorista (`NO_DRIVERS_AVAILABLE`) com motivo legível e código técnico (`unfulfilledReason`) na lista e no detalhe, acessível a `manager`.
- Relatórios operacionais em shell única `/admin/reports`:
  - tabs lazy `Resumo`, `Explorador de Viagens` e `Extrato do Cliente`;
  - `Resumo` e `Explorador` disponíveis para `admin` e `manager` com permissão `vr`;
  - `Extrato do Cliente` restrito a `admin`;
  - `Explorador` e `Extrato` usam paginação explícita por cursor e preservam scroll, filtros e resultados já carregados por tab;
  - pesquisa global do topo é `debounced` e não invalida a tab inteira a cada tecla;
  - Fase 1 usa filtros estruturados na query fonte e pesquisa global apenas como pós-filtragem local sobre resultados já carregados;
  - cartões relacionais da Fase 1 são sempre rotulados como `Relações nos resultados carregados`;
  - `Exportar resultados carregados` em `Explorador` e `Extrato` exporta apenas a janela já carregada no ecrã;
  - roadmap Fase 2: read models dedicados com Algolia para pesquisa textual/facetada e BigQuery para analytics, reconciliação histórica e exports completos.
  - Período de viagens concluídas é avaliado por `completedAt` (janela temporal `[from, to)`).
  - Identidade de cliente/motorista/viatura é resolvida em modo `snapshot-only` a partir de `clientSummary`/`driverSummary`/`vehicleSummary`.
  - Quando faltar summary legível, o fallback é `Referência ABCD...WXYZ` (sem ID cru por defeito).
- Auditoria administrativa apresenta `Alvo` em formato legível; IDs completos ficam apenas em `Detalhes técnicos`.
  - Quando o alvo representa um utilizador, a identidade principal é `nome - email`.
  - Novos registos persistem `subjectDisplayName`/`subjectEmail` no momento da ação sempre que essa identidade já exista no fluxo.
  - Registos legacy sem estes campos usam resolução best-effort em runtime via callable em lote + cache local do ecrã.
- Criação de eventos administrativos com lembretes configuráveis por evento para motoristas:
  - alvo `broadcast` (todos) ou `driver` com `targetIds` explícito
  - seleção multi-motorista com pesquisa + checklist até `200` destinatários por evento direcionado
  - `1..5` tempos por evento
  - UI do formulário apresenta offsets em ordem crescente (`1 -> 60`) para melhor leitura
  - cada tempo entre `1..60` minutos antes do horário agendado em novas gravações
  - eventos legacy com offset `>60` continuam legíveis, mas não podem ser regravados sem correção
  - fallback `[15]` quando a lista chega vazia/inválida ao backend
  - normalização interna de persistência/dispatch mantém ordem canónica existente (descendente)
  - contrato `targetId` (singular) removido do runtime
- Edição de tarifário:
  - admin configura `1..5` faixas contínuas de preço por km em `tariffs/admin_default`;
  - o contrato ativo do tarifário não inclui preço por minuto de viagem nem tarifa própria de extensão;
  - a única componente temporal monetária configurável é `perWaitMinute`;
  - a edição das faixas de distância é sequencial: a faixa seguinte só desbloqueia quando a anterior estiver completa;
  - valores monetários na UI são editados em unidades major formatadas (ex.: `12,50`), com persistência em `amountMinor`;
  - com multi-moeda de UI: edição pode ser feita em `CVE`/`EUR`/`USD`, com helper em tempo real `≈ €X.XX` e persistência sempre em EUR (`amountMinor`);
  - se a moeda de exibição mudar com o formulário aberto, os valores monetários já introduzidos são reconvertidos para a nova moeda de UI; nunca são reinterpretados na nova moeda;
  - admin configura `1..5` períodos de multiplicador `time_range` com regras:
    - sem sobreposição;
    - overnight permitido (ex.: `22:00-02:00`);
    - início inclusivo e fim exclusivo;
    - multiplicador entre `0.50` e `3.00` (2 casas decimais);
  - admin pode configurar multiplicador `holiday` por lista explícita de datas;
  - o contrato ativo do tarifário não suporta multiplicador por dia da semana;
  - `tariffs/public_default` é espelhado automaticamente por Cloud Function idempotente;
  - `public_default` não é editável diretamente por write de cliente/app.
- Padrão de validação de inputs administrativos:
  - formulários operacionais com `Form` + erro inline;
  - submit bloqueado quando inválido;
  - foco/scroll para o primeiro erro apenas no submit;
  - parsing numérico locale-aware (`pt-PT`) com aceitação de `,` e `.` no input.

## Filtros e ordenação em listas administrativas (Fases 1 e 2)
- Padrão de recuperação:
  - quando existirem filtros ativos, a `FilterBar` expõe `Repor filtros` inline;
  - se os filtros levarem a zero resultados, o cabeçalho e a `FilterBar` mantêm-se visíveis;
  - o empty state filtrado expõe `Repor filtros` e `Ajustar filtros`.
- Relatórios (`admin_reports_screen`):
  - `Resumo`:
    - barra superior com tipo rápido (`cliente`, `motorista`, `viatura`, `período`), pesquisa global e ordenação (`maior custo`, `mais viagens`, `maior duração`, `ordem alfabética`);
    - filtros avançados em bottom sheet (intervalo de datas, dívida e pesquisa contextual por cliente/motorista/viatura);
    - mantém exportação CSV completa do resultado agregado filtrado.
  - `Explorador de Viagens`:
    - lista crua paginada com blocos operacional, financeiro, relacional e auditoria;
    - filtros estruturados fonte: `dateRange`, `clientId/client text`, `driverId/driver text`, `vehicleId/vehicle text`, `tripStatus`, `debtFilter`;
    - pesquisa global do topo é `debounced` (`350ms`) e aplicada localmente apenas aos resultados já carregados;
    - cartões relacionais da Fase 1 mostram apenas relações derivadas dos resultados já carregados;
    - exportação visível como `Exportar resultados carregados`, com nota explícita de export parcial.
  - `Extrato do Cliente`:
    - requer cliente selecionado antes de carregar resultados;
    - mostra reconciliação completa do período: `saldo inicial`, `créditos`, `débitos`, `saldo final`, `dívida no fim do período`;
    - lista paginada com movimentos do ledger base `balance_adjustments`, enriquecidos com contexto de viagem/extensão/ajuste quando houver `tripId`;
    - pesquisa global do topo é `debounced` (`350ms`) e aplicada apenas aos movimentos já carregados;
    - exportação visível como `Exportar resultados carregados`, com nota explícita de export parcial.
  - todas as tabs preservam estado próprio, não perdem scroll ao alternar e não fazem refresh destrutivo ao escrever na pesquisa;
  - cabeçalho, filtros e resultados participam no mesmo scroll vertical de cada tab;
  - exportação CSV usa share sheet nativa em mobile e diálogo de fallback em web/desktop;
  - período mantém-se obrigatório para consulta.
- Auditoria (`admin_audit_screen`):
  - barra superior com tipo de ação rápido e ordenação (`mais recentes`/`mais antigas`);
  - filtros avançados em bottom sheet (`dateRange`, `email do administrador`);
  - cabeçalho, filtros e lista participam no mesmo scroll vertical do ecrã;
  - ordenação ascendente/descendente aplicada localmente sobre os registos recebidos.
  - `Alvo` com padrão human-friendly e fallback de referência curta em vez de ID cru.
  - auditorias user-targeted apresentam `Nome - email` quando a identidade do alvo existe ou pode ser resolvida.
  - novos registos usam `adminEmail` como identidade principal do actor quando disponível; `adminName` é legado/opcional.
  - identidade principal do actor mostrada por `adminEmail` quando disponível;
  - registos legacy sem `adminEmail` usam resolução best-effort por callable em lote + cache local do ecrã;
  - `adminId` completo fica restrito a `Detalhes técnicos`.
  - `subject` bruto continua apenas em `Detalhes técnicos`.
- Utilizadores (`admin_users_screen`):
  - barra superior com pesquisa, chips rápidos por papel (ou disponibilidade no modo restrito) e ordenação;
  - filtros avançados em bottom sheet (`status`, `disponibilidade do motorista`);
  - cabeçalho, filtros e lista participam no mesmo scroll vertical do ecrã;
  - filtragem aplicada localmente sobre o stream combinado de utilizadores.
  - cards de motorista em formato operacional human-friendly:
    - primário: nome legível;
    - secundário: contacto (`telefone` e/ou `email`);
    - metadata: estado da conta, disponibilidade e viatura atribuída;
    - IDs completos ocultos por defeito.
  - fallback de identidade:
    - pessoa: `displayName -> name -> email -> phone -> Referência ABCD...WXYZ`;
    - viatura: `plate -> model -> Referência ABCD...WXYZ`.
  - detalhes técnicos em bottom sheet dedicado com ação de copiar e dismiss explícito.
- Frota (`admin_fleet_screen`):
  - barra superior com pesquisa, chips rápidos por estado da viatura e ordenação;
  - filtros avançados em bottom sheet (`atribuição`, `tipo de transporte`);
  - cabeçalho, filtros e lista participam no mesmo scroll vertical do ecrã;
  - filtragem aplicada localmente sobre o stream de viaturas e mapa de atribuições.
- Saldos (`admin_balances_screen`):
  - barra superior com pesquisa, chips rápidos de risco de saldo e ordenação;
  - filtros avançados em bottom sheet (`estado do cliente`);
  - cabeçalho, filtros e lista participam no mesmo scroll vertical do ecrã;
  - filtragem aplicada localmente sobre o stream combinado de perfis/saldos.
- Tipos de transporte (`admin_transport_types_screen`):
  - cabeçalho, ação principal e lista participam no mesmo scroll vertical do ecrã;
  - catálogo suporta criação e edição no mesmo bottom sheet;
  - cartões expõem ação explícita de editar;
  - updates com backfill parcial devolvem feedback com ação `Tentar novamente`.
- Persistência local de filtros ativa para `adminReports`, `adminAudit`, `adminUsers`, `adminFleet` e `adminBalances`.

## Regras de autorização
- `admin`: permissões totais de administração.
- `manager`: subconjunto operacional (suporte e operações de terreno).
- `manager` não recebe leitura global de `users`; visibilidade transversal de recuperação de password é exclusivamente via `supportRequests`.
- Enforcement em três camadas para manager:
  - UI/rota: guards por permissão (`vt`, `vd`, `vr`, `va`, `vs`, `me`).
  - Firestore Rules: gates explícitos `managerCan*` por coleção/ação.
  - Callables: verificação de claims em operações sensíveis (`cs`, `rp`).
- Query safety (“rules are not filters”):
  - no modo manager, consultas de utilizadores evitam query mista insegura;
  - `vc=false`: query apenas `role == driver`;
  - `vc=true`: duas queries separadas (`driver` + `client`) com merge local determinístico.
- `client`/`driver`: sem permissões de administração global.
- Firestore Rules e callables aplicam fronteiras de acesso.
- O atalho de definições por ícone segue a política global de navegação:
  - visível apenas no landing por role;
  - oculto nos ecrãs internos administrativos/operacionais.

## Operação de suporte (manager)
- `supportStatus` no detalhe operacional é enum fechado com os códigos:
  - `open`, `in_analysis`, `waiting_client`, `resolved`, `escalated`.
- Cancelamento por suporte é pré-viagem:
  - permitido apenas até `DRIVER_ARRIVED`;
  - bloqueado de `IN_TRIP` em diante.
- O bloqueio é aplicado em UI e callable backend (`failed-precondition`, `reason=cannot_cancel_after_trip_started`).
- Lista e detalhe do gestor exibem estado operacional com chips coloridos + ícone + texto (acessível, sem depender apenas da cor).

## Integrações e dependências
- Firestore: coleções administrativas e operacionais.
- Cloud Functions: ações administrativas sensíveis (ex.: delete user, eventos).
- UI admin/manager para operação diária.

## Estados de erro e edge cases
- Operação negada por papel insuficiente (`permission-denied`).
- Entidades em estado inválido para ação (ex.: associação de viatura inexistente).
- Conflitos de consistência entre estado operacional e ação manual.

## Fora de escopo
- Workflow de aprovação multinível para ações administrativas.
- Integração com IAM externo granular por recurso.

## Desvios do baseline MVP
- Papel `manager` mantém um subconjunto de capacidades operacionais de administração.
- `manager` tem acesso a relatórios operacionais filtráveis via módulo de operações.

## Referências de implementação
- `lib/features/admin/presentation/screens/`
- `lib/features/manager/presentation/screens/`
- `functions/src/admin/buildAdminFunctions.ts`
- `functions/src/index.ts` (composition root/export surface)
- `firestore.rules`
