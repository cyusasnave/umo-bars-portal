# M5 — Finance: build design

The repo is `umo-bars-portal` and the branch is `feature/finance`, cut from `main` at d629f22 (M0 to M4 merged). M6, M7 and M8 are built at the same time on their own branches.

## Inputs in this folder
- `canvas-vouchers.json`: the Finance hub, the three voucher lists (Payments made, Payments received, Money transfers) and voucher details, slip and delete.
- `canvas-voucher-form.json`: the voucher form for each kind, new and edit, its pickers with balances, the New account sheet, the date sheet and the error states.
- `canvas-accounts.json`: Financial accounts (list, search, group filter, export, add/edit/delete sheet) and every rule on the Specs board.
- `contract.json`: the real API, as used by portal origin/main e6a6044 and the core service on origin/main a31d158.
- `reuse.json`: what the app already has after M4, and what M5 must add.
- `critic.md`: 49 points, each with a recommendation.
- `units.json`: the build split (8 units), already updated with the owner answers below.

## Settled decisions

### Owner, 2/12
These override the canvas, BUILD_PLAN and `critic.md`.
1. **Receipts the server created for another record keep Edit and Delete, as on the portal.**
   - These are credit-sale payments (including bills paid with several methods at the till) and supplier-return refunds.
   - Delete adds one warning line: "{client}'s unpaid amount on {sale no.} won't change."
   - Edit has no warning.
2. **Voucher lists open on All, as the portal does.** This applies to Payments made, Payments received and Money transfers. The other presets stay.
3. **Financial accounts get the portal's date filter.** The filter sheet adds a created-date range on the shared date picker, next to the group filter.

### Everything else
Everything else in `critic.md` is adopted as recommended. In particular:
- **Scope:**
  - no journal vouchers;
  - no Balances tab;
  - the hub is navigation only: one flat list gated from the MENU tree, and four quick actions with + badges (READ + CREATE).
- **Account groups:** the money-account groups come from `/core/ledger-group/account`, which returns 6, as on the portal.
- **Accounts route:** `/finance/financial-accounts`.
- **Permissions:** finance routes redirect through one `financeRedirect`, as in M4.
- **Matching on edit:** vouchers carry ledger and account names, not ids.
  - Edit matches by name once and keeps the ids.
  - A failed match leaves the picker empty and asks for a choice.
- **Balances:**
  - the "after" figure is balance + new effect − saved effect;
  - the server checks only the payment's Payment mode and the transfer's From account;
  - Save is blocked only by the server's own rule, and its insufficient-balance message shows under the account;
  - From ≠ To is enforced in the app.
- **Loan charges:** a 409 refuses update and delete when a loan charge is active. The message shows in place.
- **Saving:**
  - no passcode on save;
  - passcode on delete, with a consequence line per kind;
  - the Canvas 5 toast replaces the Canvas 9 confirmation sheet;
  - creates are never retried automatically;
  - read the record again after an edit, because the slip URL changes.
- **Decimal amounts:** a saved decimal amount is sent as it is until the user changes it.
- **Slips:** a slip is the server's A4 PDF, shown with Share and Print. It stays English.
- **Exports:** exports are built on the phone, with the portal's columns.
- **Purchase form "New account":** the row is unhidden. It opens the shared NewAccountSheet and needs CREATE on `/finance/financial-accounts`.
- **Account delete:** the wording is neutral.
- **Largest text size:**
  - the 36 pt amount shrinks to fit;
  - balance lines wrap;
  - Save wraps to two lines.

## Build rules (as in M4)
- **Ownership:**
  - Each unit owns only the files listed for it in `units.json`.
  - When it needs a change in another unit's file, it says so in its report and doesn't make it.
- **Codegen:** no `build_runner` except in `core-plumbing`. Every other unit writes its Riverpod providers by hand.
- **Strings:**
  - `core-plumbing` adds every M5 ARB key up front, prefixed `fin…`, in one block per ARB: en verbatim from the canvas, fr and rw as drafts.
  - Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`.
  - Deletions go in `<unit>_remove.json`.
- **Shared files:**
  - Only `core-plumbing` edits the router, `placeholder_screens.dart`, `gates.dart`, the ARBs and `pubspec.yaml`.
  - Its edits stay small and grouped, because M6–M8 edit the same files on other branches.
- **Product rules:**
  - Money in full; names wrap and are never truncated.
  - 48 pt targets, Semantics, the largest text size and Reduce Motion.
  - Show only what the portal shows, except where an owner decision above says otherwise.
  - Printed slips stay English.
- **Working rules:**
  - Load the `anthropic-skills:apple-hig` skill before UI work, if it is installed.
  - Temporary tests go only in a scratch copy and are deleted after.
  - Don't run the app and don't commit.
  - Run `dart format` only on the files you edit.
  - `flutter analyze <your files>` must be clean, except for undefined `AppLocalizations` getters on fragment keys.
  - Board PNG rendering is broken on this Mac, so read the markup, `fin.css` and `renderVals`.
- **Reuse M2–M4's shared pieces** rather than duplicating them:
  - PagedController, CountRequest, the gates;
  - the scaffolds, list kit, filter and picker sheets, record and detail rows;
  - the export kit, lookups, the core fields and KeyboardBar;
  - the attachments and media kit, the PDF preview;
  - PasscodeSheet, the date picker and PeriodButton, activity rows, the business switch.
