# Technical Risks & Limitations

A living register. Each risk has a mitigation and an owner trigger.

| # | Risk | Impact | Likelihood | Mitigation |
| --- | --- | --- | --- | --- |
| R1 | **MapLibre Flutter 3D terrain not stable** (terrain branch, not released) | High — core ambition | Medium | Phased 3D (roadmap Phase 3); `MapEngine` seam allows drop-in `MapboxMapEngine`; ship 3D buildings + hillshade now. |
| R2 | **MapLibre package is young (0.3.x)** — API churn | Medium | Medium | Pin version; semantic-versioning + migration guides; keep engine isolated so breakage is contained. |
| R3 | **Tile/basemap provider cost or license** | Medium | Medium | Use free/self-hostable vector tiles (OpenFreeMap/Protomaps); document attribution (ODbL/CC0); provider is swappable. |
| R4 | **Offline maps size & storage** | Medium | High | Region-based download with size budgets; user control; cache eviction. |
| R5 | **Location permission denial / platform differences** | Medium | High | Graceful degradation; clear rationale prompts; test both platforms. |
| R6 | **Performance on low-end devices** (3D, large data) | High | Medium | Perf budgets, adaptive quality via `device_info`, avoid over-styling, golden + integration perf checks in CI. |
| R7 | **iOS build/signing complexity in CI** | Medium | Medium | macOS runners, secrets for certs; document; unsigned PR builds. |
| R8 | **Open-source scope creep** | Medium | High | Strict phase gates; "no dependency without reason"; ADRs for decisions. |
| R9 | **Search/geocoding quality & cost** | Medium | Medium | Prefer open geocoders with caching; abstract behind repo; add paid only if needed. |
| R10 | **License compliance of data/styles** | Medium | Low | Track and document every external dataset/style license; attribution built into UI. |
| R11 | **CI minutes / build time** | Low | Medium | Cache pub + Gradle; only build APK/IPA on tags/manual; analyze+test on PRs. |
| R12 | **Local env constraints (low-power machines)** | Low | High | Local = authoring only; CI = builds; keep local steps to `analyze`/targeted `test`. |
| R13 | **Google Maps key + billing required for photorealistic 3D** | High | High | App falls back to plain MapLibre 3D when no key; document required APIs + attribution; keep key out of VCS. |
| R14 | **WebView (not native) performance for 3D tiles** | Medium | Medium | Confine WebView to photorealistic mode; plain 3D is native; profile on low-end devices; revisit native SDK if needed. |

## Limitations (current)

- 3D terrain: not yet available in stable MapLibre Flutter (see R1).
- Offline regions: mobile only (not web) in MapLibre.
- No committed secrets; paid providers require user-supplied configuration.
- iOS release builds require Apple signing assets provided via CI secrets.