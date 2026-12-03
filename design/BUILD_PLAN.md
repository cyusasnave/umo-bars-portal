# umo-bars-portal — Flutter build plan

## Context
All mockup canvases (0–9) and the linked Live app were approved on 2026-11-29. The next step is the Flutter phone app that covers the whole umo-pos-bars-portal back office. It must match the canvases screen for screen.

This plan turns the approved design into a buildable order of work. The order is: foundation first, then one module per milestone, in the same sequence as the canvases. It also records the API contract found in the portal and two existing gaps that need decisions before their screens are built.

## Decisions
| Topic | Decision |
|---|---|
| Repo | New git repo at `Umo POS/umo-bars-portal`. The user adds the GitHub remote later. |
| App id | `rw.umo.bars.portal` on Android and iOS; Dart package `umo_bars_portal`. `flutter create` can't produce both, so set `applicationId` and `PRODUCT_BUNDLE_IDENTIFIER` by hand. |
| Toolchain | Flutter 3.47.5 / Dart 3.13.4 (installed). SDK constraint `^3.13.2`, as in the Dio reference. |
| API contract | The portal's: one gateway, base URL from `.env`. Dev is `https://umopos-api.maneraconnect.com`, prod `https://api.umopos.com`. Prefixes are `/auth`, `/administration`, `/access`, `/core`, `/subscription`, `/storage`, `/device`, `/audit`, `/process`. umo-pos-app's `/userManager/*` endpoints are not used. |
| Business context | No `X-Business-Id` header. Like the portal, use `GET /administration/user/configuration` and switch with `POST /administration/business/activate/{id}`, then reload in place. |
| State and API | The `reusabe_api_with_dio` format: Dio 5.11.1, flutter_riverpod 3.4.3, riverpod_annotation 4.0.7, riverpod_generator 4.0.9, build_runner 2.16.1, fpdart 1.2.0, flutter_secure_storage 11.1.0, flutter_dotenv 6.0.1, flutter_lints 6.0.0. Models are written by hand, with no freezed. |
| Navigation | go_router with `StatefulShellRoute.indexedStack`, so each tab keeps its own stack. Business tabs: Home · Inventory · Finance · Admin · Reports. Staff tabs: Home · Customers · Plans · Apps · Resources. |
| Connectivity | Online only. Nothing is cached for display and no drafts are kept on the device. |

## Architecture

### Packages beyond the Dio stack
These are added with `flutter pub add` so they get current stable versions:
- `go_router`, `intl`, `flutter_localizations`
- `shared_preferences` (locale, first-launch flag)
- `material_symbols_icons` (as in the bars app; rounded variant with fill)
- `mobile_scanner ^7.1.3` (as in umo-pos-app)
- `image_picker`, `webview_flutter` (IremboPay)
- `share_plus`, `pdf`, `printing`, `csv`, `excel` (device-built exports and slips, as the portal builds them in the browser)
- `package_info_plus` (App version row), `url_launcher`
- `flutter_native_splash ^2.4.8` and `flutter_launcher_icons` (both dev)

