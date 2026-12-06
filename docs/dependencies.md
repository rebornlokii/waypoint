# Dependencies

Guiding rule from the brief: **do not introduce dependencies without a clear
reason.** Each package below earns its place. Versions are pinned in
`pubspec.yaml`; this doc explains *why*.

## Core

| Package | Purpose | Why |
| --- | --- | --- |
| `flutter` / `dart` | Framework / language | Required. |
| `maplibre` | Map rendering (plain 3D) | Primary vector engine; 3D extrusions, offline, no key. See [ADR 0001](mapping-decision.md). |
| `webview_flutter` | Photorealistic 3D + Street View host | Hosts Google Maps JS API (`Map3DElement`) for photorealistic 3D + Street View. See [ADR 0002](mapping-decision.md). |
| `flutter_riverpod` | State management | Compile-safe, testable, no context coupling. |
| `get_it` | Service locator (minimal) | For non-widget long-lived services only. |
| `go_router` | Routing | Declarative, deep-link friendly. |

## Data & Networking

| Package | Purpose | Why |
| --- | --- | --- |
| `dio` | HTTP client | Interceptors, retries, error mapping. |
| `isar` (or `drift`) | Local DB | Fast embedded store for places/prefs/offline metadata. |
| `connectivity_plus` | Network status | Offline UX. |

## Location & Device

| Package | Purpose | Why |
| --- | --- | --- |
| `geolocator` | GPS / heading | Current position, bearing. |
| `permission_handler` | Runtime permissions | Location/notifications. |
| `device_info_plus` | Device capabilities | Adaptive perf/quality. |

## UI / Identity

| Package | Purpose | Why |
| --- | --- | --- |
| `google_fonts` (or bundled fonts) | Typography | Excellent type is core to identity. Bundle fonts for offline determinism. |
| `flutter_animate` | Motion | Smooth, declarative transitions. |
| `freezed` + `json_serializable` | Immutable models / DTOs | Safety, less boilerplate (dev-time codegen). |

## Quality / Dev

| Package | Purpose | Why |
| --- | --- | --- |
| `flutter_lints` | Lint rules | Baseline static analysis. |
| `very_good_analysis` | Stricter lints | Higher bar for open-source quality. |
| `mocktail` | Test doubles | Fast, null-safe mocking. |
| `golden_toolkit` / `alchemist` | Golden tests | Guard visual identity. |
| `build_runner` | Codegen | Required by freezed/json_serializable. |

## Deliberately Avoided (for now)

- Heavyweight state/DI combos (`bloc` + `get_it` + `injectable`) — overkill for
  current needs; Riverpod covers it.
- Multiple mapping SDKs up front — one engine behind `MapEngine`; add others
  only when needed.
- WebView-based maps *for the plain/2D view* — the plain 3D view stays native
  MapLibre. WebView is used **only** for the Google photorealistic engine, where
  no native Flutter option exists (see [ADR 0002](mapping-decision.md)).

## External Services & Licensing

| Service | Role | License / Cost |
| --- | --- | --- |
| MapLibre GL Native | Renderer | BSD-3-Clause, free. |
| Vector basemap (e.g. OpenFreeMap / Protomaps PMTiles) | Map data | Open data (check each: ODbL/CC0); self-hostable. |
| Mapbox (optional fallback) | Alt renderer | Commercial; free tier then usage billing. |
| Google Maps Platform | Photorealistic 3D + Street View | **Paid; API key + billing required.** Map Tiles API + Maps JavaScript API + Street View Static API. Free monthly credit, then usage billing. |
| Geocoding / search | Places | TBD — prefer open (Photon/Nominatim) with caching; document ODbL attribution. |

> **No API keys or credentials are committed.** Keys are injected at build/run
> time via `--dart-define` or a git-ignored config. See `.env.example`.