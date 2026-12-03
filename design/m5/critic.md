# M5 critic: Finance (Canvas 5)

This compares the five M5 extracts with the sources they were built from:
- the extracts: `canvas-vouchers.json`, `canvas-voucher-form.json`, `canvas-accounts.json`, `contract.json`, `reuse.json`;
- the boards in `umo-canvas5/project` (Main, Vouchers, VoucherForm, Accounts, the dc-import wrappers, Specs) and `fin.css`;
- the Live app (`umo-live/project/finance`);
- the owner's decisions (the 29/11 navigation bullets win over the Canvas 5 paragraph), `umo-bars-portal-api-only.md`, BUILD_PLAN M5, and M4's `DESIGN.md` and `critic.md`;
- the portal (`origin/main` e6a6044) and umo-pos-service (`origin/main` a31d158);
- the app on `feature/finance` (= `main` d629f22, M0–M4 merged).

Spot checks made for this review:
- Boards:
  - `Main.dc.html` renderVals: 4 rows in the portal menu's order (Payments made, Payments received, Money transfers, Financial accounts), no notes. The 4 quick actions carry `.qplus` and link NewMade, VoucherForm, NewTransfer and AccNew. The Live copy differs only in the tab-bar hrefs and the logo blob.
  - `Vouchers.dc.html` props: variants `live | filtered | noResults | empty | loading` only. `period: 'month'` is the default.
  - `Accounts.dc.html` props: variants `live | filtered | duplicate` only. No loading, empty or no-results board. The delete sheet is neutral: "Enter your 4-digit passcode to confirm."
  - `VoucherForm.dc.html` renderVals: `delta = amt − s.old` moves whichever account is picked (lines 211–216). Save is blocked on the phone when the checked account is short (line 303). The balance line `.pb` is `white-space: nowrap`.
  - `Specs.dc.html`: "This month is the default", "Amounts must be whole numbers above 0", "the four money groups for payment modes and transfers", "Export needs EXPORT", and the one open question (credit-sale payments).
- Service:
  - `VoucherService.validateBalance` (2206–2252) checks the CREDIT side only:
    - the payment's Payment mode and the transfer's From;
    - for a RECEIPT the source is the Payment from ledger, which comes from `/core/ledger/list` (NOT_ACCOUNT_GROUP + BOTH) and is never validated.
  - On update, the saved amount is added back only when the saved source account is the new source account.
  - The message uses `DecimalFormat("#,##0")` and has no final full stop.
  - `getTotalAmountFromRequest` (1191): a payment's total is the sum of its particulars.
  - `requireNoLoanChargeInForce` (708–712) gives a 409 "…belongs to a loan charged to an employee. Revert the charge first." It runs on delete (834) **and** on update (1281).
  - `delete` (832–862) cascades only from a CREDIT_SALES voucher to its receipts. Deleting a receipt never restores the sale's `unpaidAmount`.
  - `recordCreditSalePayment` (633–660):
    - it writes "Payment for credit sale {no}" and sets `client` and `referenceId`;
    - split payments at the till go through it too (1518, 1543);
    - `updateVoucherRequest` resets `client` from the request (receipts carry none), so an edit drops the client.
  - `updateVoucherRequest` (2086): other-income receipts keep their category's party name on edit.
  - `LedgerGroupRepository:48`: `/core/ledger-group/account` returns ACCOUNT_GROUP **and BOTH**, so 6 groups.
  - `LedgerRepository:88–95`: `/accounts` returns ACCOUNT_GROUP + BOTH and `/list` returns NOT_ACCOUNT_GROUP + BOTH, neither with inventory groups. `/accounts` computes a balance for each ledger.
  - `VoucherResponse` has no ledger or account ids.
