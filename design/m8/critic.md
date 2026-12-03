# M8 critic: Staff (Canvas 8)

This compares the eight M8 extracts with the sources they were built from:
- the extracts: `canvas-home.json`, `canvas-customers.json`, `canvas-plans.json`, `canvas-apps.json`, `canvas-resources.json`, `contract-subscription.json`, `contract-device.json`, `reuse.json`;
- the boards in `umo-canvas8/project` with `staff.css` and `Specs.dc.html`, Canvas 0, Canvas 9, and the Live app's `staff` folder;
- the owner's decisions (the "Staff … own app shell" paragraph of 29/11 wins over the Canvas 8 paragraph's "Entry = Settings › Umo staff"), `umo-bars-portal-api-only.md`, BUILD_PLAN M8;
- the portal (`e6a6044`), umo-pos-administration (`e2f724e`);
- the three backends read-only on GitHub with `gh api` (not on disk): **MANERA-CONNECT/subscription-service main `3c553d1`** (2026-10-09), device-manager `e72ca7b`, authorization-service `4184946`;
- the app at `d629f22` (M0–M4).

The extracts for Home, Customers, Plans and `contract-subscription.json` say the subscription service "is not on disk" and mark its lists, fields and statuses UNVERIFIED. It is on GitHub, and `contract-device.json` already read the other two services the same way. This review read it. Section A replaces their guesses with what the code says. `ss:` paths are relative to `src/main/kotlin/com/maneraconnect/subscription/`.

Spot checks made for this review:
- subscription-service:
  - `application.yml`: context path `/subscription`; Jackson `non_null`, UTC, ISO dates (`write-dates-as-timestamps: false`).
  - Controllers: `@RequestMapping("/subscription")`, `/invoice`, `/payment`, `/customer`, `/plan`, `lookup`, so the lists are `GET /subscription/subscription`, `/subscription/invoice`, `/subscription/payment`. Every list takes the JSON `query` header.
  - `common/utils/list/SpecificationBuilder.kt`:
    - filters OR only when there are 2+ and **all values are identical**, otherwise AND (line 231);
    - IN takes **one entry with a comma-separated value** (101);
    - a relation field with a non-UUID value falls back to `.name` or `.code` (44-53, 70-77);
    - date conversion only handles `java.util.Date` (339). `Instant`/`LocalDate` values stay strings (see 12).
  - DTOs: `CustomerResponse`, `SubscriptionResponse`, `InvoiceResponse`, `PaymentResponse`, `CustomerPaymentMethodResponse`, `CustomerContactResponse`, `PlanResponse`, `PlanFeatureResponse`.
  - `CustomerService.getAll`: `includeDetails = false`, so the list has **no contacts and no payment methods** (131-135). `getById` includes them.
  - `PlanService.updateWithDetails`: child rows without ids are deleted and re-inserted (207-283). Null `statusId`/`currencyId` leave the plan's values unchanged (167-177). `delete` is a soft delete.
  - V1 migration seeds (lines 514-585): see 8.
  - No scheduler or job in the repo.
- Boards:
  - `Main.dc.html` renderVals arrays A, F, SB (Active, Trial, Past due, Cancelled, Expired), NC, PY and lists().
  - `Specs.dc.html`: "Who sees what", "Portal behaviours not copied" ("edit forms keep lookup ids"), "Open questions" (status names, Reset cache).
- App:
  - `list_query.dart`: IN expands to one entry per value (no current callers). `sort` is left out when `sortField` is null. `filters: []` is always sent.
  - `permissions_providers.dart`: `permissionsOwnerOf(userId, businessId?)`. Route scopes **already load for staff without a business**: `canvas-home`, `canvas-plans` and `reuse` say otherwise.
  - `app_router.dart`: `_staffTabs` uses `Symbols.group_rounded`. `_pushed`/`_fullScreen` exist. `sessionRedirect(staff)` allows `/settings`.
  - `settings_screen.dart` shows a Business group when `activeBusiness` is set.
  - `lib/core/l10n/arb/fragments/` doesn't exist yet (M4 merged and removed it). `design/scripts/merge_fragments.py` is present.

Board PNG rendering is broken on this Mac. Everything was read from markup, `staff.css` and renderVals.

Each point gives the gap and a recommendation. Points marked **Owner** need the owner (questions at the end). Everything else is settled by the sources: the latest statement wins, then show-only-what-the-portal-shows, then the backend code.

## A. Where the extracts are wrong or disagree (backend code settles it)

