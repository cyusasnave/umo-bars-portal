# umo-bars-portal — design direction, mockup plan and API foundation

## Context

Today the bar business runs on two products:
- **umo-pos-bars-app**: the Flutter POS used at the counter.
- **umo-pos-bars-portal**: the Next.js back office, 75 pages.

Owners and managers want the back office on their phones. We will build a new Flutter app, **umo-bars-portal**, from scratch. It will:
- cover every portal feature;
- reuse the umo-pos-app auth flow, restyled;
- get a branded splash and onboarding with the feel of the Kanda app;
- replace the portal's wide tables with phone-native patterns;
- use the user's reusable **Dio + Riverpod** API format instead of the bars app's `http` + provider layer.

This plan has three outputs, in order:
1. **Design direction** (Part A) and the **screen inventory** mapped to every portal route (Part B).
2. **Mockups:** one design-canvas artifact per module, approved one at a time before any code (Part C).
3. **API foundation and build outline** (Part D). The Dio repo is cloned first; app code starts only after all canvases are approved.

### What this revision adds
- **The `ui-ux-design-engineering` skill applied throughout:**
  - three-tier tokens;
  - full state sets for every control and every view;
  - money flows that show the effect before confirming;
  - visible options instead of dropdowns;
  - kinder validation;
  - a copy glossary;
  - dashboards built around questions;
  - honest plan and payment terms;
  - shorter in-app motion;
  - its review checklist as a gate for each canvas.
- **Design improvements:**
  - Home leads with "Needs attention" and shows comparisons with a previous period;
  - quick filter chips on lists;
  - recent picks first in pickers;
  - success screens that name exactly what happened;
  - stock and statement checks.
- **API foundation (Part D):** the `reusabe_api_with_dio` format, cloned into `Learnings/flutter_projects`, plus the Umo-specific extensions it needs (token refresh, headers, envelopes, pagination).

### Decisions already made
| Topic | Decision |
|---|---|
| Devices | Phones first, iOS and Android, portrait. Tablets reuse the phone layout for now. |
| Visual base | Bars app identity (tokens, Inter, Material Symbols Rounded, 16 px cards, slate shadows) laid out with iOS structure |
| Appearance | Light only in v1. Semantic tokens leave room for dark mode later. |
| Mockups | One design canvas per module, approved one at a time |
| Auth | Start from **umo-pos-app**'s auth flow and screens and restyle them with Kanda's onboarding feel, keeping the Umo family look. Wire them to the current `/auth/*` endpoints; the old `/userManager/auth/*` endpoints are outdated. |
| Unlock | 4-digit passcode only |
| Splash | Native logo launch, then a Kanda-style animated hand-off |
| Users | Anyone with portal access. Tabs, rows and buttons follow the portal's permission scopes. |
| Sign-up | Everything the portal does, including IremboPay plan payment. Flag: Apple may require its own in-app purchase for subscriptions paid inside an iOS app, so payment is one replaceable step. Check before release. |
| Staff-only pages | Included, visible to super-admin and support only, designed last |
| Tabs | Home · Orders · Inventory · Finance · Reports. Administration and account open from the avatar. |
| Headlines | Inter in a tight display cut, with tabular figures for amounts |
| API layer | The `reusabe_api_with_dio` format: Dio 5, Riverpod 3 with codegen, fpdart `Either`, sealed `ApiException`s |
| Backend | No API changes. Gaps are reported, not fixed. |
| Connectivity | **Online only.** No offline mode, no cached data shown when there is no connection, no drafts saved on the device. |

---

## Part A — Design direction

### A0. Principles we design by (from both skills)
1. **One job per screen.** Its primary action is reachable with the thumb, in a sticky bottom bar on long screens.
2. **Answer doubts in place.** Exact figures, the effect of an action shown before it happens, smart defaults (business date, last-used account).
3. **One system everywhere.** Same tokens, row anatomy, sheet behaviour and words across all 8 modules, the POS and the portal.
4. **Trust through transparency.** Honest status for money, explicit plan terms, no dark patterns.
5. **Restraint** (the standing rule against an "AI-made" look):
   - neutral surfaces;
   - one accent;
   - real content instead of decorative tiles;
   - chevrons on anything that opens;
   - full money amounts.
6. **Accessible by default.**
   - Contrast ≥ 4.5:1 for text and ≥ 3:1 for UI boundaries.
   - **48 pt touch targets** everywhere, which meets both the iOS 44 pt and Android 48 dp minimums with one layout.
   - Text reflows up to 200% size.
   - Changes are announced to screen readers.
   - Every animation has a Reduce Motion version.

