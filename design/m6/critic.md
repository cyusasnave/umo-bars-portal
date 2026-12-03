# M6 critic: Reports (Canvas 6)

This compares the six M6 extracts with the sources they were built from:
- the extracts: `canvas-lists.json`, `canvas-charges.json`, `canvas-statements.json`, `contract-loans.json`, `contract-statements.json`, `reuse.json`;
- the boards in `umo-canvas6/project`, `rep.css` and `Specs.dc.html`; Canvas 0, Canvas 9 and the Live app (`umo-live/project/reports`);
- the owner's decisions (the Canvas 6 paragraph and the 29/11 navigation bullets), `umo-bars-portal-api-only.md`, BUILD_PLAN M6, and the M4 critic's settled rules;
- the portal (`e6a6044`) and umo-pos-service (`a31d158`);
- the app on `feature/reports` (`d629f22`, M0–M4 merged).

Spot checks made for this review:
- Service:
  - `LoanChargeController:53-60` + `LoanChargeRepository:25`: `totalCharged` runs with the same `reverted` filter as the page, so it follows the tab (a missing `reverted` = false).
  - `LoanChargeService.charge`: each charge takes `employeeId = sale.getCreatedBy()` and `employeeName = sale.getCreatorName()`; skipped only for a pending payment claim; an empty `voucherIds` falls through to the date-range path (charges every open sale by name "contains").
  - `AccountsReceivable:68-69`: `creator_name ILIKE %seller%`; `group()` sets `created_by` and `server_name` = the user's CURRENT full name, else the stamped name. `ClientLoansResponse` carries both keys.
  - `AccountsPayable:195-211`: rows carry `supplier_*` and `ledger_*`; ordered by `ABS(balance) DESC`.
  - `ReportingController:179-199`: `export-to-pdf` returns `{message, data: <url>}`; any failure is a 500 `"Failed to generate PDF: " + e.getMessage()`, and `ReportExportService:73` adds the same prefix again.
  - `GeneralLedger`: list `ORDER BY ledger_name`; transactions `ORDER BY t.transaction_date, v.created_on` (oldest first).
- Portal:
  - `config/menus.ts:65-85`: sidebar items kept only with `grantedScopes.includes("READ")`.
  - `business-loans/page.tsx:22-51`: columns `ledger_name`, total loan, paid loan, remaining loan; no supplier.
  - `ChargeLoansForm.tsx:135-136`: all charged → toast, then `router.push(CHARGED_LOANS_ROUTE)`.
  - `Export.tsx:286-460`: without `exportValue` the cell is rendered and its text joined, so Client loans' Client column exports "name phone".
- Canvas: `ReportList` business rows use supplier names as titles ("Bralirwa Ltd"); `Specs` sections and its two open questions.
- App:
  - `paged.dart:48-78`: `Paged.metadata` is `Map<String, num>` (`_numbers` drops strings); `PagedItems` has no metadata.
  - `period.dart:59`: `PeriodPreset.lists` ends with `allTime`.
  - `export_sheet.dart:60-64`: `subtitle` and a table builder are required; `filter_sheet.dart:77`: `count` is required; `hub.dart:90`: `_HubRow` is private.
  - `app_router.dart:899-908`: the Reports branch is `PlaceholderTabRoot` plus a `client-loans` `PlaceholderPushed`; the redirect chain is `ordersRedirect ?? inventoryRedirect`.
  - `HomeGates.clientLoans` = READ `/reports/client-loans`; `SellersRequest` dedupes by name; `ordersChipServer` = "Server: {name}"; `pdfHttpProvider` has a 20 s timeout; ARBs hold no `rep*` keys and `lib/core/l10n/arb/fragments/` doesn't exist yet.

Board PNG rendering is broken on this Mac, so every check was made on markup, `rep.css` and renderVals.

Each point gives the gap and a recommendation. Points marked **Owner** need the owner (questions at the end). Everything else is settled by the sources: the latest statement wins, then the portal's behaviour (the owner picked it every time in M4), then show-only-what-the-portal-shows.

## A. Where the extracts disagree with each other

