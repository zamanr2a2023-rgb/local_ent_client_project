# Source of Truth: Location & Tracking

## Objetivo do domínio
- Disponibilizar tracking operacional de motorista em tempo real para execução da viagem.

## Entidades e contratos
- Localização do motorista em RTDB `driverLocations/{driverId}`.
- Presença do motorista em RTDB `driverPresence/{driverId}`.
- Entidade de domínio de localização no app: `DriverLocation`.

## Workflow canónico
1. Driver inicia sessão operacional e ativa partilha de localização.
2. App publica updates de localização/presença no RTDB.
3. Cliente consome localização do motorista durante viagem ativa.
4. Backend usa localização/presença para atribuição e monitorização de heartbeat.

## Invariantes de negócio
- Tracking ativo apenas em contexto operacional válido.
- Localização stale pode excluir motorista de atribuições automáticas.
- Encerramento de sessão remove/atualiza presença para evitar falso disponível.

## Regras de autorização
- Escrita de localização/presença é ownership-based por `driverId`.
- Leitura por cliente é condicionada a participação na viagem ativa.
- Operações globais de monitorização são backend/admin.

## Integrações e dependências
- RTDB para coordenadas e presença.
- Firestore para estado de viagem e relação cliente-motorista.
- Cloud Functions para heartbeat monitor e dispatch operacional.

## Estados de erro e edge cases
- Permissão de localização negada no dispositivo.
- Falha de stream de localização ou conectividade.
- Dados stale e inconsistentes entre presença e estado real da viagem.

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
