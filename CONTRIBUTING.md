# Contributing to WAYPOINT

Thanks for helping build WAYPOINT — an open-source mapping platform. By
contributing you agree to the [Code of Conduct](CODE_OF_CONDUCT.md).

## Getting Started

1. Fork & clone the repo.
2. Install the pinned Flutter (stable) — see README.
3. `flutter pub get`
4. `dart run build_runner build --delete-conflicting-outputs`
5. `flutter analyze && flutter test`
6. Pick a `good first issue` or open one describing your change.

## Principles

- **Map-first, beautiful, performant.** Don't trade frame rate for effects.
- **No dependency without a clear reason** — justify in the PR.
- **Respect architecture.** Keep the layer boundaries and the `MapEngine` seam;
  no SDK types leaking into `domain`.
- **Document decisions.** Significant changes get an ADR in `docs/`.
- **Never commit secrets.** Use `--dart-define` / CI secrets.

## Workflow

- Branch from `main`: `feat/<slug>`, `fix/<slug>`, `docs/<slug>`.
- Keep PRs focused; link the issue.
- Add/adjust tests; update docs.
- CI must be green (format, analyze, test).
- Use clear commit messages (Conventional Commits preferred).

## Code Style

- `dart format` + `very_good_analysis`/`flutter_lints` (CI enforces).
- Prefer immutable models (`freezed`), small widgets, pure domain logic.
- Write tests for domain and critical widget flows.

## Reporting Bugs / Requesting Features

Use the issue templates. For bugs include: platform, device, Flutter version,
steps, expected vs. actual, logs.