1. **Route paths.**
   - `canvas-statements.json` uses `/reports/balance-sheet`, `/reports/general-ledger/:ledgerId`. `canvas-lists.json` and `reuse.json` use the portal aliases.
   - Use the portal aliases, so routes, gates and redirects read one string:
     - `/reports/inventory-report`, `/reports/business-loans`, `/reports/client-loans`;
     - `/reports/client-loans/charged` (`?tab=reverted`), `/reports/client-loans/charged/new`;
     - `/reports/financial-reports/{balance-sheet|income-statement|cash-flow-statement|trial-balance|general-ledger}`;
     - `/reports/financial-reports/general-ledger/transactions/:ledgerId` (extra = ledger name and code as seed).
   - The redirect translates `charged/**` to `/reports/client-loans` and `transactions/:id` to the general-ledger alias, as `path-translations.ts` does.

2. **Hub row gates.**
   - `Specs` says INVENTORY_REPORT / CLIENT_LOANS_REPORT / SHOP_LOANS_REPORT on `/reports` for the first three; `reuse.json` and `contract-loans.json` want those AND READ; `canvas-lists.json` wants READ only.
   - The decisions say the hub IS the portal's sidebar, and the sidebar keeps a row only with READ on its alias (`menus.ts`). The legacy scopes gate the `/reports` card page, which the app doesn't copy.
   - Recommendation: all eight rows from `menuCanReadProvider(alias)` (the M4 critic 9 pattern: loaded at sign-in, no rows popping in). The "Financial reports" header shows only when one of its rows does. No legacy scope constants.
   - Home's Client loans action and "All client loans" stay READ on `/reports/client-loans`; `HomeGates.clientLoans` becomes an alias of `ReportsGates.clientLoans`.

3. **Exact employee on Charge to employee.**
   - `canvas-charges.json` compares `server_name` with the picked name. `contract-loans.json` compares `created_by` with the picked user's id.
   - `server_name` is the user's current name while the `seller` filter matches the stamped name, and `SellersRequest` collapses same-named users. The id is the only exact key.
   - Recommendation:
     - send `seller=<name>` to narrow the query;
     - keep loans whose `created_by` equals the picked id;
     - when `created_by` is missing, fall back to trimmed `server_name == name`.
   - The picker needs an undeduped, id-keyed users list (`employeesProvider`, `GET /administration/user?size=10000`). When two users share a name, show the username under each, so they can be told apart. The same list maps `chargedBy` / `revertedBy` to names.

4. **What "Total charged" covers.** `canvas-charges.json` says it includes reverted charges. The server filters it by the tab (`LoanChargeRepository:25`). Show `metadata.totalCharged` for the current tab and nothing else; the figure changes with the tab. Fix the line in `canvas-charges.json` at build time.

5. **Applied filter chips.**
   - `canvas-lists.json`: "Server: Jean Niyonzima". `canvas-statements.json` and `reuse.json`: the bare value, as drawn.
   - Specs say chips "use the filter's own name", and the app's chips already read "Server: {name}", "Product: {name}".
   - Recommendation: "Key: value" on every M6 list: Server, Product, Year, Category.

6. **Export button wording.**
   - `canvas-statements.json` and `reuse.json` give the sheet Canvas 6's "Export PDF"; `canvas-lists.json` and `canvas-charges.json` keep the kit's "Export as PDF".
   - M4 kept the kit's wording (critic 3 and 40). Keep "Export as PDF / Excel / CSV" app-wide.
   - A PDF-only sheet (statements, transactions) shows the single checked PDF row as drawn, with "Export as PDF".

7. **Client loans export columns.**
   - `canvas-lists.json` says there is no phone. The portal renders the Client cell and exports its text, so the phone is in it.
   - Export Client, Phone, Loans ("RWF 9,500 · 8/11 · Steve", joined with ", "), Total loan. Splitting name and phone is display only.

8. **How long a period lasts.**
   - `canvas-lists.json` resets to All time each time a screen opens; `reuse.json` keeps one per screen for the session.
   - Follow M3/M4 (`ScreenPeriod`, critic 8): one `ReportPeriods` scope per screen, per (user, business), kept for the session. The default is All time; the balance sheet defaults to As of today.
   - Transactions have one scope of their own, not carried from the list (Specs). The two Charged loans tabs share the screen's period, server and search.

