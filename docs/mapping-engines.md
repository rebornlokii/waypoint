# Mapping Engine Evaluation

WAYPOINT's map is the central experience and the highest-risk dependency. This
document evaluates candidate rendering solutions against the criteria in the
brief. The final recommendation is in
[mapping-decision.md](mapping-decision.md).

## Evaluation Criteria

1. 3D terrain / elevation
2. 3D buildings (extrusions)
3. Custom map styles
4. Camera control & animation
5. Offline capabilities
6. Global map coverage
7. Licensing & operational cost
8. Flutter integration quality
9. Long-term extensibility (provider-agnostic)

## Candidates

### 1. MapLibre GL Native — `maplibre` (new Dart-first package)

The current-generation Flutter package (0.3.x) renders through a Flutter
`Texture` (not a platform view), is Dart-first (FFI on native, JS interop on
web), and exposes typed, declarative style layers and annotations.

| Criterion | Assessment |
| --- | --- |
| 3D terrain | **Partial / in progress.** Hillshade + fill-extrusion available; true 3D terrain is on a `feature/terrain3d` branch (as of late 2026), not yet stable. |
| 3D buildings | **Yes** — `fill-extrusion` layers (typed). |
| Custom styles | **Yes** — full MapLibre/Mapbox style spec, typed Dart classes. |
| Camera | **Yes** — synchronous reads, smooth animation, bearing/pitch. |
| Offline | **Yes** — offline regions API (not on web). |
| Global coverage | **Yes** — any vector/raster tile provider or self-hosted. |
| Licensing / cost | **BSD-3-Clause**, no API key, no usage fees. Pay only your tile provider (or self-host free). |
| Flutter integration | **Excellent** — map lives in the widget tree; widgets at map coordinates; desktop too. |
| Extensibility | **High** — open spec, self-hostable, provider-agnostic. |

### 2. `maplibre_gl` (legacy platform-view package)

Wraps the MapLibre Android/iOS SDKs + maplibre-gl-js via platform views.

- Pros: mature, battle-tested, 3D extrusions, offline on mobile.
- Cons: platform view (layering/perf limits), imperative async controller,
  untyped styles, **no desktop**, older maintenance cadence vs. `maplibre`.
- Verdict: viable fallback; superseded by `maplibre` for new work.

### 3. Mapbox Maps SDK for Flutter — `mapbox_maps_flutter`

The most feature-complete commercial option.

| Criterion | Assessment |
| --- | --- |
| 3D terrain | **Yes (best-in-class)** — full 3D terrain, sky, atmosphere. |
| 3D buildings | **Yes** — extrusions + detailed 3D. |
| Custom styles | **Yes** — Mapbox Studio, powerful. |
| Camera | **Yes** — advanced, free-camera. |
| Offline | **Yes** (mobile). |
| Coverage | **Yes** — global. |
| Licensing / cost | **Mapbox terms + access token, billed by usage.** Free tier: 50k web loads / 25k mobile MAU monthly; then ~$5/1k loads. Credit card required. |
| Flutter integration | **Good** — official, but platform view, mobile+web only. |
| Extensibility | Medium — tied to Mapbox account/billing. |

### 4. Google Maps Flutter — `google_maps_flutter`

| Criterion | Assessment |
| --- | --- |
| 3D terrain / 3D buildings | **No** (2D maps; no vector tiles / extrusions). |
| Custom styles | Cloud styling / JSON, limited vs. vector engines. |
| Offline | **No** offline regions. |
| Licensing / cost | Google API key, billed; 10k free loads/month then higher rates. |
| Flutter integration | Good but platform view, mobile+web only. |
| Verdict | **Rejected** — no 3D, weakest for WAYPOINT's ambitions and identity. |

### 5. `flutter_map` (Flutter-canvas renderer)

- Pros: pure Dart, fully widget-based, easy custom layers.
- Cons: CPU/canvas rendering — slower with large vector data, labels, and 3D;
  no built-in 3D terrain/extrusions; offline via plugins.
- Verdict: great for simple/custom 2D maps, not for an immersive 3D platform.

### 6. Other / adjacent

- **MapLibre Native SDKs directly** (via `maplibre_gl` or FFI): same engine as
  #1/#2.
- **PMTiles / self-hosted tiles** (e.g. Protomaps, OpenFreeMap): a *data*
  choice that pairs with MapLibre for free, global, self-hostable basemaps.
- **deck.gl / custom GPU**: maximum control, maximum cost — out of scope now.

## Summary Matrix

| Engine | 3D Terrain | 3D Buildings | Custom Style | Offline | Cost | Flutter | License |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **maplibre (new)** | Partial (beta) | ✅ | ✅✅ | ✅ | Free + tiles | Excellent | BSD-3 |
| maplibre_gl | ❌ | ✅ | ✅ | ✅ (mobile) | Free + tiles | Good | BSD-3 |
| Mapbox | ✅✅ | ✅✅ | ✅✅ | ✅ | Paid (free tier) | Good | Commercial |
| Google Maps | ❌ | ❌ | ⚠️ | ❌ | Paid | Good | Commercial |
| flutter_map | ❌ | ❌ | ✅ | plugins | Free | Good (2D) | BSD-3 |

## Open Question

The one gap for WAYPOINT's 3D-terrain ambition is MapLibre Flutter's terrain
branch maturing. The architecture mitigates this: MapLibre now, and a
`MapboxMapEngine` (or the terrain branch once stable) behind the same
`MapEngine` interface later. See [risks.md](risks.md).