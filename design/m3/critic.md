# M3 critic: Orders and Clients (Canvas 3)

This compares the five M3 extracts (`canvas-lists.json`, `canvas-detail.json`, `canvas-clients.json`, `contract.json`, `reuse.json`) with:
- the boards;
- the Live app;
- the owner's decisions and BUILD_PLAN;
- the portal (`a583312`, plus `560d658` and its parent);
- umo-pos-service (`a31d158`);
- the app on `origin/main` (`9d098d9`, M0–M2 merged).

Spot checks made for this review:
- Portal:
  - the `560d658` diff, which removed the `pay-credit-sale` call, "receive payment", "preview & print receipt", the `OrderDetailsModal` import and "view details";
  - `git grep` on main: `PayCreditForm`, `InvoicePreviewModal` and `OrderDetailsModal` are defined but mounted nowhere;
  - `/orders/details/[id]` still exists, but nothing links to it.
- Service:
  - `PayCreditSaleRequest` and the controller: no `@Valid`;
  - `payCreditSale`: idempotent on `id`;
  - `LoanPaymentClaimService.confirm`: the 409 "now owes";
  - the `VoucherRepository` sales query: `creditPaymentStatus` is a `LIKE '%…%'`;
  - `DocumentType`: SV-, CSV- and others are separate series;
  - `VoucherResponse`: `unpaidAmount` is omitted unless > 0;
  - credit sale creation: `unpaidAmount` = total;
  - `templates/sales-receipt.html`: no paid or credit lines;
  - `OpenHtmlToPdfUtils`: 90 mm wide, height capped at 1000 mm.
- Boards and specs:
  - Canvas 3 `Main.dc.html`: the filter sheet's Product group (lines 460–462), and the sale and Clients layers at z 4 over the tab bar;
  - Canvas 3 Specs: "Receipt", "Infinite scroll", "Who sees what" and "Fixed";
  - Canvas 4 Specs: "Pushed screens … cover the tab bar";
  - Canvas 9: "Push to a detail", "What doesn't move", "New items arrive" and "Money saved";
  - the Live app: the Inventory row `'Orders', '5 open'` and Home's Open tabs link.
- App:
  - the router: Settings on the root, the Orders placeholder in the Inventory branch, `PlaceholderInventoryRoot`'s Orders row;
  - `open_tabs.dart`, the `showPasscodeSheet` / `confirmWithPasscode` API, and `Period.applyTo`;
  - `pubspec.lock`: `archive`, `xml` and `uuid` are transitive.
- Rendered: `ListFiltered` (Closed with two filters) at 393 × 852, which matches the lists extract.

Each point gives the gap and a recommendation. Points marked **Owner** need the owner (questions at the end). Everything else is settled by the sources: where they disagree, the latest statement wins.

## A. Where the extracts disagree with each other

1. **Tab bar under the sale screen and Clients. Owner.**
   - The two extracts disagree:
     - `canvas-detail.json` G1 says follow the board and use the root navigator, as M2 did for Settings;
     - `canvas-clients.json` G1 says keep the tab bar.
   - The sources disagree too:
     - Canvas 3 draws both layers over the tab bar (z 4);
     - Canvas 4 Specs say "pushed screens … cover the tab bar";
     - Canvas 9 (29/11, the latest) says "Push to a detail (orders, products, vouchers, customers…) … The tab bar stays" and "only full-screen forms cover it". The decisions file records this.
   - M2's `PushedScaffold` defaults to keeping the bar. Settings was an exception because both shells open it.
   - Recommendation: keep the tab bar. Put both routes as children of `/inventory/orders` in the Inventory branch, with Inventory selected.
   - On the sale screen:
     - the Receipt / Receive bar sits directly above the tab bar, with padding 12 16 12 instead of 34 at the bottom;
     - the scroll ends 24 pt above that bar;
     - the toast rises above the action bar, not at 104.
   - This sets the rule for every pushed screen in M4–M8, so confirm it once (question 4). If the owner picks the boards, it is a one-line `parentNavigatorKey: root` change per route.

2. **The receipt's source.**
   - `reuse.json` proposes building the slip on the phone (`ReceiptData`, `ReceiptSlip`, `buildReceiptPdf`). `canvas-detail.json` and Canvas 3 Specs say "The sale's preview PDF shown in a sheet".
   - The board's slip is a stand-in: a hard-coded "Kigali Heights Lounge" and address, and "Thank you. Murakoze.". The app's `Business` model has no address.
   - Recommendation: show the server PDF (`sale.preview`). Do not build `ReceiptData` or a device slip.

