# Source of Truth: Location & Tracking

## Objetivo do domínio
- Disponibilizar tracking operacional de motorista em tempo real para execução da viagem.

## Entidades e contratos
- Localização do motorista em RTDB `driverLocations/{driverId}`.
- Presença do motorista em RTDB `driverPresence/{driverId}`.
- Entidade de domínio de localização no app: `DriverLocation`.
- `driverStatus/{driverId}` no Firestore usa schema estrito para campos operacionais (`isAvailable`, `isActive`, `availabilityEnabled`, `updatedAt`).

## Workflow canónico
1. Driver inicia sessão operacional e ativa partilha de localização.
2. App publica updates de localização/presença no RTDB com cadência adaptativa:
   - modo idle disponível: menor frequência (45s) e envio condicional por mudança relevante;
   - modo operacional de viagem: maior frequência (30s).
3. App atualiza `driverStatus.lastSeenAt` no Firestore com limitação de frequência (máximo 1 escrita por 120 segundos por motorista) para controlo de custos.
4. Cliente consome localização do motorista durante viagem ativa.
5. Backend usa localização/presença para atribuição e monitorização de heartbeat.
6. A atribuição backend aplica pesquisa por raios progressivos (`12km` → `24km` → `40km`) e seleciona o melhor candidato dentro do primeiro raio com elegíveis.

## Invariantes de negócio
- Tracking ativo apenas em contexto operacional válido.
- Localização stale pode excluir motorista de atribuições automáticas.
- Janela stale canónica de localização RTDB para matching: `180s`.
- Heartbeat stale em Firestore é avaliado com margem operacional superior ao throttling do app para evitar falsos positivos de offline.
- Encerramento de sessão remove/atualiza presença para evitar falso disponível.
- Paths RTDB canónicos (`driverLocations/{driverId}` e `driverPresence/{driverId}`) e contrato de `onDisconnect` mantêm-se.

## Regras de autorização
- Escrita de localização/presença é ownership-based por `driverId`.
- Leitura por cliente é condicionada a participação na viagem ativa.
- Operações globais de monitorização são backend/admin.

## Integrações e dependências
- RTDB para coordenadas e presença.
- Firestore para estado de viagem e relação cliente-motorista, incluindo heartbeat resumido (`lastSeenAt`) com write throttling.
- Cloud Functions para heartbeat monitor e dispatch operacional.

## Estados de erro e edge cases
- Permissão de localização negada no dispositivo.
- Falha de stream de localização ou conectividade.
- Dados stale e inconsistentes entre presença e estado real da viagem.
- Documento `driverStatus` inválido é tratado como erro explícito (sem coerção de tipos legados).

## Fora de escopo
- Replaying histórico avançado de trajetos para analytics.
- Navegação turn-by-turn nativa no domínio de tracking.

## Desvios do baseline MVP
- Nenhum desvio funcional intencional relevante identificado neste domínio.

## Referências de implementação
- `lib/features/driver/domain/services/driver_location_sharing_coordinator.dart`
- `lib/features/driver/data/repositories/driver_location_repository_impl.dart`
- `lib/features/driver/data/repositories/driver_presence_store_impl.dart`
- `functions/src/trips/buildTripsFunctions.ts` (despacho por localização RTDB)
- `functions/src/drivers/buildDriversFunctions.ts` (monitorização heartbeat/sync público)
- `functions/src/index.ts` (composition root/export surface)
- `docs/adr/0016-firestore-strict-read-validation.md`
