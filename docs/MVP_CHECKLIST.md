# MVP Checklist (Vertical Slices)

This checklist is aligned to the current repo structure (features split into `data`, `domain`, `presentation`, dependency injection via `lib/app/di/injection.dart`, routing via `lib/app/router/*`, and localization via `lib/l10n/*.arb`). Each phase is a vertical slice with small tickets and clear acceptance criteria.

## Phase 0 — Foundation Alignment (Architecture + UX)
- [ ] **Ticket: Confirm role model + routing entry points**
  - **Scope:** `lib/app/router/app_role.dart`, `lib/app/router/app_router.dart`, `lib/app/router/routes.dart`
  - **Acceptance:** AppRole supports Client/Driver/Admin routes without hard-coded role logic in UI widgets; unknown routes use localized copy (`context.l10n`).
- [ ] **Ticket: Localization coverage baseline**
  - **Scope:** `lib/l10n/app_pt_PT.arb`, `lib/l10n/app_en.arb`, `l10n.yaml`
  - **Acceptance:** All user-facing copy for existing screens is moved to ARB files with pt-PT primary locale; no new hard-coded strings.
- [ ] **Ticket: Design tokens used in UI surfaces**
  - **Scope:** `lib/app/theme/*` (colors, spacing, typography, motion)
  - **Acceptance:** New UI screens consume tokens; no raw color/spacing constants added.

## Phase 1 — Authentication + Role Entry (Client/Driver/Admin)
- [ ] **Ticket: Role-aware onboarding flow**
  - **Scope:** `lib/features/onboarding/presentation/*`, `lib/app/router/app_router.dart`
  - **Acceptance:** Onboarding directs to login per role; copy localized; no business logic in widgets.
- [ ] **Ticket: Auth state management**
  - **Scope:** `lib/features/auth/presentation/bloc/*`, `lib/features/auth/domain/use_cases/*`, `lib/features/auth/data/repositories/fake_auth_repository.dart`
  - **Acceptance:** AuthBloc exposes loading/error/success states; errors are localized and surfaced in UI; fake auth remains in Data layer.

## Phase 2 — Core Map + Driver Availability (Client/Driver)
- [ ] **Ticket: Client map view with available drivers**
  - **Scope:** `lib/features/map/presentation/*`, `lib/features/map/domain/*`, `lib/features/map/data/*`
  - **Acceptance:** Map renders markers from repository data; empty/loading/error states are visible; no data logic in UI.
- [ ] **Ticket: Driver availability toggle**
  - **Scope:** `lib/features/map/domain/use_cases/*`, `lib/features/map/data/repositories/map_availability_repository_impl.dart`
  - **Acceptance:** Driver availability is managed via use case + repository; UI only reacts to state.
- [ ] **Ticket: Device location pipeline**
  - **Scope:** `lib/features/location/domain/usecases/*`, `lib/features/location/presentation/cubit/*`
  - **Acceptance:** Location permissions + live updates handled in cubits; failures show explicit UI state.

## Phase 3 — Trip Request → Assignment → Completion (Linear Workflow)
- [ ] **Ticket: Trip request (Client)**
  - **Scope:** New `lib/features/trips/...` aligned with existing feature structure
  - **Acceptance:** Client can request a trip; request state is reflected on map; mock data lives in Data layer.
- [ ] **Ticket: Auto-assignment (Driver)**
  - **Scope:** `lib/features/drivers/...` (new) and trip use cases
  - **Acceptance:** Assignment runs in domain use case; driver sees incoming request; no platform code in Domain/Presentation.
- [ ] **Ticket: Trip lifecycle states**
  - **Scope:** Trips domain entities + BLoC/Cubit
  - **Acceptance:** States cover requested → accepted → en-route → completed; UI reflects state transitions and loading/error cases.
- [ ] **Ticket: Payment summary + rating**
  - **Scope:** Trips presentation pages + localized strings
  - **Acceptance:** Payment summary and rating screens work on mock data; strings localized; no hard-coded values.

## Phase 4 — Reservations + Pricing
- [ ] **Ticket: Reservation creation and list**
  - **Scope:** `lib/features/reservations/...` (new)
  - **Acceptance:** Client can create and view scheduled rides; state-driven UI with explicit empty/loading/error.
- [ ] **Ticket: Pricing model**
  - **Scope:** Domain use cases + entities; Data mock calculators
  - **Acceptance:** Pricing computed in Domain use case (not UI); locale-aware currency formatting in Presentation.

## Phase 5 — Cancellations + Debt Limit
- [ ] **Ticket: Cancellation flow**
  - **Scope:** Trips domain + presentation
  - **Acceptance:** Cancellation reasons localized; policy logic in Domain; UI reflects penalty/debt state.
- [ ] **Ticket: Debt limit enforcement**
  - **Scope:** Domain use case + repository interface
  - **Acceptance:** Client blocked when debt limit exceeded; UI shows clear localized state.

## Phase 6 — Admin Reporting + Audit Logs
- [ ] **Ticket: Admin dashboard basics**
  - **Scope:** `lib/features/admin/...` (new)
  - **Acceptance:** Admin sees summary metrics; reports are mock-backed; localization complete.
- [ ] **Ticket: Audit log view**
  - **Scope:** Domain entities + Data mock repository + presentation list
  - **Acceptance:** Audit log entries are queryable in Data layer; UI lists entries with filters handled in Domain.

## Phase 7 — Firebase Replacement Readiness (Post-MVP)
- [ ] **Ticket: Swap mock repositories to Firebase implementations**
  - **Scope:** Data layer only; DI registration in `lib/app/di/injection.config.dart`
  - **Acceptance:** Presentation + Domain untouched; switching DI bindings updates data sources only.
