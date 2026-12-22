<p align="center"><img src="assets/logo/logo.png" width="96" alt="nanabank logo"></p>

<h1 align="center">nanabank</h1>

<p align="center">A small, private pocket-money bank for a child, on Android.</p>

<p align="center">
  <a href="https://github.com/LorenzoSciuto/nanabank/actions/workflows/release.yml"><img alt="Release" src="https://github.com/LorenzoSciuto/nanabank/actions/workflows/release.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-black"></a>
  <a href="https://github.com/LorenzoSciuto/nanabank/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/LorenzoSciuto/nanabank?color=black"></a>
  <img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-black?logo=flutter">
  <img alt="Dart 3.14" src="https://img.shields.io/badge/Dart-3.14-black?logo=dart">
  <img alt="Android 7.0+ (API 24), target API 36" src="https://img.shields.io/badge/Android-API%2024%2B%20%C2%B7%20target%2036-black?logo=android">
  <img alt="Riverpod 3.5" src="https://img.shields.io/badge/Riverpod-3.5-black">
  <img alt="SQLite via sqflite 2.4" src="https://img.shields.io/badge/SQLite-sqflite%202.4-black?logo=sqlite">
  <img alt="Gradle 9.9, AGP 9.5, Kotlin 2.5" src="https://img.shields.io/badge/Gradle%209.9%20%C2%B7%20AGP%209.5%20%C2%B7%20Kotlin%202.5-black?logo=gradle">
  <img alt="Java 25" src="https://img.shields.io/badge/Java%20(CI)-25-black?logo=openjdk">
</p>

## Why

Pocket money, birthday gifts and small purchases get lost when they live in a
drawer or in a parent's memory. nanabank keeps one honest ledger per *wallet*
(savings, a holiday, a toy to buy...) and makes two ideas visible to a child:
**saving regularly** and **earning interest**.

> [!IMPORTANT]
> **nanabank is not a bank.** It is a notebook for keeping track of a child's
> pocket money, with no real money, account or institution behind it.
> Read the [disclaimer](#disclaimer) before relying on it.

## Features

- **Several wallets**, each with its own balance, yearly interest rate and history.
- **Interest paid monthly on a yearly rate**: each month the wallet earns
  one twelfth of its rate on that day's balance, so it compounds.
- **Add and deduct money**, always with a reason, so every cent is explained.
  A wallet can never go below zero.
- **Automatic deposits**, weekly or monthly (e.g. pocket money every Saturday).
- **Always up to date**: whenever the app is opened or brought back, it applies
  every interest payment and automatic deposit that fell due, in date order,
  even after months away. Each one appears in the history on its due date.
- **History**: the wallet shows the latest movements; *See all* opens the full
  history with search by reason, filters (added, deducted, interest, automatic)
  and paging.
- **Private**: everything stays in a local SQLite database on the phone. No
  account, no network, no tracking.
- **English and Italian**, chosen in Settings (or following the system).
- **Black and white**, minimal design with the Inter typeface.

## Install

Download the APK of the [latest release](https://github.com/LorenzoSciuto/nanabank/releases/latest)
on the phone and open it (allow installing from this source when asked). Each
new release installs over the previous one and keeps the data.

## Develop

Requires the Flutter stable SDK and, for Android, the Android SDK.

```bash
./start.sh            # run on the PC (Linux desktop window)
./start.sh android    # run on a connected phone, or boot the emulator (AVD=Medium_Phone)
./start.sh test       # static analysis + unit tests
./start.sh apk        # release APK in build/app/outputs/flutter-apk/
./start.sh outdated   # show dependencies that are behind
```

On the PC the database lives in `.dart_tool/sqflite_common_ffi/databases/`.

## Releases and versioning

Every push to `main` runs [`.github/workflows/release.yml`](.github/workflows/release.yml):
analysis, tests, a signed release APK and a GitHub Release `v<major>.<minor>.<patch>`
with the APK attached.

- **patch** goes up by one on every release, automatically (`0.1.0`, `0.1.1`, ...).
  CI computes it from the existing tags; nothing is committed by CI.
- **major** and **minor** are bumped by hand in `pubspec.yaml`
  (`version: 0.2.0+1`); the next release is then `0.2.0`. The patch and build
  number written there are ignored by CI.
- The Android `versionCode` is the workflow run number, so every release
  installs over the previous one.

The signing key is never in the repository: CI reads it from the repository
secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD`. Locally,
`android/key.properties` (git-ignored) points to it; without that file release
builds fall back to the debug key.

## Project layout

```
lib/
  core/            database, money helpers, theme, shared widgets
  features/
    wallets/       domain (entities, accrual rules) · data (sqflite) · presentation
    settings/      language choice
  l10n/            app_en.arb, app_it.arb
test/              accrual rules and repository tests
doc/               feature and architecture notes
```

## Documentation

- [doc/features.md](doc/features.md): how interest, automatic deposits, catch-up and history work.
- [doc/architecture.md](doc/architecture.md): layers, state management, data model, design.
- [AGENTS.md](AGENTS.md): rules for anyone (human or AI) changing the code.

## Disclaimer

**Not a bank, not real money.** nanabank is a personal bookkeeping and
teaching tool. It does not hold, move or guarantee any money. Balances are
only numbers typed in by the user; the real money stays wherever the family
keeps it.

**No link to any bank or financial institution.** nanabank is not affiliated
with, endorsed by or connected to any bank, credit institution, payment
service or financial authority, and is not a regulated financial product.

**Interest is simulated.** The interest shown is calculated by the app from a
rate the user chooses, to teach how saving and compound interest work. It is
not a real return, not an offer and not financial advice. Nobody pays it
except whoever decides to honour it.

**Your data lives only on the phone.** There is no nanabank server, cloud or
account, and no one but the phone's owner can see or recover the data.
Uninstalling the app, clearing its storage, resetting or losing the phone can
**permanently delete every wallet and its history**. Android's own device
backup, when enabled on the phone, may include the app's data, but it is not
guaranteed and should not be relied on. Keep a separate note of important
balances.

**No warranty, no liability.** The software is provided "as is", without
warranty of any kind, as stated in the [MIT license](LICENSE). The authors are
not responsible for lost data, calculation errors, disagreements over pocket
money or any other damage arising from its use. Using it means accepting
these terms; a responsible adult remains in charge of the child's real money.

## License

[MIT](LICENSE) © 2026 Lorenzo Sciuto.

## Credits

Typeface: [Inter](https://rsms.me/inter/) by Rasmus Andersson, SIL Open Font
License 1.1 (`assets/fonts/Inter-LICENSE.txt`).
