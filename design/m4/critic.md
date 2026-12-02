# M4 critic: Inventory (Canvas 4)

This compares the seven M4 extracts with the sources they were built from:
- the extracts: `canvas-products.json`, `canvas-product-forms.json`, `canvas-purchases.json`, `canvas-movements.json`, `contract-products.json`, `contract-purchases.json`, `reuse.json`;
- the boards in `umo-canvas4/project` and their `inv.css`, Canvas 0 Fields, and Canvas 9 Spec;
- the Live app (`umo-live/project/inventory`, `home`);
- the owner's decisions (the 29/11 navigation bullets win over the 28/11 Canvas 4 paragraph), `umo-bars-portal-api-only.md`, BUILD_PLAN M4 and its open questions, and M3's `DESIGN.md`;
- the portal (`a583312`) and umo-pos-service (`a31d158`);
- the app on `origin/main` (`d9b57e6`, M0–M3 merged).

Spot checks made for this review:
- Boards:
  - `Main.dc.html` renderVals: 8 rows, Orders' note '5 open' and every other note empty; the four quick actions with `.qplus`. The Live copy differs only in the Orders href (`/orders/Main.dc.html`).
  - The `PER` preset arrays on `Purchases`, `Returns` and `Movements` disagree (see 8).
  - `inv.css` `.fld`: 56 pt, r16, white, inset 1 px `#A1A1AA`, 2 px `#2563EB` on focus, 2 px `#B91C1C` on error.
  - Canvas 0 `Fields.dc.html`: "control border 3.25:1", a stepper with a typed quantity between − and +, and "+12 / +24 crate" preset chips.
  - `Specs.dc.html`: every section, including "Export PDF, Excel, CSV or HTML", "Type has no filter in the API", "the server needs exactly one whole unit" and the two open questions.
  - Canvas 9 `Spec.dc.html`: "Full-screen form … Rises from the bottom … Cancel … fullscreenDialog with a slide-up transition", and "Money saved … The sheet shows a green check".
- Service:
  - `ProductRepository.findAllByBusinessIdsNonDeleted`: OUT_OF_STOCK is `stockQuantity <= 0` with no type check. `missingOpeningStock=false` limits to STANDARD with `hasOpeningStock = true` and no variant missing it.
  - `OpeningStockService` sets `product.hasOpeningStock` for variable products too.
  - `ProductService:1000`: `isForSale` null becomes TRUE on PUT.
  - `StandardProductRequest`: `@NotNull` "Product unit is required".
  - `PortionSizeService.createDefaults`: Shot is FIXED with no size and `addToNewProducts` TRUE.
  - `PurchaseDraftService`: `delete` runs `ensurePending` (409 "already been completed"). `ensureStockCovers` throws the "were already sold" 400.
  - `VoucherItemService.reverseStockChanges`: reverses `voucherItem.getQuantity()`, the full quantity.
- Portal:
  - `path-translations.ts`: purchases new/edit/details/suppliers map to `/inventory/purchases`; the movement and supplier-return pages map to their own aliases.
  - `purchases/page.tsx`: the Pending tab, with Complete under `create` and Discard under `delete`.
  - The per-record activity modal uses `/audit/activity-log/table/{table}/record/{id}`.
- App:
  - `app_router.dart`: `Routes.purchaseNew` / `purchaseNewFor` are a `_fullScreenPlaceholder` (sideways push on the root navigator), and `ordersRedirect` exists.
  - `HomeGates.purchase` / `newProduct` are hard-coded.
  - `home_states.dart:61`: "No product form until M4: the Inventory tab stands in for it."
  - `Info.plist`: the camera and photo strings mention only the business logo.
  - `pubspec`: `mobile_scanner` and `image_picker` are present; there is no `file_picker`.

Rendering boards to PNG is broken on this Mac, so every check was made on markup, `inv.css` and renderVals. The extracts did the same.

Each point gives the gap and a recommendation. Points marked **Owner** need the owner (questions at the end). Everything else is settled by the sources: where they disagree, the latest statement wins, then the show-only-what-the-portal-shows rule.

## A. Where the extracts disagree with each other

1. **The Out of stock chip. Owner.**
   - The extracts propose different params:
     - `canvas-products.json` sends `type=STANDARD` with Low and Out of stock;
     - `contract-products.json` sends `missingOpeningStock=false` with Out of stock.
   - Facts:
     - OUT_OF_STOCK is `stockQuantity <= 0`, and every service, promotion and never-stocked product sits at 0.
     - `type=STANDARD` removes services and promotions but keeps never-stocked stock items. Those already carry their own, higher-priority "No opening stock" chip.
     - `missingOpeningStock=false` implies STANDARD (`openingStockTypes`). It leaves exactly the stock items that were stocked and are now at or below 0, which is what Canvas 4 means.
     - Low stock needs nothing: anything at 0 isn't `> 0`.
   - Recommendation (question 3): send `missingOpeningStock=false` on the Out of stock chip and its count only.
   - The portal's raw filter lists all of them, and in M3 the owner chose portal parity for the Paid filter, so ask.

