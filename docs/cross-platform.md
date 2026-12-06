# Cross-Platform Strategy

## Principles

- **Android & iOS are first-class from day one.** Shared Dart codebase wherever
  practical; platform-specific code only at the edges.
- **Local machines write & analyze code; CI compiles & tests.** Local environments
  (including low-power ones) are not build machines. Heavy compilation, APK/IPA
  builds, and integration tests run on **GitHub Actions**.
- **Reproducible environments.** Pinned Flutter version via `.fvmrc`/CI,
  pinned dependencies via `pubspec.lock`.

## Platform Matrix

| Platform | Priority | Rendering | Notes |
| --- | --- | --- | --- |
| Android | P0 | MapLibre (Texture) | API 23+ (Android 6) target; arm64 + armv7. |
| iOS | P0 | MapLibre (Texture) | iOS 13+; Metal. |
| Web | P2 | MapLibre (JS interop) | Good for demos; offline limited. |
| macOS/Windows/Linux | P3 | MapLibre (Texture) | Free win from `maplibre`; low priority. |

## Shared vs. Platform-Specific

- **Shared (Dart):** all domain, application, data, and the vast majority of UI.
- **Platform channels / plugins (only when unavoidable):**
  - Location & permissions → `geolocator`, `permission_handler`.
  - Offline storage paths, background fetch.
  - Any future Mapbox/Google engine is isolated behind `MapEngine`.
- Keep a `core/platform` boundary so conditional code is minimal and testable.

## Build & CI/CD (GitHub Actions)

Workflows in `.github/workflows/`:

| Workflow | Trigger | Job |
| --- | --- | --- |
| `ci.yml` | PR / push | `flutter pub get`, `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test` (unit + widget). |
| `build-android.yml` | tag / manual | Build debug + release APK (unsigned for PRs, signed on tags via secrets). |
| `build-ios.yml` | tag / manual | Build `.app`/IPA (macOS runner, requires signing secrets). |
| `release.yml` | tag `v*` | Create GitHub Release with artifacts + changelog. |

**Secrets** (never committed): signing keystore, key.properties, Apple
certificates/provisioning, any map/geocoding API keys — injected via GitHub
Actions secrets and `--dart-define`.

## Reproducible Dev Environment

```bash
# Install pinned Flutter (stable) — see README
flutter --version
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

CI is the source of truth for "does it build & pass." Local is for authoring
and fast feedback (`flutter analyze`, targeted `flutter test`).