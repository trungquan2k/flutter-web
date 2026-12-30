FVM ?= $(shell command -v fvm 2>/dev/null || echo /Users/sparkminds/fvm/bin/fvm)

.PHONY: get gen feature run-dev run-stg run-prod build-dev build-stg build-prod analyze test

get:
	$(FVM) flutter pub get

# Generate type-safe Dart asset & color classes
gen:
	$(FVM) dart run build_runner build --delete-conflicting-outputs

# Scaffold a clean-architecture feature + auto-wire DI/routes
#   make feature name=profile
#   make feature-wire name=chat
feature:
	@test -n "$(name)" || (echo 'Usage: make feature name=profile'; exit 1)
	$(FVM) dart run tool/scaffold_feature.dart $(name)

feature-wire:
	@test -n "$(name)" || (echo 'Usage: make feature-wire name=chat'; exit 1)
	$(FVM) dart run tool/scaffold_feature.dart $(name) --wire-only

# Run Flavors on Chrome
run-dev:
	$(FVM) flutter run -d chrome -t lib/main_dev.dart --dart-define=FLAVOR=dev

run-stg:
	$(FVM) flutter run -d chrome -t lib/main_stg.dart --dart-define=FLAVOR=stg

run-prod:
	$(FVM) flutter run -d chrome -t lib/main_prod.dart --dart-define=FLAVOR=prod

# Build web release per Flavor
build-dev:
	$(FVM) flutter build web -t lib/main_dev.dart --dart-define=FLAVOR=dev --release

build-stg:
	$(FVM) flutter build web -t lib/main_stg.dart --dart-define=FLAVOR=stg --release

build-prod:
	$(FVM) flutter build web -t lib/main_prod.dart --dart-define=FLAVOR=prod --release

analyze:
	$(FVM) flutter analyze

test:
	$(FVM) flutter test test/