### Folder layout
The layout is feature-first. Each feature keeps the reference repo's file shapes: model, request, repository and provider.
```
lib/
  main.dart                 dotenv.load, ProviderScope(retry: apiRetryPolicy)
  app.dart                  MaterialApp.router, theme, l10n delegates
  core/
    api/                    copied from reusabe_api_with_dio/lib/common/api (client, request, auth, error, config)
      envelope.dart         ApiEnvelope<T> {data, message}
      paged.dart            Paged<T> {data[], pagination{pageNumber 1-based, pageSize, totalPages, totalElements, last}, metadata}
      list_params.dart      query-string lists (page, size, search, startDate/endDate | businessDateFrom/To, repeated keys)
      list_query.dart       JSON `query` header {page,size,sort,filters[{field,operator,value}]}; only for /subscription/plan, /subscription/customer, /device/application*, /process
      interceptors/         refresh_token_interceptor.dart, app_headers_interceptor.dart (Accept-Language), logging (debug only, ENABLE_NETWORK_LOGS)
    exception/              ApiException family from the reference + ConflictException (409, purchase-draft discard)
    session/                token store (access + refresh), JWT claims (sub, id, fullName, authorities, timezone, exp), session controller, expiry sheet trigger
    permissions/            MENU tree (/access/resource/type/MENU) + scopes per route (/access/resource/alias/scopes?alias=), Can(scope) widget
    router/                 routes, both shells, guards (signed out / no business / staff)
    theme/                  tokens.dart (primitives → semantic → component, from Canvas 0), type.dart (Inter), motion.dart (Canvas 9 tokens), haptics.dart
    l10n/                   app_en/fr/rw.arb, fallback delegate, context.l10n
    widgets/                the design system (below)
    utils/                  money (RWF 1,284,500), business day (/core/business-day + JWT timezone), dates
  features/{auth,home,orders,inventory,finance,reports,admin,staff,settings}/
    data/ (models, requests, repository)   application/ (@riverpod notifiers)   presentation/ (screens, widgets)
```

### Reuse, with sources
- **API core:** `~/Desktop/Workspace/Learnings/flutter_projects/reusabe_api_with_dio/lib/common/api/*`, `lib/common/exception/*`, `lib/retry_policy.dart`, and `lib/app_access_token_store.dart` (extended with refresh-token read, save and clear).
  - Fix two flaws in the reference UI pattern:
    - Don't force-cast errors to `ApiException`.
    - Keep data on screen while refreshing, instead of matching `AsyncLoading` first.
- **Refresh and JWT logic:** `umo-pos-bars-app/lib/services/auth_service.dart:48-104` (single in-flight refresh, proactive refresh 60 s before `exp`) and `lib/utils/jwt_helper.dart`. Add the `fullName` and `authorities` claims.
- **Models:** `umo-pos-bars-app/lib/models/user_config.dart` (`UserConfig`, `Business`, `Currency`, all with String ids).
- **Theme primitives:** `umo-pos-bars-app/lib/config/app_theme.dart`. Map them into Canvas 0's semantic tier, which keeps its contrast fixes (placeholder #5E6E84, control border #8190A5).
- **Localisation:** `umo-pos-bars-app/lib/utils/fallback_localizations_delegate.dart` (rw → English Material strings) and `l10n.yaml`.
  - Seed the ARBs from the bars app ARBs (965 keys) and the portal dictionaries `umo-pos-bars-portal/app/dictionaries/{en,fr,rw}.json`.
  - The app **sends** `Accept-Language`. Both POS apps have a bug where it is never sent.
