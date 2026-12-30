# Personal Ideal

Flutter Web scaffold mirrored from `mobile` — **Feature-First**, **Flavors (`dev` / `stg` / `prod`)**, **BLoC & Cubit**, **GetIt**, **GoRouter**.

Minimal flow for now: **Login → fake session cookie → Home**.

## Stack

| Concern | Choice |
| :--- | :--- |
| Flutter | FVM `3.29.3` |
| State | `flutter_bloc` (Cubit) |
| DI | `get_it` |
| Routing | `go_router` + auth redirect |
| Session | Browser cookie `pi_web_session` (fake) |

## Structure

```
lib/
  main*.dart / bootstrap.dart / app.dart
  common/                 # reusable UI + utils (prefer import common.dart)
    constants/            # AppSpacing, AppRadius, AppBreakpoints
    widgets/              # AppText, AppButton, AppSizedBox, AppTextField, AppLoading
    utils/                # AppValidators, AppFormatters, Result, extensions
  core/
    config/ auth/ network/ di/ router/ theme/ ...
  features/
    auth/                 # domain + data + presentation
    home/presentation/
```

## Scaffold feature

Generate domain/data/presentation stubs **and auto-wire** DI / route / permission / ApiPaths:

```bash
make feature name=profile
# already generated? only wire:
make feature-wire name=chat
```

## Run (Chrome)

```bash
# DEV
fvm flutter run -d chrome -t lib/main_dev.dart --dart-define=FLAVOR=dev
# or: make run-dev

# STG
make run-stg

# PROD
make run-prod
```

Demo credentials: `admin@personalideal.dev` / `password`

After login, DevTools → Application → Cookies should show `pi_web_session`. Refresh keeps you on Home until Sign out.

## Build

```bash
make build-dev
make build-stg
make build-prod
```
