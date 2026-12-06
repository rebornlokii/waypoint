# WAYPOINT Architecture

This document describes the technical foundation for WAYPOINT. It defines the
layering, module boundaries, and the contracts that let individual components
evolve independently.

## 1. Goals & Constraints

- **Map-first, immersive experience.** The map is the central surface; everything
  else is a layer around it.
- **Beautiful, distinctive identity.** Custom cartography and typography, not a
  clone of existing maps.
- **Long-term extensibility.** New map providers or rendering engines must be
  addable without rewriting the app.
- **Maintainability & testability.** Clear seams, minimal abstraction, no
  premature frameworks.
- **Performance.** Visual effects must never cost frame rate.
- **Open source.** Readable, documented, licensed, reproducible, CI-ready.

## 2. Layered Architecture

WAYPOINT uses a clean, feature-modular architecture with strict dependency
direction. Dependencies point **inward** only.

```
┌─────────────────────────────────────────────────────────────┐
│  Presentation (UI)        lib/features/*/presentation        │
│  Widgets, screens, routing, theming, animations              │
├─────────────────────────────────────────────────────────────┤
│  Application (State)      lib/features/*/application         │
│  Controllers / providers, view models, intents               │
├─────────────────────────────────────────────────────────────┤
│  Domain (Business logic)  lib/features/*/domain              │
│  Entities, value objects, use cases, repository contracts    │
├─────────────────────────────────────────────────────────────┤
│  Data / Infrastructure    lib/features/*/data                │
│  Repository impls, DTOs, mappers, local cache                │
├─────────────────────────────────────────────────────────────┤
│  Platform & Services      lib/core, lib/shared               │
│  Mapping engine, location, networking, DI, logging           │
└─────────────────────────────────────────────────────────────┘
```

**Rule:** `presentation → application → domain ← data`. The domain layer knows
nothing about Flutter, MapLibre, or HTTP. Outer layers depend on inner contracts
(abstract repositories), never the reverse.

## 3. Module Map

```
lib/
├── main.dart                     # Composition root (bootstrap)
├── app.dart                      # MaterialApp, router, theme
├── core/                         # Cross-cutting, no feature logic
│   ├── config/                   # Env config, secrets loading (no keys in VCS)
│   ├── di/                       # get_it service locator + providers
│   ├── error/                    # Result/Failure types, exceptions
│   ├── logging/                  # Structured logging
│   ├── network/                  # HTTP client, interceptors
│   └── theme/                    # Design tokens, typography, color, motion
├── shared/                       # Reusable widgets & utils
│   ├── widgets/                  # Buttons, sheets, cards, etc.
│   └── utils/                    # Geo math, formatters
├── features/
│   ├── map/                      # The central experience
│   │   ├── domain/               # MapState, Camera, Layer entities, repo contracts
│   │   ├── application/          # MapController (Riverpod)
│   │   ├── data/                 # MapStyleRepository, TileProvider impls
│   │   └── presentation/         # MapScreen, overlays, controls
│   ├── search/                   # Search & discovery
│   ├── places/                   # Place details, markers, saved places
│   ├── layers/                   # Geographical layer toggles
│   ├── location/                 # GPS, heading, geofencing
│   └── settings/                 # Preferences, units, theme
└── l10n/                         # Localization (ARB)
```

Each feature owns its four layers. Cross-feature communication goes through
**domain contracts** or a thin application-level event bus — never by reaching
into another feature's internals.

## 4. Mapping Abstraction (critical seam)

The mapping engine is the highest-risk dependency, so it sits behind a
**provider-agnostic interface** in the `map/domain` layer:

```dart
/// Domain-level contract. No MapLibre/Google/Mapbox types leak through.
abstract class MapEngine {
  Stream<CameraUpdate> get cameraStream;
  Future<void> moveCamera(CameraTarget target, {CameraOptions? opts});
  Future<void> setStyle(MapStyleSpec style);
  Future<void> addLayer(MapLayer layer);
  Future<void> removeLayer(String id);
  Future<void> setTerrain(TerrainSpec? terrain);   // 3D elevation
  Future<void> setBuildings(BuildingsSpec spec);    // 3D extrusions
  Future<List<PlaceFeature>> queryFeatures(Rectangle bounds);
  Future<void> dispose();
}
```

- `MapLibreMapEngine` (plain 3D vector) and `GoogleMapsWebEngine`
  (photorealistic 3D + Street View via a WebView) both implement this interface.
- A future `MapboxMapEngine`, `GoogleMapEngine`, or custom renderer implements
  the same interface and is swapped at the composition root via DI.
- Street View is a separate `StreetViewSupport` capability so engines without it
  (the plain 3D view) stay clean.
- Domain types (`CameraTarget`, `MapStyleSpec`, `MapLayer`, `TerrainSpec`) are
  plain Dart, mapped to/from engine-specific types in `data/`.

This is the single most important architectural decision: **the rest of the app
must not depend on any specific map SDK.**

## 5. State Management & DI

- **State management:** [Riverpod](https://pub.dev/packages/flutter_riverpod).
  Chosen for compile-safe providers, easy testability (override providers),
  no `BuildContext` coupling, and first-class async. It scales from a single
  `MapController` to app-wide state without ceremony.
- **Dependency injection:** Riverpod providers for app/service graph, plus
  `get_it` only where a service locator is genuinely needed (e.g. inside
  long-lived non-widget services). Avoid overusing DI.
- **Routing:** `go_router` (declarative, deep-link friendly).

Rationale and rejected alternatives are in [dependencies.md](dependencies.md).

## 6. Data & External Services

- Repositories expose domain contracts; implementations live in `data/`.
- Network via `dio` with interceptors; all API keys come from `--dart-define`
  or a git-ignored config, **never** committed.
- Local cache for offline maps/regions via the engine's offline API and an
  embedded store (e.g. `isar`/`drift`) for places & preferences.
- Tile/style providers are swappable and documented with their licensing.

## 7. Testing Strategy

- **Unit:** domain use cases and mappers (pure Dart, fast).
- **Widget:** presentation with overridden providers.
- **Integration:** critical flows (map load, search, place open) on CI.
- **Golden:** visual identity / theming regressions.

## 8. Build & CI/CD

Compilation is heavy; the source of truth for builds is **GitHub Actions**
(local environments are not build machines). See
[cross-platform.md](cross-platform.md) and `.github/workflows/`.

## 9. Non-Goals (Phase 0)

- No full feature build yet.
- No committed secrets or paid-provider credentials.
- No premature abstraction beyond the mapping seam and feature boundaries.