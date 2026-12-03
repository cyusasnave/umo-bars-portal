# M7 — Administration: build design

The repo is `umo-bars-portal`, the worktree is `.claude/worktrees/admin-541669` and the branch is `feature/admin`. M0 to M4 are merged into `main` (d629f22). M5, M6 and M8 are built at the same time in other worktrees.

## Inputs in this folder
- `canvas-hub-business-activity.json`: the Admin hub, Business profile and its form, Activity logs.
- `canvas-employees.json`: the employee list, sheet, actions, form and business access.
- `canvas-roles-permissions.json`: role permissions, role details, the Permissions menu tree, who has a menu, assign and per-role scope switches.
- `contract-business-employees.json` and `contract-access.json`: the real API, as used by portal e6a6044 and the administration, auth, authorization and audit services.
- `reuse.json`: what the app already has after M4, and what M7 must add.
- `critic.md`: 73 points, each with a recommendation.
- `units.json`: the build split (10 units), already updated with the owner answers below.

## Settled decisions

### Owner, 2/12
These override the canvas, BUILD_PLAN and `critic.md`. Where the owner chose the portal's behaviour, copy the portal exactly and add nothing of our own.
1. **Anyone who can open Permissions can change a role's access, as on the portal.** Assign role and every scope switch need only READ on `/administration/permissions`. No read-only mode.
2. **The Assign role sheet offers every role, as on the portal.** It reads `GET /auth/role`, without the hidden-roles filter.
3. **Built-in roles get no protection, as on the portal.** Business Owner, System Administrator, Customer Support and Cashier keep Edit and Delete. Turning off a permission on your own role asks nothing extra.
4. **Keep the red Locked chip on employee rows**, as drawn.
5. **Editing an employee drops roles the editor can't see, as on the portal.** The PATCH sends only the visible roles that are selected.
6. **Hide Lock and Delete on your own row.** The signed-in user can't lock or delete themselves from Employees. Edit stays.
7. **A phone typed as +250… is saved as 0…** on the employee form, the same way the app's sign-in reads it, so the employee can sign in on the app.

### Everything else
Everything else in `critic.md` is adopted as recommended. In particular:
- **Aliases:** gate Business profile on `/administration/business-profile`; roles are gated on `/administration/employees` (the Specs board's `/administration/business` and `/administration/roles` are wrong).
- **Admin tab:** shown only when one of the four hub screens is readable.
- **Hub:** tab root with the Umo mark and centred title; rows Business profile, Employees, Permissions, Activity logs; quick actions New employee (+ badge) and Edit business only.
- **Business profile:** every save sends the whole record (fields left out are saved as null); `cutoffTime` is `HH:mm`; the phone needs at least 7 digits; if the logo upload fails nothing is saved; a deleted credit category shows and saves as None.
- **Employees:** business access is add-only, assigned businesses show as fixed "Has access"; search and period are sent together; every edit turns two-factor off, as the portal does (reported).
- **Roles:** role details are view-only; permissions change one switch at a time (no tree save); scopes in a fixed order.
- **Activity logs:** no user filter; reuse M4's record Activity rows and details sheet; `requestTime` is a duration, not a date (the fix also corrects M4); an empty page may be the server hiding an audit failure (reported, not fixed in the app).
- **Raw server errors:** duplicate TIN/email, duplicate role name and role still in use get their own messages instead of SQL text.
- **Backend report:** the security gaps in critic 53 (any signed-in user can lock or delete any account, `GET /auth/user/{id}` returns the two-factor secret, no scope checks) and the userId filter go in one note for the backend team.
- **Settings:** has no Administration row (checked in code).

## Build rules (as in M4)
- **Ownership:** each unit owns only the files listed for it in `units.json`. When it needs a change in another unit's file, it says so in its report and doesn't make it.
- **Codegen:** no `build_runner` except in `core-plumbing`. Every other unit writes its Riverpod providers by hand.
- **Shared files with M5/M6/M8:** router, placeholder screens, gates, period, ARBs, pubspec. Keep M7 edits small and in one marked block per file; prefix new string keys `adm…`, `emp…`, `role…`, `perm…`, `act…`.
- **Strings:**
  - `core-plumbing` adds every M7 ARB key up front: en verbatim from the canvas, fr and rw as drafts.
  - Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`; deletions go in `<unit>_remove.json`.
- **Product rules:** money in full; names wrap and are never truncated; 48 pt targets, Semantics, the largest text size and Reduce Motion; show only what the portal shows, except where an owner decision above says otherwise.
- **Working rules:** load the `anthropic-skills:apple-hig` skill before UI work if it is installed; temporary tests only in a scratch copy, deleted after; don't run the app and don't commit; `dart format` only the files you edit; `flutter analyze <your files>` clean except undefined `AppLocalizations` getters on fragment keys; board PNG rendering is broken on this Mac, so read the markup, `adm.css` and `renderVals`.
- **Reuse M2–M4's shared pieces** rather than duplicating them: PagedController, CountRequest, the gates, TabRootScaffold and PushedScaffold `.slivers`, PagedCardSliver, the Inventory hub's quick actions, search field, filter button, chips and sheet, picker sheet, record rows, detail rows, record Activity, the core fields and KeyboardBar, FullScreenFormScaffold, PasscodeSheet, the date picker and PeriodButton, the business switch.
- **Live API:** never lock, delete or change real employees, roles or permissions.