9. **Clear all.** Hide it in the sheet header and after the chip on the single-filter lists (Inventory report, Business loans, Client loans, Charged loans): `showClearAll: false`. Statements, Trial balance and both ledger screens have two filters and keep Clear all, as drawn.

10. **Where a refused charge or revert shows.**
    - `canvas-charges.json` puts the server's message under the passcode dots. Specs: "a failure keeps the sheet open with the server's message". The portal shows a FormError on the form. M4 (critic 54) left the passcode sheet for refusals.
    - The POST runs inside the passcode sheet after the code is verified. On a refusal the sheet hands off (`PasscodeCheck.handOff`):
      - **Revert:** back to the revert sheet with the reason kept, the server's text in an error `InlineNotice` above Revert charge. A 409 "…was already reverted" closes it instead, with the server's text in a toast, and both tabs reload.
      - **Charge:** back to the form with an `InlineNotice` above the sticky bar: the server's text plus "Nothing was charged." (new copy). The loans reload, as the portal refetches.
    - Wrong passcode keeps the shared "Wrong passcode. Please try again." under the dots.

11. **Income statement result labels.** The board says "Gross profit/loss"; the API sends "Gross Profit" or "Gross Loss". Show the API's word for the actual sign, sentence-cased and translated ("Gross profit", "Net loss"), as cash flow already does.

12. **Smaller settled differences:**
    - **Year wheel:** "Any year", then T's year back to 2024 (the app's `YearWheel` floor, same as the date wheels). That replaces the board's 2022 and the portal's 1570.
    - **Checkbox:** one look, the M4 `controlBorder` #71717A 2 pt (critic 6), not rep.css `.ck` #A1A1AA.
    - **Hub top:** `TabRootScaffold`'s 132, not the board's 128.
    - **Business loans row id:** `ledger_id + supplier_id` (the rows have no id), used for paging dedupe and exports.
    - **Inventory product filter:** one row per product (`/core/product`, paged, searchable), sending `productName` = the product name. Never a variant name: the server compares product names exactly.
    - **Voucher-type words:** a reports-local `voucherTypeLabel`: PAYMENT "Payment made", RECEIPT "Payment received", CONTRA "Money transfer", SALES "Sale", CREDIT_SALES "Credit sale", PURCHASE "Purchase", JOURNAL "Journal", else the raw value. M5 may land its own; integration-review merges the two later, not now.

## B. What the canvas shows vs what the API and portal return

13. **Business loans rows all read "Accounts Payable". Owner.**
    - The portal shows only `ledger_name`. A business with the default ledger sees identical titles; only the figures differ.
    - The board's titles are supplier names, and the API returns `supplier_name` on every row.
    - Recommendation (question 3): `supplier_name` as the title, `ledger_name` in the meta line ("Accounts Payable · Total … · Paid …"). It is data the endpoint returns and the approved board draws. The alternative is strict portal parity.

14. **Amounts are pre-formatted strings** on the statements, Trial balance, General ledger and Transactions, including their metadata.
    - The format is "RWF 1,284,500"; negatives are "RWF -50,000" (hyphen after the code), not the board's "−RWF 50,000". A null is "0" with no code. Cash flow's empty-side category total is the number 0.
    - Recommendation: show the strings verbatim (Specs). The app formats only two figures:
      - Liabilities + equity: the portal's own client-side sum, written back in the API's style;
      - a numeric 0 or a bare number: `formatMoney` with a sibling's currency code.
    - "RWF -0" counts as zero. Screen readers say "minus RWF 50,000". Never shorten, wrap or re-round.

15. **Balance sheet date and year.**
    - The server ignores `startDate`, and ignores `year` whenever `endDate` is sent.
    - Mapping:
      - As of today (default) sends nothing;
      - Yesterday or a picked day sends `endDate` only;
      - Year alone sends `year`, meaning 31 Dec of that year.
    - To avoid a "2025" chip over figures that are really as of yesterday, picking a date clears the year, and applying a year resets the As-of to today, with the button reading "As of 31/12/2025". The app sends only what the portal can send.

16. **Year with a period on the other reports.** `year` is AND-ed with the dates, so "This month" + 2025 is empty. That is portal parity. The empty card then says "Try another category or year." with "Clear filters".

