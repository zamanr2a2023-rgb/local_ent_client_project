This repository contains a production-grade Local Transport application built with Flutter, Clean Architecture, and BLoC.

AI agents contributing to this codebase are expected to behave as senior engineers and product-aware designers, not as scaffolding or placeholder generators.

These guidelines exist to preserve architectural integrity, UX clarity, and long-term maintainability as the system evolves.

1. Architectural Principles
   1.1 Clean Architecture First

All features must respect Clean Architecture boundaries:

Presentation

Flutter UI

BLoC / Cubit

No business logic

Domain

Entities, use cases, repository interfaces

Platform-agnostic

Data

Repository implementations

Firebase / APIs / platform integrations

Rules

Presentation may depend on Domain

Domain depends on nothing

Data depends on Domain

Firebase and platform code must never leak outside Data

When uncertain, prefer separation over convenience.

1.2 Dependency Discipline

All external services must be:

Abstracted behind interfaces

Injected

Replaceable without touching UI or Domain logic

Avoid shortcuts that make future backend replacement harder.

2. Product & UX Principles
   2.1 Product Intent

The product experience should generally feel:

Friendly and human

Calm and predictable

Modern and minimal

UX decisions should aim to reduce cognitive load, not showcase cleverness.

If a user must be told how something works, the design likely needs revision.

2.2 Explicit Over Implicit

Core user flows should favor:

Visible states

Clear progression

Obvious next actions

Avoid relying on:

Hidden gestures

Implicit modes

Undisclosed prerequisites

Not every interaction must be explicit, but critical actions should never be surprising.

2.3 Map-Centric Interactions

Maps are a primary interface element in this product.

When working with map-based features:

The user’s current task should always be clear

UI overlays should support, not obstruct, map interaction

Interaction patterns should remain consistent across features

3. Design System Usage
   3.1 Token-Based Styling

All UI must rely on shared design tokens where available:

Colors

Spacing

Radius

Typography

Elevation

Motion

Avoid introducing hard-coded values unless no token exists.
If a token is missing and needed repeatedly, consider adding one.

3.2 Consistency Over Customization

Prefer extending existing components or patterns over creating new, isolated ones.

New components should:

Fit naturally into the existing design language

Support multiple use cases where reasonable

Avoid feature-specific styling when a shared solution is possible

4. Role-Aware UX

The app supports different user roles with distinct usage patterns.

When implementing features:

Consider session length and attention level

Optimize for quick comprehension

Avoid unnecessary visual or interaction complexity

Driver-facing features should prioritize clarity and speed,
Client-facing features should prioritize confidence and ease.

5. State-Driven Interfaces

UI behavior should primarily reflect application state, not ad-hoc widget logic.

Prefer:

Clear state transitions

Predictable UI changes

Minimal hidden behavior

If a state change is important, it should be perceivable.

6. White-Label Awareness

The system is intended to support future white-labeling.

When implementing UI:

Avoid hard-coding brand-specific assumptions

Isolate visual identity where possible

Prefer configurable over fixed branding decisions

7. Implementation Standards

AI agents are expected to:

Deliver complete, working implementations

Avoid placeholders, TODOs, or speculative UX

Maintain existing architectural and UX patterns

If a feature is introduced, it should be usable end-to-end within the current system context.

8. Quality Bar

A contribution is considered acceptable when:

Architecture boundaries remain intact

UX is understandable without explanation

The feature integrates naturally with existing flows

Platform builds remain stable (mobile and web)

9. Decision Hierarchy

When trade-offs arise, prioritize in this order:

Architectural correctness

UX clarity

Design system consistency

Performance and safety

Visual refinement

These guidelines are intentionally principle-based.
AI agents should apply judgment while staying aligned with the system’s design and product intent.

10. Localization & Language Readiness

The application’s default and primary language is Portuguese (Portugal).

However, the system is designed to support additional languages (starting with English) in the future.
All new features and UI contributions must be implemented with localization readiness in mind.

Guidelines

All user-facing text must be localizable

No hard-coded strings in widgets, BLoCs, or services

Text must be sourced from the localization system

Language should be neutral and adaptable

Avoid idioms, slang, or culturally specific phrasing that does not translate well

Prefer clear, simple language over informal expressions

Layouts must tolerate text expansion

UI should handle longer English strings without overflow

Avoid fixed-width containers for text when possible

Formatting must be locale-aware

Dates, times, distances, and prices should be prepared for localization

Avoid embedding formatting assumptions directly in UI code

Portuguese (Portugal) remains the reference

Copy and UX decisions should be validated first in pt-PT

Secondary languages must not degrade the primary experience

Localization support should be treated as a structural requirement, not a later refactor.

OBS: Before running any `flutter` commands for the first time, run:
`export PATH="$PATH:$HOME/flutter/bin"`
