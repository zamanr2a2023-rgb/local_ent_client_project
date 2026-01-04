# UI Spec — MVP (Map-First, Role-Based)

This spec defines the MVP UI for Client, Driver, and Admin roles using existing design tokens in `lib/app/theme/*` and localization via `lib/l10n/*.arb`. It is intentionally minimal, calm, and implementable with Flutter widgets and current architecture patterns.

## Global Principles
- **Map-first layout:** map is the primary surface for Client and Driver flows. Overlays must be compact and anchored (bottom sheets/cards) and must not block map interaction.
- **State-driven UI:** loading/empty/error/success states are explicit and visible.
- **Localization required:** all user-facing text is defined as ARB keys (pt-PT primary). No hard-coded strings.
- **Mock data only:** all data comes from Data layer mocks; UI reflects domain state.

---

## Information Architecture by Role

### Client
- **Primary objectives:** Request a ride quickly, track current trip, manage reservations and past trips, access account.
- **Navigation (bottom tabs):**
  1. **Request Ride** (map-first)
  2. **Reservations**
  3. **Trips**
  4. **Account**

### Driver
- **Primary objectives:** Toggle availability, accept incoming trips, navigate active trip, review trip history, account.
- **Navigation (bottom tabs):**
  1. **Availability** (map-first)
  2. **Incoming/Active Trip** (contextual state)
  3. **Trips**
  4. **Account**

### Admin
- **Primary objectives:** High-level monitoring, manage users/fleet, configure tariffs, view reports and audit logs.
- **Navigation (side rail on tablet/web; bottom tabs on mobile):**
  1. **Dashboard**
  2. **Users**
  3. **Fleet**
  4. **Tariffs**
  5. **Reports**
  6. **Audit**

---

## Screens (Purpose, CTA, States, Required Data)

### Client — Request Ride (Map)
- **Purpose:** Choose pickup/drop-off, preview route, request trip.
- **Primary CTA:** `ctaRequestRide` (e.g., "Pedir viagem").
- **States:**
  - **Loading:** map data/loading drivers; show subtle loader + disabled CTA.
  - **Empty:** no drivers available; show message and retry action.
  - **Error:** map/driver load failed; show retry action.
  - **Success:** route preview + driver availability shown.
- **Required data:** device location, available drivers, pickup/drop-off selections, fare estimate, ride options.

### Client — Reservations
- **Purpose:** View upcoming reservations and create new.
- **Primary CTA:** `ctaNewReservation`.
- **States:** loading list, empty list, error fetching, success list.
- **Required data:** reservations list, reservation status, scheduled time, pickup/drop-off.

### Client — Trips
- **Purpose:** View active and past trips.
- **Primary CTA:** `ctaViewTripDetails` (contextual per trip item).
- **States:** loading, empty, error, success list.
- **Required data:** trip list, status, driver name, timestamps, fare.

### Client — Account
- **Purpose:** Profile, payment methods, debt limit info, support.
- **Primary CTA:** `ctaSignOut`.
- **States:** loading profile, error, success.
- **Required data:** user profile, debt balance, payment methods.

### Driver — Availability (Map)
- **Purpose:** Go online/offline, broadcast location, see demand.
- **Primary CTA:** `ctaGoOnline` / `ctaGoOffline`.
- **States:** loading availability, error toggling, success (online/offline).
- **Required data:** driver availability state, current location.

### Driver — Incoming/Active Trip (Map)
- **Purpose:** Accept/decline incoming request; manage active trip.
- **Primary CTA:**
  - Incoming: `ctaAcceptTrip`
  - Active: `ctaStartTrip`, `ctaCompleteTrip`, `ctaReportIssue`
- **States:** loading request, empty (no requests), error, success (active trip).
- **Required data:** incoming request details, route, rider info, ETA, trip status.

### Driver — Trips
- **Purpose:** Trip history and earnings summary.
- **Primary CTA:** `ctaViewTripDetails`.
- **States:** loading, empty, error, success list.
- **Required data:** trip list, earnings, trip status.

### Driver — Account
- **Purpose:** Profile, documents, vehicle info, payout settings.
- **Primary CTA:** `ctaSignOut`.
- **States:** loading, error, success.
- **Required data:** driver profile, vehicle, payout settings.

### Admin — Dashboard
- **Purpose:** KPIs overview (rides today, active drivers, revenue).
- **Primary CTA:** `ctaViewReports`.
- **States:** loading metrics, error, success.
- **Required data:** KPI aggregates.

### Admin — Users
- **Purpose:** Manage clients/drivers/admins.
- **Primary CTA:** `ctaInviteUser`.
- **States:** loading list, empty, error, success list.
- **Required data:** user list, roles, status.

### Admin — Fleet
- **Purpose:** Manage vehicles and assignments.
- **Primary CTA:** `ctaAddVehicle`.
- **States:** loading list, empty, error, success list.
- **Required data:** vehicle list, assignments, status.