- Portal:
  - `payments-made/page.tsx`: `daybookTime` starts at `"all"`. Filters: Payment for and Payment mode (selects), plus a "Start and end date" range. Row Preview is ungated, Edit is `update`, Delete is `delete`.
  - `data-table.tsx:321`: the per-row Activity column is gated by `view_activity_logs`.
  - `data-table-toolbar.tsx:328`: Export is shown when `enableExport && !isEmpty`, with **no scope check**.
  - `financial-accounts/page.tsx`: columns Code, Name, Group. Filters: ledger group and **date**. Edit (`update`) and Delete (`delete`) are separate row actions.
  - `AddPaymentTransactionForm.tsx`:
    - `ledgerGroupUrl` is `/core/ledger-group/non-account` for Payment for and `/core/ledger-group/account` for Payment mode (548, 558);
    - the + buttons use `permissionRoute="/finance/financial-accounts"` (635, 702);
    - attachments have `maxSize: 2000000` (285);
    - "Current balance" shows under Payment mode (655).
- App:
  - `app_router.dart:883–893`: the Finance branch is a `PlaceholderTabRoot` plus `_fullScreenPlaceholder('payments-made/new')`, which is a sideways `_pushed` on the root navigator (501–509).
  - The redirect chain is `sessionRedirect → ordersRedirect → inventoryRedirect` (680–698).
  - `HomeGates.paymentMade` is `(route '/finance/payments-made', Scope.create)` only (`home_controller.dart:35`).
  - `purchase_pickers.dart:113–115`: "New account" stays hidden until M5.
  - `pdf_preview_sheet.dart:62` takes only a URL. `pdf_download.dart` uses a plain Dio with no interceptors and accepts http and https.

Rendering boards to PNG is broken on this Mac, so every check was made on markup, `fin.css` and renderVals. The extracts did the same.

Each point gives the gap and a recommendation. Where sources disagree, the latest owner statement wins, then the portal's behaviour (the owner chose portal parity at every M4 question), then the approved canvas. Points marked **Owner** are in the questions at the end.

## A. Where the extracts disagree with each other

1. **Groups offered by the inline "New account" sheet for money pickers.**
   - The extracts disagree:
     - `canvas-voucher-form.json` (`lookups.accountGroups`) and `canvas-accounts.json` (`purchaseFormNewAccount`) say `/core/ledger-group/account` returns "the four ACCOUNT_GROUP groups";
     - `contract.json` says six.
   - The service settles it: the query is `accountType = :accountType OR accountType = 'BOTH'`, so Sundry Debtors and Sundry Creditors come back too.
   - The Specs rule is "New account … offers only the groups that picker lists". The money pickers list `/core/ledger/accounts`, which also returns BOTH ledgers (Credit Sales, Accounts Payable), so the rule itself gives six. The canvas's "four" was a wrong reading of the API.
   - Recommendation: offer whatever `/core/ledger-group/account` returns (six), in the money picker's section order, as the portal does. Use the same sheet from the purchase form. Ledger pickers (Payment for, Payment from) use `/core/ledger-group/non-account` minus inventory groups (Stock In Hand), as `canvas-accounts.json` says.

2. **The Financial accounts route.**
   - `canvas-accounts.json` drafts `/finance/accounts`, while `reuse.json` and `contract.json` use `/finance/financial-accounts`.
   - M4 used the portal aliases as paths (`/inventory/thefts-or-losses`).
   - Recommendation:
     - the list is `/finance/financial-accounts`;
     - the hub quick action opens `/finance/financial-accounts?new=1`, which pushes the list and opens the add sheet once (the flag is consumed);
     - activity is `/finance/financial-accounts/:id/activity`.

3. **What a route does when a scope is missing.**
   - `canvas-voucher-form.json` and `canvas-accounts.json` show an "unauthorised state" on the route. M4 used a redirect (`inventoryRedirect`).
   - Recommendation: one `financeRedirect`, as in M4 (see E).

4. **Forgot passcode.**
   - `canvas-accounts.json` wires it to the Live app's Unlock. `reuse.json` keeps M4's behaviour, where the flows pass no `onForgot`.
   - Recommendation: use the shared `PasscodeSheet` exactly as the M4 deletes do. Don't wire it per screen.

