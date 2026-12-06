# Roadmap

Phased delivery. Each phase is shippable and testable. Phase 0 (this phase)
establishes the foundation; feature work follows.

## Phase 0 — Foundation ✅ (current)

- [x] Architecture, mapping-engine evaluation, ADR, dependencies, cross-platform
      strategy, roadmap, risks.
- [x] Repo scaffold: Flutter project structure, linting, CI workflows, license,
      contributing, templates.
- [x] Local `flutter analyze` + `flutter test` green (via CI).
- [x] "Hello map" screen renders a styled MapLibre basemap on Android/iOS.
- [x] Dual 3D modes behind `MapEngine`: plain MapLibre 3D + Google photorealistic
      (WebView) with Street View; `MapMode` toggle; no-key fallback to plain 3D.

## Phase 1 — Map Core

- `MapEngine` interface + `MapLibreMapEngine` (plain 3D) + `GoogleMapsWebEngine`
  (photorealistic + Street View) implementations.
- Custom WAYPOINT map style (distinct identity), camera gestures, zoom/rotate.
- User location + "recenter" + compass; Street View entry point.
- 2D layers toggle scaffolding; wire custom info overlays/markers.
- Performance budget & golden tests for style.

### Done in Phase 0/1 so far
- [x] Custom WAYPOINT vector style (`assets/map/waypoint_style.json`) with 3D
      buildings, on OpenFreeMap keyless tiles; 3D tilt default.
- [x] "Go to my location" control (geolocator) with permission handling.
- [x] Street View toggle wired to `StreetViewSupport` (photorealistic mode).
- [x] Location + internet permissions (Android manifest, iOS Info.plist).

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