17. **Income statement zero groups.** The API always adds every income/expense group (a join that never matches), and the portal shows them as "RWF 0" rows. Show them as plain rows with no chevron and no body. Raw FIXED/VARIABLE/… names: show as returned.

18. **Statement shape.**
    - `details` is an object on the balance sheet and income statement, a list on cash flow.
    - Categories in a fixed order (Assets, Liabilities, Equity / Income, Expense / Cash Inflows, Cash Outflows); result rows after them in received order; groups, sub-categories and lines in JSON order.
    - The server's fixed English labels ("Retained Earnings", "Net Increase in Cash") are translated, with the raw value as fallback. Ledger, group and category names are user data: never translated.

19. **Trial balance.**
    - The API gives gross debit and credit turnover per ledger name, not net balances. Show it as is (portal parity).
    - An empty side shows "–" (Specs).
    - The Total row is always present and last. When it is the only row, show the empty card and no Total.

20. **Ledger balance. Owner (Specs open question).** `metadata.ledgerBalance` adds every ledger's signed balance (incomes, expenses and assets together). Built without it (question 2).

21. **Transactions.**
    - Rows are per voucher ITEM:
      - `transaction_id` repeats;
      - pages overlap and can hold up to 1.5× size;
      - dedupe by `transaction_id|item_id`;
      - stop at `pagination.last`;
      - the footer count stays `totalElements`, as the portal's pager.
    - Order is oldest first (server). Keep it; don't reverse a paged list.
    - Opening balance is "RWF 0" without a start date (All time, or year only); with a year only, Closing is that year's movement. That is portal parity: no carried-in balance is invented.
    - The running, opening and closing balances are debits − credits, so credit-normal ledgers (Sales, Accounts Payable) read negative while the list shows them positive. Show the API figures (parity).
    - Search changes Total debits/credits and the running balance, not Opening/Closing, and matches raw enums ("PAYMENT"), not the app's words. Accepted.
    - An `item_name` equal to the row's voucher type, or "N/A", means no item line.
    - An unknown ledger id is an empty 200: a deep link without a seed fetches the name from `GET /core/ledger/{id}`; a 404 there shows "This ledger is no longer available." (new copy).

22. **Inventory report.**
    - `date` is a UTC instant: show local "Sun 29/11 00:42". The period filters `transactionDate` (the business day), so a 00:40 movement can sit under the previous day. Accepted.
    - Operations are free English text ("Sold", "Opening Stock", "Stock Count (In)", …), not the board's "Sale / Purchase / Damage". Map the known values to translated labels, with the raw string as fallback.
    - `remainingStockQuantity` is the product's total even on a variant row. Show it as returned, with the API's unit.
    - Quantities are positive; the sign comes from `type` (IN "+48 pc", OUT "−12 pc" with U+2212). Up to 3 decimals.
    - No metadata, so no totals.

23. **Client loans.**
    - `size` counts clients; each client's `loans` array is unbounded.
    - Search, period and server narrow the loans inside a client, and its total and `totalLoanBalance` shrink to match.
    - Two loans show, then "+N more" / "Show less".
    - The rows have no tap target (portal).

24. **Charged loans.**
    - Filter by server is the server's name "contains" match on the stamped name, so the list and Total charged include near-matches. That is portal parity, as M3 accepted for Orders. Filtering exactly on the phone would break the total and the paging.
    - The period filters the day the charge was made (`businessDate`); the form filters the sale date. The labels "Date charged" and "Start date / End date" keep them apart.
    - Row line 3 reads "Charged {businessDate}", not `chargedOn`'s day (they differ after midnight).
    - Details' Sale row shows `voucherNo` (portal); rows and summaries show the sale label (tab, else voucher number).
    - `chargedOn` / `revertedOn` are wall-clock "yyyy-MM-dd HH:mm:ss" in the business zone: parse as local, never as UTC.

25. **Charging.**
    - A charge goes to the sale's maker (`createdBy`), whatever the form's employee says. The id rule (3) keeps the screen honest.
    - Never send an empty `voucherIds`. The server would then charge every open sale in a date range by name "contains". Save stays off with no tick, and the request builder asserts at least one id.
    - Errors are all-or-nothing (404, 400, 409 "owes nothing": nothing charged, rolled back). A pending payment claim is a partial 200 with `skipped`.
    - A charged sale can't be edited, deleted or returned against (409) until it is reverted. Nothing to show here; list it in the M6 report.