5. **The change signal.**
   - `reuse.json` prefers a generic `lib/core/signals/data_changed.dart` and moving `inventoryChanged` onto it. `canvas-voucher-form.json` suggests `financeChanged`.
   - Recommendation:
     - add only `lib/core/finance/finance_changed.dart` (topics: `vouchers(kind)` and `accounts`);
     - don't touch `inventoryChanged` in M5;
     - the purchase form's quick add (inventory) and the finance screens both import it from core, so no feature imports another.

6. **Where the before → after maths lives.**
   - `reuse.json` puts it in an extended PickerField. `canvas-voucher-form.json` puts it in the form controller.
   - Recommendation: the form owns the maths in `voucher_form/domain/balance_rules.dart`, and the picker field only displays `(before, after?, negative)`. This keeps the rule in one place and testable (see F 32).

7. **Default list period.** **Owner.**
   - `canvas-vouchers.json` builds This month (Specs, renderVals). `contract.json` notes the portal opens on All.
   - See C 18 and question 2.

## B. What the canvas shows vs what the API and portal return

8. **No ids on vouchers.**
   - `VoucherResponse` has `ledger` and `account` names only. Edit has to match names against the lookups, as the portal does. The match:
     - Payment for and Payment from use `/core/ledger/list`;
     - Payment mode, From and To use `/core/ledger/accounts`;
     - for a transfer, From is the response's `ledger` and To is its `account`.
   - Recommendation:
     - match once, when the voucher and both lookups have arrived, then keep the ids (the Specs "keep ids" rule);
     - a lookup refetch, for example after a New account, never rewrites the form;
     - a name that doesn't match leaves that picker empty and shows its required error on Save, as the portal does. This happens for a deleted account, and for the "Inventory" ledger on supplier-return refunds, which `/list` never returns.

9. **Credit-sale payments and split-bill receipts in Payments received. Owner (question 1).**
   - A receipt created by `recordCreditSalePayment` behaves like this:
     - description "Payment for credit sale {no}", `partyName` the client, `client` and `referenceId` set but not returned;
     - deleting it never restores the sale's unpaid amount;
     - editing it drops the client;
     - neither changes the sale's status.
   - Bills paid with more than one method at the till also go through it.
   - Supplier-return refunds ("Purchase Return refund Ref: …") have the same problem: editing or deleting them leaves the stock return untouched.
   - The portal allows edit and delete on all of them, with no warning.
   - Recommendation (portal parity):
     - keep Edit and Delete;
     - detect a credit-sale payment by `description` starting with "Payment for credit sale " and `partyName ≠ ledger` (trimmed, case-insensitive);
     - show the board's "Credit sale payment" chip and the consequence line "{party}'s unpaid amount on {no} won't change." (`{no}` parsed from the description);
     - if the description was edited, show a plain receipt.

10. **Other-income receipts** (POS, `partyName` = category).
    - They land in Payments received. The service keeps the category's party name on edit (2086), which answers `canvas-vouchers.json` open question 5.
    - Recommendation: the title is the party name (it differs from the ledger), with no chip. Edit opens the plain receipt form, as on the portal.

11. **The balance check covers only two of the three kinds.**
    - Receipts are never checked: their source is a `/list` ledger, and BOTH-group ledgers are skipped for RECEIPT.
    - Paying from a Sundry Creditors ledger (Accounts Payable, negative balance) is always refused.
    - Recommendation: portal parity. Keep BOTH ledgers in the Payment mode picker; their red negative balance shows why. Check only the payment's Payment mode and the transfer's From on the phone (F 33).

12. **The server never checks amount > 0, From ≠ To, or an empty particulars list.**
    - Null particular fields give a 500, and `[]` fails late, in the slip step.
    - Recommendation: the phone is the only guard, using the Specs messages: whole numbers above 0, From ≠ To, at least one particular, and a name and amount above 0 on every card.

13. **Attachments.**
    - The API returns `{id, url}` only. The board's "96 KB" and the file names are sample data.
    - PUT replaces the whole list, and ids change on every edit.
    - Recommendation:
      - show the name from the URL's last path segment, with no size;
      - on PUT always send the kept URLs plus the new ones;
      - never reuse attachment ids.

