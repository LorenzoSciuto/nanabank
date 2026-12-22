# Architecture

Clean architecture, **feature first**, state with **Riverpod** (no code
generation), local storage with **sqflite** (FFI on the PC).

```
lib/
  main.dart                 open DB, catch up, start the app
  app.dart                  MaterialApp, theme, locale, resume → catch up
  core/
    database/app_database.dart   open + schema + databaseProvider
    money.dart                   parse/format cents and rates
    theme.dart                   black and white theme, Inter font
    widgets/                     SectionTitle, LedgerRow (shared look)
  l10n/                     app_en.arb, app_it.arb (+ generated code)
  features/
    wallets/
      domain/               entities, repository interface, accrual (pure)
      data/                 sqflite repository + row mappers
      presentation/         providers, pages, widgets/
    settings/
      data/                 key/value settings table
      presentation/         locale provider, settings page
```

## Layers

- **domain**: plain Dart. `Wallet`, `WalletTransaction`, `RecurringRule`, the
  `WalletRepository` interface and `accrue()`, the pure function that computes
  interest and recurring deposits. All money rules live here and are unit
  tested without a database.
- **data**: `SqfliteWalletRepository` implements the interface. It wraps every
  multi-step write (movement, catch-up) in a transaction.
- **presentation**: widgets read `FutureProvider`s; every write goes through
  `mutate()`, which writes, runs catch-up, then invalidates the wallet
  providers so all screens refresh. The history is one provider family keyed
  by a `TransactionQuery` record (wallet, search, filter, limit); paging grows
  the limit, and the page keeps the previous rows visible while the next
  query loads.

The settings feature has no domain layer: it only stores the language code.

## Data model (SQLite, version 1)

| table | columns |
|---|---|
| `wallets` | id, name, annual_rate, balance_cents, next_interest_at |
| `transactions` (indexed on wallet_id, created_at) | id, wallet_id → wallets (cascade), amount_cents (signed), reason, kind (manual/recurring/interest), created_at |
| `recurring_rules` | id, wallet_id → wallets (cascade), amount_cents, reason, period (weekly/monthly), next_run_at |
| `settings` | key, value |

Dates are milliseconds since epoch, local time. The balance is stored on the
wallet (not summed on every read) and only changes inside the same transaction
that writes the matching history row.

Schema changes: bump `version` in `openAppDatabase` and add an `onUpgrade`
step; never edit `createSchema` for existing users without one.

## Platforms

Android is the target. Linux desktop is there to run and test the app on the
PC: `openAppDatabase` switches sqflite to its FFI factory on desktop.

## Design

Black on white only, square corners, 1 px hairline borders (`Colors.black12`),
secondary text in `Colors.black54`. Typeface: Inter 4.1 (Regular, Medium,
SemiBold; OFL, `assets/fonts/`), bundled so it works offline. Amounts use
tabular figures so they line up. Sections open with a small uppercase caption
(`SectionTitle`); every ledger line is a `LedgerRow`.

## Logo

`assets/logo/logo.svg` is the source (black coin, white "n").
`logo_foreground.svg` is the same mark scaled for the Android adaptive icon.
After changing them:

```bash
inkscape assets/logo/logo.svg -w 1024 -o assets/logo/logo.png
inkscape assets/logo/logo_foreground.svg -w 1024 -o assets/logo/logo_foreground.png
dart run flutter_launcher_icons
```
