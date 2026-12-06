# Roadmap

Phased delivery. Each phase is shippable and testable. Phase 0 (this phase)
establishes the foundation; feature work follows.

## Phase 0 — Foundation ✅ (current)

- [x] Architecture, mapping-engine evaluation, ADR, dependencies, cross-platform
      strategy, roadmap, risks.
- [x] Repo scaffold: Flutter project structure, linting, CI workflows, license,
      contributing, templates.
- [ ] Local `flutter analyze` + `flutter test` green (via CI).
- [ ] "Hello map" screen renders a styled MapLibre basemap on Android/iOS.

## Phase 1 — Map Core

- `MapEngine` interface + `MapLibreMapEngine` implementation.
- Custom WAYPOINT map style (distinct identity), camera gestures, zoom/rotate.
- User location + "recenter" + compass.
- 2D layers toggle scaffolding.
- Performance budget & golden tests for style.

## Phase 2 — Discovery

- Search (open geocoder, cached) with graceful offline behavior.
- Place markers, place details sheet, saved/favorite places (local DB).
- Category layers (e.g. food, transit, nature).

## Phase 3 — 3D & Terrain

- 3D building extrusions (available now) enabled with style.
- 3D terrain when MapLibre Flutter terrain stabilizes — or `MapboxMapEngine`
  behind `MapEngine` if required earlier.
- Camera animation polish, tilt/horizon.

## Phase 4 — Everyday Utilities

- Location tools (heading, coordinates, share), offline region download.
- Units, theme, accessibility, localization (ARB).
- Widgets/home-screen (platform) as stretch.

## Phase 5 — Hardening & Release

- Integration & golden coverage, accessibility audit, perf pass.
- Signed release builds via CI, store listings, open-source release `v1.0.0`.

## Ongoing

- Track MapLibre terrain releases; keep `MapEngine` swap ready.
- Maintain docs/ADRs for significant decisions.
- Keep CI green; expand test coverage per phase.