26. **The server checks no permissions** on `/report/**` or `/loan-charge/**`. The app's gates are the only protection: fail closed, guard every route as well as every button.

27. **Search and seller go into LIKE unescaped**, so "%" and "_" act as wildcards. That is harmless and matches the portal: don't escape.

28. **Metadata labels:** `totalLoanBalance` reads "Total loan balance", `totalCharged` "Total charged", and the four transaction keys "Opening balance", "Closing balance", "Total debits", "Total credits", in that fixed order, not the portal's HashMap order.

## C. Contradictions between boards, Live app, decisions, BUILD_PLAN and Specs

29. **The tab bar.**
    - The boards draw none on drill-downs. The 29/11 decisions and Canvas 9 win: every report screen and its sheets keep the tab bar with Reports selected.
    - Only Charge to employee covers it: `_fullScreen` on the root navigator, slide up 350 ms, Reduce Motion fade.
    - Toasts sit at 104 above the bar; over the form, above its sticky bar.

30. **Specs "Who sees which row"** (legacy scopes, and "the portal shows the financial rows to everyone") is superseded by the sidebar rule (2). Correct the Specs text in the M6 report; this critic is read-only.

31. **All charged.** The prototype stays on the form; the portal shows the toast and opens Charged loans. Follow the portal: the form slides down, Charged loans shows the Active tab at the top, and the toast reads "Loans charged: 3". Opened from the list's +, that is a `pop`. Opened any other way, `pushReplacement` to Charged loans.

32. **Transactions default period.** The board shows This month (sample state). Specs and the owner's scope say All time. Use All time.

33. **Preset order.** Canvas 6 puts All time first; `PeriodPreset.lists` puts it last. Add `PeriodPreset.reports = [allTime, today, yesterday, thisWeek, thisMonth]` and `PeriodPreset.asOf = [today, yesterday]`. Don't touch `lists`.

34. **Canvas 9 "Money saved"** lists charges with a green-check sheet. Canvas 6 and the portal use a toast and the result sheet. Use those (M4 critic 39).

35. **BUILD_PLAN "Exports: built on the device".** Transactions export the server's PDF, as BUILD_PLAN's Statements line says. Every other export is built on the device. Note it in BUILD_PLAN at merge.

36. **Specs "Category (product categories)".** The portal's filter is `GET /core/product-category?kind=ALL`, other-income categories included, sending `categoryId`. A category filter drops every entry without a category (rent, transfers, most payments). Accepted.

37. **Live app.** Home's Client loans action and "All client loans" do `context.go(Routes.clientLoans)` (built in M2). The Reports stack becomes [hub, Client loans], and back goes to the hub. Keep it.

38. **Copy and shapes.**
    - **Names:** rep.css `.ot` / `.om` ellipses are overridden: names, descriptions and meta lines wrap; amounts never wrap.
    - **Exports:** one title per screen ("Export inventory report", …), written out per language, never lower-cased at runtime.
    - **Text links:** the `.tlink` actions ("+2 more", "Show all time", "Clear search") get 48 pt hit areas.
    - **Count footers:** keep the board's "{n} movements / ledgers / clients / charges / transactions", from `totalElements` (Specs), although M3/M4 lists have none.

## D. States the canvas does not draw

