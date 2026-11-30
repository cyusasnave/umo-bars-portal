# umo-bars-portal

Flutter phone app that covers the whole umo-pos-bars-portal back office (owners, managers, Umo staff). It must look and behave **identically** to the approved design canvases.

## Where things are
- `design/BUILD_PLAN.md`: the approved build plan, milestones M0–M9.
- `design/DESIGN_DIRECTION_PLAN.md`: the original design direction (Part A).
- `design/memory/*.md`: product decisions made with the owner. Read `umo-bars-portal-decisions.md` first.
- `design/umo-canvas0` to `umo-canvas9`: the approved design canvases.
  - Each `project/*.dc.html` board is HTML markup plus a `renderVals()` logic class, with `{{ }}` holes, `<sc-if>` and `<sc-for>`.
  - `project/canvas.json` lists the boards.
  - Each canvas has a `Specs.dc.html` board with field, endpoint and state rules.
  - Canvas numbering: 0 Foundations, 1 Splash & auth, 2 Home & Settings, 3 Orders, 4 Inventory, 5 Finance, 6 Reports, 7 Administration, 8 Staff, 9 Motion.
- `design/umo-live`: all canvases linked into one prototype. It shows how screens connect: tab bar, quick actions, settings links.
- `design/preview/blobs/<id>`: the images the boards reference as `/_blob/<id>`.
- `design/scripts/`: render a board to PNG to compare with the app.
  - `render_static.js` and `shotc.sh` need Node and Chrome.
  - `shotc.sh <canvasNum> <Board>.dc.html <name> [propsJson]` writes to `design/preview/nav/`.
  - `tall.sh` renders full-length boards.
- `design/m1/`: M1 build design (`DESIGN.md`, with the settled auth decisions), per-screen specs extracted from Canvas 1, and the portal's auth/onboarding API contract (`contract.json`).

## Stack
- Flutter 3.47 / Dart 3.13.
- Dio 5.11 + Riverpod 3.4 with codegen + fpdart.
  - API core in `lib/core/api` (from the owner's `reusabe_api_with_dio` format) plus Umo extensions: refresh-and-replay, Accept-Language, envelopes, `Paged<T>`, `ListParams`, `ListQuery`.
- go_router with `StatefulShellRoute` tabs.
  - Business tabs: Home · Inventory · Finance · Admin · Reports.
  - Staff tabs: Home · Customers · Plans · Apps · Resources.
  - Orders lives inside Inventory.
- Tokens, typography, motion and haptics in `lib/core/theme`, taken from the canvases. Base widgets in `lib/core/widgets`.
- Strings in `lib/core/l10n/arb` (en, fr, rw). fr and rw are drafts for the owner to review. Printed slips stay English.
- API: the portal's contract, through one gateway (`API_BASE_URL`).
  - No X-Business-Id header; switch business with `POST /administration/business/activate/{id}`.
  - Lists return `{data, pagination{pageNumber 1-based, totalElements…}, metadata}`.
  - Some staff lists use a JSON `query` header.
- `.env.dev` / `.env.prod` are gitignored. Create them from `.env.example` (dev API: `https://umopos-api.maneraconnect.com`). The secrets (`DEFAULT_PASSWORD`, `SECRET_KEY`, `IREMBOPAY_PUBLIC_KEY`) are only on the owner's machine. Leave them empty in the cloud.
- After changing providers, run `dart run build_runner build --delete-conflicting-outputs`. After changing ARBs, run `flutter gen-l10n`.
- The dev dependency `analyzer` stays below 14.5 (build_runner 2.16.1). The `excel` package clashes with flutter_native_splash; export Excel another way or decide in M6.

## Product rules (from the owner)
- Show only what the portal shows: no extra totals, fields or screens. Counts come from `size=1` + `totalElements`.
- Money always in full: `RWF 1,284,500`, never 1.28M.
- Names are never truncated.
- Restrained, Apple-like look: neutral surfaces, one blue accent, no glows, no liquid glass, no fully rounded controls.
- The plain BK-style tab bar: the current tab colours only its icon and label.
- Quick actions that create something carry a blue + badge.
- One reusable date picker everywhere: quick tiles plus day/month/year wheels, in range, one-date and year modes.
- Online only: nothing cached for display.

## Working rules (the owner's, applied to every commit and PR)
- Commits use the configured git user only (Snave CYUSA). Never add Co-authored-by or any Claude, Anthropic or AI attribution to commits, PR titles or PR bodies.
- Branches use `feature/`, `fix/`, `chore/`… prefixes, never `claude/`. One branch per milestone: `feature/auth`, `feature/home`, `feature/orders`, `feature/inventory`, `feature/finance`, `feature/reports`, `feature/admin`, `feature/staff`, `feature/polish`.
  - During the autonomous build (owner's call, 29/11), merge each milestone into `main` after it passes review, then cut the next branch from `main`.
- Tests written only to verify a change are temporary: delete them once they pass, and don't commit them.
- Comments only where intent is not obvious; no doc comment on every member.
- UI work follows the Apple HIG and the ui-ux design checklist: 48 pt targets, screen-reader labels, largest text size, Reduce Motion fallbacks.
