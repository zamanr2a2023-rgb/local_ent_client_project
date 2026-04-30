# AGENTS.md

## Role & Expectations

You are an AI assistant contributing to a **production-grade Flutter application** built with **Clean Architecture** and **Riverpod**.

Behave as a **senior engineer with product and UX awareness**.

Notes:

- The app is not in production yet, so prefer **simplification and deletion** over compatibility layers unless explicitly required.

---

## Architecture (Strict)

### Layers

- **Presentation**: Flutter UI + UI state (Riverpod Notifiers/Async state) — no business rules.
- **Application**: Coordinators/use-case orchestration + DI wiring (Riverpod providers live here).
- **Domain**: Entities, value objects, use cases, repository interfaces — pure Dart, platform-agnostic.
- **Data**: Repository implementations, Firebase/HTTP/DB code, DTOs, mappers.

### Dependency Rules

- Presentation → Application → Domain (allowed)
- Data → Domain (allowed)
- Domain → Dart only (no Flutter, no Firebase, no platform)
- ❌ Firebase/platform code must never leak outside Data
- ❌ Domain must not import Flutter/Riverpod
- ✅ Riverpod is used for DI and state management, but providers must not live in Domain

### UI Logic Rules

- Presentation may do **view-only transforms** (formatting, localized strings, simple mapping to UI models).
- ❌ Presentation must not implement business decisions (eligibility, pricing, permissions, state transitions).

When unsure, prefer separation over convenience.

---

## Documentation (Required)

Docs are part of the deliverable.

When you change any **business rule**, **workflow**, **state machine**, **role permissions**, **data contract**, or **user-facing copy**, you MUST:

1. Update the relevant canonical docs under `docs/source_of_truth/`
2. If you discover inconsistencies, record them in `docs/smells.md`
3. If you make an architectural decision (new layer, dependency pattern, contract change), write/update an ADR in `docs/adr/`

Do not leave the repo in a state where code and docs disagree.

### Docs cleanup policy

- Outdated docs must be **deleted** (git keeps history) OR moved to `docs/_archive/`
- Archived docs MUST start with: `DEPRECATED — do not use` and link to the replacement canonical doc
- Deprecated docs must not appear in `docs/README.md` navigation

---

## Dependencies

- All external services must be abstracted (interfaces in Domain), injected (via Application), and replaceable.
- Avoid shortcuts that lock UI or Domain to specific backends.

---

## UX & Product Principles

- Experience should feel **calm, predictable, and modern**
- Reduce cognitive load; avoid clever/surprising behavior
- Core flows must be explicit and discoverable
- Critical actions should never rely on hidden gestures

---

## Design System

- Use shared design tokens (color, spacing, typography, motion, etc.)
- Avoid hard-coded values unless unavoidable
- Avoid creating new components/screens when we already have them:
  - Prefer refactor + reuse
  - If replaced, delete the old one

---

## Role-Aware UX

- Optimize for quick comprehension and low attention
- Driver-facing features → clarity and speed
- Client-facing features → confidence and ease

---

## State-Driven UI

- UI must reflect application state, not ad-hoc widget logic
- State changes should be clear and perceivable
- Loading, empty, and error states must be explicit and user-visible

---

## White-Label Readiness

- Avoid brand-specific assumptions
- Isolate visual identity
- Prefer configurable over fixed branding

---

## Localization (Required)

- Primary language: **Portuguese (Portugal)**
- ❌ Never hardcode user-facing strings in UI code. All screen/component copy, labels, hints, tooltips, semantic labels, SnackBars, dialogs, empty/loading/error states, and button text MUST come from `AppLocalizations`/ARB entries.
- User-authored or backend-authored content may be displayed as stored, but app-owned copy must always be localized.
- Layouts must tolerate text expansion
- Dates, times, distances, and prices must be locale-aware
- For now, keep all texts in pt-PT (no translations yet)

Localization is a **structural requirement**, not a future task.

---

## Decision Priority

1. Architecture correctness
2. UX clarity
3. Design system consistency
4. Performance and safety
5. Visual polish

---

## Commands (use these as default quality gates)

- Format: `dart format .`
- Analyze: `flutter analyze`
- Tests: `flutter test`

If Firebase Functions exist:

- Functions lint/build: `npm run lint && npm run build`

---

## Environment Note

Before running `flutter` commands for the first time:

```bash
export PATH="$PATH:$HOME/flutter/bin"
```