### A1. Identity
- **Brand colours only at brand moments:** splash, welcome and the app icon. These are the logo's `brandBlue #3751B2` and `brandGold #EFBE35`.
- **Inside the app there is one accent,** `primary #2563EB`, shared with the POS and the portal. It is used only for interactive elements and selection.
- **Money:**
  - always shown in full, `RWF 1,284,500`, in tabular figures;
  - the figure is dominant and the `RWF` unit is smaller and in secondary colour;
  - negative amounts get a minus sign and danger colour, never colour alone.

### A2. Tokens in three tiers
**1. Primitives:** the slate scale, the blue scale, and green, amber and red pairs, taken from `umo-pos-bars-app/lib/config/app_theme.dart`.

**2. Semantic tokens:** screens use only these.

| Group | Role | Value |
|---|---|---|
| Surfaces | canvas (page) | #F7F8FA |
| | surface (cards, rows, sheets) | #FFFFFF |
| | surface pressed | #F1F5F9 |
| | surface sunken (fields) | #F8FAFC |
| | scrim | slate900 at 40% |
| Text | primary | #0F172A |
| | secondary | #475569 (7.5:1) |
| | tertiary | #64748B (captions only, 4.8:1) |
| | placeholder | #94A3B8 (hints only) |
| | on-primary | #FFFFFF |
| | link | #2563EB |
| | disabled | #94A3B8 on #F1F5F9 |
| Borders | subtle (hairline) | #E9ECF1 |
| | default | #E2E8F0 |
| | strong | #CBD5E1 |
| | focus | #2563EB, 2 pt |
| Actions | primary / pressed | #2563EB / #1D4ED8 |
| | primary subtle (selection) | #EFF6FF |
| | destructive | #DC2626 |
| Feedback (strong / subtle) | success | #15803D / #F0FDF4 |
| | warning | #B45309 / #FFFBEB |
| | danger | #B91C1C / #FEF2F2 |
| | info | uses primary / primary subtle |
| Brand | brandBlue / brandGold / brandInk | #3751B2 / #EFBE35 / #0F172A. Gold is never used for small text on blue (3.8:1); brandInk on gold is 9.8:1. |

- **Increase Contrast** setting: borders step up to "strong", tints are dropped, and secondary text becomes primary.

**3. Component tokens:** for example `button.primary.bg → action.primary` and `chip.selected.bg → action.primarySubtle`. Canvas 0 documents every component's anatomy against these.

### A3. Typography
Inter **variable**, so the `opsz` axis gives the tight display cut at large sizes. Body is 17 pt on phones.

| Style | Size / leading | Weight |
|---|---|---|
| Display (welcome) | 44/46 | 800, −0.04 em |
| Large title | 34/41 | 700, −0.022 em |
| Title 1 / 2 / 3 | 28/34, 22/28, 20/25 | 700 / 700 / 600 |
| Headline | 17/22 | 600 |
| Body | 17/22 single line, **17/24 for paragraphs** (empty states, help text) | 400 |
| Callout / Subheadline | 16/21, 15/20 | 400 |
| Section header | 13/18, sentence case | 600, secondary |
| Footnote / Caption | 13/18, 12/16, 11/13 | 400–500 |
| Hero amount / Row amount | 34/41 / 17/22 | 700 / 600, tabular |

- Fixed titles stay fixed; changing values live in their own controls ("Payments made" plus a "Today" chip, not "Payments made – Today").
- Everything follows the phone's text-size setting. Each canvas checks key screens at the largest accessibility size.

### A4. Icons, shape, elevation, spacing
- **Icons:** Material Symbols Rounded, weight 400, outline. The selected tab uses the filled variant. 24 pt in bars and rows, 20 pt inline with text. Every icon-only button is labelled for screen readers.
- **Spacing:**
  - scale 4 · 8 · 12 · 16 · 24 · 32 · 48;
  - screen margins 16;
  - space between groups at least twice the space within a group.
- **Radii (concentric):**
  - cards and inset-grouped sections 16; elements inset by 4 inside them 12;
  - fields 12; big auth input 18; buttons 16;
  - chips and avatars full (capsule or circle);
  - sheet top 28.
- **Elevation levels:**

| Level | Used for | Treatment |
|---|---|---|
| Flat | the canvas | — |
| Raised | cards | white + hairline, no shadow |
| Floating | tab bar, sticky bars, menus | slate900 3% blur 2 y1 + 4% blur 24 y8 |
| Modal | sheets, dialogs | floating shadow + scrim |

- **Separation:** whitespace and background shifts first; light hairlines inside grouped lists only. One method per level.

### A5. Navigation structure
- **Floating bottom tab bar:** Home · Orders · Inventory · Finance · Reports.
  - Flutter-drawn and translucent with blur, so it is identical on iOS and Android. It turns opaque when Reduce Transparency is on.
  - Each tab keeps its own stack and scroll position, including when returning from a detail screen.
  - Tapping the active tab scrolls to the top, then pops to the root.
  - The bar is hidden inside full-screen forms.
