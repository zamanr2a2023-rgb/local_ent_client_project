# Source of Truth: Balances

## Objetivo do domínio
- Controlar saldo e limite de dívida do cliente com regra financeira única e previsível.

## Entidades e contratos
- Entidade: `Balance` com `balance` e `debtLimit` do tipo `Money`.
- Saldo e limite devem partilhar a mesma moeda.
- Snapshot financeiro de viagem e recibos alimentam atualização de saldo no backend.

## Regras de limite e elegibilidade
- Regra canónica de limite: `balanceAfterMinor >= -creditLimitMinor`.
- Violação da regra devolve `LIMIT_EXCEEDED` em caminhos críticos.
- Pré-check no cliente é auxiliar; decisão final é sempre server-side.

## Guardrails monetários
- Todos os valores novos usam `{ amountMinor, currency }`.
- `currency` obrigatório em payloads monetários.
- Operações monetárias no domínio exigem same-currency.
- Formatação de moeda apenas na borda de apresentação.

## Regras de autorização
- Cliente lê o próprio saldo.
- Ajustes administrativos de saldo são restritos a papéis operacionais autorizados.
- Débitos automáticos por viagem concluída são feitos no backend transacional.

## Integrações e dependências
- Firestore: `balances`, `ledger` e snapshots financeiros em `trips`.
- Functions: validação de elegibilidade e finalização de cobrança.
- UI cliente/admin para consulta e ações permitidas.

## Estados de erro e edge cases
- Payload sem moeda explícita é inválido.
- Tentativa de operação entre moedas diferentes gera erro.
- Divergência legado (`*Cents`) permanece apenas em pontos ainda não migrados e deve ser tratada como dívida técnica.

## Fora de escopo
- Carteira multi-moeda por utilizador.
- Integração com gateway de pagamentos externo em tempo real.

## Desvios do baseline MVP
- Compatibilidade interna com campos `*Cents` permanece em componentes não críticos (principalmente reporting/validação legada).

## Referências de implementação
- `lib/features/client/domain/entities/balance.dart`
- `lib/features/client/data/mappers/balance_firestore_mapper.dart`
- `lib/features/client/domain/usecases/validate_trip_eligibility.dart`
- `functions/src/trips/buildTripsFunctions.ts` (eligibilidade e finalização)
- `functions/src/index.ts` (composition root/export surface)
- `docs/adr/0003-money-contract-and-minor-units.md`