3. **The receipt is not stale after a payment.**
   - `canvas-detail.json` G16 says that after Receive payment the PDF "still shows the old Paid / On credit figures".
   - It doesn't: `sales-receipt.html` prints only the business, number with barcode, dates, client, items, discount and total. It has no paid, credit or status lines. The contract is right.
   - Drop G16 from the backend report.
   - Report this instead: the template prints `quantity.intValue()`, so a 0.5 kg line prints as 0.

4. **The portal's Open/Paid details modal is not mounted.**
   - `canvas-detail.json` (obsolete list, and its `portalVsCanvas`) says the portal's tables open `OrderDetailsModal`. On `a583312` nothing imports it: `560d658` removed it together with "view details". The contract is right.
   - Consequence: the details sheet's content comes from the approved canvas and the facts in the portal's table columns. Keep it as approved (decision 28/11 names the sheet and its content).

5. **The filter sheet has a Product group.**
   - The contract's `products.app` says "Canvas 3's filter sheet board shows no Product group at all". `Main.dc.html:460-462` draws it: a caps "Product" header and an "Any product" card row with a chevron.
   - Build it, as `canvas-lists.json` says (see 23).

6. **Clients can be sorted A–Z.**
   - `canvas-clients.json` G2 says the board's A–Z order "can't be kept". The contract shows that `GET /core/client` without page/size returns every client of the active business.
   - Recommendation: do what the board does.
     - Fetch the whole list once, unpaged. Fetch it again on pull to refresh, after a save or delete, and on a business switch.
     - Sort by name, case-insensitively.
     - Filter on the phone exactly as the board does: name, phone, email and TIN, lower-cased with whitespace removed.
     - The footer is the count of shown rows ("6 clients").
   - That means no server search, no paging and no debounce: the list filters as you type, as drawn.
   - A bar's client list is small. Even a few thousand rows are fine in a lazy list. Nothing is kept after leaving the screen.
   - The unpaged search skipping email doesn't matter, because search is local.

7. **Where T comes from.** `canvas-lists.json` describes T as worked out from `cutoffTime` + timezone. M2 settled T = `currentBusinessDate` from `GET /core/business-day` (M2 critic 16). Use `businessDateProvider` as built.