1. **Subscription, invoice and payment lists exist.** They are `GET /subscription/subscription`, `/subscription/invoice` and `/subscription/payment`, with the query header and `{data, pagination}`. Drop every "UNVERIFIED path" flag and every "flag-gated Home" fallback (`contract-subscription` openQuestions 1, gotchas 1).
   - Real response fields:
     - **Subscription:** id, subscriptionNumber, customerId, planId, statusId, statusName, startDate, endDate?, nextBillingDate?, billingCycleId, totalAmount, currencyCode, autoRenew, quantity. There is **no plan name, no billing-cycle name and no trial end date** (the entity's `trialEndDate` isn't in the DTO).
     - **Invoice:** id, invoiceNumber, customerId, subscriptionId, invoiceDate, dueDate, statusId, statusName, subtotal, totalAmount, amountPaid, amountDue, currencyCode, invoicePdfUrl, createdOn.
     - **Payment:** id, paymentNumber, customerId, invoiceId, paymentDate (Instant), amount, **currencyId and currencyName (no code)**, **paymentMethodId only (no method name)**, paymentStatusId, paymentStatusName, failedReason, notes, refundAmount, and more.
   - Fixes:
     - Plan names: a `planId → name` map from one unfiltered `GET /subscription/plan` (size 200).
     - Cycle names: a `billingCycleId → name` map from `/subscription/lookup/billing-cycles`.
     - Payment currency code: the `currencyId → code` map from `/subscription/lookup/currencies` (lookup rows are full entities: id, code, name, symbol, isDefault, isActive).
     - Payment method label: only from the customer's `paymentMethods` (`GET /subscription/customer/{id}`). See 2.

2. **The customer list returns no contacts and no payment methods.** `includeDetails = false`, and `non_null` drops the keys. `canvas-customers`, `canvas-home` and `reuse` build every owner name, initials, the trial "payment method saved" line and the payment "method" from the list. They can't.
   - Names need one `GET /subscription/customer/{id}` per record (20 a page on Customers, one per distinct customer in each Home sheet).
   - Payments, invoices and subscriptions carry only `customerId`. Even the customer CODE needs one batched call: `GET /subscription/customer` with `{field:'id', operator:'IN', value:'id1,id2,…'}`.
   - **Owner** (question 1). Recommendation, portal parity: list rows and Home sheets lead with the customer code(s), as the portal's staff table does. Names, contacts and payment methods appear on the details screen, which calls `GET /customer/{id}` for each of the owner's records anyway. Leave the payment method off the Home rows.

