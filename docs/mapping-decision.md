# ADR 0001 — Mapping Engine: MapLibre (new `maplibre` package)

- **Status:** Accepted (Phase 0)
- **Date:** 2026-12-06
- **Deciders:** WAYPOINT architecture (lead)

## Context

WAYPOINT needs an immersive, beautiful, extensible map with a path to 3D
terrain and 3D buildings, custom styles, offline, global coverage, and a
sustainable open-source license/cost. The engine is the highest-risk dependency
and must not lock the whole app in. Full evaluation:
[mapping-engines.md](mapping-engines.md).

## Decision

Adopt **MapLibre GL Native via the new Dart-first `maplibre` Flutter package**
as the primary rendering engine, isolated behind the domain-level `MapEngine`
interface (see [architecture.md](architecture.md#4-mapping-abstraction-critical-seam)).

Tile/style data will come from a **provider-agnostic source** (initially a
free/global vector basemap such as OpenFreeMap/Propmaps PMTiles, with the
option to self-host). No API key is required by the engine itself.

## Rationale

- **Open & sustainable:** BSD-3-Clause, no per-load billing, self-hostable —
  aligns with the open-source, long-term-platform goal.
- **Best Flutter integration:** renders into the widget tree (Texture), typed
  declarative styles, synchronous camera reads, desktop-capable.
- **3D path:** 3D building extrusions and hillshade today; 3D terrain landing
  on the terrain branch — and a clean swap to Mapbox behind `MapEngine` if
  needed.
- **Distinct identity:** full control of the style spec enables WAYPOINT's own
  cartographic look, unlike Google's fixed data.
- **Provider freedom:** any MapLibre/Mapbox-compatible style, any tile source.

## Consequences

- **Positive:** zero engine fees, no vendor lock-in, self-hostable, strong
  identity, future 3D via the same seam.
- **Negative / accepted:** true 3D terrain is not yet stable in the Flutter
  package; we accept a phased 3D rollout and keep Mapbox as a drop-in fallback.
- **Mitigations:** `MapEngine` abstraction; terrain feature flagged; tile
  provider documented and swappable; offline regions on mobile only.

## Alternatives Considered

- **Mapbox** — best 3D today, but paid, token-gated, and platform-view bound.
  Kept as a fallback implementation behind `MapEngine`.
- **Google Maps** — rejected: no 3D, no offline, weakest identity control.
- **flutter_map** — rejected as primary: canvas-rendered, no 3D.
- **maplibre_gl (legacy)** — fallback only; superseded by `maplibre`.

## Follow-ups

- Track `maplibre` terrain-3d stabilization; upgrade when released.
- Validate chosen vector basemap license/attribution.
- Add `MapboxMapEngine` behind the interface when 3D terrain is required.