14. **Create and update answers are incomplete.**
    - They come back as the base `VoucherResponse`, with no particulars and no attachments, and the `preview` URL is regenerated.
    - Recommendation: GET `/core/voucher/{id}` after every save before showing details or the slip (M4's "read the record again" rule).

15. **List search and filters over-match.**
    - Every voucher's status is "Pending", so searching "pen" matches everything.
    - The `ledger` and `account` filters use contains: "Cash" also matches "Petty Cash".
    - The accounts group filter uses contains: "Secured Loans" also returns "Unsecured Loans".
    - Recommendation: send exactly what the portal sends (names, URL-encoded, 300 ms debounce). Don't filter the page on the phone, because that would break `totalElements`. Applied chips use the filter's own name.

16. **Financial accounts hides system ledgers.**
    - `GET /core/ledger` hides Cash, Mobile Money, Sales and the other system ledgers, so a new business sees an empty list while every picker shows them. Their names still return the 409 on create.
    - Recommendation: portal parity, so don't fetch them. The empty card reads "No financial accounts yet" / "Accounts you add show here." (new strings, no extra data). The 409 copy explains taken names.
    - `GET /core/ledger` returns everything when `page` or `size` is missing, so always send both.

17. **Portal pieces the canvas leaves out.**
    - Voucher lists:
      - the portal's "Start and end date" range is the custom range on the period sheet, so nothing is lost;
      - the details modal's Currency row is covered by the RWF on the hero;
      - the portal's "N/A" for an empty description becomes "None".
    - Financial accounts: the portal's **Filter by date** (`startDate`/`endDate` on `createdOn`) is missing from the canvas. **Owner (question 3).**
    - Journal vouchers stay out (decision 29/11).

## C. Contradictions between boards, Live app, decisions and BUILD_PLAN

18. **The list period default. Owner (question 2).**
    - Specs and renderVals: This month, with presets Today, Yesterday, This week, This month, All and a custom range.
    - Portal: All.
    - Whichever wins, the empty-state rule follows M4 decision 9:
      - "No payments made yet" only when the kind's global count (`size=1`, no params) is 0 or the period is already All;
      - otherwise "Nothing in this period" with "Show all" (period All plus filters cleared).
    - One `PeriodScope` per kind in `FinancePeriods` (session, per user and business).

19. **The tab bar on lists, details and Accounts.**
    - The Vouchers and Accounts boards draw none (bottom 48). The decisions (29/11), Canvas 9 and M4 say drill-downs keep the tab bar.
    - Recommendation: keep it, with Finance selected. Bottom room is 124, the details bar sits above the tab bar (padding 12 16 12), and toasts sit at 104. Only the voucher forms cover the tab bar.

20. **The hub.**
    - The Canvas 5 paragraph had groups; the later bullet ("flat list") and `Main.dc.html` agree on one flat card. Build:
      - `TabRootScaffold` with the Umo mark and "Finance";
      - 4 quick actions with `+` badges;
      - `HubList` of 4 rows, each shown with `MenuTree.canRead` on its alias;
      - no data, no states except "No finance access" (M4's StateCard pattern, new copy).
    - The hub's New account goes to Financial accounts with the add sheet open (board `AccNew`). That answers `canvas-vouchers.json` open question 6 without the owner.

21. **Where forms go back to.**
    - The Live hrefs go to the list.
    - Recommendation: `context.push` and close back to the opener (M4 critic 5). The back label names the opener: "Back to Payments made", "Back to Finance", "Back to Home", "Back to {no}" on edit.

22. **How full-screen forms open.**
    - Today `payments-made/new` slides sideways.
    - Recommendation: convert it to M4's `_fullScreen` builder (slide up 350 ms, down 250 ms, a 150 ms fade under Reduce Motion), keeping `Routes.paymentMadeNew`. The chevron acts as Cancel, with the discard prompt when anything was typed.

23. **"Money saved" (Canvas 9) vs Canvas 5.**
    - Canvas 9's demo has a confirmation sheet and a drawn check. Canvas 5 saves straight from the sticky button with a toast.
    - Recommendation: Canvas 5, with the toast and the new row's glow (same call as M4 critic 39). No passcode on save (decisions).

24. **The slip.**
    - `DetSlip` draws an HTML receipt. Specs and the portal use the server's `preview` PDF (Thymeleaf templates, A4).
    - Recommendation: the server PDF in the M4 PDF sheet with Share and Print. The drawn slip is only a reference. The slip stays English.

25. **Whole numbers vs saved fractions.**
    - Specs require whole amounts above 0, but the portal let decimals through.
    - Recommendation: M4 decision 10's rule. Show the whole-RWF value, and send the saved value unchanged until the user edits that amount or particular. Don't ask the owner again.

26. **The voucher date's third tile.**
    - The board says "Friday · Fri 27/11"; M4 says "Fri 27/11".
    - Recommendation: the shared M4 wording (`voucherDateText`). Dates go from 1 Jan 2024 to the business date, never in the future.

27. **Passcode consequence lines.**
    - M4 decision 8 made **movement** deletes neutral. Canvas 5 (decisions 29/11) keeps a consequence line on voucher deletes.
    - Recommendation:
      - vouchers keep the lines: "{amount} goes back into {account}." for made, "{amount} comes back out of {account}." for received, "{amount} moves back from {To} to {From}." for transfers, and the credit-sale line from B 9;
      - account delete stays neutral, as drawn, because the server deletes in-use accounts without a check. That answers `contract.json` open question 3.

28. **Export.**
    - Specs say EXPORT. The portal shows Export to anyone who can read the list, hidden when the list is empty.
    - Recommendation: keep EXPORT, as M4 critic 49 did (owner-adopted), and hide Export when the list is empty or failed.
    - Columns match the portal table:
      - made: No, Date, Payment for, Payment mode, Amount;
      - received: No, Date, Payment from, Payment mode, Amount;
      - transfers: No, Date, From account, To account, Amount;
      - accounts: Code, Name, Group.
    - Formats are PDF, Excel and CSV, built on the device with the M3/M4 export kit. That answers `canvas-vouchers.json` open question 7.

29. **Truncation and field borders.**
    - `fin.css` ellipsises `.ot` and `.om`, and the balance line doesn't wrap. The owner rule says names are never truncated.
    - Recommendation:
      - everything wraps, except attachment file names, as in M4;
      - fields use `controlBorder` #71717A, not the board's #A1A1AA (M4 decision).

30. **BUILD_PLAN M5.** It's consistent with the decisions. At merge, add one line: "no journal vouchers; no Balances tab; slips are the server PDF; the voucher lists default to {owner answer}".

## D. States the canvas does not draw

31. Build these from approved pieces, with no new design:
    - **Hub:** "No finance access" StateCard when no row and no action is allowed. The tab stays.
    - **Voucher lists:**
      - offline and error on page 1 (`ErrorStateView` with Retry);
      - retry row on a later page;
      - "Couldn't refresh" toast;
      - filter-sheet options that fail to load (the row shows "Couldn't load" with Retry, and "Show N" stays enabled);
      - count line "1 payment" vs "5 payments".
    - **Voucher details:**
      - cold open (deep link, or the row seed missing particulars): skeleton, then GET `/core/voucher/{id}`;
      - 404 or already deleted: the M4 `RecordIssue.notFound` card with "Back to {list}";
      - offline.
    - **Slip:**
      - `preview` missing: "This slip isn't ready yet." (Specs);
      - download failed or not a PDF: the M4 sheet's failure card with Retry.
    - **Voucher form:**
      - edit while the voucher or lookups load: the fields' skeleton, with Save disabled;
      - lookups failed: an inline error with Retry in place of the pickers, never silently empty pickers;
      - an empty account list in a picker: "No accounts yet", plus New account when allowed;
      - a picker's lookup offline;
      - 409 loan charge on Save: the server message in an error sheet; the form stays;
      - an upload failure mid-save: the file is marked failed, nothing is posted, and the button reads "Try again";
      - business switch: `PopFormOnBusinessSwitch`.
    - **Accounts:** none of these are drawn:
      - loading (skeleton rows);
      - empty for a new business (B 16);
      - no results ("No results for "{q}"" plus Clear search);
      - offline and error;
      - a sheet save that fails offline (toast; the sheet stays).
    - **Delete:** a voucher or account already gone (404 on DELETE) means close, toast "Already deleted." (new), and refresh the list.

## E. Permissions

32. **Gating table.**
    - Rules (M2–M4):
      - hidden, never dimmed;
      - fail closed while scopes load;
      - keep the last answer while scopes reload after a business switch;
      - core enforces nothing, so every route is guarded too.
    - **Hub:**
      - each row needs READ on its alias: `/finance/payments-made`, `/finance/payments-received`, `/finance/money-transfers`, `/finance/financial-accounts`;
      - each quick action needs READ + CREATE (`CreateGates`) on the same alias.
    - **Each voucher kind** (its alias):
      - READ: the list, details, the slip (Preview is ungated beyond READ on the portal) and the filter options;
      - CREATE: the list's +, the first-use "Add payment" or "Add transfer", the hub action, and for made also Home's "Payment made";
      - UPDATE: Edit on details and the edit route;
      - DELETE: ⋯ › Delete with the passcode;
      - EXPORT: Export, only while the list has a row;
      - VIEW_ACTIVITY_LOGS: ⋯ › Activity (table `voucher`);
      - with neither Activity nor Delete allowed, there is no ⋯ button.
    - **Financial accounts** (`/finance/financial-accounts`):
      - READ: list, search, filter;
      - CREATE: + and the hub's New account;
      - UPDATE: the editable sheet and "Update account";
      - DELETE: Delete account with the passcode;
      - EXPORT: Export;
      - VIEW_ACTIVITY_LOGS: the activity icon (table `ledger`);
      - **DELETE or VIEW_ACTIVITY_LOGS without UPDATE**: the row still opens the sheet with Name and Group read-only and no Update button. The portal lets such a user delete; this settles `canvas-accounts.json` open question 2;
      - with none of UPDATE, DELETE or VIEW_ACTIVITY_LOGS, rows are plain, with no chevron.
    - **New account inside a picker** (voucher forms and the purchase form's Paid from): CREATE on `/finance/financial-accounts`. M4 critic 49 already settled the purchase form's gate (owner-adopted), so `reuse.json` open question 1 is closed.
    - **Redirects** (`financeRedirect`, applied after `inventoryRedirect`):
      - any `/finance/{alias}/…` route without READ goes to `/finance`;
      - `…/new` without CREATE goes to the list;
      - `…/:id/edit` without UPDATE goes to the details;
      - `…/:id/activity` without VIEW_ACTIVITY_LOGS goes to the details;
      - `?new=1` without CREATE drops the flag.
    - `HomeGates.paymentMade` becomes an alias of `FinanceGates.paymentMadeCreate` (READ + CREATE). Otherwise a CREATE-only role taps it and bounces.

## F. Forms, balances and saving

33. **Balance before → after.** This is the riskiest rule; write it once in `balance_rules.dart`.
    - Effects by role:
      - received: Payment mode +amount;
      - made: Payment mode −total;
      - transfer: From −amount, To +amount;
      - ledgers (Payment for, Payment from) show no balance, because `/list` balances are always 0.
    - New: `after(X) = balance(X) + effect(X)`.
    - Edit:
      - `after(X) = balance(X) + newEffect(X) − savedEffect(X)`. The saved voucher is already inside the balance;
      - with unchanged accounts this is the board's `± (amount − saved)`;
      - a newly picked account moves by the full amount;
      - a swapped transfer (old To becomes From) is handled by the same formula;
      - the board's "delta for any account" rule is wrong whenever the account changes, and no board shows that case.
    - Display:
      - before an amount is typed, or while it equals the saved one: "Balance RWF 420,000";
      - otherwise "RWF 420,000 → RWF 400,000";
      - a negative "after" shows in #B91C1C and is spoken as "minus";
      - it updates as each digit is typed and never counts up.
    - Balances use the business currency and are debit-positive. Accounts Payable is negative; never flip signs.

34. **Insufficient balance.**
    - The phone blocks Save with the **server's** rule only:
      - made: check the Payment mode; transfer: check From; received: no check;
      - `available = balance(S) + (editing && savedSource == S ? saved : 0)`;
      - short when `amount > 0 && available < amount`.
    - In the swapped-transfer case the true "after" can be red while the server accepts the save. Let the server decide: the red line is information, not a block.
    - Message under the checked row, after a Save attempt: "Insufficient balance for {name} account. Available: {money}, Requested: {money}." (the server's text plus a full stop).
    - If the server still answers 400 "Insufficient balance for …" (the balance changed since the lookup):
      - re-read `ledgerAccountsProvider`;
      - put that message under the same row;
      - match the prefix, not the figures, which drop decimals;
      - any other 400 goes in the error sheet.

35. **Particulars sum** (payment made).
    - There's no amount field: the total is the sum of the particular amounts, in whole RWF.
    - The total shows on the Total line, in the button ("Add payment · RWF 20,000") and in the Payment mode's "after".
    - Validation:
      - every card needs a name and an amount above 0;
      - a blank extra card shows its own errors;
      - the last remaining card has no remove button.
    - Cap each amount at 9 digits (MoneyField), and keep the sum as an int; there's no overflow at that cap.
    - Send `paymentParticulars` in card order as `{name, amount, description}`. The server deletes and recreates them, so no ids are sent.
    - Saved fractional amounts are sent unchanged until edited (C 25).

36. **No automatic retries.**
    - Creates (vouchers, ledgers, uploads) are never retried automatically.
    - Uploaded files keep their URL, so tapping Save again never uploads twice.
    - The voucher POST has no client id, so a lost answer plus a retry would duplicate it. After a timeout on create, show "Check Payments made before trying again." (new copy) rather than retrying silently.

37. **After a save, bump `financeChanged(vouchers(kind))`.**
    - It refreshes the kind's list and count (new row on top, with the glow), the details record and `ledgerAccountsProvider`.
    - A quick-added account also bumps `financeChanged(accounts)` and invalidates `ledgersProvider` and `ledgerAccountsProvider`.
    - Delete does the same and pops details.

38. **Lists sort by save time, not voucher date.**
    - A back-dated voucher lands at the top. That's portal parity; the row shows its own date.
    - Rows from page 2 are de-duplicated by id.

## G. Attachments, slips, documents and printing

39. **Attachments** use M4's media kit:
    - Camera, Photos, Files, 2 MB each ("File size must be less than 2 MB.");
    - uploaded on Save with `POST /storage/upload`, one at a time; stop on the first failure.
    - `AttachmentsField` must accept `hint: null` and draw no subtitle; Canvas 5's header is just "Attachments".
    - Existing attachments open by URL in the M4 viewer (PDF sheet or image).

40. **Slip printing on iOS and Android.**
    - The `preview` file lives on the storage host, not the gateway, so `pdfHttpProvider` downloads it with no token.
    - Risks:
      - if the dev storage URL is **http**, iOS ATS and Android cleartext rules block it. Reuse M4 integration-review's finding: report it, don't patch platform config;
      - Print uses `printing`: AirPrint on iOS, and the system print service on Android, which may be missing on emulators;
      - Share writes `Payment-{no}.pdf`, `Receipt-{no}.pdf` or `Transfer-{no}.pdf`;
      - the PDF is A4 (Thymeleaf), so don't pass a roll `pageWidthMm`.
    - After an edit, read the record again before opening the slip, because `preview` changes.

41. **The ledger-groups guide** (`public/files/ledger-groups.pdf`, 95,848 bytes).
    - The gateway doesn't serve it, and the app has no portal base URL.
    - Recommendation: bundle it as `assets/docs/ledger-groups.pdf` (English, like slips).
    - Add an asset or bytes source to `showPdfPreviewSheet` (additive; existing callers unchanged).
    - One `showLedgerGroupsGuide(context)` in core, used by the account sheet and the quick-add sheet.

## H. Risky technical points

42. **Large forms at the largest text size.**
    - The 36 pt amount hero shrinks to fit (`FittedBox`, minimum 28 pt) before it wraps, and never clips.
    - The balance line wraps under the value: drop the board's `nowrap` and put the arrow line on its own row.
    - The sticky button's "Update payment · RWF 1,284,500" wraps to two centred lines inside a taller button, and never ellipsises.
    - Particular cards stack Name, Amount, then Description, all full width.
    - The flow dot between From and To is decorative. Anchor it to the gap between the two pickers, and hide it when either picker is taller than one default row.
    - KeyboardBar's Done is above the keyboard. Targets are 48 pt. Remove buttons are drawn at 40 pt inside 48.

43. **Picker sheets.**
    - Money pickers group by ledger group in a fixed order: Cash In Hand, Bank Accounts, Deposits (Asset), Loans & Advances (Asset), Sundry Debtors, Sundry Creditors, then others A–Z.
    - Ledger pickers use the kind's order from `canvas-voucher-form.json`.
    - Rows within a group are sorted by code. Search hides empty groups.
    - This needs `showPickerSheet` grouping and a red negative subtitle in core (one widget for Canvas 4 and 5).
    - `/core/ledger/accounts` computes every balance on each call, so read it once on form open and once per picker open. Never call it per keystroke.

44. **A business switch during a form or sheet** pops it (`PopFormOnBusinessSwitch`, `CloseOnBusinessSwitch`). Lookups are per business and autoDispose.

45. **Router.**
    - Six voucher forms on the root navigator.
    - Static children (`new`) are declared before `:id`.
    - Home's push of `payments-made/new` must keep Home selected under and after the form, as M4 verified for `purchases/new`.

## I. Parallel build hygiene

46. **Shared files** (`app_router.dart`, `placeholder_screens.dart`, `gates.dart`, the ARBs, `pubspec.yaml`, `session_period.dart`, `tokens.dart`, `home_controller.dart`) are also edited by the M6–M8 branches. `core-plumbing` alone touches them, in one grouped block each:
    - **Router:**
      - the Finance `_branch(...)` block;
      - Routes constants in one finance group;
      - one `?? financeRedirect(...)` line plus the function after `inventoryRedirect`.
    - **Placeholders:** don't delete `PlaceholderTabRoot` or `PlaceholderPushed`, because other branches still use them. Remove `_fullScreenPlaceholder` only if nothing else references it.
    - **gates.dart:** one `FinanceGates` class appended.
    - **ARBs:** every new key in one contiguous block at the end, prefixed `fin…`. Reuse existing keys (`voucherDate`, `newAccount`, `currentBalance`, `passcodeWrong`…).
    - **pubspec:** one `- assets/docs/` line, and no new package.
    - The generated l10n files are regenerated, not hand-merged.

47. **Strings.** Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`. `integration-review` merges them with `design/scripts/merge_fragments.py`.

48. **Codegen.** Only `core-plumbing` runs `build_runner`. Every other unit writes its providers by hand.

49. **Ownership.** One owner per file. `purchase_pickers.dart` and `purchase_form_screen.dart` belong to `pickers-balances`, which also moves the voucher-date helpers and the opener-aware back label out of them into core.

## Questions for the owner

1. **Receipts the server created for another record** (credit-sale payments, including bills split across payment methods, and supplier-return refunds).
   - Deleting one here never restores what the client owes, and editing one drops its client.
   - The portal allows both with no warning.
   - Options:
     - keep Edit and Delete, as the portal does; the delete sheet says "{client}'s unpaid amount on CSV-118 won't change." (recommended);
     - hide Edit and Delete on them, and point to the sale in Orders;
     - keep Delete with the warning, and hide Edit.

2. **What the Payments made, Payments received and Money transfers lists show first.**
   - The approved canvas opens on This month; the portal opens on All.
   - Options:
     - All, as the portal does (recommended);
     - This month, as drawn.

3. **A "Filter by date" (account creation date) on Financial accounts.** The portal's list has it; Canvas 5 kept only the group filter.
   - Options:
     - add it to the filter sheet as a date range on the shared picker, as the portal has it (recommended);
     - leave it out, as drawn.
