# codebase_app

Flutter **template + product modules** app.

## Architecture

```text
lib/
  app/          # bootstrap, DI, go_router
  core/         # network, theme, widgets, storage, errors
  features/     # reusable template features (auth, home, splash, settings, profile)
  modules/
    content/    # product domain (folk medicine, herbal, news, tip, …)
  gen/          # generated i18n / assets
```

- **Template core:** `core/` + `features/auth` + `features/home` (shell).
- **Product:** `modules/content` — remove or replace when cloning for another app.
- **State:** `flutter_bloc` + `get_it`.
- **HTTP:** single `Network` client in `core/network`.
- **Routing:** `go_router` for splash/auth/home; legacy `Routes.generateRoute` bridged for module screens.

## Getting started

```bash
flutter pub get
flutter run
```

Configure API via `.env` (`API_URL`, `STORAGE_URL`).

## Cloning as a blank template

1. Keep `app/`, `core/`, `features/auth`, `features/splash`.
2. Replace `features/home` body / `MainShell` tabs.
3. Delete or swap `modules/content`.
4. Trim DI registrations in `app/di/injection.dart`.
