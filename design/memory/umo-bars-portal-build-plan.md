---
name: umo-bars-portal-build-plan
description: "Approved 2026-11-29 Flutter build plan for umo-bars-portal — repo, app id, API contract facts, milestones M0–M9, open questions"
metadata:
  node_type: memory
  type: project
  originSessionId: 51f1c50b-d620-4875-ad1f-922ee14c737f
  modified: 2026-11-29T13:40:30.909Z
---

The build plan was approved 2026-11-29. Full text: `/Users/cyusasnave/.claude/plans/parsed-napping-shore.md`.

**Repo and ids**
- Repo: `Umo POS/umo-bars-portal`, a new git repo. The user adds the GitHub remote later.
- App id `rw.umo.bars.portal` (Android and iOS). Dart package `umo_bars_portal`.
- Toolchain: Flutter 3.47.5 / Dart 3.13.4.

**API contract (from the portal; differs from the POS apps)**
- One gateway: dev `https://umopos-api.maneraconnect.com`, prod `https://api.umopos.com`.
- No X-Business-Id header. The business is switched with `POST /administration/business/activate/{id}`.
- Refresh: `POST /auth/user/refresh-token` with the refresh token as Bearer; both tokens rotate.
- Lists:
  - `{data, pagination{pageNumber 1-based, totalElements…}, metadata}`;
  - a JSON `query` header only for `/subscription/plan`, `/subscription/customer`, `/device/application*`, `/process`.
  - `daily-report` fields are snake_case.
- The portal builds exports in the browser. IremboPay is a browser inline.js widget, so the app uses a WebView.
- The POS apps never send Accept-Language (a prefs key mismatch). The new app must send it.

**Milestones**
- M0 foundation
- M1 auth
- M2 home and settings
- M3 orders
- M4 inventory
- M5 finance
- M6 reports
- M7 admin
- M8 staff
- M9 polish

Each milestone is its own feature branch and PR. Ask about the branch first (CLAUDE.md).

**Open questions**
- Receive payment: the portal has no wired endpoint (PayCreditForm is unmounted). Keep it hidden until the backend confirms an endpoint.
- IremboPay vs Apple's in-app purchase rule.
- `SECRET_KEY` and `DEFAULT_PASSWORD` ship in the client (already public in the portal).

**Why:** the canvases are approved; the app must match them ([[umo-bars-portal-decisions]]), using the [[reusable-dio-api-format]] and showing only what the portal shows ([[umo-bars-portal-api-only]]).

**How to apply:** follow the milestone order. Verify each one in the iOS Simulator and an Android emulator against the Live app canvas (https://claude.ai/artifact/SEDeNzV17Z8eaiJjJpsvgj). The user signs in themselves; never type real passwords.

**Progress**
- **2026-11-29, M0 done.** `main` = flutter create (58e7e78). `feature/foundation` = b7ce308, not merged, no remote yet.
- **Verified:** iOS Simulator (iPhone 17) and the Pixel_9a emulator. Five temporary API tests passed and were deleted.

**Notes for later milestones**
- Dev dependency `analyzer` is held below 14.5, because build_runner 2.16.1 breaks on 14.7.
- `excel` is deferred: it clashes with flutter_native_splash's image/archive. Decide in M6.
- Not built yet: DatePickerSheet, PasscodeSheet, FilterSheet, ExportSheet and form fields. Build each with its first user (passcode in M1, date picker in M2).
- Drill-downs keep the tab bar (Canvas 9), which overrides Canvas 4's "cover the tab bar".
- Env files are `.env.dev` / `.env.prod`, gitignored, with values copied from the bars app and the portal `.env`. `.env.example` is committed.