39. **Lists** (Inventory report, Business loans, Client loans, both Charged loans tabs, General ledger, Transactions), with the M3/M4 patterns:
    - a skeleton on first open, on a tab's first visit and on a business switch;
    - rows dimmed to 70% while a search, period or filter change loads;
    - offline vs couldn't load;
    - an `InlineNotice` when a refresh fails with rows on screen;
    - "Couldn't load more · Retry";
    - empty precedence: search ("No results for “{q}”", Clear search), then filter ("Clear filters"), then period ("Nothing in this period", "Show all time"). That also covers Client loans' empty period, which the board doesn't draw.
    - Summary cards: hidden while loading and on error; shown on empty results ("RWF 0", the server's figure).

40. **Statements and Trial balance:**
    - a skeleton;
    - `ErrorStateView` with the period and filter controls still usable;
    - refetch keeps the old figures until the new ones land (Canvas 9 "Figures change");
    - empty: "Nothing in this period" with "Show all time" (balance sheet: "Show as of today");
    - a stale category (404 "Product category … does not exist"): drop the category, reload, and show "That category no longer exists." (new copy).

41. **Charge form** (board states plus):
    - the employee picker loading or failing inside its sheet;
    - loans failing: a StateCard with Try again in place of the loans card;
    - nothing left after the exact match: the drawn "No open loans found";
    - saving: the form locked behind the busy passcode sheet;
    - unknown outcome (45);
    - offline: M1's "Not saved yet." notice.

42. **Charged details:** users list failed or user gone: Charged by / Reverted by read "-" (portal). Revert in flight: the sheet is busy and back is ignored.

43. **Transactions PDF:**
    - "Creating PDF…" in the export sheet: generation can take long, so the request timeout is 60 s;
    - a server failure: a generic error toast, "Couldn't create the PDF. Try again." (new copy), never the doubled "Failed to generate PDF: Failed to generate PDF: …" text;
    - a download failure: the kit's error toast.

44. **Hub and business switch.**
    - With no readable row: a StateCard "No reports access" / "Ask the business owner to give your role access to reports." (new copy). The tab stays.
    - A business switch closes any open reports sheet, and pops the charge form without the discard prompt.
    - Every provider watches `activeBusinessIdProvider`.

## E. Permissions

45. **Gating table.**
    - Rules (M4):
      - hidden, never dimmed;
      - fail closed while scopes load;
      - keep the last answer while they reload after a switch;
      - core enforces nothing, so every route is guarded too.
    - **Hub:** each row needs READ on its alias from the MENU tree (2). Taps wait for the router's scopes with the Inventory hub's open-once-granted behaviour, as a new core file (`open_when_granted.dart`); the Inventory hub stays untouched.
    - **Inventory report:** READ `/reports/inventory-report`; Export needs EXPORT and rows > 0.
    - **Business loans:** READ / EXPORT `/reports/business-loans`, same rule.
    - **Client loans:**
      - READ `/reports/client-loans`;
      - EXPORT for Export;
      - the Charged loans row needs nothing more (portal: no permission).
    - **Charged loans** (`/reports/client-loans`):
      - READ: the screen and the details;
      - EXPORT: Export;
      - "+" Charge to employee: READ (portal), or CREATE if the owner says so;
      - Revert: no check beyond READ (portal), or UPDATE if the owner says so (question 1).
      - Build both as named gates (`ReportsGates.charge`, `ReportsGates.revert`), so the owner's answer changes one line.
    - **Charge form route:** the charge gate; without it, go to Charged loans.
    - **Statements:** READ on each alias; EXPORT for Export.
    - **Trial balance:** READ; no export at all.
    - **General ledger:** READ and EXPORT. Transactions and their PDF use the general-ledger alias.
    - **`reportsRedirect`**, chained after `inventoryRedirect`:
      - a route without READ goes to `/reports`;
      - `charged/new` without the charge gate goes to `charged`;
      - `transactions/:id` without general-ledger READ goes to `/reports`.
    - **Home:** `HomeGates.clientLoans` = `ReportsGates.clientLoans`.

## F. Risky technical points

46. **Pre-formatted amounts** (14).
    - One parser in `reports/shared`: `apiMoneyNumber(Object?)`:
      - a num as is;
      - a string with its `^[A-Za-z]{2,4}\s?` prefix, spaces and commas stripped (keep "-"), else 0.
    - Also `apiCurrencyCode`, `isZeroApiAmount` ("RWF -0" is zero) and `spokenApiMoney`.
    - Don't assume RWF: the code is the business currency.
    - Exports:
      - PDF cells keep the API string;
      - Excel and CSV get the parsed number, so a sheet can add them up, the same rule as the loans lists, whose amounts are numbers.
    - Number parsing in tests must cover "RWF 0", "RWF -0", "0", "1,200", the number 0 and null.

47. **String metadata.**
    - `Paged._numbers` silently drops the GL and transaction totals.
    - Add `Paged.rawMetadata` (`Map<String, Object?>`), `PagedItems.metadata` (taken from page 1, kept by append and by the load-more states) and `PagedState.metadata`, plus `metaNumber` / `metaText`. Existing numeric `metadata` stays, so M3/M4 callers are unchanged.
    - The summary dims with the rows on a query change.

48. **Server PDF download and share** (Transactions):
    - Call `GET …/export-to-pdf` with the screen's search, period, year and category, no page or size, with a 60 s timeout. Read `data` as the URL.
    - Download the bytes with `pdfHttpProvider` (token-less), with a 60 s timeout for this call. `absoluteHttpUri` resolves a relative URL.
    - Write the file to the temp folder as "Transactions for {ledger}.pdf" (translated, with file-name-unsafe characters replaced). Share it with `shareFile`, which gives the share origin on iPad; on Android, share_plus's FileProvider handles it.
    - The sheet's cancel aborts our requests; the server keeps generating, which is harmless.
    - Check one real URL's scheme on the dev API. Report `http://`; don't patch ATS or cleartext (M4 58).

49. **Exports without the `excel` package.**
    - `xlsx_writer.dart` (archive + xml) already covers Excel. No new package; pubspec stays unchanged.
    - Rows come from `fetchAllPages`, with the screen's query, size 200 and dedupe keys:
      - Business loans: `ledger_id|supplier_id`;
      - Client loans: `client_id`;
      - General ledger: `ledger_id`;
      - Charged loans: `id`.
    - Accounts payable and receivable page in memory: each page re-runs the whole query. Size 200 with 3 in parallel is fine. Never size=1e9 (on GL, page × size overflows an int).
    - **Statement PDF:**
      - a new device writer in the statements unit, built on `pdf` with `loadPdfTableFonts` (check that "–", "−" and the API's hyphen render);
      - A4 portrait, header with business name, report title, period and filters;
      - every group open, the check figures or result rows included;
      - multi-page with the header repeated;
      - built in the existing cancellable isolate.
    - The portal's version is a screenshot of the HTML table; ours is the same data laid out like the screen.

50. **Nested and accordion lists at the largest text size.**
    - **Statements:** names wrap; when a name and its amount no longer fit on one line, the amount moves under the name, right-aligned.
      - The chevron stays leading at 20 pt.
      - Accordion rows are at least 48 pt, full-width hit.
      - Expand / Collapse all is a 48 pt text button.
      - `AnimatedSize` 200 ms; at once under Reduce Motion.
      - Each group header is one Semantics button: "{group}, {total}", expanded or collapsed.
    - **Client loans:** the loan panel lines (amount, date, server) stack. "+N more" announces the hidden count and toggles `aria-expanded`. Focus stays on the toggle after expanding.
    - **Trial balance:** the Debit/Credit grid drops under the name.
    - **Charge form:** loan rows stay one checkbox each, with the row's text as the label. Select all is a tri-state checkbox.
    - **Summary figures:** 2 columns become 1 at accessibility sizes. Values never shorten; they scale down only within the cell.

51. **Exact employee matching** (3). Also:
    - the seller sent is the picked name, so a renamed user can get fewer loans than the id rule could keep (the server's filter uses the stamped name). Accepted and listed;
    - loans load with `page=1&size=10000` (portal); fetch the next page if `last` is false.

52. **Partial-success charge results.**
    - `skipped` empty: toast and go (31).
    - Otherwise, the result sheet:
      - "Loans charged: N" or "No loans charged";
      - Total charged (`totalCharged`) when N > 0;
      - "Loans not charged: k", each with client · sale · amount and the server's reason;
      - View charged loans only when N > 0, and Close.
    - After Close the form stays and its loans reload: charged ones leave, skipped ones stay ticked.
    - `POST /core/loan-charge` and `/revert` are not idempotent and have no client id:
      - `ApiRun.run`, never `runRetrying`;
      - lock while saving;
      - no automatic retry.
    - **Unknown outcome** (timeout or a drop after sending): "We couldn't confirm it was saved. Check the list before trying again." (M4 copy). Nothing closes, and the loans or charges reload behind. A blind retry is safe: a charged sale gives 409 "owes nothing", and a reverted charge gives 409 "already reverted", which is handled as in 10.

53. **Invalidations.** After a charge or revert, bump `reportsChanged(clientLoans, chargedLoans)`; Client loans and both Charged loans tabs watch it. The form and the revert flow never import list providers (M4 critic 57). Home's credit figures refresh on their own reload; integration-review checks that.

54. **Router.**
    - Declare `charged` before any `:param`, and `new` as a child of `charged`.
    - Read `?tab=` on every route update (M3 lesson 64).
    - The Reports tab re-tap scrolls to top first, then pops to the hub (Canvas 9).
    - A temporary test confirms that `go(Routes.clientLoans)` from Home leaves Reports selected, and that the charge form slides over the tab bar and back.

55. **Three date formats:**
    - Inventory `date` is ISO UTC;
    - loan-charge and client-loan instants are wall-clock in the business zone;
    - `voucher_date`, `businessDate` and `transaction_date` are LocalDate;
    - every "today" is the business date T.

## G. Parallel build hygiene

56. **Shared files** (also edited by M5, M7 and M8 at the same time): `core-plumbing` alone owns `app_router.dart` (+ `.g`), `placeholder_screens.dart`, `gates.dart`, the ARBs and the generated l10n.
    - Its edits there stay small and grouped:
      - one `// Reports (M6)` block of `Routes` constants;
      - the Reports branch routes;
      - `reportsAccessProvider` + `reportsRedirect`;
      - one added link in the redirect chain;
      - one `ReportsGates` class appended;
      - one contiguous block of `rep*` keys at the end of each ARB.
    - pubspec stays unchanged.

57. **Additive changes only to shared core widgets** (`filter_sheet`, `filter_bar`, `export_sheet`, `message_sheet`, `hub`, `checkbox`): optional parameters with today's defaults, so M3/M4 callers render pixel-identically. They have one owner, `reports-kit`.
    - Prefer new files (`summary_figures.dart`, `choice_list_sheet.dart`, `date_range_editor.dart`, `open_when_granted.dart`) over edits.
    - `date_picker_sheet.dart`, `tokens.dart`, `type.dart` and the eight private `_FadeIn` copies stay untouched. Report-only styles live in `reports/shared/presentation/rep_styles.dart`; the StateFadeIn promotion waits for M9.
    - The `kind=ALL` category lookup is added in `core/lookups` (new request + provider). The inventory one stays where it is; no move, no shim.

58. **Strings.**
    - `core-plumbing` adds every M6 key up front, prefixed `rep`:
      - en verbatim from the boards and the extracts' copy, plus this critic's new copy;
      - fr and rw as drafts;
      - ICU plurals for movements, ledgers, clients, loans, charges and transactions.
    - Other units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`.
    - `integration-review` merges them with `design/scripts/merge_fragments.py`.

59. **Code generation.**
    - Only `core-plumbing` runs `build_runner` and `gen-l10n`.
    - Every other unit writes Riverpod providers by hand.
    - Temporary tests live in a scratch copy and are deleted once they pass.

60. **Shared reports data** (`lib/features/reports/shared/data`, written by `core-plumbing`):
    - the client-loans and loan-charge models and requests, used by three units;
    - the reports repository, with GETs retried on connection errors only and the two POSTs never retried;
    - `reportsChanged`;
    - `api_money`;
    - the label maps (voucher types, operations, server strings).
    - Feature units import these and core only, never each other.

## Questions for the owner

1. **Who can charge loans to an employee and revert charges** (open on the Specs board).
   - On the portal, anyone who can open Client loans can do both, and the server checks nothing.
   - Asking for Create and Update only works if roles can be given those rights on Client loans. The portal never asks for them there, so today no role may have them, and nobody could charge or revert in the app until roles are updated.
   - Options:
     - copy the portal: viewing Client loans is enough (recommended for now; tighten once the roles have the rights);
     - charging needs Create and reverting needs Update on Client loans (both move money between accounts).

2. **The general ledger's "Ledger balance" total** (open on the Specs board).
   - The portal shows it above the list, but it adds every ledger's balance together (incomes, expenses, assets), so the figure means nothing.
   - Options:
     - leave it out (recommended);
     - show it as the portal does.

3. **Business loans row titles.**
   - The portal titles each row with the ledger, so with the usual single "Accounts Payable" ledger every row reads the same. The approved board shows supplier names, and the API returns the supplier on every row.
   - Options:
     - supplier name as the title, ledger in the line under it (recommended);
     - ledger name only, exactly as the portal shows.