- **Tab roots:** a collapsing large title. Trailing items:
  - the **avatar**, which opens the Account sheet;
  - the **out-of-stock bell** with a count badge, for users with CREATE on purchases.
- **Account sheet:**
  - name and role;
  - business switcher (only if assigned to several businesses);
  - **Administration**;
  - Language (English, Français, Kinyarwanda);
  - Change password, Change passcode;
  - Lock now, Sign out;
  - staff-only section.
- **Hubs:** the Inventory, Finance and Reports roots are inset-grouped lists. Each row shows a **real figure for the current period**, for example:
  - "Products · 142 · 6 out of stock"
  - "Payments made · Today RWF 86,000"
  - "Client loans · RWF 412,000 owed by 23 clients"
- **Permissions:**
  - The tab set is fixed at sign-in from READ scopes. Tabs are never disabled or toggled while the app is running.
  - Rows and actions without the needed scope are hidden.
  - Scopes come from `GET /access/resource/type/MENU` and `/access/resource/alias/scopes`.
- **Back:** iOS edge-swipe back and Android predictive back. The back button carries the previous screen's title.

### A6. Portal tables → phone patterns
Each list gets a **column-priority map**, recorded in the canvas Specs page:
- **P1** goes on the row's first line and trailing edge.
- **P2** goes on the second line.
- **P3** is shown only in the detail screen.

1. **Record row**
   - Line 1: identifier (Headline).
   - Line 2: meta, as in "No. 1043 · Jean · 21:14" (Subheadline, secondary).
   - Trailing: amount, right-aligned in one column across rows so amounts can be compared, with a status chip under it and a chevron.
   - Same anatomy and order in every list.
2. **Day-grouped lists**
   - Sticky business-day headers ("Tonight", "Thu 27 Nov") with the day total.
   - Infinite scroll with prefetch.
   - Footer: "124 orders · RWF 3,420,000".
   - When new items arrive during auto-refresh, a "3 new orders" pill appears; the list never jumps.
3. **Summary card:** the portal's `metadata` totals shown as at most 3 figures; more become a label/value list.
4. **Quick filter chips** for 7 or fewer options, shown openly. Examples:
   - Products: All · Low stock · Out of stock · Not for sale · No opening stock
   - Activity: Created · Updated · Deleted
   - Charged loans: Active · Reverted
   - Longer option sets go in the Filter sheet.
5. **Expandable rows** for nested data: order items, purchase items, a loan holder's open sales, a server's category split.
6. **Matrix data** (dashboard figures by server or by payment method × category): one row per server or method with its total; expanding shows category lines and a thin proportion bar. No sideways-scrolling tables.
7. **Financial statements**
   - Accordion: category → group → sub-category → ledger, indented, with right-aligned tabular amounts and "Expand all".
   - **A check chip pinned at the top:** "Balanced · Assets = Liabilities + Equity" or "Net profit RWF …".
   - Trial balance has a sticky Debit/Credit header and a totals footer.
   - General ledger: ledger list → transactions with a running balance.
8. **Detail screen**
   - Top summary: hero amount, status chip, key meta.
   - Then inset-grouped label/value sections; line items as "qty × price = total".
   - Attachment thumbnails open a full-screen viewer; long-press a voucher number to copy it.
   - Actions in a bottom toolbar plus a "…" menu. Destructive actions come last, in red, away from frequent ones.
9. **Search**
   - Pull down to reveal; live results 300 ms after typing stops.
   - Recent searches, shown first and clearable.
   - The query stays visible on a no-results screen.
10. **Filter sheet**
    - All filters on one scrolling sheet.
    - The apply button shows the **live count**, "Show 24 orders" (from a `size=1` request that reads `totalElements`).
    - Applied filters show as removable chips with "Clear all".
11. **No dead ends:** zero results say why and offer the fix, such as "Clear 2 filters" or "Try This month".
12. **Export:** a sheet to pick the format (PDF, Excel, CSV) and fields, then the system share sheet. Slips open in a viewer with Share and Print.