### Admin — Tariffs
- **Purpose:** Configure pricing and fees.
- **Primary CTA:** `ctaUpdateTariffs`.
- **States:** loading, error, success.
- **Required data:** tariff configuration, last update timestamp.

### Admin — Reports
- **Purpose:** View operational and financial reports.
- **Primary CTA:** `ctaExportReport`.
- **States:** loading, empty, error, success list.
- **Required data:** report list, filters, generated timestamps.

### Admin — Audit
- **Purpose:** View audit logs for key actions.
- **Primary CTA:** `ctaFilterAudit`.
- **States:** loading, empty, error, success list.
- **Required data:** audit log entries, actor, action, timestamp.

---

## Trip Status Language (Localized Keys)
Use explicit status language for clarity. Keys are examples; actual text lives in ARB.
- `tripStatusRequested` (Pedido)
- `tripStatusAssigned` (Motorista atribuído)
- `tripStatusAccepted` (Aceite pelo motorista)
- `tripStatusArriving` (A caminho do ponto de recolha)
- `tripStatusArrived` (Chegou ao ponto de recolha)
- `tripStatusInProgress` (Viagem em curso)
- `tripStatusCompleted` (Concluída)
- `tripStatusCancelledClient` (Cancelada pelo cliente)
- `tripStatusCancelledDriver` (Cancelada pelo motorista)
- `tripStatusNoShow` (Cliente ausente)

---

## Copy Guidelines (pt-PT Keys)
- Use concise, calm language.
- Avoid blame or urgency; prefer neutral explanations.
- All labels, buttons, and messages must be ARB keys (no hard-coded strings).

### Example key groups
- **CTAs:** `ctaRequestRide`, `ctaAcceptTrip`, `ctaCompleteTrip`, `ctaNewReservation`, `ctaSignOut`
- **Errors:** `errorNetwork`, `errorUnavailableDrivers`, `errorLocationPermissionDenied`
- **Empty states:** `emptyNoReservations`, `emptyNoTrips`, `emptyNoRequests`
- **Loading:** `loadingGeneric`, `loadingMap`, `loadingTrips`

---

## Map-First Layout Rules
- Map occupies full screen behind overlays.
- Overlays are bottom sheets or compact cards with max height ~40% of screen.
- Primary CTA remains visible without blocking map gestures.
- Use translucent scrim only when necessary for focus; allow map pan/zoom whenever safe.

---

## Shared UI Primitives (Existing + Added)
Use and reuse these primitives instead of duplicating components:
- **Buttons:** `AppButton` (`lib/app/widgets/app_button.dart`) with `primary`, `secondary`, `danger`.
- **Cards:** `AppCard` (`lib/app/widgets/app_card.dart`) for list items and surface grouping.
- **Bottom sheets:** `AppBottomSheet` (`lib/app/widgets/app_bottom_sheet.dart`) for modal actions.
- **Banners:** `AppBanner` (`lib/app/widgets/app_banner.dart`) for inline alerts.
- **Loading indicator:** `AppLoadingIndicator` (`lib/app/widgets/app_loading_indicator.dart`).
- **Status chip:** `AppStatusChip` (`lib/app/widgets/app_status_chip.dart`) for trip and availability states.
- **State view:** `AppStateView` (`lib/app/widgets/app_state_view.dart`) for empty/loading/error.
- **Map overlay:** `AppMapOverlay` (`lib/app/widgets/app_map_overlay.dart`) for non-blocking map overlays.

---

## Minimal Design Language (Tokens-Based)
Use existing tokens in `lib/app/theme/*`.

### Spacing Scale
- Use `AppSpacing` values for padding/margins (no raw numbers).

### Typography
- Use `AppTypography` presets.
- Titles: screen header.
- Body: content and descriptions.
- Labels: chips and small metadata.

### Surfaces & Cards
- Use `AppColors.surface`/`surfaceContainer*` for cards and sheets.
- Elevation via `AppElevation` to indicate overlays above map.

### Button Hierarchy
- **Primary:** main action (e.g., request/accept/complete).
- **Secondary:** less critical (e.g., retry, view details).
- **Tertiary/Text:** dismiss, cancel, or auxiliary actions.

### Status Chips
- Use compact chips with role-neutral colors from tokens:
  - Success: `AppColors.tertiaryContainer` / `onTertiaryContainer`
  - Warning: `AppColors.secondaryContainer` / `onSecondaryContainer`
  - Error: `AppColors.errorContainer` / `onErrorContainer`

---

## Navigation Rationale (Brief)
- **Client/Driver:** bottom tabs for quick, predictable access; map-first screens are default to reduce friction.
- **Admin:** more sections; side rail on larger screens improves scanning, with mobile fallback to bottom tabs.
