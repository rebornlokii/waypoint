# ADR 0002 — Photorealistic 3D + Street View via Google Maps JS API (WebView)

- **Status:** Accepted (Phase 0)
- **Date:** 2026-12-06
- **Supersedes:** the single-engine assumption of [ADR 0001](mapping-decision.md)
  (MapLibre is retained as the **plain 3D** engine, not the only engine).

## Context

WAYPOINT wants an immersive **photorealistic 3D** view (Google-style 3D tiles),
**Street View**, and the ability to **overlay custom info** — on Android & iOS
from one codebase. No native Flutter plugin renders Google's photorealistic 3D
tiles. Research ([mapping-engines.md](mapping-engines.md)) shows Google's 3D is
delivered as **OGC 3D Tiles** (Map Tiles API, ~49 countries / 2,500+ cities),
renderable by CesiumJS, deck.gl, or Google's own `Map3DElement`
(Maps JS API `maps3d`).

## Decision

Add a **second engine** behind the existing `MapEngine` seam:

- **`GoogleMapsWebEngine`** — a `webview_flutter` WebView running the Google
  Maps JS API. Uses `Map3DElement` (photorealistic 3D, `HYBRID` mode),
  `Marker3DInteractiveElement` + `PopoverElement` (custom info overlays), and
  `StreetViewPanorama` (Street View). A Flutter↔JS bridge
  (`assets/map/waypoint_map.html`) carries camera, markers, and events.
- **`MapLibreMapEngine`** — retained as the **plain 3D** vector view
  (3D buildings + hillshade, custom WAYPOINT style). No API key required.

A `MapMode` toggle switches between **Photorealistic** and **3D**. The mode
defaults to photorealistic when a Google API key is configured, otherwise plain
3D, so the app always runs.

## Rationale

- **Only single-codebase path** to photorealistic 3D + Street View + custom
  overlays on both platforms with one key.
- **Custom identity preserved:** WAYPOINT's branding, markers, popovers, and UI
  chrome live in Flutter and in our own marker/popover styling — not a clone.
- **Graceful degradation:** no key → plain 3D, still fully usable.
- **Isolation:** all Google/JS specifics are confined to the engine + HTML
  asset; the rest of the app depends only on `MapEngine`.

## Consequences

- **Requires** a Google Cloud project with billing and an API key (Map Tiles
  API + Maps JavaScript API + Street View Static API). Logged as R13.
- **WebView** rendering (not native) — good for 3D tiles, but not as fast as a
  native SDK; acceptable for now, revisit if perf demands.
- **Coverage** of photorealistic 3D is limited (~49 countries / 2,500+ cities);
  elsewhere the plain 3D / 2D view is used.
- **Attribution & ToS:** Google requires on-screen attribution; the HTML keeps
  credits visible.

## Alternatives Considered

- **Mapbox** — great 3D, but no Google photorealistic tiles and no Street View.
- **Google native Maps SDK (Android/iOS)** — photorealistic 3D is limited and
  not exposed by `google_maps_flutter`; no Street View; needs platform channels.
- **CesiumJS / deck.gl in WebView** — viable for 3D tiles but no built-in Street
  View and heavier; Google's `Map3DElement` gives 3D + Street View together.

## Follow-ups

- Add a "Street View" entry point wired to `StreetViewSupport`.
- Replace the approximate zoom↔range mapping with a projection-accurate one.
- Add `MapboxMapEngine` behind the seam only if a non-Google 3D option is needed.