- **Language switcher pattern:** `umo-pos-bars-app/lib/widgets/common/language_switcher.dart` and flags `assets/images/flag-1/2/3`.
- **Assets:** Inter fonts and the logo from umo-pos-bars-app `assets/`.
- **Barcode scanning:** `umo-pos-app/lib/widgets/barcode_scanner.dart` (mobile_scanner setup and camera permissions).
- **Kanda** (`~/Desktop/Workspace/Personal/projects/kanda`):
  - `lib/widgets/pressable.dart` (Pressable/KButton, retimed to 100 ms press and scale 0.97)
  - `lib/widgets/bits.dart` Shake (wrong passcode)
  - `lib/widgets/keypad.dart` key behaviour (the passcode keypad is new; Kanda has none)
  - `lib/screens/splash_screen.dart` and `onboarding/onboarding_screen.dart` structure
  - `flutter_native_splash.yaml` (brandBlue #3751B2 instead of green)
  - Use Canvas 9 durations, not Kanda's longer ones.
- **Portal TypeScript types to mirror:**
  - `types/orders.ts`
  - `types/purchaseDraft.ts`
  - `components/dashboard/dashboard.types.ts` (daily-report fields are snake_case)
  - `api/elements/businessDay.ts`

### Design system (`core/widgets`, built once in M0, each matching Canvas 0)
- **Shell and bars:** TabShell (the BK-style bar), TopBar (Umo mark / back), LargeTitle.
- **Buttons and actions:** Pressable, UmoButton (states from Canvas 0), QuickAction (circle with + badge or count badge).
- **Rows and cards:** HubRow, RecordRow, Card, Chip/QuickChips, SegmentTabs, PeriodButton.
- **Sheets:** SheetScaffold (grabber, detents, keyboard), DatePickerSheet (one widget; range, one-date and year modes; wheels from Canvas 0), PasscodeSheet (+ `POST /auth/passcode/verify/{userId}`), FilterSheet ("Show N" count via `size=1`), ExportSheet.
- **Feedback and view states:** Toast, Skeleton, EmptyState, ErrorState, OfflineState.
- **Fields and figures:** form fields per Canvas 0 Specs (keyboard type, return key, autofill), MoneyText.
- **Motion:** every animation reads `motion.dart` and falls back to a 150 ms fade under Reduce Motion.

### Session, permissions, money flows
- **Sign-in sequence:**
  1. `POST /auth/login` → tokens
  2. `GET /auth/user/logged-in-user`
  3. `GET /administration/user/configuration`
  4. Route by role and business:
     - superAdministrator / supportStaff → staff shell
     - no business and canCreateConfigurations → Complete setup
     - no business otherwise → No business
     - several businesses → business picker
- **Token refresh:**
  - On a 401, a QueuedInterceptor makes one `POST /auth/user/refresh-token` call with the refresh token as Bearer. It saves both tokens and replays the request.
  - If the refresh fails, the passcode/password sheet opens over the current screen, which keeps the user's place.
  - Proactive refresh 60 s before `exp`, plus the Canvas 1 session-expiry sheet.
- **Tabs and gating:** the tab set is fixed at sign-in from MENU READ scopes. The Admin tab needs any `/administration` READ. Actions are hidden, not disabled, without their scope (READ, CREATE, UPDATE, DELETE, EXPORT, VIEW_ACTIVITY_LOGS, LOCK_AND_UNLOCK_ACCOUNTS, ADD/REMOVE_PERMISSION).
- **Destructive actions:** consequence sheet → PasscodeSheet → call → toast.
- **Business switch:** activate, then invalidate the feature providers. There is no app restart.

## Milestones
Each milestone is its own branch and PR (`feature/<name>`). Before each one, per CLAUDE.md:
- ask about the branch;
- bring in the latest `main`;
- write commits without any AI attribution;
- delete temporary tests once they pass.

"Done" for every module milestone: every screen in its canvas runs against the dev API, and matches the canvas in the iOS Simulator and an Android emulator. That means icons, weights, radii, spacing, sheets and detents, keyboards, and the loading, empty, error and offline states.

**M0 — Scaffold and foundation**
- **Project:**
  - `flutter create`, set the ids, `git init` on `main`;
  - `.gitignore` covers `.env*`; `.env.example` holds `API_BASE_URL`, `APP_ENV`, `ENABLE_NETWORK_LOGS`, timeouts, `APPLICATION_CODE`, `DEFAULT_PASSWORD`, `SECRET_KEY`, `IREMBOPAY_PUBLIC_KEY`;
  - `.env.dev` and `.env.prod` are chosen with `--dart-define=ENV`;
  - analysis options.
- **Code:**
  - `core/api` with the extensions, exceptions, retry;
  - session and token store, JWT helper;
  - theme tokens, motion, haptics, fonts and icons;
  - l10n scaffold;
  - router with both shells and placeholder tab roots;
  - the design-system widgets.
- **Branding:** native splash and launcher icons.
- **Temporary API tests:** Paged decodes `/core/voucher/payment` with `metadata`; a 401 is refreshed and replayed; `Accept-Language` is sent.

**M1 — Splash and auth (Canvas 1)**
- **Entry:** splash → welcome → sign in.
- **Default password:** if the password equals `DEFAULT_PASSWORD`, go to OTP → set password → create passcode (`POST /auth/passcode/set/{userId}?secretKey=`).
- **Other screens:**
  - business picker, passcode unlock;
  - forgot password and forgot passcode, each with OTP and reset;
  - sign up → verify (`/auth/register/user`, `/auth/activate-account/{otp}`);
  - unlock account (`/auth/unlock-account/{otp}`);
  - No business, session expiry.
- **Complete setup:**
  - `/process` with the `query` header and `/process/with-step`, which resumes where it stopped;
  - plans from `/subscription/plan`, price from `/plan/{id}/balance`;
  - `POST /administration/onboarding/process` → invoice;
  - a free trial completes directly; a paid plan goes through **IremboPay in a WebView** (inline.js with the public key and invoice, then a JS-channel callback → `PATCH /process/{id}/complete`).

**M2 — Home and Settings (Canvas 2)**
- **Home:**
  - quick actions, of which New purchase and Payment made carry the + badge;
  - the period button;
  - the sales card from `/core/report/daily-report`, with chevrons on Total sales, Paid and Credits that open breakdown sheets;
  - payment-mode rows and server rows;
  - the out-of-stock bell (`/core/report/out-of-stock-alerts`);
  - states: new business, caught up, offline, error.
- **Settings:** business switch, language, change password and passcode (`/auth/user/update-password|passcode`), app version, Lock now, Sign out.

**M3 — Orders (Canvas 3)**
- **Lists:** pushed from Inventory, with Open / Paid / Closed.
  - Open and Paid: `/core/voucher/sales/draft?status=ORDER_PLACED|BILLED&businessDateTo`.
  - Closed: `/core/voucher/sales` with its filters.
- **Detail and edit:** sale detail (`/core/voucher/{id}`), edit sale (`PUT …/sales`), receipt viewer with share and print.
- **Clients:** `/core/client` CRUD.
- **Receive payment:** see the open questions.

**M4 — Inventory (Canvas 4)**
- **Hub and quick actions:** the flat hub, with Orders first; New product, New purchase, New adjustment and Record damage.
- **Products:**
  - list and filters;
  - detail and form (standard, service, combo, plus `availability-for-sale`);
  - opening stock, categories, portion sizes.
- **Purchases:**
  - list and form, with scan-to-add on the purchase form only (it matches `code`); no crate presets;
  - drafts (`/core/purchase-draft`; a refused discard is a 400, a 409 means the draft was already completed);
  - suppliers.
- **Stock adjustments:** stock adjustments and damage / loss / sample (`/core/stock-adjustment/{kind}`, `…/bulk?autoApprove=true`). A cashier's entries are saved as PENDING and shown as the portal shows them: no Pending chip, no Approve or Reject.
- **Supplier returns:** with lookup by voucher number and the return window.

**M5 — Finance (Canvas 5)**
- **Hub:** navigation only, with no Balances tab. Payments made, Payments received, Money transfers and Financial accounts, plus four quick actions with + badges.
- **Vouchers:** payment, receipt and contra through one list, one detail and one form (`/core/voucher/{type}`). No journal vouchers.
  - The lists open on All, as the portal does; the other period presets stay.
  - Receipts the server created for another record (credit sales, supplier-return refunds) keep Edit and Delete; Delete adds a warning line.
- **Slips:** the server's A4 PDF, shown with Share and Print. It stays English.
- **Balance preview:** pickers show balances from `/core/ledger/accounts`, plus "before → after".
- **Accounts:** financial accounts at `/finance/financial-accounts` (`/core/ledger`, ledger groups), with the portal's group and created-date filters.
- **Attachments:** `POST /storage/upload`.

**M6 — Reports (Canvas 6)**
- **Hub:** the portal's Reports sidebar order; each row shows only with READ on its route, as the sidebar does.
- **Inventory report.**
- **Client loans:** `/core/report/accounts-receivable`.
- **Charged loans:** `/core/loan-charge`, charge and revert, both with a passcode.
- **Business loans.**
- **Statements:** balance sheet, income statement, cash flow, trial balance, general ledger (`/core/report/*`), plus transactions with the PDF from `…/export-to-pdf`.
- **Exports:** the transactions export is the server's PDF (downloaded, then shared); every other export is built on the device. Trial balance has none.

**M7 — Administration (Canvas 7)**
- **Admin tab:** shown only when one of the four hub screens is readable (`/administration/business-profile`, `/administration/employees`, `/administration/permissions`, `/administration/activity-logs`).
- **Hub:** the Admin tab hub with the New employee and Edit business quick actions.
- **Business profile:** `/administration/business/active`, PUT; day-end is the business's `cutoffTime`.
- **Employees:**
  - list, form, lock / unlock / delete;
  - business access (`/administration/business/user/{userId}`).
- **Roles:** roles and the permissions tree (`/auth/role`, `/access/resource/role/{id}`); role details are view-only.
- **Permissions:** `/access/resource`, scopes and grants; access changes one scope switch at a time (no tree save).
- **Activity logs:** `/administration/user/activity-logs`, plus per-record `/audit/activity-log/...`.

**M8 — Staff (Canvas 8)**
- **Shell and Home:** the staff shell; staff Home counts via `size=1` + `totalElements`.
  - The Businesses figure shows to super administrators only.
  - Needs attention keeps Overdue invoices, Failed payments and Suspended customers; the Payments figure and Failed payments share one count.
- **Customers:** grouped by `accountId` (`/subscription/customer`, `query` header). List rows, Home sheets and Latest payments lead with the customer code(s); names, contacts and payment methods only on the details screen.
- **Left out (owner, 2/12):** the subscription service's date filters are broken, so everything that needs one is left out: Customers' "Customer since" period and chips, Home's period button and "N new", the in-period payment counts, and the Renewals this week and Trials ending rows and sheets. The bug goes to the backend team in the PR.
- **Plans:** list and form (`/subscription/plan/with-details`).
- **Applications:** list, versions, policies and allowances (`/device/application*`).
- **Resources:** tree, forms, delete and switch policy type. Permission types live under each resource: a "Permission types" row in the resource sheet opens that resource's list with New and Remove (`resources/:id/permission-types`); nothing is added to Administration.

**M9 — Polish and release prep**
- **Accessibility:** largest text size, VoiceOver and TalkBack labels, Reduce Motion and Reduce Transparency.
- **Translations:** complete fr and rw.
- **Release:** app icons, store metadata, and a release build check on both platforms.

## Open questions (reported, not decided here)
1. **Receive payment on unpaid credit sales.**
   - Canvas 3 shows it, but the portal has no wired endpoint: `components/pos/PayCreditForm.tsx` isn't mounted and posts nothing.
   - The backend needs to confirm the endpoint before that action is built. Until then the action stays hidden.
2. **IremboPay inside an iOS app.** Apple may require its own in-app purchase for subscriptions paid in-app. The payment step stays one replaceable WebView screen; check before store release.
3. **Secrets the app has to ship.** `SECRET_KEY` (passcode set) and `DEFAULT_PASSWORD` are already public in the portal bundle. The app follows the contract, and the issue is reported to backend.

## Verification
- **Static checks** on every milestone: `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze` (clean), `flutter test` for the temporary API tests, which are deleted after they pass.
- **Run the app:**
  - iOS Simulator through the simulator tool (attach the panel first, then build and launch);
  - an Android emulator.
  - Point both at the dev API. The user signs in with their own test account in the simulator; I don't type real passwords.
- **Fidelity:** compare each screen side by side with its canvas board in the Live app (https://claude.ai/artifact/SEDeNzV17Z8eaiJjJpsvgj). Check the BK tab bar, + badges, chevrons, full money amounts, untruncated names and the Reduce Motion fallback.
- **Foundation behaviours:**
  - an expired access token → refresh → replay;
  - an expired refresh token → passcode sheet with the user's place kept;
  - a business switch reloads without a restart;
  - changing the language changes `Accept-Language` and the strings.
