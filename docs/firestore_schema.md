# Esquema Firestore MVP

## Coleções

### users/{uid}
- uid (string, id do documento)
- role (string: `client`, `driver`, `admin`)
- name (string)
- phone (string)
- isActive (bool)
- availability (bool, apenas para condutores)
- createdAt (timestamp)
- updatedAt (timestamp)

Para condutores, `isActive` e `availability` vivem em `users/{uid}` como fonte de verdade.

### vehicles/{vehicleId}
- plate (string)
- make (string)
- model (string)
- color (string)
- isActive (bool)
- createdAt (timestamp)
- updatedAt (timestamp)

### driverVehicleAssignments/{driverId} (fonte de verdade)
- vehicleId (string)
- updatedAt (timestamp)

Esta coleção é a **única** fonte de verdade para atribuições condutor → viatura.
Os campos `users/{driverId}.vehicleId` e `vehicles/{vehicleId}.driverId` estão
**descontinuados** e não devem ser escritos.

### vehicleDriverAssignments/{vehicleId} (modelo derivado)
- driverId (string)
- vehicleId (string)
- updatedAt (timestamp)

Modelo de leitura mantido automaticamente a partir de
`driverVehicleAssignments/{driverId}` para pesquisas rápidas por viatura.

### driverStatus/{driverId}
- isAvailable (bool)
- lastSeenAt (timestamp)
- lastHeartbeatAlertAt (timestamp)
- updatedAt (timestamp)

Localização do condutor é mantida apenas no Realtime Database em
`driverLocations/{driverId}`.

### tariffs/{tariffId}
- baseCents (int)
- perKmCents (int)
- perMinCents (int)
- perWaitMinCents (int)
- multiplierRules (array<map>)
  - id (string)
  - type (string: `dayOfWeek`, `timeRange`, `holiday`)
  - multiplier (double)
  - daysOfWeek (array<int>, opcional)
  - timeRange (map, opcional)
    - startMinutes (int)
    - endMinutes (int)
  - holidayDates (array<timestamp>, opcional)
- createdAt (timestamp)
- updatedAt (timestamp)

### balances/{clientId}
- balanceCents (int)
- debtLimitCents (int, default `-2000`)
- updatedAt (timestamp)

### trips/{tripId}
- state (string, ver estados abaixo)
- participants (map)
  - clientId (string)
  - driverId (string?)
  - vehicleId (string?)
- pricingSnapshot (map)
  - baseCents (int)
  - perKmCents (int)
  - perMinCents (int)
  - perWaitMinCents (int)
  - lateCancellationFeeCents (int)
  - noShowFeeCents (int)
  - appliedMultiplierId (string?, regra aplicada)
  - appliedMultiplier (double)
  - estimatedTotalCents (int?)
- timestamps (map)
  - createdAt (timestamp)
  - requestedAt (timestamp?)
  - acceptedAt (timestamp?)
  - arrivedAt (timestamp?)
  - startedAt (timestamp?)
  - completedAt (timestamp?)
  - cancelledAt (timestamp?)
  - updatedAt (timestamp?)

### tripEvents/{tripId}/events/{eventId}
- fromState (string)
- toState (string)
- actorId (string)
- createdAt (timestamp)

### reservations/{reservationId}
- clientId (string)
- scheduledAt (timestamp)
- status (string: `scheduled`, `pending`, `confirmed`, `cancelled`, `failed`, `completed`)
- assignedDriverId (string?)
- createdAt (timestamp)
- updatedAt (timestamp)

## Estados da viagem (MVP workflow fechado)

`requested → accepted → arrived → inProgress → completed`

`cancelled` pode ser aplicado a partir de qualquer estado antes de `completed`.

## Estratégia de timestamps do servidor

- Todos os documentos com `createdAt`/`updatedAt` usam `FieldValue.serverTimestamp()` na criação.
- Atualizações usam `FieldValue.serverTimestamp()` apenas em `updatedAt`.
- Ao ler, os timestamps devem ser convertidos para `DateTime`.

## Realtime Database

### driverLocations/{driverId}
- lat (double)
- lng (double)
- heading (double?)
- speed (double?)
- ts (epoch em milissegundos)
