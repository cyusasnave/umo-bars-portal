# M8 — Staff: build design

The repo is `umo-bars-portal`, worktree `.claude/worktrees/staff-3687ed`, branch `feature/staff`, cut from `main` d629f22 (M0–M4). M5 Finance, M6 Reports and M7 Admin are built at the same time in other worktrees.

## Inputs in this folder
- `canvas-home.json`: the staff shell, tab bar and staff Home.
- `canvas-customers.json`: Customers list, filter, export and customer details.
- `canvas-plans.json`: Plans list, details, actions, delete and the plan form.
- `canvas-apps.json`: Applications, versions, policies, allowances and the date-and-time sheet.
- `canvas-resources.json`: Resources tree, resource forms, policy type and permission types.
- `contract-subscription.json` and `contract-device.json`: the real API as the portal (e6a6044) uses it. Where they disagree with `critic.md` section A, the critic wins: it read subscription-service 3c553d1, device-manager e72ca7b and authorization-service 4184946 on GitHub.
- `reuse.json`: what the app already has after M4, and what M8 adds.
- `critic.md`: 68 points, each with a recommendation.
- `units.json`: the build split (9 units). This file overrides it where they differ.

## Settled decisions

### Owner, 2/12
These override the canvas, BUILD_PLAN, `critic.md` and `units.json`.
1. **Customers are titled by customer code in lists.** List rows, Home sheets and Latest payments lead with the customer code(s), as the portal's staff table does. Names, contacts and payment methods appear only on the customer details screen, which loads each record. No per-row details calls.
2. **Date filters on the subscription service are treated as broken; leave out everything that needs one.** The service converts only `java.util.Date` (critic 12). No API test is run. Leave out:
   - Customers' "Customer since" period button and its chips;
   - Home's period button and "N new";
   - the in-period payment counts ("In this period");
   - the Renewals this week and Trials ending rows in Needs attention, and their sheets.
   Needs attention keeps Overdue invoices, Failed payments and Suspended customers (status filters, no dates). Payments figure and the Failed payments row share one count. Note the bug in the PR so it can go to the backend team.
3. **The Businesses figure shows to super administrators only.** Support staff don't see it.
4. **Permission types live in the resource details sheet.** A "Permission types" row opens that resource's "Only on {resource}" list with New and Remove (route `resources/:id/permission-types`, pushed). Nothing is added to Administration.
5. **No staff sidebar screenshot.** Follow the approved Canvas 8 tabs and order.
6. **A staff account exists on dev.** The owner signs in for the Simulator check.

### Parallel-build rules (M5–M7 run at the same time)
- Keep edits to shared core files small, additive and grouped in one block:
  - `app_router.dart` (staff branch, `Routes.staff*`, staff redirect only), `placeholder_screens.dart` (remove only the staff placeholders), `gates.dart` (one `StaffGates` block at the end), `menu_resource.dart` (`Scope.manageUiElements`), the ARBs (all keys prefixed `staff`), `settings_screen.dart` (staff stage only).
  - `list_query.dart`, `paged_controller.dart`, `live_counts.dart`, `count.dart`: add new members only (a comma-joined IN, `LESS_THAN`, `QueryCountRequest`, an overridable scope hook). Don't change existing behaviour or signatures other features use.
- Everything else staff-only goes under `lib/features/staff/**`: staff period/date helpers, text helpers, status tones and staff type styles live in `lib/features/staff/shared/`, not in `lib/core/utils` or `lib/core/theme`. New widget files may go where `units.json` puts them (new files don't conflict). An existing core widget (`segmented_control`, `figures`, `umo_sheet`, `filter_sheet`, `chips`, fields, `form_errors`, `date_wheels`) only gets an optional parameter whose default keeps today's behaviour, in the smallest hunk possible.
- No temporary API tests and no contact with the live API: units.json's "Temporary API tests first" step is dropped. Answers 1 and 2 settle what those tests were for; the rest follow critic section A.

### Everything else
Everything else in `critic.md` is adopted as recommended. In particular:
- Customers are grouped by `accountId`; `totalElements` counts records, so the filter sheet button reads "Show results" without a number.
- Customer filters: one search field (customerCode only when another filter is applied), `accountStatus.name` and `currency.code`; IN is one comma-joined entry.
- Plans: the edit form matches lookup names to ids and sends child ids for existing features, tiers and add-ons (critic 9, deviation from the portal that avoids the 500). Reset cache is left out.
- Applications: PUT with the id in the path; version dates are composed as `yyyy-MM-dd HH:mm:00` wall clock; "No end date" omits `effectiveTo`; future dates allowed; the date-and-time sheet is staff-local.
- Resources: send `Accept-Language: en`; the delete copy says children move to the top level; resource writes invalidate the menu tree and route scopes.
- Gates per critic 49; Customers tab icon `Symbols.groups_rounded`; staff Settings hide the Business group.
- T for any staff period is the device date (staff have no business day).

## Build rules (as in M4)
- **Ownership:** each unit owns only the files listed for it in `units.json` (narrowed by the parallel-build rules above). When it needs a change in another unit's file, it says so in its report.
- **Codegen:** no `build_runner` except in `core-plumbing`. Other units write Riverpod providers by hand.
- **Strings:** `core-plumbing` adds every M8 ARB key up front (prefix `staff`): en verbatim from the canvas, fr and rw as drafts. Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`; deletions in `<unit>_remove.json`.
- **Product rules:** money in full; names wrap and are never truncated; 48 pt targets, Semantics, the largest text size and Reduce Motion; show only what the portal shows, except where an owner decision says otherwise.
- **Working rules:** load `anthropic-skills:apple-hig` before UI work; temporary tests only in a scratch copy, deleted after; don't run the app and don't commit; `dart format` only your files; `flutter analyze <your files>` clean except undefined `AppLocalizations` getters on fragment keys; board PNG rendering is broken, so read the markup, `staff.css` and `renderVals`.
- **Reuse M2–M4's shared pieces** rather than duplicating them: PagedController, CountRequest/LiveCounts, the gates, TabRootScaffold and PushedScaffold `.slivers`, PagedCardSliver, text tabs, segmented control, search field, filter button, chips and sheet, picker sheet, record rows, detail rows, export kit, lookups, WholeWordsText, core fields and KeyboardBar, FormErrors, PasscodeSheet, the date picker and PeriodButton.
