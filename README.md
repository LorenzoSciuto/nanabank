<p align="center"><img src="assets/logo/logo.png" width="96" alt="nanabank logo"></p>

# nanabank

A small Android app to keep track of a child's money.

## Why

Pocket money, birthday gifts and small purchases get lost when they live in a
drawer or in a parent's memory. nanabank keeps one honest ledger per "wallet"
(savings, holidays, a toy to buy...) and teaches two ideas a child can see
grow: **saving regularly** and **earning interest**.

- **Several wallets**, each with its own balance and history.
- **Interest**: every wallet has a yearly rate, paid **monthly** (one twelfth
  of the yearly rate on the balance of that day), so it compounds.
- **Add and deduct money**, always with a reason, so every cent is explained.
- **Automatic deposits**, weekly or monthly (e.g. pocket money every Saturday).
- **Always up to date**: every time the app is opened or brought back, it
  applies the interest and deposits that fell due, in date order, even after
  months away.
- **Private**: everything stays in a local database on the phone. No account,
  no network.
- **Italian and English**, chosen in Settings (or follow the system).
- Black and white, minimal, nothing to distract.

## Run it

Requires Flutter (stable) and, for Android, the Android SDK.

```bash
./start.sh            # run on the PC (Linux desktop window)
./start.sh android    # run on a connected phone, or boot the emulator (AVD=Medium_Phone)
./start.sh test       # analyze + unit tests
./start.sh apk        # release APK in build/app/outputs/flutter-apk/
./start.sh outdated   # show dependencies that are behind
```

On the PC the database lives in `.dart_tool/sqflite_common_ffi/databases/`.

## Releases

Every push to `main` runs `.github/workflows/release.yml`: analyze, tests,
signed release APK, and a GitHub Release (`v<version>-build.<run>`) with the
APK attached. Download it from the repository's Releases page and install it
on the phone; each build installs over the previous one.

## Documentation

- [doc/features.md](doc/features.md): how interest, deposits and catch-up work.
- [doc/architecture.md](doc/architecture.md): layers, folders, data model.
- [AGENTS.md](AGENTS.md): rules for anyone (human or AI) changing the code.
