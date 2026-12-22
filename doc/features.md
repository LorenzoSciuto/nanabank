# Features

## Wallets

A wallet has a name, a balance and a yearly interest rate (0–100 %). Wallets
can be renamed, have their rate changed (it applies from the next payment) and
be deleted together with their history and recurring deposits.

## Money is stored in cents

Every amount is an integer number of cents, so no rounding errors build up.
The currency shown is the euro.

## Movements

*Add* and *Deduct* both require an amount and a reason. A deduction that would
make the balance negative is refused: a child's wallet cannot go into debt.

## Interest

- The rate is **yearly**, paid **monthly**: each payment is
  `balance × rate / 100 / 12`, rounded to the cent.
- The first payment is one month after the wallet is created; then every month
  on the same day (clamped to the month's last day, e.g. 31 → 28 February).
- It is computed on the balance **on the payment day**, not on the monthly
  average: simple for a child to check by hand.
- No interest on an empty balance, so no zero rows in the history.

## Recurring deposits

A recurring deposit has an amount, a reason, a period (weekly or monthly) and
a first payment date. It adds money on that date and then every 7 days or
every month.

## Catch-up

There is no background job. When the app starts or comes back to the
foreground, `catchUp` replays everything that fell due since the last time,
**in date order**, so a deposit made on the 1st earns interest paid later the
same month. When a deposit and an interest payment fall at the same moment,
the deposit goes first. All of it is written in one database transaction, so
an interrupted catch-up leaves nothing half-done, and running it twice adds
nothing.

## Language

Settings → Language: System, English or Italiano. The choice is saved in the
local database.