8. **Status chip colours.**
   - `canvas-lists.json` adds new tones. `canvas-detail.json` G17 changes the warning text colour app-wide.
   - Recommendation: add `ChipTone` caution (#92400E on #FFFBEB) and successSoft (#166534 on #F0FDF4) for Canvas 3 and later. Leave Home's existing tones alone, since M2 matches Canvas 2.

9. **Status filter casing.** `canvas-lists.json` says the API needs "Partially Paid" with a capital P. The query is `LOWER(status) LIKE LOWER('%…%')`, so case doesn't matter. Send the API names anyway, and see 12 for the real problem.

## B. What the canvas shows vs what the API and portal return

10. **Sale and tab numbers carry prefixes.**
    - Voucher numbers are `SV-1047` and `CSV-12`, in separate series (`DocumentType`). So `SV-12` and `CSV-12` can both exist, and stripping the prefix makes duplicates. Draft numbers are `SD-<n>` or the terminal's own.
    - Recommendation: keep the board's words with the API value verbatim. Settled; no question.
    - Examples:
      - "Sale SV-1047" in the sale title and Closed rows;
      - "No. SD-1058" for drafts;
      - "for Sale CSV-12" in the loan-payment hint;
      - `Sale-SV-1047.pdf` for the receipt file.

11. **"Payments so far by MoMo" has no source.** `payments[]` is sent only for split sales, and a credit sale's `account` is the client's debtor ledger. Show "Credit" with no hint.

12. **The "Paid" credit-status filter returns every credit sale. Owner.**
    - `creditPaymentStatus` is a contains match, and both "Unpaid" and "Partially Paid" contain "paid". No value selects only fully paid sales.
    - With the Paid chip, the list and its "Show N sales" count would include unpaid sales showing red Unpaid chips.
    - The portal has the same bug.
    - Recommendation (question 2): leave out the Paid chip, keep Partially paid and Unpaid (both exact in practice), and report it to the backend.

13. **The category filter cuts each sale down to that category.**
    - Each row's items, amount and discount become that category's share. `GET /core/voucher/{id}` then shows the full sale. This is portal parity, so keep it.
    - The export inherits the trimmed amounts, as on the portal.
    - Recommendation: while a category filter is applied, the sale screen must not prefill from the row. It would show trimmed items, then jump. Show the skeleton until `GET /core/voucher/{id}` lands.

14. **Old credit sales with no `unpaidAmount`.**
    - The response omits `unpaidAmount` when it is null or 0. The service's own rule (`remainingOf`) treats null as the full total.
    - Recommendation: `unpaid = unpaidAmount ?? (type == CREDIT_SALES && status != 'Paid' ? amount : 0)`. This drives "still to pay" and Receive, so a legacy unpaid sale doesn't read as settled.

15. **Known API limits** (Canvas 3 Specs "reported, not fixed"):
    - a split-paid credit sale comes back as `SALES` with no status, so no Credit chip and no Receive;
    - credit sales never report `returnedQuantity`.
    - Build to the API as it is and list both in the M3 report.

16. **Quantities and units.** Quantities can be fractional, with units such as pc, g or kg.
    - Open rows: "6 items" is the sum of quantities when every line is in pc (or has no unit); otherwise the number of lines.
    - Sale screen: "· N units" only when every line is in pc.
    - Item lines:
      - whole numbers as drawn ("6 × RWF 1,800");
      - otherwise up to 3 decimals with no trailing zeros, and the unit when it isn't pc ("0.5 kg × RWF 6,000").
    - Plurals go through the ARB files ("1 item").

17. **Paid amounts.**
    - Port the portal's `settlementOf` once, in `orders-data`, and use it for the Paid row, the details sheet and the export.
    - Board rules that stay:
      - split parts show amount + tip, so the parts add up to Handed over (G8);
      - credit bills have no "Paid on the bill" line (G9);
      - the loan hint is `accountName · Paid by X · for Sale {voucherNo} · {tabName}`, with item amounts only when a claim covers several sales (G10).

18. **Clients with no phone.**
    - Every business has a system "Walk In Customer" with no phone. The portal lists it, so list it too.
    - Its row shows the name only, with the "WI" avatar. Its sheet shows "Not added" rows and no Edit or Delete (`systemGenerated`).

19. **A deleted client's phone stays taken.** The 409 duplicate check counts soft-deleted clients, so "A client with … already exists." can point at a client nobody can see. Keep the canvas copy and report it to the backend.

20. **Client form rules.**
    - Canvas rule: digits with an optional leading +, at least 10 characters. Short numbers saved through the portal exist.
    - Run the phone check only when the phone was changed (new client, or edited on Edit). Send it with spaces and hyphens stripped.
    - `PUT /core/client/{id}` replaces all five fields. Always send every field, with null for empty optional ones; the portal sends "".

21. **Deleting a client who still owes money.** The server doesn't check for unpaid credit sales; neither does the portal. Add no extra warning (portal parity) and mention it in the backend report.

22. **Masked phones.** "078•••2145" for 10-digit numbers, "+250•••2145" for + numbers, and short numbers as stored. Screen readers hear "phone ending 2145" (new string), never the bullets.

23. **Product filter picker.**
    - Product search covers the name and code only, not variant names or barcodes. The filter value is the variant name for products with variants, otherwise the product name. The portal only offers the 10 newest products.
    - Recommendation:
      - page `GET /core/product?search=` in a picker sheet;
      - list a product with variants as one row per variant;
      - send the picked name.
    - Scan: Specs say "search and scan", but there is no barcode lookup. Build search only in M3, and add scan with M4's shared scanner once barcode matching is designed for purchases.

24. **Server and payment-mode filters are contains matches.** "Cash" also matches "Petty Cash", and the Server options are every user assigned to the business. This is portal parity; no workaround.

25. **Earlier-day mark on every older row**, Closed included, and on every row under Yesterday. Specs list it as an explicit fix ("Earlier day on every older row"). Keep it.

26. **Count at the end of a list.** Specs say "the list simply ends after the last row … (user's call)", which is later than the decisions note "count at the end". Orders has no count line. Clients keeps its drawn "6 clients" footer.

## C. Contradictions between boards, Live app, decisions and BUILD_PLAN

27. **BUILD_PLAN M3 "edit sale (PUT …/sales)" is superseded.**
    - Decision 28/11 and Specs say "No Edit and no Delete". Build neither.
    - Correct the BUILD_PLAN line when M3 merges. This critic is read-only.

28. **BUILD_PLAN open question 1 has the wrong premise. Owner.**
    - BUILD_PLAN says "the portal has no wired endpoint … posts nothing". Three things are true instead:
      - `PayCreditForm` itself posts nothing, but `closed-orders.tsx` posted `pay-credit-sale` until `560d658` (14 Nov);
      - the endpoint is live on `a31d158` and the retail POS calls it;
      - it is idempotent when the client sends an `id`.
    - The real risk is elsewhere. Bar staff take loan repayments on the POS as loan-payment claims, which wait for a manager to confirm. `pay-credit-sale` ignores pending claims. If the owner records the same money in the app, the claim's later confirmation fails with 409 "Bill … now owes …, less than the … declared". Charged loans (Reports) do check pending claims; this endpoint doesn't.
    - The portal removed the action on purpose, and the 29/11 rule is "show only what the portal shows".
    - Recommendation (question 1): build Receive fully, but keep the button hidden behind one constant, `kReceiveCreditPayment = false`, until the backend handles pending claims. Never show a disabled Receive.

29. **The portal shows no sale screen, receipt or details sheet any more.** Since `560d658`, nothing links to them.
    - On 28/11 the owner approved the sale screen, Receipt and the details sheet knowing that. All canvases were re-accepted on 29/11, and BUILD_PLAN lists "receipt viewer with share and print".
    - Keep all three. Only Receive is open (28).

30. **Header layout.**
    - Decisions mention earlier headers: search, Clients and Export in the bar, and the filter button left of the period row.
    - The final board has the back button, "Orders" and the Clients circle in the bar. The period sits at the left of the next row and Export is an icon at its right. Search is full width, and on Closed the filter button sits to its right.
    - Follow the board, as `canvas-lists.json` does.

31. **Canvas 9 "New items arrive · Orders (auto-refresh)".** Neither Canvas 3 nor the portal has auto-refresh. Leave it out. Lists reload on pull to refresh, on a period, search or filter change, and when coming back from a sale after a payment.

32. **Receive's ending (if it ships).**
    - Use the board's: the busy line "Recording the payment" in the passcode sheet, then the sheet closes and the toast shows.
    - Canvas 9's "Passcode confirm" (the sheet closes and the action runs) agrees with it. Its "Money saved" check animation is for form saves.

33. **Passcode sheet copy.**
    - Use the shared sheet's later wording, "Wrong passcode. Please try again.", and its "Forgot passcode?" link (Canvases 5–8; M2 built `onForgot`).
    - Settle delay: 220 ms.
    - This applies to both Receive and Delete client.

34. **Control shapes.**
    - Empty-state actions ("Clear search", "Clear filters", "Try last 7 days") are drawn 44 pt and fully rounded. Build them as 48 pt tinted buttons with radius 12, under the owner's "no fully rounded controls" rule. M2's Home empty button does the same.
    - Selection chips keep radius 20, like M2's Purchase pill.
    - Clients' "+" uses the 44 pt pushed-bar action of Canvases 4–8 in a 48 pt target. Canvas 3 draws it at 40 pt.

35. **Inventory entry.**
    - The Inventory hub stays a placeholder until M4. M3 adds three things to the placeholder's Orders row:
      - a translated title;
      - the READ /orders gate;
      - the "{n} open" note from `openTabsCountProvider`, hidden at 0, on error and while unknown, like Home's badge.
    - Home's Open tabs already calls `context.go('/inventory/orders')`, and Open is the default tab, so Home needs no change.

36. **Names are never truncated.** The boards ellipsise row titles, sheet titles and client names. All of them wrap. Amounts never wrap.

37. **Smaller settled points:**
    - the custom period label is the span only, "23/11 – 27/11" (M2);
    - Clients' search gets the same clear button as Orders' (one search field);
    - Canvas 9's large-title collapse applies to Clients (a pushed list), not to the sale screen (drawn without it);
    - Close on Edit client returns to the list, and Save returns to the Client sheet (board, G12).

## D. States the canvas does not draw

38. **Lists:**
    - the skeleton on first open, on a tab's first visit and on a business switch;
    - search, filter and period changes dim the old rows to 70% instead;
    - offline vs couldn't load: offline only for `isOfflineError`;
    - a failed refresh with rows on screen: `InlineNotice` above the card;
    - load-more failure: "Couldn't load more · Retry";
    - empty precedence: search, then filters, then the tab's card.
    - "Try last 7 days" shows only when the period is Today or Yesterday.

39. **Filter sheet:**
    - while lookups load: chip skeletons per group;
    - a failed lookup: `InlineRetry` in that group;
    - a failed count: the button reads "Show sales" and still applies;
    - a closed sheet discards the draft without asking (nothing typed).

40. **Details sheet:**
    - no items: leave out the items card and keep Bill;
    - the sheet is a snapshot and doesn't follow list refreshes.

41. **Sale screen:**
    - prefill from the row, except under a category filter (13);
    - a skeleton when opened without row data;
    - 404: "This sale is no longer available" with Back (new copy);
    - 403 after a business switch: pop to Orders.

42. **Receipt sheet:**
    - while the PDF loads: a slip-shaped skeleton, with Share and Print off;
    - download failure: `InlineNotice` with Try again;
    - no `preview`: "This sale has no receipt yet." and no Share or Print.

43. **Receive payment** (built even while hidden):
    - while modes load: chip skeletons; on failure, `InlineRetry`;
    - no modes: the button stays off;
    - tapping with no mode chosen: error haptic and "Choose how they paid." (new copy, G21);
    - 400 "cannot exceed": reload the sale, keep the sheet, show the "more than" line with the new balance;
    - offline or 5xx after the passcode: reopen Receive with the same values and id, and a danger notice "Not saved. Nothing was recorded.";
    - timeout: retry only with the same id.

44. **Clients:**
    - list: skeleton, offline, error and empty (practically never, because of Walk In Customer);
    - form: saving, offline (M1's "Not saved yet." copy), 400, 403, 404 and 409 mapping;
    - delete refused (403 or 404) or offline: shown in the passcode sheet's error line;
    - a business switch closes any open client sheet, form or passcode sheet.
    - New copy is needed for: the Clients offline body, the empty state, the 404, "Choose how they paid." and "phone ending {n}". The en wording comes from the extracts; fr and rw are drafts.

## E. Permissions

45. **Gating table** (hidden, never dimmed; the portal's aliases):
    - **Inventory "Orders" row, the `/inventory/orders` route, Home's Open tabs and its count:** READ `/orders`. Without it the route redirects to the Inventory hub.
    - **Closed tab:** READ `/orders`, the same as the page.
    - **Export:** EXPORT `/orders`, and only while the current list has at least one row (portal). The boards draw it in every state; the product rule wins.
    - **Clients button and route:** READ `/orders/clients`.
    - **Clients actions:**
      - CREATE: "+";
      - UPDATE: Edit client;
      - DELETE: Delete client.
      - Edit and Delete are never shown for `systemGenerated` clients.
    - **Receipt:** no scope.
    - **Receive:** no scope (Specs: "not scope-gated there"), subject to 28.
    - **Search and filters:** not gated.

46. **No server enforcement.** core and admin check no scopes, so hiding is the only protection. Guard the routes too, not just the buttons.

47. **While scopes load.**
    - Fail closed: hide gated actions while the check is pending, as M2's bell does.
    - Keep the last answer while scopes reload after a switch (M2's `HomeAllows` behaviour, promoted to core).

## F. Export

48. **Formats.** All are built on the phone, then shared through the system share sheet.
    - **PDF** (the `pdf` package):
      - an A4 grid like the portal's: title, a leading "#" column, a dark header row;
      - with Inter embedded from `assets/fonts`, because Helvetica has no −, • or curly quotes.
    - **CSV:** with a UTF-8 BOM.
    - **Excel:** a minimal hand-written `.xlsx`:
      - one sheet, "Sheet1";
      - a header row;
      - numbers stored as numbers;
      - zipped with `archive` and written with `xml`, both already in `pubspec.lock` as transitive dependencies of `pdf`. Make them direct dependencies at the locked versions, so nothing new is downloaded.
      - The `excel` package stays out (CLAUDE.md: "export Excel another way").
    - No question needed.

49. **Data.**
    - Use the tab's current query (period, search, filters) and page through at size 200.
    - Never copy the portal's `size=1000000000` with the current page kept: exporting from page 2 or later exports nothing there.
    - Build the file in an isolate, passing Inter's bytes in. Show "Preparing" on the button. Cancel when the sheet closes. Show an inline error and share nothing on failure.

50. **Columns.**
    - Open: No, Date (+ " Earlier day"), Tab, Items, Total Amount, Server.
    - Closed: No (+ Credit / Returned text), Date, Tab, Payment Mode, Items sold, Total Amount, Server.
    - Paid: **Owner**, question 3. The portal's file has no amount, payment mode or Declared column, only because those table columns have no accessor key.
    - Values:
      - items as "2 pc x Primus 72 cl = 3,000", joined with ", ";
      - amounts as numbers in CSV and XLSX, in full in the PDF.
    - File names are the portal's titles ("Open Orders", "Paid Orders", "Closed Orders") in the app language. Exports are not printed slips.

51. **Sharing.**
    - `SharePlus.instance.share` with `XFile.fromData` and `fileNameOverrides`.
    - Pass `sharePositionOrigin`, because the share sheet crashes on iPad without it.
    - The format choice is remembered for the session only.

## G. Receipt: view, share and print on iOS and Android

52. **Download.**
    - `preview` is an absolute URL on the file service's host, outside the gateway. The portal loaded it with no token.
    - Use a plain Dio with no auth or refresh interceptors, `responseType: bytes`, and a 20 s timeout.
    - The host and scheme are unknown. During integration, check one real `preview` from the dev API.
    - If it is `http://`, iOS App Transport Security and Android's cleartext policy will block it. Report that and ask before adding a platform exception.

53. **Display.**
    - Rasterise the PDF (`Printing.raster`) at the slip's width (337 pt) inside the board's slip frame. The page is 90 mm wide, not 80 mm.
    - It is one image labelled "Receipt for Sale SV-1047, RWF 9,500".
    - The slip is the server's English PDF, as the rule on printed slips requires. Only the sheet chrome is translated.

54. **Share and print.**
    - **Share:** the PDF bytes as `Sale-SV-1047.pdf`.
    - **Print:** `Printing.layoutPdf` with the PDF's own page format. That opens AirPrint on iOS, and the Android print service on Android, including "Save as PDF".
    - Bar thermal printers (ESC/POS over Bluetooth, which the bars POS uses) are not reachable this way. Specs say "system print", so this is in scope as is. Mention it in the M3 report; no question.
    - Neither plugin needs Info.plist or manifest changes.

## H. Risky technical points

55. **Paged lists keep their rows while the query changes.**
    - A Riverpod family keyed by (tab, period, search, filters) has no previous value for a new key, so it would show the skeleton instead of the 70% dim (M2 critic 39).
    - Build one generic `PagedController<T, Q>` that holds the query in its state:
      - keyed by `activeBusinessId`;
      - an epoch or cancel token so a slow old page never lands over a newer one;
      - `refresh()` returns page 1's future for pull to refresh;
      - de-duplicates by id when appending pages.
    - Keep one controller per tab, so a tab keeps its rows and scroll position while you visit another, a sale or Clients.
    - Leave `OutOfStockNotifier` as it is (M2 works).

56. **Slivers.** Orders and Clients need a `CustomScrollView`:
    - the header slivers (tabs, period row, search, chips) start at status bar + 56;
    - the rows sit inside a white radius-20 card (`DecoratedSliver`), with the first and last rows clipped and "Loading more" 16 pt below the card;
    - the 132 pt top fade, pull to refresh with its haptic, and closing the keyboard on drag are kept.
    - Today's scaffolds use a non-lazy `ListView`.

57. **Moving shared pieces out of features.**
    - Several pieces are generic but live in feature folders:
      - `HomeAllows` and the gates, the size=1 decoder and the retry runner (Home);
      - `openTabsCountProvider` (Home);
      - `BigInputField`, `GuidanceLine`, `KeyboardBar`, `phone_rules` and `masked_phone` (auth).
    - Move them once, in one unit, and leave `export` shims at the old paths so no M1 or M2 file changes. M1 and M2 screens must stay pixel-identical. These are moves, not edits.

58. **Never a sheet on a sheet.**
    - The flows are:
      - Receive → Passcode, and Cancel returns to Receive with the amount, mode and id kept;
      - Client → Edit form or Delete passcode, and Cancel returns to Client;
      - Filter → Product picker → back to Filter with the draft kept.
    - Add one `runSheetFlow` helper. It waits for the close animation before opening the next sheet, and sheets return a "next step" result.

59. **Verifying the passcode and acting in the same sheet.**
    - Add a public `verifyPasscodeThen<T>(passcode, action)` that returns a `PasscodeCheck<T>`. Then the busy line ("Recording the payment", "Deleting") and server errors stay inside the sheet, as drawn.
    - A wrong passcode is a 401, so each wrong try costs one token refresh and replay (M2 critic 43). It is harmless.

60. **`pay-credit-sale`:**
    - Validation:
      - there is no `@Valid`, so a missing amount or `accountId` is a 500: validate both on the phone;
      - the "remaining" in its 400 message is a raw BigDecimal: map it to app copy after reloading the sale.
    - Idempotency: generate one UUID per payment (make `uuid` a direct dependency at its locked version) and reuse it on every retry of that payment. Never retry automatically.
    - The response has no items: re-read the sale afterwards.
    - Invalidate the sale, the Closed list and its count, and Home's daily report.

61. **Timestamps.** `createdOn` and `settledOn` are "yyyy-MM-dd HH:mm:ss" wall-clock times in the user's JWT timezone. Parse them as local and never convert zones. The time is characters 11–16, as the portal does.

62. **Live counts and search.**
    - "Show N sales": a size=1 call, debounced 250 ms, cancelling the previous call.
    - Orders search: 300 ms after typing stops, cancelling the call in flight, trimmed on the phone (the sales endpoint doesn't trim).
    - `GET /core/ledger/sales-accounts` computes every balance on each call: load it once per sheet opening.

63. **Business switch and rollover.**
    - Every M3 provider watches `activeBusinessIdProvider`. An open sale, client or sheet from the old business closes, because it would answer 403 or 404.
    - When T rolls over, the Today preset rebases and the earlier-day marks recompute. The Orders period is its own per-business session value, separate from Home's.

64. **Going to `/inventory/orders?tab=open` when Orders is already open.** The page is reused, so read the tab from the route on every update (`didUpdateWidget`), or the tab won't switch.

65. **Accessibility:**
    - the tabs form a tab list, each tab "Open, tab, 1 of 3, selected";
    - 48 pt targets around the 44 pt and 40 pt drawings;
    - one merged label per row;
    - "+RWF" and "−RWF" are read as "plus" and "minus";
    - the count button, empty cards and "Loading more" are live regions;
    - at the largest text size, two-button bars stack and key-value rows stack.

## I. Parallel build hygiene

66. Single owners for the hot spots:
    - `app_router.dart`, the ARB files, `pubspec.yaml` and `.lock`, and the moved Home and auth files each have exactly one owner (`core-plumbing`).
    - `core-plumbing` adds every M3 ARB key up front: en verbatim from the boards, fr and rw as drafts, with ICU plurals.
    - Other units add missing keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`.

67. Code generation:
    - Only `core-plumbing` runs `build_runner`.
    - Every other unit writes providers by hand, with no `@riverpod`.
    - `integration-review` merges the fragments and runs `gen-l10n` and `flutter analyze` once.

68. Units that build on each other's files:
    - `core-plumbing` creates the screen stubs the router needs;
    - `orders-data` creates the sheet entry points with model-typed signatures;
    - each is then handed to its owner.
    - Temporary tests live only in a scratch copy and are deleted after they pass.

## Questions for the owner

1. **Receive payment on unpaid credit sales.**
   - The endpoint is live and safe to retry. The portal removed the button on 14 Nov.
   - Recording a payment here doesn't check loan repayments that servers took on the POS and are still waiting to be confirmed. Recording the same money twice makes that confirmation fail later.
   - Options:
     - build it but keep the button hidden until the backend handles that (recommended);
     - turn it on now;
     - leave it out entirely.

2. **The "Paid" option in the Closed filter.** The API matches by "contains", so "Paid" also returns Unpaid and Partially paid sales. The portal has the same bug.
   - Options:
     - offer only Partially paid and Unpaid until the backend fixes it (recommended);
     - keep all three, as the portal does.

3. **What the Paid (bills) export contains.** The portal's file has only No, Date, Tab, Items and Server: no amount, payment mode or Declared column.
   - Options:
     - export what the Paid list shows, adding Payment mode, Amount handed over and Declared (recommended);
     - copy the portal's five columns.

4. **The tab bar on screens opened from a list** (the sale screen and Clients now; product, purchase, voucher and other details later). The boards draw them over the tab bar. The Motion canvas says the tab bar stays and only full-screen forms cover it.
   - Options:
     - keep the tab bar, with the sale screen's Receipt bar sitting just above it (recommended);
     - cover the tab bar, as the boards draw it.
