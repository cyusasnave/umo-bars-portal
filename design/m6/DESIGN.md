# M6 — Reports: build design

The repo is `umo-bars-portal` and the branch is `feature/reports`, cut from `main` at d629f22 (M0 to M4 merged). M5, M7 and M8 are built at the same time in other worktrees.

## Inputs in this folder
- `canvas-lists.json`: the Reports hub, Inventory report, Business loans, Client loans and the shared list sheets and states.
- `canvas-charges.json`: Charged loans (tabs, details, revert) and Charge to employee.
- `canvas-statements.json`: Balance sheet, Income statement, Cash flow statement, Trial balance, General ledger and its transactions.
- `contract-loans.json` and `contract-statements.json`: the real API, as used by portal e6a6044 and the core service a31d158.
- `reuse.json`: what the app already has after M4, and what M6 must add.
- `critic.md`: 60 points, each with a recommendation.
- `units.json`: the build split (8 units), already updated with the owner answers below.

## Settled decisions

### Owner, 2/12
These override the canvas, BUILD_PLAN and `critic.md`.
1. **Charge and revert rights copy the portal.** Anyone who can read Client loans can charge loans to an employee and revert charges. Both are built as named gates (`ReportsGates`), so tightening them later is one line.
2. **No Ledger balance total.** The general ledger shows no "Ledger balance" figure: it adds every kind of ledger together.
3. **Business loans rows are titled with the ledger, exactly as the portal shows.** Not the supplier name from the board. Every row may read "Accounts Payable"; only the figures differ.

### Everything else
Everything else in `critic.md` is adopted as recommended. In particular:
- **Hub:** the portal's Reports sidebar order, each row shown only with READ on its route (from the menu, M4 pattern); Sales and Business overview left out; no data, no quick actions.
- **Periods:** one period button per screen, kept for the session, starting on All time; the balance sheet starts on "As of today" (one-date mode). On the balance sheet, picking a date clears the year and picking a year resets the date to today, because the server ignores the year whenever a date is sent.
- **Totals:** only from `metadata`. Statement and ledger amounts arrive as formatted strings ("RWF -50,000") and are shown as sent; a raw metadata map keeps the string totals.
- **Charge form:** full-screen over the tab bar; match the employee on the loan's `created_by` id, name as fallback; never send an empty voucher list (the server would charge every open sale in the period); charge and revert are never retried automatically; an unknown outcome gets M4's "couldn't confirm" message. All charged closes the form to Charged loans' Active tab with the toast, as on the portal.
- **Charged loans:** Total charged follows the current tab. A refused revert keeps the revert sheet open with the server's message.
- **Transactions PDF:** the server returns a file URL; the app downloads it and hands it to the share sheet, with the app's own error message.
- **Exports:** on the device with the existing export kit and XLSX writer (no `excel` package); the statement PDF is drawn on the device; Trial balance has no export.
- **Shared core files:** edits are additive only so M3/M4 screens don't change, and M6's router, gates and string edits stay grouped in one block each.

## Build rules (as in M4)
- **Ownership:** each unit owns only the files listed for it in `units.json`; changes another owner must make go in its report.
- **Codegen:** no `build_runner` except in `core-plumbing`. Every other unit writes its Riverpod providers by hand.
- **Strings:** `core-plumbing` adds every M6 ARB key up front (keys prefixed `rep`; en verbatim from the canvas, fr and rw as drafts). Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`; deletions in `<unit>_remove.json`.
- **Product rules:** money in full; names never truncated; 48 pt targets, Semantics, the largest text size and Reduce Motion; show only what the portal shows except where a decision above says otherwise; printed slips stay English.
- **Working rules:** load `anthropic-skills:apple-hig` before UI work; temporary tests only in a scratch copy, deleted after; don't run the app and don't commit; `dart format` only your files; `flutter analyze <your files>` clean except undefined `AppLocalizations` getters on fragment keys; board PNG rendering is broken on this Mac, so read the markup, `rep.css` and `renderVals`.
- **Reuse M2–M4's shared pieces** rather than duplicating them (see `reuse.json`).
