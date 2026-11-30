# M2 — Home and Settings: build design

The repo is `umo-bars-portal` and the branch is `feature/home`. M0 and M1 are merged into `main` (15a94f8).

## Inputs in this folder
- `canvas-home.json`, `canvas-settings.json`, `canvas-shared.json`: per-screen specs taken from Canvas 2, Canvas 0 and Canvas 9. They give exact copy, sizes, colours, data bindings, states and motion, and they list which boards are obsolete.
- `contract.json`: the real API, as the portal (a583312) and the services (core a31d158, auth) use it.
- `reuse.json`: what the app already has, and what M2 must add.
- `critic.md`: 45 gaps, each with a recommendation.
- `units.json`: the build split.

## Settled decisions
**Owner, 30/11.** These override the canvas and `critic.md`:
1. **Total sales:** bind `totals.total ?? totals.sales`, the portal's number including other income. Keep the label "Total sales". The Total sales and Paid sheets list the other-income lines.
2. **Credits under each server:** compute from `credit_holders[].credits[]`, summed by `server` name, when `servers[].credit` is absent. In credit-category mode, use `servers[].credit`.
3. **Empty card:**
   - Show it whenever the chosen period has no sales.
   - The title follows the period: "No sales yet today" for Today, otherwise "No sales in this period".
   - Show "Add your products" only when `GET /core/product?page=1&size=1` returns `totalElements == 0` and the user has CREATE on products.
4. **Sign out lands on Sign in with the phone filled in,** as M1 does everywhere. This overrides `critic.md` #20 and the Welcome on the board: no one-shot Welcome flag. Sign out is `SessionController.signOut()`, unchanged.

**Everything else in `critic.md` is adopted as recommended.** In particular:
- point 4: a chevron only when the sheet has lines;
- points 9–10: bell and open tabs counts via `totalElements`;
- point 12: partial-empty lines;
- point 13: no Owner/Manager subtitle;
- points 16–19: Today comes from `/core/business-day`, portal preset dates, a span-only custom label, the period kept per business in memory, date names from the ARBs;
- point 21: Settings on the root navigator, staff let through, a gear on the staff Home placeholder;
- point 22: Unlock returns to Home;
- point 23: map known server errors and show a language toast on every change;
- point 24: sheet chrome #E4E4E7 and #D4D4D8, hugging the content, 64 pt from the top;
- point 27: the password rules list and the discard prompt;
- point 28: toast timing;
- point 29: ignore the stale lines in Specs;
- points 30–35: states the canvas doesn't draw;
- point 36: the gating table;
- points 37–41: business switch, keeping figures while loading, refresh and retry;
- point 42: fix the M0 drift;
- point 44: accessibility.

## Build rules for every unit
- **Files:** each unit owns only the files listed for it in `units.json`. When a unit needs a change in someone else's file, it says so in its report and does not make it.
- **Providers:** no `build_runner` except in `core-plumbing`. Later units write Riverpod providers by hand (`Provider`, `NotifierProvider`, `AsyncNotifierProvider`, `.family`, `.autoDispose`), with no `@riverpod`.
- **Strings:** `core-plumbing` adds every M2 ARB key up front: en verbatim from the canvas, fr and rw as drafts, plus weekday and month names. Later units add missing keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`. Changed values use the same files; deletions go in `<unit>_remove.json`. An integrator merges them.
- **Language:** English copy is verbatim from the canvas. fr and rw are drafts.
- **Product rules:**
  - money in full (`RWF 1,284,500`);
  - names wrap and are never truncated;
  - 48 pt targets, Semantics, the largest text size and Reduce Motion;
  - show only what the portal shows.
- **Owner's UI rule:** load the `anthropic-skills:apple-hig` skill before UI work.
- **Tests:** temporary tests go only in a scratch copy and are deleted after. Nothing new goes under `test/`.
- **Dev loop:** no app runs and no commits. `dart format` only the files you edit. `flutter analyze <your files>` must be clean, except undefined `AppLocalizations` getters for fragment keys.
