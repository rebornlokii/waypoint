# WAYPOINT

> Make exploring the real world an experience worth opening an app for.

WAYPOINT is an open-source, worldwide map and everyday-utility application built
with Flutter. It aims to make exploring and understanding the real world
**beautiful, accessible, and useful** — an immersive, visually impressive
mapping experience that pairs practical everyday utilities with beautiful
cartography and a modern interface.

It is deliberately **not** a Google Maps clone. WAYPOINT develops its own
visual identity and is architected as a long-term, extensible mapping platform
rather than a quick prototype.

## Status

**Phase 0 — Foundation.** The technical foundation is being established:
architecture, mapping-engine evaluation, dependency choices, cross-platform
strategy, roadmap, and risk register. See [`docs/`](docs/).

## Documentation

| Document | Purpose |
| --- | --- |
| [Architecture](docs/architecture.md) | System architecture, layers, and module boundaries |
| [Mapping Engines](docs/mapping-engines.md) | Evaluation of MapLibre, Mapbox, Google, and others |
| [Mapping Decision](docs/mapping-decision.md) | Recommended engine + justification (ADR) |
| [Dependencies](docs/dependencies.md) | Proposed package list and rationale |
| [Cross-Platform Strategy](docs/cross-platform.md) | Android/iOS-first, shared code, CI/CD |
| [Roadmap](docs/roadmap.md) | Phased implementation plan |
| [Risks](docs/risks.md) | Technical risks and limitations |
| [Contributing](CONTRIBUTING.md) | How to contribute |
| [Code of Conduct](CODE_OF_CONDUCT.md) | Community standards |

## Tech Stack (planned)

- **Framework:** Flutter (Dart)
- **Platforms:** Android & iOS first-class; desktop/web opportunistic
- **Mapping:** MapLibre (plain 3D) + Google Maps JS API in a WebView (photorealistic 3D + Street View) — see [decision](docs/mapping-decision.md)
- **State:** Riverpod
- **DI:** Riverpod + `get_it`
- **CI/CD:** GitHub Actions

## License

WAYPOINT is released under the [MIT License](LICENSE). External services and
their licensing requirements are documented in
[docs/dependencies.md](docs/dependencies.md).