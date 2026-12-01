# M3 — Orders: build design

The repo is `umo-bars-portal` and the branch is `feature/orders`. M0 to M2 are merged into `main` (9d098d9).

## Inputs in this folder
- `canvas-lists.json`, `canvas-detail.json`, `canvas-clients.json`: per-screen specs from Canvas 3.
- `contract.json`: the real API, as used by portal a583312 and service a31d158.
- `reuse.json`: what the app already has after M2, and what M3 must add.
- `critic.md`: 68 points, each with a recommendation.
- `units.json`: the build split.

## Settled decisions

### Owner, 1/12
These override the canvas, BUILD_PLAN and `critic.md`.
1. **Receive payment is left out entirely.**
   - No button, no sheet, no hidden flag, and no `pay-credit-sale` call.
   - The Closed sale screen keeps only Receipt in its bottom bar.
   - Unpaid and partially paid credit sales still show what is owed, as drawn.
   - Build nothing that only Receive payment needs.
2. **The Closed filter's credit status offers Paid, Partially paid and Unpaid, as the portal does.**
   - The API matches this by "contains", so "Paid" also returns the other two. That is accepted for portal parity.
   - Don't add any note about it.
3. **The bills (Paid tab) export** has the columns the Paid list shows: No, Date, Tab, Items, Payment mode, Amount handed over, Declared, Server.
4. **Drill-downs keep the tab bar.** This covers the Closed sale screen, Clients, and every detail screen in M3 to M8.
   - The sale screen's Receipt bar sits just above the tab bar.
   - Only full-screen forms cover it, as Canvas 9 says.
   - Settings stays the exception, because both shells open it.
   - The current tab stays highlighted: Inventory for Orders.

### Everything else
Everything else in `critic.md` is adopted as recommended, including what its summary lists as settled without the owner:
- no edit or delete on sales;
- a receipt from the server's preview PDF;
- no count line on Orders, while Clients keeps its count footer;
- Export hidden without the EXPORT scope and when the list is empty;
- .xlsx written by hand;
- a search-only product picker;
- the earlier-day mark on every older row;
- sale numbers with their SV- or CSV- prefix;
- Clients sorted A–Z by fetching the list unpaged and filtering on the phone;
- Inventory's Orders row with the READ gate and the "N open" note.

Remove the Receive-payment parts from every unit, following decision 1.

## Build rules (as in M2)
- **Ownership:**
  - Each unit owns only the files listed for it in `units.json`.
  - When it needs a change in another unit's file, it says so in its report and doesn't make it.
- **Code generation:** no `build_runner` except in `core-plumbing`. Every other unit writes its Riverpod providers by hand.
- **Strings:**
  - `core-plumbing` adds every M3 ARB key up front: en verbatim from the canvas, fr and rw as drafts.
  - Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`; deletions go in `<unit>_remove.json`.
- **Product rules:**
  - Money in full.
  - Names wrap and are never truncated.
  - 48 pt targets, Semantics, the largest text size and Reduce Motion.
  - Show only what the portal shows, except where an owner decision above says otherwise.
  - Printed slips and receipts stay English.
- **Working rules:**
  - Load the `anthropic-skills:apple-hig` skill before UI work.
  - Temporary tests go only in a scratch copy and are deleted after.
  - Don't run the app and don't commit.
  - Run `dart format` only on the files you edit.
  - `flutter analyze <your files>` must be clean, except for undefined `AppLocalizations` getters on fragment keys.
- **Reuse M2's shared pieces** rather than duplicating them: the date picker and PeriodButton, PasscodeSheet, rows, chips, PagedList, AsyncBody, sheets, alerts, toasts, the business switch with `activeBusinessId`, and permission gating.