2. **Open-bottle grams.**
   - The extracts disagree: `canvas-products.json` uses whole grams (the portal's `formatStockForChecking`); `reuse.json`'s `stockText` rounds to 10 g, as the board's sample does.
   - Recommendation: whole grams everywhere: the row stock text, the details hint "The open bottle should weigh 723 g on the scale.", and the opening-stock and count summaries.
     - Use one helper in `inventory-shared`, so the phone and the portal read the same scale figure.
     - Without weights, fall back to the portal's portions ("3 pc + 1 Quarter + 3 Shot") and leave the scale hint out.

3. **HTML export.**
   - `reuse.json` adds `ExportFormat.html` and an HTML writer, while `canvas-purchases.json` and `contract-purchases.json` drop it.
   - The portal's Purchases export offers PDF, Excel and CSV only. Drop HTML and leave the export kit unchanged.

4. **How full-screen forms open.**
   - `canvas-movements.json` keeps the codebase's sideways root push. `canvas-product-forms.json`, `canvas-products.json`, `canvas-purchases.json` and `reuse.json` follow Canvas 9.
   - Canvas 9 (the motion source, accepted 29/11) is explicit: rises from the bottom over the tab bar, 350 ms ease in, 250 ms ease-in out, a 150 ms fade under Reduce Motion, `fullscreenDialog`.
   - Recommendation:
     - one `_fullScreen` route builder in `core-plumbing`, used for every M4 form;
     - convert the existing `purchases/new` placeholder to it.
   - Keep the boards' frosted chevron as the control, because the boards are the visual source. It acts as Cancel:
     - it closes at once when nothing was typed;
     - otherwise it asks first (`showUmoDiscardPrompt`);
     - Android back does the same.
   - There's no iOS edge swipe on a `fullscreenDialog`; that is accepted.

5. **Where a form goes back to.**
   - `canvas-movements.json` opens forms from the hub with `context.go('{list}/new')`, so back lands on the list, as the Live prototype's static hrefs do.
   - `canvas-products.json` and `canvas-purchases.json` go back to whatever opened the form. M2's Home already does `context.push(Routes.purchaseNew)`.
   - Recommendation: `context.push` everywhere.
     - Cancel and Save both slide the form down to its opener.
     - Save shows the per-kind toast there.
     - When the opener is the matching list, the list refreshes and the new row gets Canvas 9's glow.
   - A static-href prototype can't express "back to the opener", so the Live links aren't a decision.

6. **The in-app field.**
   - `canvas-product-forms.json` adds a focus ring to `BigInputField` with a `#71717A` border. `reuse.json` adds `FieldStyle.solid` with the board's `#A1A1AA`.
   - Canvas 0 requires a control border of at least 3:1. `#A1A1AA` on white is 2.6:1 (the app token `fieldBorder` has the same value).
   - Recommendation: one field implementation.
     - `BigInputField(style: FieldStyle.solid)`: white, 56 pt, r16, floating label, a 2 pt blue focus ring and a 2 pt red error ring.
     - Its border is a new token `controlBorder` `#71717A` (4.8:1, the same border as the M3 client form).
     - MoneyField, PickerField, the text area and the inline price field use the same token.
     - Leave `fieldBorder` and every M1–M3 field untouched.

7. **Barcode matching.**
   - `canvas-purchases.json` matches a scan against "code/barcode". `contract-products.json` shows that `barcode` and `qrcode` are image URLs (`ImageGenerationService`).
   - Match `code` only: `product.code`, then `variants[].code`, trimmed and case-insensitive. Match against the selection list already loaded for the form, which lists only products with opening stock.
   - Don't copy the portal's `search=…&size=1`: a newer product whose name contains the code can hide the exact match.

8. **Period presets.**
   - The boards disagree:
     - Purchases: Today, Yesterday, This week, This month, All;
     - Returns: All first;
     - movement lists: no All.
   - Recommendation:
     - Purchases and Supplier returns share Purchases' list and order (All last);
     - the four movement lists keep their four presets, as drawn;
     - every list defaults to This week;
     - This week is Sunday to Saturday (`PeriodPreset.thisWeek`, 22/11 – 28/11), not the boards' 23/11;
     - the Pending tab has its own period, defaulting to All, labelled "Received · Any day";
     - each list keeps its period for the session per (user, business, scope), like M3's `ScreenPeriod`. That replaces `canvas-movements.json`'s reset on every open.

9. **Where the hub rows' gates come from.**
   - `canvas-products.json` suggests the MENU tree; M3's Orders row used `allowsProvider`.
   - Recommendation: build the rows from `MenuTree.canRead(alias)`. It is already loaded, it is the portal sidebar's source, and it stops rows popping in one by one.
   - Quick actions, buttons and route guards use `allowsProvider` (scopes), failing closed.

10. **Supplier search.**
    - The Suppliers screen pages the server, newest first. The paged search covers name, phone, email and TIN; the unpaged one skips email and has no order.
    - The purchase form's Supplier picker loads the unpaged list once and filters on the phone. It needs every supplier anyway, to match Edit's prefill by name.

11. **Names of promotion items and movement rows.**
    - The API names a variant item by the variant alone ("Large", "Six-pack"); the boards draw "Chips · Large" and "Heineken 33 cl · Bottle".
    - Recommendation:
      - details screens and movement rows show the API name, as the portal does (movement search doesn't match variant names either);
      - the product form's picker and its promotion item rows show "Product · Variant", because `/core/product/selection/combo-items` carries both names.

12. **The Counted row.** Canvas details show "Counted 7 pc" on plain counts; the portal shows Counted only when `countDetail` exists. Follow the portal (the Canvas 5 precedent: rows the portal doesn't show were removed). Portion counts keep "0 full · 900 g (53%)".

## B. What the canvas shows vs what the API and portal return

13. **Numbers and documents.**
    - Purchase numbers are `PUV-45`, not `P-0045`. Show `no` exactly as returned, as M3 does with SV- and CSV-. That includes:
      - the placeholder "e.g. PUV-43";
      - the file name `Purchase-PUV-45.pdf`.
    - Draft references come from the bars app; show them as returned.
    - Preview is the server's A4 "Goods Received Note" PDF (`preview`), English and untouched, not the board's slip. It can run to several pages (see 58).
    - Attachments are `{id, url}` only:
      - the details screen shows the name from the URL's last segment, with no size;
      - sizes appear only for files picked in the form.

14. **Responses that return an incomplete product.**
    - Create, update and the for-sale PATCH return `ProductResponse.of(product)`: no variants or combos, and `unitCost` hidden for portion products.
    - Purchase create and update return no items or attachments.
    - Always re-read the record (`GET /core/product/{id}`, `GET /core/voucher/{id}`).
    - For the for-sale switch:
      - patch `isForSale` locally;
      - refetch quietly;
      - never replace the model with the PATCH response.

15. **PUT replaces the whole record.**
    - Product PUT sends the whole product every time:
      - `isForSale` explicitly (null turns a not-for-sale product back on);
      - description;
      - `productUnitId`;
      - variants with their ids (one left out is deleted);
      - promotion items;
      - the bottle size and weights (null clears them).
    - Purchase PUT sends:
      - every existing attachment URL (an omitted list deletes them all);
      - the narration (omitted means cleared).
    - Both form units build their bodies from the full state, never from a diff.

16. **Product unit.**
    - The service requires `productUnitId` for stock items, and the form has no unit field.
    - Load `/core/product-unit/base` with the form and send the unit whose `shortName` is `pc`, falling back to the first. On Edit, send the unit matching `product.productUnit`.
    - Print the API's unit on every quantity ("86 pc", "Quantity (pc)"). Never hard-code "pc" in a string.
    - This settles the Specs open question "product unit always pc".

17. **Changing a stock item's pricing structure on Edit wipes or orphans stock. Owner.**
    - On the server:
      - fixed → variable sets the product's stock to the sum of the new variants (0);
      - variable → fixed deletes the variants and leaves their sum on the product;
      - a kept variant moving between independent and portion is reset to 0.
    - Nothing records any of these.
    - The portal allows it, then prompts for opening stock.
    - Recommendation (question 5):
      - keep the tiles active on Edit;
      - once the user picks another structure for a product with opening stock, show a one-line caution under the tiles: "Changing how it's priced resets its stock. You'll set opening stock again." (new copy);
      - after saving, show the opening-stock prompt (see 22).

18. **The default Shot has no size.**
    - `createDefaults` makes Shot FIXED with no size and adds it to new products. The first portion product in a new business therefore carries a Shot row that the server refuses: "Set the size of Shot in Portion sizes before using it on a product".
    - Recommendation:
      - on a portion row that follows an unsized FIXED size, show the warning hint "Set its size in Portion sizes first." with the form's existing "Portion sizes" link;
      - on Save, put the server's sentence under that row and block the call.
    - Keep the row, because the user may set the size and come back: the form watches `portionSizesProvider`.

19. **Defaults on a new product. Owner.**
    - The board's constructor preselects Portion pricing for stock items, with Shot and Quarter rows and a 750 ml bottle. FormErrors passes `fixed`. The portal preselects nothing and says "pricing structure is required".
    - Recommendation (question 7): preselect Fixed price for both types, with no bottle chip.
      - It's the commonest product.
      - It avoids the unsized-Shot trap (18) on a first product.
      - It needs no new error string.
    - When the type changes, keep name, description and Available for sale, and reset the rest (portal), because portions sent for a made-to-order product are refused.

20. **Opening stock rules the board doesn't enforce.**
    - **Variable products:** the first call needs EVERY variant ("Opening stock must be provided for all variants of this product"), although the board enables Save with one. Require every listed variant.
    - **Open bottles:** an open bottle with a blank weight blocks Save, with "Fill this in, or remove the row." (portal); the board would send an empty container.
    - **No full weight:** a product without one is count-only, with the portal's line "To count open ones on a scale, add what a full one weighs on the product."
    - **Cost:**
      - `unitCost` = cost ÷ purchase quantity, sent rounded to 2 decimals and shown as whole RWF;
      - the server keeps 2 dp, so a later read may differ by a cent.
    - **Seeds:** the screen starts with 0 sealed and no open bottle (the prototype's 3 + 930 g are demo seeds).

21. **Promotion items.**
    - Cap the quantity at stock for stock items (portal); the board never disables +.
    - Picker:
      - rows include variants as "Product · Variant";
      - made-to-order items that are not for sale are disabled with the Not for sale chip.
    - Each item's hidden `unitPrice` is the picked product's (or variant's) `unitCost`, else its `unitPrice`. When both are 0, the server refuses; show its message under the item.

22. **Opening-stock prompts after Edit.**
    - The portal asks after an edit that:
      - added variants to a variable product;
      - switched variable → fixed;
      - moved into or out of portion pricing.
    - Build the same sheet, with new copy: "Set opening stock for the new variants?" / "You added variants. Until they have opening stock, they can't be bought or counted."; the product wording for a pricing switch.
    - This is portal parity, so no question is needed. It also matters because of 17.

23. **Purchases.**
    - Leave these as the portal has them and list them in the M4 report:
      - purchases have no paid or unpaid state; `unpaidAmount` appears only on rows paid from a "Sundry Creditors" ledger and is never shown;
      - search over-matches ("pen" and "purch" hit the status and ledger);
      - the Product filter can never find portion-product purchases;
      - lists sort by `createdOn`, not the purchase date.
    - **Payment mode filter:** its options are the sales accounts, as on the portal. Reuse M3's `paymentModesProvider` (contains-match on the name).
    - **Zero total:** allowed. Canvas 4 Specs say "isn't silently blocked" and the server accepts it, but a line's amount may not be blank (amount ≥ 0).
    - **Quantities:** whole numbers ≥ 1 on the phone, because plain create silently turns 0 into 1 and accepts fractions.

24. **Supplier returns.**
    - A return creates a receipt voucher (`RV-`) in Finance; deleting the return deletes it. Show nothing extra.
    - The lookup by number accepts any voucher type:
      - trim the number;
      - check `type == 'PURCHASE'`;
      - otherwise show "No purchase with number {no}." (new copy).
    - The window GET is a 404 until first saved; treat it as 7 days and allow saving.
    - Payment mode:
      - shown only when the value returned is more than `unpaidAmount ?? 0` (portal), which is in practice whenever value > 0;
      - omit `unitPrice` on items, because a re-rounded number can be refused.
    - When every item's available quantity is 0, show "Everything on this purchase was already returned." (new copy) instead of the items.

25. **Stock movements.**
    - The change is computed against the stock at save time, not the system figure the card showed. A zero difference is stored with no voucher. Accept it, and reload system figures each time the form opens.
    - `totalCost` is missing from create responses: value = `totalCost ?? |quantity| × unitCost`.
    - The server accepts any date. The app defaults to T and greys future dates (Canvas 4).
    - Every bulk call is one transaction. A malformed card gives an opaque 500 (method validation isn't mapped), so validate every card fully on the phone and keep `/bulk` (portal parity).
    - Removal pickers leave out products with no stock (board); counts list every stocked product.

26. **Suppliers.**
    - Field limits: phone is VARCHAR(20) and the other fields VARCHAR(255), and longer values are a 500. Set those max lengths on the fields.
    - Phone:
      - the board's rule (`+` or a digit, then at least 8 digits, spaces or hyphens) and its copy;
      - spaces and hyphens stripped on save;
      - the helpers move to `core/utils/phone.dart` for clients and suppliers.
    - Phones aren't unique, and the email "unique" constraint isn't in the schema, so add no duplicate check.

27. **Categories and portion sizes.**
    - Ordering: unpaged categories come oldest first, paged ones newest first. The form's toggles and the Categories screen both use the unpaged `kind=ALL` / `PRODUCT` lists, in server order.
    - A type change refused with 409 "'Bar' already holds N product(s)…" goes under the sheet's Type section.
    - A delete refused with 409 gives the drawn "Can't delete" sheet, with the server's count.
    - The first `GET /core/configuration/portion-sizes` creates the four defaults.
    - Portion sizes save in sequence: DELETE, then PUT, then POST, one at a time (see 50).

28. **Product delete has no server guard.** Stock, history and promotion use are all dropped. This is portal parity (passcode only); list it in the report.

29. **Variable products in the stock chips.**
    - The server tests the sum of the variants.
    - List rows and the details header chip use the server's rule, so rows, chips and counts agree. Each variant line on the details keeps its own chip.
    - Settled; no question.

30. **API-only fields stay out.**
    - Not shown:
      - image, brand, barcode, qrcode, favourite, guarantee;
      - the tax type, the sale and purchase units, and the alert quantity (the form never sets them);
      - the Products export (the portal has a table export; Canvas 4 doesn't draw one, and the rule is a ceiling, not a floor);
      - the Units page.

## C. Contradictions between boards, Live app, decisions and BUILD_PLAN

31. **The hub.**
    - The 28/11 Canvas 4 paragraph ("menu groups: Products, Purchases, Stock movements") is superseded by the 29/11 bullets, which `Main.dc.html` draws: one flat list of 8, Orders first, with only Orders carrying a note.
    - Specs' "Purchases (with pending ones from the bar app)" and "Supplier returns (with the return window)" describe the screens behind the rows, not row notes.
    - The canvas board's Orders href points at itself. Use the Live link (`Routes.orders`).
    - The hub has no pull to refresh, no skeleton and no error state (Specs: navigation only). The Orders note updates through `openTabsBadgeProvider` as in M3.

32. **The tab bar on drill-downs.**
    - Specs' "Pushed screens … cover the tab bar", and boards that draw no bar, lose to the owner's 1/12 decision and Canvas 9.
    - These keep the tab bar with Inventory selected:
      - Products and product details;
      - Categories and Portion sizes (when opened from Products);
      - Purchases, purchase details and Suppliers;
      - Supplier returns;
      - the four movement lists;
      - every sheet over them.
    - Bottom action bars (product details: Edit / New purchase; purchase details: Preview / Edit) sit above the tab bar with padding 12 16 12. The scroll ends 24 pt above them, and toasts rise to 104.
    - Only these cover the tab bar:
      - the product form and Opening stock;
      - the purchase form (new, complete, edit);
      - New stock adjustment and the three removal forms;
      - New return.
    - Categories and Portion sizes opened from inside the product form go on the root navigator, over the form, with no tab bar.

33. **BUILD_PLAN "scan-to-add and crate presets".**
    - Scan is drawn only on the purchase form. "No Scan on stock count" was a late Canvas 4 change.
    - M3's product filter picker stays search-only: no filter board draws a scan.
    - Crate presets: Canvas 0 Fields draws "+12 / +24 crate" chips under a generic stepper, but Canvas 4 (the later, module board) draws none, and its Specs say no crate conversion. Leave them out.
    - A typed quantity covers big deliveries (see 47).
    - Correct the BUILD_PLAN line when M4 merges. This critic is read-only.

34. **BUILD_PLAN "a 409 on discard → ConflictException".**
    - A refusal because part was already sold is a **400**, with "{n} of {item} from this delivery were already sold. Lower the quantity to at least {n}."
    - **409** means the draft was already completed ("…already been completed and can no longer be changed").
    - Map them:
      - 400 → the DraftRefused sheet, with the server's text plus "Complete it instead. Nothing was changed.";
      - 409 or 404 → an error toast, and the list reloads.
    - Correct the BUILD_PLAN line at merge.

35. **BUILD_PLAN "…bulk?autoApprove=true".**
    - autoApprove is ignored for cashiers: their entries are saved PENDING, with no stock change and no voucher.
    - The lists show them like applied entries, and the delete sheet's "goes back into stock" line is wrong for them.
    - This is the Specs open question (36).

36. **Approving or rejecting pending cashier adjustments. Owner.**
    - The API has `POST …/{id}/approve` and `…/{id}/reject {rejectReason}`. The portal shows no status.
    - Neither call checks the current state: approve accepts a REJECTED row, and reject accepts an APPROVED row without restoring its stock. An app that offers them only on PENDING rows can't reach that, apart from two managers racing.
    - Recommendation (question 1): a "Pending" chip (amber `#92400E` on `#FFFBEB`) on the row and in the details for `status == PENDING`, with no Approve or Reject yet. For a pending entry:
      - the delete sheet leaves out the stock line;
      - after a cashier saves, the toast says "Recorded. Stock changes once a manager approves it." (new copy).
    - Keep `status` in the model either way.

37. **Label printing.**
    - Print labels was removed entirely (29/11), so there are no labels to print on iOS or Android.
    - Drop the copy that still mentions labels:
      - details: "Set its opening stock before you can buy or count it.";
      - opening prompt: "{name} is saved. Until it has opening stock, it can't be bought or counted.";
      - Specs' "Opening stock › Rules" (canvas text only).
    - The Specs open question "labels print code only" is moot.

38. **Smaller Specs claims that are wrong.**
    - "Type has no filter in the API": it has `type`. There is still no UI type filter, as on the portal.
    - "The server needs exactly one whole unit": not enforced. Full bottle stays non-removable as a UI rule. Purchases of portion products count in full bottles, and a hand-typed conversion-1 row counts as the Full bottle row (G4 in the forms extract).

39. **Canvas 9 "Money saved" lists purchases**, but its demo is Finance's confirmation sheet, which purchases don't have. Use Canvas 4's toast, then the new row's glow on Purchases. No drawn check.

40. **Copy and shapes.**
    - Wording:
      - use the shared passcode wording "Wrong passcode. Please try again.", not the boards' "Try again.";
      - use per-kind toasts for movements (the kinds table), not the boards' one generic "Stock adjustment created successfully.".
    - Never truncate names: the boards' `.ot`, `.om` and `.stitle` ellipses, picker rows, line cards, attachment names and the "Return RWF … to Kigali Spirits" button all wrap. If the button can't fit, it drops the name and keeps the amount.
    - Make these 48 pt tinted buttons with radius 12 (M3 rule 34):
      - the Opening stock done card's "Back to products" capsule;
      - the Suppliers "Clear search" pill;
      - the 44 pt round empty-state actions.

41. **Home's "Add your products".**
    - `home_states.dart:61` sends it to the Inventory tab "until M4".
    - It now pushes `Routes.productNew` (gate CREATE `/inventory/products`, as today).
    - `hub-products` owns that one line.

42. **Movements are one screen per kind**, through one list screen and one removal form parameterised by `MovementKind`. There is no kind switcher (late Canvas 4 change). `MovementsDamages` and `RemovalGift` are duplicate boards.

## D. States the canvas does not draw

43. **Lists** (Products, Purchases, Pending, Suppliers, Supplier returns, the four movement lists). M3 patterns:
    - a skeleton on first open, on a tab's first visit and on a business switch;
    - rows dimmed to 70% while a search, filter, chip or period change loads;
    - offline vs couldn't load;
    - an `InlineNotice` when a refresh fails with rows on screen;
    - "Couldn't load more · Retry";
    - empty precedence: search, then filters or chip, then the list's empty card.
    - Products also has:
      - "Nothing in this view" for a chip with 0 rows;
      - counts hidden while unknown or failed, never shown as 0;
      - "Available for sale: Yes" with the Not for sale chip treated as 0 rows, with no call made.
    - On Pending, the "No pending purchases" card shows only when the global count is 0 (portal).

44. **Details:**
    - opened without a seed: a skeleton;
    - a failed refetch: an `InlineNotice`;
    - 404: "This product is no longer available." or "This purchase is no longer available." with Back (new copy);
    - 403, or a business switch: pop to the list.
    - On product details:
      - a failed for-sale PATCH reverts the chip, with an error toast;
      - a promotion item whose product was deleted shows its API name with no stock line.

45. **Product form:**
    - loading Edit's prefill;
    - a failed lookup (categories, base unit, portion sizes, combo items) inline in its section with Try again;
    - saving, with the inputs locked;
    - a server refusal under its field when it names one, otherwise an `InlineNotice` above the sticky bar;
    - offline: M1's "Not saved yet." notice;
    - no product categories: the category step shows only Promotions plus "Manage";
    - the unsized portion (18).

46. **Purchase form:**
    - a draft that is not found or already completed:
      - "Purchase not found";
      - "This purchase was already completed as {voucherNo}", with "View purchase" and "Back to pending purchases" (portal copy);
    - Edit's load failure;
    - a picker's lookup failing inside its sheet;
    - an upload failure: the file is marked, nothing is posted and the form stays;
    - the server's insufficient-balance message under Paid from;
    - `purchaseNewFor` with a product missing from the selection: nothing is added (portal);
    - a create timeout (see 52).

47. **Steppers.**
    - Board steppers are taps only. A delivery of 72 bottles, or a count of 120, needs typing.
    - Tapping the number makes it editable (numeric keyboard with the Done bar), as Canvas 0 Fields draws a typed quantity between − and +.
    - Holding − or + repeats.
    - The value is announced on every change.

48. **Movement and return forms:**
    - the picker with no stocked products ("No products with stock" in the picker body);
    - the drawn insufficient-stock card;
    - an opaque bulk 500: a generic notice, "Couldn't save. Check the entries and try again.";
    - return lookups: searching, not found, not a purchase, fully returned (24), window ended (drawn);
    - payment modes loading or failed;
    - the return window GET 404 shown as 7.

## E. Permissions

49. **Gating table.**
    - Rules:
      - hidden, never dimmed;
      - fail closed while scopes load;
      - keep the last answer while they reload after a switch (M3);
      - core enforces nothing, so every route is guarded as well.
    - **Hub:**
      - each row needs READ on its alias: `/orders`, `/inventory/products`, `/inventory/purchases`, `/inventory/supplier-returns`, `/inventory/stock-adjustments`, `/inventory/damages`, `/inventory/thefts-or-losses`, `/inventory/sample-or-gift`;
      - each quick action needs CREATE: products, purchases, stock-adjustments, damages;
      - with no readable row and no action, show a StateCard "No inventory access" / "Ask the business owner to give your role access to inventory." (new copy). The Inventory tab stays, as the tab set is fixed at sign-in.
    - **Products** (`/inventory/products`):
      - READ: the list, details, Categories, Portion sizes and every product route;
      - CREATE: +, "Add a product", the hub's New product and Home's "Add your products";
      - UPDATE: Edit and the for-sale switch (the portal forgets both);
      - DELETE: Delete product;
      - VIEW_ACTIVITY_LOGS: Activity;
      - **Set opening stock** (the details button, the prompt and its route): CREATE. It creates records and a journal voucher; the portal leaves it ungated.
      - Details' "New purchase" needs CREATE on `/inventory/purchases` and a stock item with opening stock.
    - **Categories** (`/inventory/products`):
      - CREATE: +;
      - UPDATE: Save on the sheet;
      - DELETE: Delete;
      - without UPDATE or DELETE, rows are plain, with no chevron and no sheet.
    - **Portion sizes:** UPDATE for Add, the row sheets and Save changes (portal). Without it, a read-only list with no chevrons.
    - **Purchases and Suppliers** (`/inventory/purchases`):
      - READ: both tabs, details and Suppliers;
      - CREATE: +, the hub, Home, Complete (pending sheet and DraftRefused), New supplier and the picker's New supplier;
      - UPDATE: Edit purchase and Edit supplier;
      - DELETE: Delete purchase, Discard and Delete supplier, each with the passcode;
      - EXPORT: Export, only while the list has a row;
      - VIEW_ACTIVITY_LOGS: Activity;
      - Preview: no scope;
      - "Return to supplier": CREATE on `/inventory/supplier-returns`;
      - the picker's "New account": hidden until M5. It then needs CREATE on `/finance/financial-accounts` and opens M5's account sheet.
    - **Supplier returns:**
      - READ: list, details and the Return window button (the value shows read-only);
      - CREATE: New return;
      - DELETE: Delete return;
      - UPDATE: the window's Save.
    - **Movement lists:**
      - READ on each alias;
      - CREATE: + and the hub actions;
      - DELETE: Delete with the passcode;
      - UPDATE: Approve and Reject, only if the owner wants them (question 1).
    - **Redirects** (`inventoryRedirect`, next to `ordersRedirect`):
      - a route without READ goes to `/inventory`;
      - a create form without CREATE goes to its list;
      - an edit form without UPDATE goes to its details;
      - opening stock without CREATE goes to the product's details.
    - `HomeGates.purchase` and `newProduct` become aliases of `InventoryGates.purchaseCreate` and `productCreate`.

## F. Forms, drafts and saving

50. **Multi-step and multi-call saves.**
    - **Product form:**
      - category step, then the full form;
      - after a new stock item is saved, the opening-stock prompt opens and "Set opening stock" uses `pushReplacement` into Opening stock, so back returns to the opener;
      - Edit prompts follow 22.
    - **Portion sizes' one Save** runs several calls:
      - stop at the first failure;
      - show its message in an `InlineNotice`;
      - reload the list;
      - re-apply the changes that hadn't gone through yet, so the user sees what is still unsaved;
      - Save changes stays on.
    - The drawn "press Save changes again to confirm" step for a used size stays.

51. **Idempotency.**
    - Draft completion is idempotent: a completed draft returns its voucher.
    - Not idempotent, with no client id:
      - plain purchase create;
      - product create;
      - category, supplier and portion-size creates;
      - bulk movements;
      - supplier-return create.
    - For all of these:
      - use `ApiRun.run`, never `runRetrying`;
      - lock the button while saving;
      - never retry automatically.

52. **Unknown outcome.**
    - When a non-idempotent POST times out or the connection drops after sending, show "We couldn't confirm it was saved. Check the list before trying again." (new copy).
    - Close nothing, and refresh the list behind the form.

53. **Validation timing.**
    - Errors appear after the first Save attempt, then live (Canvas 9 inline errors: fade and slide 4 pt in 150 ms, one error haptic).
    - The first failing field scrolls into view.
    - Promote M3's `_ComeIn` and `_pointToErrors` once, in `core-form-kit`.

54. **One sheet at a time.**
    - Every chain uses `runSheetFlow`:
      - picker → variant sheet;
      - filter → product picker → filter;
      - portion edit → size helper → edit;
      - supplier form → passcode;
      - passcode → message sheet.
    - Discard refused (400) and Category "Can't delete" (409) leave the passcode sheet for a message sheet instead of the error line. That needs a hand-off result from `verifyPasscodeThen`, added without changing M2/M3 callers.

55. **Uploads** (purchase attachments):
    - files over 2 MB are refused when picked, with the error toast;
    - uploads run on Save, before the POST or PUT, one at a time;
    - a failed upload marks its file and stops, with nothing posted;
    - uploaded URLs are kept, so a retry doesn't re-upload them;
    - Edit always sends the existing URLs (15).

56. **A business switch** closes any open inventory sheet. A full-screen form pops without the discard prompt. Every provider watches `activeBusinessIdProvider`.

57. **Invalidations after a stock change** (purchase saved, completed, edited, deleted or discarded; opening stock; movement saved or deleted; return saved or deleted; product deleted):
    - Home's out-of-stock bell;
    - the Products lists and counts;
    - the affected list.
    - Forms never import list providers. They bump one `inventoryChanged(topic)` signal from `inventory-shared`, and lists watch it, so units stay independent.

## G. Scanning, attachments, documents and printing

58. **Preview and print** (the purchase GRN):
    - Download `preview` with a plain Dio (no auth or refresh interceptors, bytes, 20 s), as M3's receipts do. Check one real URL's scheme on the dev API; report `http://` rather than patching ATS or cleartext rules.
    - Rasterise every page (`Printing.raster` streams pages) at the sheet's width, in a vertical list, one label per page. M3's receipt assumed one 90 mm page.
    - Share: `Purchase-PUV-45.pdf`.
    - Print: `Printing.layoutPdf` with the PDF's own A4 format (AirPrint, or the Android print service and Save as PDF).
    - Generalise M3's receipt sheet into `core/widgets/pdf_preview`. The receipt becomes a thin caller and must stay pixel-identical.

59. **The barcode scanner.**
    - `mobile_scanner` 7.5.0 is installed and unused; no new package is needed.
    - Use `DetectionSpeed.noDuplicates`, the back camera, a torch toggle and a framed cut-out. The first non-empty value closes the scanner with the success haptic.
    - Stop and start the controller with the app lifecycle.
    - A denied permission shows "Allow camera access in Settings to scan barcodes." with "Open Settings" (new copy).
    - iOS: Vision framework, nothing extra. Android: the plugin adds CAMERA and bundles ML Kit; keep the default bundled model (works without Play Services, about 3 MB).
    - Matching and results:
      - matching follows 7;
      - a product already on the purchase: toast "{name} is already on this purchase.", and scroll to its line;
      - no match, or no opening stock: "No product with code “{code}”." (portal wording).
    - The screen itself is drawn nowhere (question 4).

60. **Purpose strings.**
    - `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` only mention the logo. App Review checks them, so before the scanner and attachments ship, change them to:
      - camera: "Umo uses the camera to scan product barcodes, photograph invoices and take your business logo.";
      - photos: "Umo opens your photos so you can attach invoices and choose a business logo."
    - `core-plumbing` owns `Info.plist`.

61. **"Files" attachments. Owner.**
    - `image_picker` covers Camera and Photos. "Files" (PDF invoices and delivery notes) needs a document picker that is not in pubspec (`file_picker`).
    - It needs no iOS keys and no Android permission (Storage Access Framework).
    - Recommendation (question 6): add it once in `core-plumbing`, pinned, for M4 and M5.

## H. Risky technical points

62. **Router.**
    - M2's Home pushes `/inventory/purchases/new`, which sits in the Inventory branch:
      - `core-plumbing` checks with a temporary test that the shell stays on Home under the form and after it closes;
      - if the branch flips, register full-screen forms as top-level routes outside the shell, keeping the `Routes.*` names, and guard them by name.
    - Declare static children (`new`, `suppliers`, `categories`, `portion-sizes`) before `:id`.
    - Read `?tab=pending` and `?filter=` on every route update (M3 lesson 64).
    - `purchaseNewFor` gains `draftId`, and Supplier returns' `new` takes `voucherNo`.
    - Tapping the Inventory tab on a drill-down scrolls to top first, then pops to the hub (Canvas 9).

63. **Lists.**
    - One `PagedController` per list, held in state with the query.
    - Products' five chip counts come from one `liveCounts` provider:
      - parallel size=1 calls;
      - cancelled together;
      - last values kept while reloading;
      - re-read after the 300 ms search debounce, after filter changes, on refresh, after a for-sale change or a delete, and on a business switch.
    - Six requests per change is acceptable.
    - Pending's tab count is the global size=1 count.

64. **Numbers.**
    - Quantities have up to 6 decimals; parse every number as `num`.
    - Show quantities with up to 3 decimals and no trailing zeros.
    - Inventory always prints the unit (`formatQuantity(…, unit: always)`), unlike M3's helper, which hides pc.
    - Grams and ml are whole, grouped numbers.
    - Money is int RWF on input, grouped as typed, at most 9 digits. Unit-cost divisions round to 2 dp when sent and to whole RWF when shown.

65. **Timestamps.** There are three formats:
    - `createdOn` is wall-clock "yyyy-MM-dd HH:mm:ss": parse as local and never convert;
    - `approvedOn` / `rejectedOn` / `lastTransactionDate` are ISO UTC;
    - movement, purchase and draft `date` / `receivedDate` are LocalDate.
    - Pending rows: the day from `receivedDate` and the time from `createdOn`.

66. **Big lookups.**
    - `/core/product/selection` and `/selection/combo-items` are unpaged and include variants. Load each once per form or picker opening, search on the phone, and drop it on close.
    - `/core/ledger/accounts` works out balances on every call: load it once per picker opening.

67. **Largest text size on the big forms** (product form, purchase form, stock count, opening stock):
    - line cards stack quantity above amount;
    - option-card scrollers keep scrolling sideways, with cards growing in height;
    - segmented controls and chip labels wrap;
    - the sticky CTA ("Add purchase · RWF 79,200") wraps to two lines and never truncates;
    - the KeyboardBar Done row sits on every numeric field;
    - the focused field scrolls clear of the keyboard and the sticky bar;
    - quick actions go 4 → 2 → 1 columns;
    - two-button bars stack.
    - Targets: the 40 pt steppers, chips and remove buttons and the 44 pt text links all get 48 pt hit areas.
    - Labels:
      - stepper buttons "One fewer {name}" / "One more {name}";
      - money fields "Total amount paid for {name}";
      - remove buttons "Remove {name}";
      - Reduce Motion fallbacks on every move.

68. **Partial-save visibility on bulk forms.** One bulk call saves all or nothing:
    - on a 400 "Insufficient stock for X", flag the card that names X (drawn) and leave the others as typed;
    - on anything else, show the generic notice (48).

## I. Parallel build hygiene

69. Single owners for the hot spots:
    - `core-plumbing` owns `app_router.dart` (plus `.g`), `placeholder_screens.dart`, the ARB files and generated l10n, `pubspec.yaml` / `.lock`, `Info.plist`, `tokens.dart`, `type.dart`, `motion.dart`, `gates.dart`, the lookups and every moved file (with export shims at the old paths, so M1–M3 screens stay identical).
    - It creates every M4 screen stub the router needs, plus `showSupplierFormSheet`'s signature stub, and hands each to its owner.

70. Strings:
    - `core-plumbing` adds every M4 ARB key up front:
      - en verbatim from the boards and the extracts' copy, with this critic's new copy;
      - fr and rw as drafts;
      - ICU plurals for products, pending, entries and items.
    - Other units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`, and deletions through `<unit>_remove.json`.
    - `integration-review` merges them with `design/scripts/merge_fragments.py`.

71. Code generation:
    - Only `core-plumbing` runs `build_runner` and `gen-l10n`.
    - Every other unit writes Riverpod providers by hand, with no `@riverpod`.
    - `integration-review` runs `gen-l10n` and `flutter analyze` once after merging fragments.

72. Shared pieces:
    - Cross-feature models and providers live in `inventory-shared`:
      - Product with its variants, combos, category, portion size and unit;
      - Purchase and PurchaseDraft;
      - product and purchase detail;
      - the selection pickers;
      - the open-bottle counter;
      - stock and items text;
      - `MovementKind`;
      - scan matching;
      - `inventoryChanged`.
    - Feature units import them and never each other's files.
    - Temporary tests live only in a scratch copy and are deleted after they pass.

## Questions for the owner

1. **Stock entries cashiers record from the bar app.**
   - The server saves them as pending, with no stock change, and the portal lists them like applied ones. The API can approve or reject them, but neither call checks the entry's current state.
   - Options:
     - show a "Pending" chip on those entries, with no Approve or Reject yet (recommended);
     - show nothing, as the portal does;
     - add the chip with Approve and Reject (needs UPDATE, offered only on pending entries).

2. **Editing or deleting a purchase after part of it went back to the supplier.**
   - Delete takes the full purchased quantity out of stock again, even the returned part.
   - Edit resets the returned quantities, so the same goods can be returned twice.
   - Options:
     - hide Edit and Delete once anything on the purchase was returned, and report both to the backend (recommended);
     - keep both as the portal does, with the delete message stating the full quantities.

3. **What the Out of stock chip lists.**
   - The portal's filter also lists made-to-order items, promotions and products that never got opening stock, because they all sit at 0.
   - Options:
     - only stock items that had opening stock and are now at 0 or below, through an existing filter (recommended);
     - copy the portal.

4. **Two screens no canvas draws.** These are the "Activity" row on products and purchases (who changed it and when) and the camera screen behind "Scan" on the purchase form.
   - Options:
     - build both plainly from approved pieces now: Activity from the Administration activity-log rows and detail sheet; the scanner as a full-screen camera with Close, torch and a frame (recommended);
     - mock both on Canvas 4 first, and leave them out of M4 until they're approved;
     - build the scanner plainly, and leave Activity out until Administration (M7).

5. **Changing a stock item's pricing (fixed, variable, portion) when editing it.**
   - The server resets or orphans its stock without any record. The portal allows it and then asks for opening stock again.
   - Options:
     - allow it with a short warning under the choice, then ask for opening stock after saving (recommended);
     - lock the pricing choice on Edit once the product has opening stock;
     - allow it silently, as the portal does.

6. **Attaching files (PDF invoices) to a purchase.** Camera and Photos work with what the app has. "Files" needs one new package (a document picker, with no new permissions).
   - Options:
     - add it and keep Files, as drawn (recommended);
     - ship Camera and Photos only.

7. **Pricing preselected on a new stock item.** The board preselects Portion pricing, with Shot and Quarter. A new business's Shot has no size yet, so that default fails on the first save.
   - Options:
     - preselect Fixed price (recommended);
     - keep Portion pricing, as drawn;
     - preselect nothing and ask, as the portal does.