### A7. States for every control and every view
- **Controls:** default, pressed (scale 0.97 + haptic), focus (2 pt ring), selected (fill + check, not colour alone), disabled (readable; tapping explains what's missing), loading (spinner inside, same size, repeat presses blocked), error (icon + message under the field), read-only (legible and selectable).
- **Views:**

| State | Behaviour |
|---|---|
| Loading | Skeleton with the same dimensions as the content |
| First-use empty | Explains what will appear, plus one action |
| No-results empty | Keeps the query, offers a fix |
| All caught up | e.g. "No open tabs from earlier nights" |
| Error | What happened, "your data is safe", Retry; entered input is kept |
| No connection | "No internet connection" with Retry. No cached data is shown. Actions that need the network say so instead of failing silently. |
| Partial | Failed sections retry in place |
| Success | Specific: "Received RWF 9,500 from Aline", with the next step |

- **Edge content each canvas tests:**
  - names 3× longer than usual, and clients with one name only;
  - 0, 1 and thousands of items, with correct plurals in en, fr and rw;
  - zero and negative amounts;
  - missing logos and photos, which fall back to initials;
  - an expired session in the middle of a flow, which keeps the user's progress.

### A8. Native mobile interactions (premium feel)
**Draggable bottom sheets** are the main secondary surface. Each has a grabber, swipe-down and scrim tap to dismiss, and inner lists that hand the drag over to the sheet at the top. Sheets ride above the keyboard, only one is open at a time, and focus moves in on open and returns on close.

| Sheet | Detents |
|---|---|
| Filters (sticky "Show N results") | medium → large |
| Period / date range (presets + calendar) | medium |
| Pickers: account, ledger, supplier, product, client, employee | large, search focused |
| Order preview from a list (drag up for the full detail) | medium → large |
| Passcode confirm (keypad, shake + error haptic) | fixed |
| Account; business switcher; export | medium |
| Session expiry (countdown + "Stay signed in") | fixed |

- **Pickers show recent picks first:** last-used accounts, suppliers and products, then all. Account rows show balances. Client and employee rows show initials and a masked phone, "078•••4521". Inline "+ New" appears where the user has permission.
- **Forms:**
  - Short forms open as large-detent sheets: client, supplier, ledger, role, return window.
  - Long forms open full-screen: vouchers, purchases, products, business setup.
  - Cancel and Save sit in the nav bar.
  - With unsaved changes, dismissing asks first in an action sheet: Discard changes / Keep editing.
  - While the form is open, what was typed survives a failed save, a lost connection or a session expiry (kept in memory, never saved on the device).

**Keyboard**
- Open: the first field is focused automatically, unless the form starts with a choice.
- Move: Next / Done return keys chain the fields. On iOS number pads, an accessory bar adds ↑ ↓ and **Done**.
- Close: when a list is dragged, on a tap outside, on submit, when leaving the screen, and when a picker opens.
- The focused field always scrolls clear of the keyboard, and the sticky total and CTA move up with it.

| Field | Keyboard | Autofill / format |
|---|---|---|
| Phone | phone pad | local format "0788 123 456" (usernames are stored as typed, so the 10 digits are sent as typed), telephoneNumber |
| Password | secure text + show/hide | password / newPassword; never prefilled; paste allowed |
| OTP (6) | number pad | oneTimeCode (iOS) and SMS User Consent (Android); paste fills every box; submits on the 6th digit |
| Amount (RWF) | number pad, no decimals | live thousands separators, "RWF" prefix |
| Quantity | number pad | − / + stepper, plus presets where they help (e.g. crate of 12 or 24 on purchase lines) |
| Unit price / cost | decimal pad only for currencies with decimals | |
| Email | email keyboard | lowercase, no autocorrect |
| Names | text | word capitals; givenName / familyName / organizationName. First and last name side by side. |
| TIN, MoMo code | number pad | |
| Address | text | streetAddress |
| Narration, notes, reason | multiline | counter where limited (reason ≤ 255) |
| Search | search key | clear button, recents |
| Day-end time | hour wheel in a sheet | |
| Dates | date picker | voucher dates default to the business date |

**Forms follow these rules**
- Labels are visible above fields, never placeholder-only.
- Mark "Optional" on the few optional fields.
- One column.
- Validate when a field is left or on submit, not on every keystroke. Live *guidance* is fine and encouraged ("Enter 4 more digits").
- Errors say how to fix the problem and never clear what was typed.

**Gestures and feedback**
- Pull-to-refresh, with an "Updated just now" line.
- Swipe actions on rows:
  - trailing: Delete (red, passcode), Edit;
  - leading: Receive payment, Preview slip.
  - Each swipe action is also in the long-press menu and the detail screen.
  - Orders segments don't swipe sideways, so they never clash with row swipes.
- Long-press context menu with a preview; actions the user can't use are left out, not dimmed.
- Haptics: selection ticks on segments, chips and steppers; light impact on primary buttons; success, warning or error on outcomes. Never the only signal.
- Toasts above the tab bar for completed actions, announced to screen readers. Alerts only for decisions.
- Camera and files:
  - barcode/QR scanning in product pickers, using `mobile_scanner` from umo-pos-app;
  - attachments from the camera, Photos or Files, compressed under 2 MB;
  - the Excel import uses the file picker.
- System share and print for labels, slips and exports.
- Status bar: light on brand blue, dark elsewhere.

### A9. Money flows (receive payment, vouchers, transfers, charge loans, purchases)
- **The amount is the hero** on its screen, with presets where real ones exist: "Full balance RWF 9,500" on receive payment.
- **The source account is always visible** and easy to switch.
- **The effect is shown before confirming:** "Cash · RWF 120,000 → RWF 95,000 after this transfer", using balances from `/core/ledger/accounts`.
- **The button carries the outcome and the figure:** "Receive RWF 9,500", "Save payment · RWF 86,000", "Transfer RWF 200,000", "Charge RWF 31,500 to Jean".
- **Irreversible actions** (save voucher, delete, charge, revert) go through a summary sheet that names the consequence, then the passcode. Example: "Delete purchase P-0042? Stock for 3 products goes down by 36 units." Reversible edits inside a form, such as removing a line or clearing filters, get **Undo** instead.
- **Honest outcome:** pending, done or failed, saying what happens next ("Not saved: nothing was recorded. Try again"). The receipt or slip has Share.

### A10. Home: built around questions, not data sources
- **Header:** "Tonight" (business day, since bars run past midnight), with a period chip that opens the period sheet.
- **"How is tonight going?"**
  - hero Total sales, with a comparison against the same business day last week ("+12% vs last Fri"), from a second `daily-report` call for the earlier period;
  - Paid, Credits and Credit payments as rows that open breakdown sheets;
  - payment-method split as one proportion bar with labelled rows.
- **"What needs attention?"** Only items that exist are shown; with none, it reads "All caught up". Sources, all existing endpoints:

| Item | Endpoint |
|---|---|
| Open tabs from earlier nights | drafts `ORDER_PLACED` with `businessDateTo` |
| Purchases pending from the app | `purchase-draft?status=PENDING&size=1` |
| Products out of stock | `out-of-stock-alerts` |
| Unpaid credit | `accounts-receivable` metadata |

- **"Who sold what?"** By server / By method, using the matrix pattern.
- **New business with no sales yet:** explains what will appear and links to "Add your products".

### A11. Copy and glossary (Canvas 0 holds the list)
- **Sentence case.** Buttons are a verb plus an object. No "OK" or "Submit".
- **Dialogs** name the action and its consequence.
- **Errors** don't blame the user and give the next step.
- **One term per concept**, aligned with the bars app ARB terms (`umo-pos-bars-app/lib/l10n/app_en.arb`) so all three products use the same words. Canvas 0 settles Tab vs Order vs Bill vs Sale, Credit vs Loan, and Account vs Payment mode.
- **Tone:** light in onboarding, calm and exact for money and security.
- **Translations:** fr and rw strings get 40% expansion room. They come from the portal dictionaries and bars ARBs.

### A12. Motion
- **Curves:** ease `Cubic(0.2, 0.8, 0.2, 1)` from Kanda for entering, ease-in for leaving. The spring `Cubic(0.2, 1.35, 0.4, 1)` is for the splash and welcome only.
- **In-app timing is shorter than Kanda's:** the skill's ranges suit an app that is opened many times a day.

| Motion | Duration |
|---|---|
| Press feedback | 100 ms |
| Small changes (chips, expand) | 150–200 ms |
| Push | 300 ms |
| Sheet in / out | 350 / 250 ms |
| Onboarding step slide (32 pt + fade) | 380 ms |
| Splash | 900 ms |

- **Motion only explains change:** expand/collapse, insert/remove, sheet detents, the large title collapsing on scroll.
- **Reduce Motion** turns movement into fades.

### A13. Splash and onboarding (Kanda feel in Umo colours)
- **Native launch** with `flutter_native_splash`, as Kanda does: brandBlue with the white "UM" and gold sun mark; an Android 12 icon variant.
- **Flutter splash:**
  - the mark springs in (scale 0.5→1, slight rotation, fade over the first third, 0.9 s) and the gold sun rises behind "UM";
  - hand-off at about 1.1 s, or when the session check finishes (capped);
  - Reduce Motion: fade only;
  - then first launch → Welcome, saved session → Passcode, otherwise → Sign in.
- **Welcome** (from Kanda's `onboarding_screen.dart`):
  - brand blue, Umo wordmark top-left, language text button top-right (globe + "English" + chevron);
  - a few navy circles with gold content (sun mark, "RWF", a receipt glyph) dropping in with the spring;
  - white 44 pt headline and a short body;
  - gold 56 pt **"Get started"** button with navy text, plus a white text button "I have an account".
- **Flows ask one question per screen:**
  - a step indicator ("Step 2 of 4") with completed steps ticked;
  - title 28–30 pt with a subline;
  - Kanda's large input card (60 pt, radius 18, 2 pt accent border when focused);
  - a live **guidance** line ("Enter 4 more digits" → "Looks right");
  - errors on submit;
  - a sticky 56 pt CTA that is enabled only when the step is valid;
  - terms links on the first account step.
- **Complete setup resumes where it stopped** (the portal's process API already supports this).
- **Plans:**
  - **selection cards** with the same attribute order on each; a "Recommended" tag only if true;
  - **Free trial:** a timeline of what happens and when, using only real dates;
  - **Paid plan:** price, frequency and quantity in full, then **"Pay RWF 30,000 with IremboPay"**, with an honest pending, paid or failed result;
  - nothing paid is preselected.
- **Passcode keypad** (Kanda round keys): 4 dots, shake and error haptic on a wrong code, "Forgot passcode?", "Use password instead".

---

## Part B — Screen inventory, mapped to every portal route

Canvas 0 holds this as a checklist, ticked as each canvas is approved.

**1 · Splash & auth**
- Base: umo-pos-app `lib/screens/auth/*`.
- Routes covered: `/`, `/auth/signin`, `/auth/signup`, `/auth/verify-account`, `/auth/create-passcode`, `/auth/forgot`, `/auth/reset-password`, `/auth/set-account-password`, `/auth/unlock-account`, `/auth/forgot-passcode`, `/auth/reset-passcode`, `/complete-setup`, `/no-business`. `/auth/change-password` moves to the Account sheet.
- Screens:
  - Launch, splash, welcome.
  - Sign in. A default password leads to OTP → set password → create passcode.
  - Business picker.
  - Passcode unlock.
  - Forgot password → OTP → reset.
  - Forgot passcode → OTP → reset passcode.
  - Sign up (name → phone → password) → verify → create passcode.
  - Complete setup: business details in 2–3 steps, with a logo from the camera or Photos → plan → trial or IremboPay payment → done.
  - No business; unlock account (OTP); session expiry.

**2 · Home** (`/dashboard`)
- Everything in A10.
- Breakdown sheets.
- Out-of-stock sheet, where "Purchase" opens a prefilled purchase.
- Account sheet.

**3 · Orders** (`/orders` Open · Paid · Closed, `/orders/details/[id]`, `/orders/edit/[id]`, `/orders/clients`)
- A segmented control plus period chips.
- **Open:** tab name / No. · server / total, with an "Earlier day" chip; items expand inline.
- **Paid:** amount handed over, payment-mode chips, Declared status; detail shows the breakdown.
- **Closed:** Credit, Split and Returned chips; a filter sheet with category, server, payment mode, credit, credit status and product.
- **Detail screen:** receive payment (A9), edit sale (full-screen), receipt viewer, delete, activity.
- **Clients:** list and form; the staff Customers view.

**4 · Inventory**
- **Products:**
  - list with stock chips and quick filters; detail;
  - new/edit: type as **selection cards** (Stock item / Made to order / Promotion, each with a one-line hint), then pricing structure as selection cards (Fixed / Variable / Portion), plus promotion items;
  - opening stock; for sale toggle; Excel import; units; print labels (pick or scan, layout, system print).
- **Purchases:**
  - list and "Pending from app" (Complete / Discard);
  - new/edit with scan-to-add, crate presets, the "update unit cost" choice showing old → new cost, attachments, and a "Save purchase · RWF …" total bar;
  - detail, GRN slip;
  - suppliers.
- **Stock counts / Damages / Thefts or losses / Samples or gifts:** one shared list plus bulk-entry pattern. The stock count shows system qty → counted qty → change for each line.
- **Supplier returns:** list, detail, new return (look up the purchase → tick items → quantities → payment mode if needed), return window.

**5 · Finance** (`/finance/*`, `/transaction/journal`)
- Payments received, Payments made (particulars editor with a running total), Money transfers, Journal: one voucher list, one detail and form variants that follow A9.
- Financial accounts: grouped list, form sheet, a ledger-group help sheet.

**6 · Reports** (`/reports/*`)
- Hub groups: Sales & stock, Loans, Financial statements, Business overview (unlinked on the portal, linked here).
- Sales; Inventory report.
- Client loans → Charged loans → Charge to employee (pick, tick, summary, passcode, skipped-loans result) → Revert (reason + passcode).
- Business loans.
- Balance sheet, Income statement, Cash flow, Trial balance, General ledger → transactions; each with Export.

**7 · Administration**
- Business profile: view, edit, add business; day-end time wheel; credit category.
- Employees: list, form, manage businesses, lock/unlock, delete.
- Roles: list and form, permissions tree.
- Permissions: resource → grant to a role or user → scope toggles.
- Activity logs: timeline with quick filters; per-record activity sheet.
- Change password and passcode.

**8 · Staff only:** Plans (list, detail, form with features, tiers and add-ons); Applications (list, form, version policy and allowance); Resources / UI elements; Customers.

**Portal bugs not to copy** (listed on Canvas 0; backend items are reported only):
- edit screens preselect ledgers by name;
- the balance-sheet total is parsed from formatted strings;
- the year list goes back to 1570;
- Business overview is unlinked;
- trial balance has no export;
- "Charge to employee" is gated on READ;
- `EditSalesForm` goes to `/sales`, which does not exist;
- sign-up's minimum length message says 4 but the check is 8;
- reset password doesn't check the confirmation;
- there is no way to cancel a plan (needed for honest subscription terms).

---

## Part C — Mockup artifact process

### C1. Set-up
- Use `Artifact` quickstart with `intent: "design"` for each canvas: a design canvas with a connected, clickable prototype.
- Canvas 0 defines the tokens from Part A. Every later canvas uses them exactly, with the Inter variable font and Material Symbols Rounded weight 400, drawn the way Flutter renders them.
- **Frames:**
  - iPhone 16 (393×852), the main frame;
  - iPhone SE (375×667), stress check;
  - Android (412×915), showing predictive back and keyboard differences;
  - largest accessibility text size for 1–2 key screens.
- **Real data:** a Kigali bar, Rwandan names, tab nicknames, Primus, Mützig, Skol, Fanta, brochettes, business-day dates, full RWF amounts. English copy.
- **Pages in each canvas:**
  1. **Prototype**: sheets shown at their detents, the keyboard up where a field is focused.
  2. **Screens**: grid.
  3. **States**: everything in A7.
  4. **Specs**: priority maps; keyboard, return key and autofill per field; sheet detents; the portal route and API endpoint each screen replaces.
- Load the `dataviz` skill before drawing any chart or proportion bar (Home, Reports).

### C2. Canvas order
| # | Canvas | Must show |
|---|---|---|
| 0 | **Foundations** | three-tier tokens; type; spacing; every control in every state; record row; day header; summary card; quick chips; expandable row; statement accordion; tab bar; nav bar; sheet anatomy per detent; passcode sheet; money-flow summary sheet; toasts; view states; motion spec; glossary and copy rules; the coverage checklist |
| 1 | **Splash & auth** | everything in B1, including the splash storyboard, keyboard-up states, OTP autofill, wrong-passcode shake, session expiry, plan cards, and IremboPay pending, paid and failed |
| 2 | **Home & account** | A10 in every state (today, custom range, new business, all caught up, no connection), breakdown sheets, account sheet |
| 3 | **Orders** | B3 |
| 4 | **Inventory** | B4 |
| 5 | **Finance** | B5 with the A9 money flows |
| 6 | **Reports** | B6, including export and expanded and collapsed statements |
| 7 | **Administration** | B7 |
| 8 | **Staff only** | B8 |

### C3. Review gate for every canvas
1. **Self-review before publishing.** Report the top failures with fixes, polish items, and what works. Use:
   - the `ui-ux-design-engineering` design-review checklist (sections A–G);
   - the `apple-hig` review checklist;
   - house rules: full amounts, nothing that reads as "AI cards", restraint.
2. Publish, then share the link with the decisions the canvas makes.
3. The user comments on the canvas, and each round is applied. Decisions go into the Specs page and into memory.
4. On approval, tick its routes on Canvas 0 and start the next canvas. Only one canvas is in review at a time.
5. Later app changes are mirrored back into the canvas so the two stay identical.

---

## Part D — API foundation and build outline

### D1. First step after this plan is approved
Clone the reference repo (its `.env` is in git; it stays local and never goes into the new app):

```bash
git clone https://github.com/cyusasnave/reusabe_api_with_dio.git ~/Desktop/Workspace/Learnings/flutter_projects/reusabe_api_with_dio
```

Then save memories, linked from MEMORY.md:
- **umo-bars-portal decisions:** the table at the top of this plan.
- **Kanda as the onboarding and splash reference:** `~/Desktop/Workspace/Personal/projects/kanda`.
- **The reusable Dio format is the API standard for new Flutter apps:** the repo path, and that it replaces the bars app's `http` + provider pattern.

### D2. The Dio format to adopt (from `reusabe_api_with_dio`)
The stack is `dio`, `flutter_riverpod` + `riverpod_annotation` + `riverpod_generator`, `fpdart`, `flutter_secure_storage` and `flutter_dotenv`.

**Shared layer**
- `lib/common/api/`:
  - `ApiClient<E>`: `execute()` returns `Either<E, Response<T>>`; `download()`.
  - `ApiConfig` and `Environment`, read from `.env`.
  - `NetworkRequest` → `ApiRequest<T>` (with a `decoder`), `MultipartRequest<T>`, `FileDownloadRequest`.
  - `AccessTokenStore` / `AccessTokenProvider` and `AuthorizationInterceptor`, driven by `requiresAuthentication` request metadata.
  - `ExceptionMapper<E>`.
- `lib/common/exception/`: a sealed `ApiException` (network, timeout, 400/401/403/404/422/5xx, cancelled) and `ApiExceptionMapper`, which reads the `message` property. The Umo backend's `{data, message}` matches this.
- `retry_policy.dart`: the ProviderScope retry, with exponential backoff only for network and timeout errors, at most 2 retries.

**Per feature, following the `users` example**
- `model/` with `fromJson`.
- `requests/`: one `ApiRequest` subclass per endpoint.
- `repository/`: `execute` → `match`, which throws the `ApiException` on failure or returns the data.
- A repository provider.
- An `@riverpod` AsyncNotifier that cancels its `CancelToken` on dispose and refreshes with `invalidateSelf`.
- UI switches over `AsyncLoading`, `AsyncError` and `AsyncData`, using the A7 states instead of a bare spinner and text.

### D3. Umo-specific extensions (the demo doesn't cover these)
- **Token pair:**
  - `AccessTokenStore` gains refresh-token read/write/clear, kept in secure storage like `AppAccessTokenStore`.
  - A **`RefreshTokenInterceptor`** (`QueuedInterceptor`):
    - on a 401 it makes a single refresh call to `/auth/user/refresh-token?rotateRefreshToken=true`, with the refresh token as Bearer;
    - saves both new tokens and replays the original request;
    - if the refresh fails, it emits "session expired", which opens the passcode or password screen and keeps the user's place.
  - Proactive refresh 60 s before the JWT `exp`, reusing the bars app's `utils/jwt_helper.dart` logic.
- **`AppHeadersInterceptor`:** `Accept-Language` from the locale provider, and `X-Business-Id` from the active business.
- **Envelopes:**
  - `ApiEnvelope<T>` decoder for `{data, message}`;
  - `Paged<T>` for `{data, pagination{pageNumber, pageSize, totalPages, totalElements, first, last}, metadata}`;
  - a `PagedRequest` base (page, size, search, filters, `startDate`/`endDate`) and a reusable **paged AsyncNotifier** for infinite scroll, load-more, refresh and the filter count.
- **Exceptions:** add `ConflictException` for 409, which the purchase-draft "already completed" case needs.
- **Uploads and downloads:** `MultipartRequest` for `/storage/upload`; `FileDownloadRequest` for the server-side PDF export and slips, which are then handed to the share sheet.
- **Logs:** Dio `LogInterceptor` only when `ENABLE_NETWORK_LOGS=true`, and only in debug builds.
- **Environments:** `.env.dev` / `.env.prod` chosen with `--dart-define=ENV`, using the demo's key names (`API_BASE_URL`, timeouts) plus `APPLICATION_CODE`.
- **Security note** (reported, not changed): the portal and POS bundle `DEFAULT_PASSWORD` and `SECRET_KEY` client-side, and create-passcode sends `secretKey`. That is a backend contract the app must follow for now.
- **State management:** Riverpod with codegen everywhere. Provider and ChangeNotifier are not carried over from the bars app. Each module's notifiers keep the user's selection (tab, period, filters) for the session.

### D4. Build outline (detailed in its own plan once the canvases are approved)
- **New repo** `umo-bars-portal` beside the others.
  - Use the Dio repo's SDK and package versions: Dart `^3.13`, Dio 5.11, Riverpod 3.4.
  - It needs its own package name and bundle ID, because the existing apps share `rw.umo.pos`.
  - Before starting, ask about branches, per the git rules.
- **Reuse:**
  - from **umo-pos-app**: the auth flow and screen structure, `language_switcher.dart`, `mobile_scanner`;
  - from **umo-pos-bars-app**: `config/app_theme.dart` tokens (converted to the three tiers), `utils/l10n_helper.dart`, `utils/fallback_localizations_delegate.dart` (rw fallback), `utils/jwt_helper.dart`, `models/user_config.dart`, brand assets and flags;
  - from **Kanda**: `config/motion.dart` (durations adjusted per A12), the `Pressable`/`KButton` press behaviour, the keypad, the splash and onboarding structure, and the `flutter_native_splash` setup.
- **Build order:** API foundation (D2 + D3) and app shell → auth → Home → Orders → Inventory → Finance → Reports → Admin → Staff.
- Each module is checked in the iOS Simulator and an Android emulator against its canvas before moving on.

---

## Verification
- **Coverage:** every portal route in Part B is ticked on Canvas 0 by an approved canvas.
- **Design gate:** each canvas passes C3, meaning both skills' review checklists plus the house rules, before the user sees it. Its Specs page lists the keyboard, return key and autofill for every field, the detents for every sheet, and the states for every view.
- **API foundation:** once code starts, check it against the dev API:
  - the token refresh replays a request that got a 401;
  - an expired refresh token leads to the passcode screen with the user's place kept;
  - `Accept-Language` and `X-Business-Id` are sent;
  - `Paged<T>` decodes a portal list (e.g. `/core/voucher/payment`) with its `metadata`.
  These are temporary tests, deleted once they pass.
- **Fidelity:** every screen is compared in the simulator and emulator against its canvas: icons, weights, radii, spacing, detents, keyboard type and keyboard dismissal.
- **Sign-off:** the user approves each canvas, and all canvases before any Flutter UI code is written.
