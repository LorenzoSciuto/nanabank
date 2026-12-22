# AGENTS.md

Rules for working on nanabank. Read README.md and doc/ first.

## Language

- English only in code, identifiers, comments, docs, commit messages and logs,
  even when the conversation is in Italian.
- Italian appears only in `lib/l10n/app_it.arb`. Every user-visible string goes
  through `AppLocalizations`; add it to **both** `app_en.arb` and `app_it.arb`.

## Versions

On every change, check that everything is on the latest stable release
before touching it, and say what was checked:
- Flutter SDK (`flutter --version` vs the stable channel), Dart SDK constraint.
- Packages: `./start.sh outdated`; bump with `flutter pub upgrade --major-versions`.
- Android build: Gradle wrapper (`android/gradle/wrapper/gradle-wrapper.properties`),
  Android Gradle Plugin and Kotlin (`android/settings.gradle.kts`).
Stay behind only for a stated reason, written here.

## Architecture

- Clean architecture, feature first: `lib/features/<feature>/{domain,data,presentation}`.
  Shared code only in `lib/core/`.
- domain is plain Dart: no Flutter, no sqflite imports.
- Riverpod (`flutter_riverpod`, no code generation). Writes go through
  `mutate()` in `wallet_providers.dart`.
- Widgets import `package:material_ui/material_ui.dart` (not `flutter/material.dart`).
- Local database only (sqflite). No network.
- Keep files short (aim under ~150 lines); split widgets into `widgets/`.

## Money rules

- Amounts are integer cents. Never use `double` for a balance.
- Every movement has a reason. Deductions never make a balance negative.
- Interest: yearly rate, paid monthly (`rate / 12`), on the balance of the day.
- Changes to `accrue()` or the repository need a test in `test/`.

## Disclaimer

The app is not a bank: never add wording, features or integrations that make it
look like one (real accounts, payments, bank links), and keep the README
disclaimer true (data only on the phone, no cloud, no account) when features
change.

## Design

Simple but polished. Black and white only: no accent colours, square corners,
hairline borders, Inter font, tabular figures for money. Theme and shared
widgets in `lib/core/` (`theme.dart`, `widgets/`): reuse them, never style a
screen ad hoc. Check a UI change with a screenshot before calling it done.

## Git

- Remote: public GitHub repo `LorenzoSciuto/nanabank`, branch `main`.
- The repo is public: never commit secrets, keystores, `key.properties`,
  personal data, local paths or e-mail addresses. Commits use the GitHub
  noreply address set in this repo's git config.
- Commits and pushes are the owner's own: use the configured git identity and
  never add AI attribution (no `Co-Authored-By: Claude`, no "Generated with
  Claude Code", no session links) in commits, PRs, tags or release notes.
- Commit messages in English.

## Release (CI)

- Push to `main` → `.github/workflows/release.yml` tests, builds a signed APK
  and publishes the GitHub Release `v<major>.<minor>.<patch>`.
- Versioning: patch is automatic (next free `v<major>.<minor>.*` tag, computed
  in CI, never committed). Major and minor are bumped by hand in
  `pubspec.yaml` (`version: 0.2.0+1`), only when the owner asks.
  versionCode = workflow run number.
- Signing key: `~/.keystores/nanabank-release.jks` (alias `nanabank`), never in
  the repo. Locally `android/key.properties` (git-ignored) points to it; CI
  rebuilds it from the secrets `ANDROID_KEYSTORE_BASE64` and
  `ANDROID_KEYSTORE_PASSWORD`. Losing the key means the app can no longer be
  updated in place: keep a backup.
- Keep the actions in the workflow on their latest release tags.

## Commands

```bash
./start.sh test       # must pass before finishing: analyze + tests
./start.sh            # run on the PC
./start.sh android    # run on phone/emulator
```