3. **Real customer fields** (`ss: customer/dto/CustomerResponse.kt`):
   - `currency` is a code string, `accountStatus` a name string, `accountId` a string, `creditLimit` nullable. Plus `accountMetadata` (JSON, don't show) and `createdOn` (ISO UTC).
   - Contacts: {id, customerId, name, email?, phone?, position?, isPrimary}.
   - Payment methods: {id, paymentMethodType (name: 'Mobile Money' | 'Debit / Credit Card' | 'Bank Transfer'), nickname?, isDefault, isActive, isVerified, verifiedOn?, cardHolderName?, cardLastFour?, cardBrand?, cardExpiryMonth?, cardExpiryYear?, bankName?, bankCode?, bankAccountNumber?, bankAccountName?, mobileMoneyProvider?, mobileMoneyNumber?, paymentGatewayToken?}.
   - Numbers come **unmasked**. The app masks them, showing the last 4 only ('078•••0120' from mobileMoneyNumber, '•••• 4242 · expires 08/2028'). It never shows `paymentGatewayToken`.
   - Bank transfer is a third type the canvas doesn't draw (see 30).

4. **How filters combine.** Both services OR filters only when every value is the same, and AND them otherwise. Consequences the extracts missed:
   - **Customers search + any filter or period breaks.** Five same-value CONTAINS filters OR together. Add Account status (different value) and everything ANDs, so a term must match all five fields and nothing comes back. The portal has the same bug.
     - Recommendation: with no other filter, send the five fields as the portal does. With a status, currency or period applied, send the search on `customerCode` only.
     - No copy change: the placeholder stays "Search customers".
   - **A single-day range ORs.** `createdOn ≥ 2026-11-29` and `≤ 2026-11-29` have equal values, so they OR and match everything. That breaks Today, Yesterday and any one-day custom range on Home, Customers and the Payments figure.
     - Recommendation: send ranges as `GREATER_THAN_OR_EQUAL from` + `LESS_THAN to+1 day` (values always differ, and the end day is fully included).
     - Add `FilterOperator.below('LESS_THAN')`. It also answers `canvas-customers` OQ7 and `contract-subscription` gotcha 4.
   - **Plans search (name + planType) works.** It's the same value, and `planType` falls back to `planType.name`. This closes `canvas-plans` OQ2 and `contract-subscription` gotcha "may be rejected".
   - **Allowance search:** `contract-device` is right. It's one field, `versionExpr`, ANDed with `application`.

5. **IN is one comma-separated entry in subscription-service too.**
   - `contract-device` says subscription-service takes one entry per value, and `canvas-customers` says to "send one IN entry per id via inList". Both are wrong: several IN entries with different values AND together and return nothing.
   - Recommendation: change `ListQuery` to emit ONE entry, `value: values.join(',')`, for every service. It has no callers today, so nothing breaks.

6. **Filter field names** (entity paths; an unknown field is silently ignored):
   - status: `status` on subscription/invoice, `paymentStatus` on payment, `accountStatus.name` on customer. The name fallback makes `status` with 'ACTIVE' work; prefer explicit `status.name` / `paymentStatus.name`.
   - Per customer: **`customer.id`** (EQUALS one id, IN for several). Not `customerId` (ignored, so every customer's rows come back) and not `customer` (the subscription builder has no id shortcut).
   - Dates: `nextBillingDate`, `trialEndDate` (entity field, filterable though not returned), `endDate`, `dueDate`, `invoiceDate` (LocalDate); `paymentDate`, `createdOn` (Instant). See 12 before relying on any of them.
   - Sorts must be entity attributes: `createdOn`, `paymentDate`, `dueDate`, `nextBillingDate`, `trialEndDate`, `id`.

7. **Plans: edit can't keep lookup ids.**
   - `PlanResponse` has names only (planType, billingCycle, status, currency code). Specs' "edit forms keep lookup ids" is impossible, so match names as the portal does (`canvas-plans` OQ1, G6).
   - On PUT, a null `statusId` or `currencyId` leaves the stored value as it is, so an unmatched Status chip clears nothing.
   - On create, the server defaults a null currency to RWF and a null status to its default.

8. **Lookup values** (seeds, V1 lines 514-585). The canvas values are samples. Render lookup names, formatted (`'SEMI_ANNUAL'` → 'Semi annual'), and colour by the values below, case-insensitively. Unknown values get muted.

   | Lookup | Values | Notes |
   |---|---|---|
   | Subscription status | TRIAL, ACTIVE, PAUSED, CANCELLED, EXPIRED, PENDING, SUSPENDED | **No "Past due".** |
   | Plan status | ACTIVE, INACTIVE, ARCHIVED | **No "Draft".** ARCHIVED is muted, INACTIVE amber (Specs). |
   | Billing cycle | MONTHLY, QUARTERLY, SEMI_ANNUAL, ANNUAL, WEEKLY, BI_ANNUAL, CUSTOM | Canvas "Yearly" is ANNUAL. |
   | Plan type | FREE, BASIC, STANDARD, PREMIUM, ENTERPRISE, CUSTOM | |
   | Plan feature type | Boolean, Numeric, Text, Quota (name + code) | Canvas showed Limit/Included/Text. |
   | Currency | RWF, USD, EUR, GBP | |
   | Customer account status | ACTIVE, INACTIVE, SUSPENDED, CLOSED | |
   | Invoice status | DRAFT, PENDING, SENT, PAID, OVERDUE, CANCELLED, REFUNDED, PARTIALLY_PAID | |
   | Payment status | PENDING, PROCESSING, COMPLETED, FAILED, REFUNDED, CANCELLED, PARTIALLY_REFUNDED | |
   | Payment method type | Mobile Money, Debit / Credit Card, Bank Transfer | |

   Chip tones:
   - success: ACTIVE, PAID, COMPLETED;
   - info: TRIAL;
   - danger: OVERDUE, FAILED;
   - caution: PENDING, PROCESSING, SENT, PARTIALLY_PAID, PAUSED, SUSPENDED, INACTIVE;
   - muted: the rest.

   The Needs attention mapping is fixed by these values: overdue = invoice OVERDUE; failed = payment FAILED; suspended = account SUSPENDED; trial = subscription TRIAL; active = ACTIVE. This closes the Specs open question.

9. **Plans: send child ids on update** (deviation from the portal).
   - The portal's id-less PUT deletes every feature, tier and add-on (orphanRemoval) and re-inserts them. `subscription_add_on.add_on_id` has an FK to `plan_add_on` (V1:312), so once any subscription uses an add-on, every plan edit fails with a 500.
   - The server matches rows by `id` (`PlanService.kt:207-283`). Send each existing row's id; new rows have none.

10. **`canvas-apps` and `canvas-resources` data notes are superseded by `contract-device`.**
    - Version filter: `application`, not `applicationId`.
    - Allowance search: `versionExpr`.
    - JSON key `mandatory`.
    - Date-times: strict `yyyy-MM-dd HH:mm:ss` wall clock in the JWT zone.
    - PUT replaces the whole record, so leaving out `effectiveTo`/`notes`/`reason` clears them. This closes `canvas-apps` gap 5.
    - Devices: `data` is a plain array; there's no `content`.
    - Users have no `fullName`.
    - Platforms are 6, with LINUX.
    - Policy types: ids 'role'/'user', names 'Role policy'/'User policy'. The label is the name, sentence case, so the canvas's 'Role based' is a sample.
    - Resources: omit `size` to get the whole tree. Date added needs both startDate and endDate. Search flattens matches to roots.
    - Resource delete does NOT cascade (see 26).

    Builders follow `contract-device` wherever the two disagree.

11. **The Customers gate.** `canvas-home` says "staff flag only" (Specs); `contract-subscription` says staff AND READ on `/orders/clients` (the portal's page gate) and EXPORT for Export. Default to portal parity: staff && READ `/orders/clients`, and Export only with EXPORT. Customer-opening elements on Home follow the same gate: the Customers chevron, See all, Open Customers and the New customers rows.

## B. Canvas vs what the API and portal return

12. **Date filters probably fail on this service.**
    - `convertValue` turns a value into `java.util.Date` only. Every date field here is `Instant` or `LocalDate`, so the string is handed to Hibernate 7 as a comparison value of the wrong type. Expect a `QueryArgumentException` → 500, or at best no filtering.
    - It hits the Customers "Customer since" filter (the portal sends the same, so it is probably broken there too), Home's "N new", Payments in the period, Failed payments, Renewals and Trials ending.
    - Recommendation: `core-plumbing`'s temporary API test checks `createdOn GREATER_THAN_OR_EQUAL '2026-11-01'` on `/subscription/customer` and `nextBillingDate` on `/subscription/subscription` before any screen relies on dates.
    - **Owner** (question 2) decides the fallback if they fail.

13. **Owner names everywhere** (Customers rows, New customers, every Home sheet title, Latest payments). See 2. **Owner** question 1.

14. **The Businesses figure.**
    - `GET /administration/business` returns every business only to superAdministrator. supportStaff get their own assignments, usually 0, so "63 · On Umo" would be false for them.
    - **Owner** (question 3). Recommendation: show it to superAdministrator only; the grid then has three tiles for support staff (Customers, Subscriptions, Payments).

15. **Customers counts are records, rows are owners.**
    - The Home figure and `totalElements` count records, which is what the portal's table shows, so keep "Customers" with the record count (parity).
    - The list's end count counts owner rows (all pages are loaded by then).
    - Filter sheet button: "Show customers" without a number, and off ("No customers match") at 0 (`canvas-customers` resolution). No owner question.

16. **Trials ending.**
    - Filter `status.name = TRIAL` with `trialEndDate` in [T, T+6].
    - The response has no trial end date, so rows show no "ends {date}". The sheet sub already reads '{T} – {T+6}'.
    - Row meta: '{plan} · {subscriptionNumber}'. The "Add a payment method to keep it" note needs the customer's paymentMethods: leave it out under question 1's recommendation.

17. **No "Past due" status.**
    - The Subscriptions rows come from the 7 real statuses, in lookup order. Show every status, including 0, as Specs say ("One row per status … with its count").
    - Drop the customer-details line "Payment failed {date}" (`canvas-customers` OQ4): there is no such status and no such field.
    - A SUSPENDED subscription reads 'Next billing {date}' when it has one, else nothing.

18. **Subscription detail line.**
    - Use '{customerCode} · {quantity} business(es) · {currency} {totalAmount} · {Cycle}'. Don't invent "every month" from enum names.
    - Line 3:
      - Active: 'Next billing {date} · Auto-renew on|off';
      - Trial: 'Next billing {date}' when present;
      - Cancelled or Expired: 'Ended {endDate}' when present.

19. **Customer details sections** (subscriptions, invoices, payments, payment methods) aren't in the portal, which has no details screen.
    - The owner approved Canvas 8 after the stricter api-only note (both 29/11, Canvas 8 later) and named subscriptions and payments in the staff-shell paragraph. Keep them; every field now exists (1, 3).
    - Invoices and payments per record: `customer.id IN 'id1,id2'`, sorted `invoiceDate` / `paymentDate` DESC, size 3.

20. **Payment amounts.** Show '{code} {amount}', with the code from the currency lookup by `currencyId`. Fall back to `currencyName`, then to the amount alone, never a guessed code.

21. **Overdue invoices** use the API's OVERDUE status only. The service has no scheduler, so the status changes only when something else sets it, and the count may stay 0. Don't derive it from `dueDate < today` (a derived figure, which also depends on 12).

22. **Soft-deleted customers.** `Customer` has `@SQLDelete` but no `@SQLRestriction`, so deleted customers stay in lists and counts, as on the portal. An `isDeleted = false` filter would AND-break search (4). Keep parity and report it to the backend.

23. **Owner businesses.** `/administration/business/user/{accountId}` includes soft-deleted businesses: drop `deleted == true`. A 404 means 'No businesses'.
    - One call per owner, at most 4 at a time, cached for the tab's life and refetched on pull to refresh. Accepted (the owner chose accountId grouping with this endpoint).

24. **Customer export.**
    - Use the shared export sheet unchanged: PDF, Excel, CSV. CSV is in the portal; HTML was dropped app-wide in M4.
    - Canvas 8 drew two formats. One sheet app-wide wins, so don't add a formats parameter.
    - Page with the same ListQuery (100 a page) and group as the list. Under question 1's recommendation, the Name column is the owner's codes.

25. **Plans display.**
    - Hide Max users, Max storage and Ordering when 0 or null. Trial shows 'No trial' at 0.
    - Hide empty sections (portal).
    - Money in the plan's currency.
    - Decimals: `basePrice` is BigDecimal and the portal accepts decimals. MoneyField allows 2 decimals when the chosen currency isn't RWF (EUR/GBP/USD plans exist). RWF stays whole.

26. **Resource delete** leaves children as top-level roots and keeps the alias reserved.
    - The ResDelete passcode copy must not say children are deleted. Use: 'Its {n} child resources move to the top level.'
    - Delete stays allowed (portal parity).

27. **Application delete** fails with an FK 500 once the app has any policy, allowance or synced device. Keep Delete (portal parity) and map the 500 to 'This application has versions or devices and can’t be deleted.'

28. **Resource names in fr/rw.** `GET /access/resource` translates names, and an edit would write the translation over the English base name.
    - Send `Accept-Language: en` on the Resources tree and on every resource read used for prefill. Staff see base names; edits are safe.
    - Decided here (data safety); not an owner question.

29. **Raw SQL 500s** (duplicate code, platform, scope name, alias, over-long strings) map to short copy through one `staffErrorText(message)` helper. Otherwise show 'Something went wrong. Try again.' and never SQL text.

## C. Contradictions between boards, Live app, decisions and BUILD_PLAN

30. **Entry points.** The Canvas 8 paragraph says Settings › Umo staff. It is superseded the same day by the staff shell; the code already has no Umo staff rows. Nothing to do.

31. **Tab bar on drill-downs.**
    - Plan details, customer details and Versions boards draw overlays covering the tab bar. Canvas 9 and the owner (1/12) say drill-downs keep it.
    - Keep it, Apps or Plans or Customers selected. Plan form, version forms and Switch policy type are full-screen (`_fullScreen`) and cover it.
    - The app form, the resource and child forms, and New permission type are sheets, as drawn.

32. **Customer details from Home.**
    - `canvas-home` opens it in the Customers branch; `canvas-customers` infers a Home-branch copy.
    - Precedent (Home's Open tabs opens Orders inside Inventory) and the Live links (rows → staff/Customers boards) pick the Customers branch: `context.go(Routes.staffCustomer(accountId))`.
    - The Customers tab is selected and back returns to the Customers list. No Home-branch route.

33. **Period preset order.**
    - Home draws All time last; Customers and Resources draw it first.
    - Keep each as drawn: `PeriodPreset.lists` for Home (default This month), a new `PeriodPreset.staffLists` (All time first) for Customers and Resources (default All time).
    - T = the device date for all staff periods (staff have no business day).

34. **Filter sheet "Clear all".** Canvas 8 puts it in the footer, beside Show; the shared sheet has it in the header. Canvas 8 is later, so add a footer variant (additive flag) to `showFilterSheet`.

35. **The version date sheet.** Tiles set the date without closing, the CTA is always visible, and there's a 'No end date' tile. That differs from the shared picker's tile-applies-and-closes. Build it as `showDateTimePickerSheet` (new, beside the range/single modes) so the existing picker stays unchanged.

36. **Customers tab icon.** The board uses Material `groups`; the app uses `Symbols.group_rounded`. Change it to `Symbols.groups_rounded`.

37. **Subscriptions-by-status rows.** The prototype sends Trial → trials, Past due → overdue, and the rest → renewals (placeholder links). Each row opens one generic list sheet for its status: title '{Status} subscriptions', sub '{n}', rows as renewals (plan, number, next billing or end date, auto-renew).

38. **Staff Settings.**
    - Hide the Business group in `SessionStage.staff`: nothing in the staff shell uses the active business. A switch would silently narrow `/administration/user` for support staff (allowance picker, policy switch subjects).
    - Back from Settings goes to `Routes.staffHome` when the stage is staff.

39. **Staff section titles.** The boards' `.h2` is 22/28 700, against business Home's 26/32 600. The boards win: add `UmoType.staffSectionTitle`.

40. **The figure grid at the largest text size.** `canvas-home` keeps two columns; the existing `FigureGrid` drops to one. Keep `FigureGrid` (one column at accessibility sizes, as on business Home): values must never be cut.

41. **Permission types.**
    - Decisions put them on Canvas 7's role-permissions screen, which staff can't reach (no Admin tab; the Live app only links back to admin/PermSubject).
    - M7 is in another worktree, and M8 must not depend on it.
    - **Owner** (question 4).

## D. States the canvas doesn't draw

42. **Home:**
    - first-load skeleton in the real shapes;
    - offline card;
    - partial failure: a section keeps its header and shows InlineRetry; a failed count hides its row, never shows 0;
    - refresh dims to 70%;
    - support-staff grid with three tiles (question 3);
    - every status count at 0, where rows still show.
    - The HomeError card shows only when all four figure counts fail.

43. **Customers:**
    - first-load skeleton;
    - "no customers at all": the no-results card without the link;
    - offline;
    - business-count skeleton and a 'Businesses unavailable' line on failure;
    - Bank transfer payment-method row: 'Bank Transfer · {bankName}', '•••• {last 4 of account}';
    - a details section that fails on its own (inline retry in that card).
    - Details use `GET /customer/{id}` for each of the owner's records, plus `accountId EQUALS` to find them when opened cold.

44. **Plans:**
    - list skeleton;
    - "No plans yet" (+ New plan with CREATE);
    - details loading, error and 404 ('This plan no longer exists.', pop, remove the row);
    - save failure as an InlineNotice above the sticky bar (M4 convention);
    - form loading (skeleton chips, button disabled, never half-filled);
    - a lookup with no items.

45. **Apps:**
    - Versions empty for policy (VerEmpty draws allowance only);
    - deep link with no seed name: refetch by id;
    - an allowance whose device or user isn't found: raw id;
    - an application with no links: Links card hidden;
    - the FK delete refusal (27).

46. **Resources:**
    - empty tree;
    - search with flattened results (render as returned, no invented parents);
    - grandchildren: indent +16 pt per level inside the top-level block, as `canvas-resources` inferred;
    - Switch policy type with no roles or users returned (inline 'Nothing to assign.' and the button still works, sending `permissions: []`).

47. **Every passcode flow:**
    - wrong passcode (shake, error haptic);
    - server refusal under the dots;
    - offline 'No internet connection. Nothing was {deleted|changed}.';
    - 404 treated as gone.
    - One `runWithPasscode` helper (reuse promote).

## E. Staff gating (superAdministrator vs supportStaff)

48. **The stage.**
    - `SessionStage.staff` comes from `superAdministrator || supportStaff`, already resolved before any business check. The two roles differ only in what the APIs return (14, 38), not in tabs.
    - Tabs come from route scopes, which already load without a business (`permissionsOwnerOf(userId, null)`). The extracts' "routeScopesProvider must answer for staff" needs no work.

49. **StaffGates** (new block in `gates.dart`; hidden, never dimmed; fail closed while loading):
    - Home: the staff flag.
    - customers = (`/orders/clients`, READ); customersExport = EXPORT.
    - plans, planCreate, planUpdate, planDelete on `/administration/plans-billing/plans`.
    - apps, appCreate, appUpdate, appDelete on `/administration/system-settings/applications`. Version create, edit and delete use the same gates; Activate/Deactivate need UPDATE (the portal checks nothing; every extract recommends it).
    - resources = READ && `MANAGE_UI_ELEMENTS` on `/administration/permissions` (add `Scope.manageUiElements`). resourceCreate (New and Add child) = CREATE; resourceUpdate (Edit and Switch policy type) = UPDATE; resourceDelete = DELETE.
    - permTypeAdd = `ADD_PERMISSION`; permTypeRemove = `REMOVE_PERMISSION`, offered only on scopes that carry `resource`.

50. **Tab set and redirects.**
    - A tab without its gate is left out. Home is always there; Customers, Plans, Apps and Resources appear when their scopes load.
    - `staffRedirect` after `sessionRedirect`:
      - a hidden tab's routes → `/staff/home`;
      - `new` routes without CREATE → their list;
      - `edit` routes without UPDATE → the details;
      - Switch policy type without UPDATE → Resources.

51. **No server-side checks.** Neither dm, authz nor subscription-service check scopes (no security dependency). These client gates are the only protection, so never show an action and rely on a 403.

## F. Forms, segments and saving

52. **Plan form, segmented control with error dots.**
    - `UmoSegmentedControl` gains an additive `errorSegments` (7 pt #B91C1C dot 5 pt after the label, read as '{label}, has errors') and a `compact` flag (14 pt, for four parts).
    - Dots show only after the first Save. Save validates all four parts and switches to the first part that fails, then reveals the field (`FormErrors.failIn`).
    - At accessibility text sizes the four segments become a 2×2 grid of the same buttons, keeping the dots. Never truncate 'Add-ons 2'.
    - Feature order on add: count + 1 (portal).
    - Body rules: `setupFee`, `trialPeriodDays`, `ordering` empty → 0; `maxUsers`/`maxStorageGb` empty → omitted; `statusId` omitted when none (7); child ids sent (9).

53. **Version dates.**
    - Compose 'yyyy-MM-dd HH:mm:00' from the picked wall clock and show received values without zone conversion. 'No end date' omits `effectiveTo`, which a PUT then clears.
    - Hours 00–23; minutes in 5-minute steps; an off-step stored value is kept until the wheel moves. Future allowed (years to the current year + 4).
    - No check that the end is after the start (neither portal nor server has one).

54. **Application links.**
    - One link per platform: a platform used in one row isn't offered in the others (server unique; the portal gets a 500).
    - Remove is hidden on the last row. Board regex and copy ('Enter a link that starts with https://').

55. **Permission type name.**
    - Use the board's normalisation (upper case, every non-A–Z0–9 run → '_', edge '_' trimmed) with the 'Saved as …' preview. Max 45 after normalising.
    - Refuse a name already present on that resource. The canvas is later than the portal's spaces-only rule, and the server stores whatever is sent.

56. **After a save:**
    - toast above the tab bar on the screen underneath;
    - full-screen forms close to their opener (`context.push` everywhere, M4 rule);
    - lists reload page 1 keeping the search;
    - resource writes also invalidate `menuTreeProvider` and route scopes.

## G. Risky technical points

57. **The JSON `query` header.** Fix `ListQuery` in `core-plumbing`:
    - always send `sort`;
    - drop `filters` when empty;
    - send every value as a string;
    - comma-joined IN (5);
    - `LESS_THAN` operator and a `dateRange(field, from, to)` helper producing `≥ from` / `< to+1` (4);
    - `search(term, fields)`;
    - value equality for provider keys;
    - escape every char > 0x7E as `\uXXXX` inside the JSON before setting the header. Dart header values aren't UTF-8 safe, and 'Nyamirambo é' must not fail.

    One shared `QueryCountRequest(path, ListQuery)` for size=1 counts.

58. **Staff scope instead of a business.** `PagedController`, `LiveCountsNotifier`, `_lookup` and `businessDateProvider` are keyed to `activeBusinessIdProvider`, which is null for most staff, so nothing would load.
    - Add `staffScopeProvider` (user id when the stage is staff), and an overridable `watchScope()` hook on `PagedController` and `LiveCounts`. The default keeps today's behaviour, so M5–M7 call sites compile unchanged.
    - Staff sheets don't close on a business switch.

59. **Size=1 counts on Home.** About 20 calls on load:
    - figures: 7;
    - attention: 4;
    - status lookup + 7 counts;
    - new customers 1 + business calls;
    - latest payments 1 + the customer-code IN call;
    - plans, cycles and currencies maps 3.

    Rules:
    - Run them through one LiveCounts-style notifier keyed to the staff scope + period, at most 6 in flight.
    - Cancel together on refresh or period change, and drop stale answers.
    - A failed count hides its row, never shows 0.
    - Renewals and trials use a fixed window from the device date; the Payments-figure failures and the Failed payments row share one count.

60. **Grouping customers by accountId across pages.**
    - Keep it in the feature, not in core: `CustomersController` holds the raw record pages, sorted createdOn DESC (portal), and exposes `OwnerRow`s in order of first appearance.
    - A record on a later page joins its owner's row; the row grows and never moves.
    - Infinite scroll triggers on records. The end count is owner rows.
    - One shared `groupCustomers()` in staff-shared, used by Home's New customers (fetch 20 records, keep the first 3 owners).
    - Details always reload every record of the owner (`accountId EQUALS`, all pages), so a filtered row and the details can differ (accepted).

61. **The resource tree.**
    - One unpaged `GET /access/resource` (no size).
    - Roots and children sorted by ordering, nulls last. Expand state per top-level node; a separate 48 pt disclosure button with `expanded` semantics.
    - The count line counts every node shown.
    - Edit sends the tree parent as `parentId`, or the resource becomes a root.

62. **The largest text size:**
    - every name, code, plan, resource and application name wraps;
    - amounts drop under labels;
    - chips drop under the name (RecordRow);
    - the Max users / Max storage grid becomes one column;
    - segments become 2×2 (52);
    - wheels keep a 48 pt row height.

    Reduce Motion: fades for push, rise and sheets; no rise on tab switch; no tree slide; no passcode shake.

63. **Dates from the services.**
    - Subscription-service DTO instants are ISO UTC: show the local date.
    - LocalDates ('yyyy-MM-dd') as is.
    - dm and authz send 'yyyy-MM-dd HH:mm:ss' wall clock: never convert.
    - The year shows only when not the current year (device year).

64. **Temporary API tests** (`core-plumbing`, deleted after they pass; dev API, the owner's test account):
    - customers list without contacts;
    - single-day OR (4);
    - date filters (12);
    - `customer.id IN 'a,b'`;
    - `status.name` filters on the three lists;
    - `/administration/business` for superAdministrator vs supportStaff;
    - `/access/resource` without size;
    - `/administration/user` with no active business.

    Record the outcome in DESIGN.md before the feature units start.

## H. Parallel build hygiene

65. **Shared files.** M5–M7 edit `app_router.dart`, `placeholder_screens.dart`, `gates.dart`, the ARBs and core widgets in parallel.
    - M8 edits to the router go in the staff branch block only.
    - Gates go in a new `StaffGates` block.
    - Every core widget change is additive (optional params, new files).
    - Remove only the five staff `PlaceholderTabRoot` uses; leave `PlaceholderTabRoot` itself for M5–M7.

66. **Strings.**
    - `core-plumbing` adds every M8 ARB key up front with the `staff` prefix: en verbatim from the boards and the extracts' copy plus this critic's new copy (2, 15, 16, 17, 26, 27, 29, 43–47), fr and rw drafts, ICU plurals.
    - Other units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`.
    - `integration-review` merges them with `design/scripts/merge_fragments.py`, then runs gen-l10n.

67. **Code generation.** Only `core-plumbing` runs `build_runner` and gen-l10n. Every other unit writes Riverpod providers by hand, with no `@riverpod`.

68. **Shared data.** Every request and model for subscription-service, device-manager, authz and the admin calls, plus `groupCustomers`, the formatters and the staff lookups, live in `lib/features/staff/shared/**`, owned by `core-plumbing`. Feature units import them and never each other's files.

## Questions for the owner

1. **Customer names in lists.** The API's customer list carries no contacts, so a name needs one extra call per customer record (20 per page on Customers, one per customer in each Home sheet and Latest payments). The payment method on Home rows needs the same call.
   - Options:
     - lead list rows and Home sheets with the customer code(s), as the portal's staff table does, and show names, contacts and payment methods on the customer details screen (recommended);
     - fetch every record's details to show names everywhere, as drawn.

2. **If the subscription API can't filter by date.** The service's date filters look broken (the portal's "Customer since" filter sends the same request). The first API test decides; this is what to do if it fails.
   - Options:
     - drop what needs a date filter: the Customers "Customer since" button, Home's period button with "N new", "In this period" and the failed count, and the Renewals and Trials rows. Report the bug to the backend (recommended);
     - keep them by paging through date-sorted lists and counting on the phone. That breaks the "counts from size=1" rule and gets slow as data grows.

3. **The Businesses figure for support staff.** The API returns all businesses only to super administrators. Support staff get just the businesses assigned to them, usually none.
   - Options:
     - show the figure to super administrators only (recommended);
     - show support staff their assigned count, labelled "Assigned to you".

4. **Where staff manage permission types.** They are drawn on the Administration role-permissions screen, which the staff tabs can't reach.
   - Options:
     - a "Permission types" row in the Resource details sheet that opens that resource's "Only on {resource}" list, with New and Remove (recommended);
     - only on the Administration screen, for staff who also have the Admin tabs;
     - leave permission types out of the app; they stay on the portal.
