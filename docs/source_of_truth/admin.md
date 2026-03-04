# Source of Truth: Admin

## Objetivo do domínio
- Centralizar operações administrativas e operacionais com controlo de permissões por papel.

## Entidades e contratos
- Entidades principais: utilizadores, motoristas, viaturas, tipos de transporte, tarifas, saldos, auditoria, eventos e relatórios.
- Ações administrativas críticas são executadas por callables/backend com validação de papel.

## Capacidades administrativas
- Gestão de utilizadores (`admin` completo; `manager` restrito a operação).
- Gestão de frota e associação motorista-viatura.
- Gestão de pricing/tarifário e dias especiais.
- Ajustes de saldo e consulta operacional.
- Consulta de auditoria e exportação de relatórios.
- Consulta operacional de recusas de motorista no detalhe da viagem (fonte `tripEvents`), acessível a `admin` e `manager`.
- Consulta operacional de viagens sem motorista (`NO_DRIVERS_AVAILABLE`) com motivo legível e código técnico (`unfulfilledReason`) na lista e no detalhe, acessível a `manager`.
- Relatórios operacionais com filtros por intervalo, tipo, dívida, motorista e viatura.
- Criação de eventos administrativos com lembretes configuráveis por evento para motoristas:
  - alvo `broadcast` (todos) ou `driver` com `targetIds` explícito
  - seleção multi-motorista com pesquisa + checklist até `200` destinatários por evento direcionado
  - `1..5` tempos por evento
  - cada tempo entre `1..180` minutos antes do horário agendado
  - fallback `[15]` quando a lista chega vazia/inválida ao backend
  - contrato `targetId` (singular) removido do runtime
- Edição de tarifário:
  - admin configura `1..5` faixas contínuas de preço por km em `tariffs/admin_default`;
  - valores monetários na UI são editados em unidades major formatadas (ex.: `12,50`), com persistência em `amountMinor`;
  - sem conversão cambial (FX): a moeda de edição é a moeda única do próprio tarifário; drift de moedas bloqueia gravação;
  - admin configura `1..5` períodos de multiplicador `time_range` com regras:
    - sem sobreposição;
    - overnight permitido (ex.: `22:00-02:00`);
    - início inclusivo e fim exclusivo;
    - multiplicador entre `0.50` e `3.00` (2 casas decimais);
  - `tariffs/public_default` é espelhado automaticamente por Cloud Function idempotente;
  - `public_default` não é editável diretamente por write de cliente/app.

## Regras de autorização
- `admin`: permissões totais de administração.
- `manager`: subconjunto operacional (suporte e operações de terreno).
- `client`/`driver`: sem permissões de administração global.
- Firestore Rules e callables aplicam fronteiras de acesso.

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
