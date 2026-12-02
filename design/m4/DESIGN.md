# M4 — Inventory: build design

The repo is `umo-bars-portal` and the branch is `feature/inventory`. M0 to M3 are merged into `main` (d9b57e6).

## Inputs in this folder
- `canvas-products.json`: the Inventory hub, the products list and the product details.
- `canvas-product-forms.json`: New and Edit product, opening stock, categories and portion sizes.
- `canvas-purchases.json`: purchases, pending purchases (drafts), the purchase form and suppliers.
- `canvas-movements.json`: stock adjustments, damages, thefts and losses, samples and gifts, stock count and supplier returns.
- `contract-products.json` and `contract-purchases.json`: the real API, as used by portal a583312 and the core service on origin/main.
- `reuse.json`: what the app already has after M3, and what M4 must add.
- `critic.md`: 72 points, each with a recommendation.
- `units.json`: the build split (14 units), already updated with the owner answers below.

## Settled decisions

### Owner, 1/12
These override the canvas, BUILD_PLAN and `critic.md`. Where the owner chose the portal's behaviour, copy the portal exactly and add nothing of our own.
1. **Pending cashier entries look as the portal shows them.**
   - Stock adjustments, damages, losses and gifts that cashiers record are saved as PENDING.
   - Add no Pending chip and no Approve or Reject.
   - The rows, details and delete wording follow the portal.
2. **Purchases with supplier returns keep Edit and Delete, as on the portal.**
   - Don't hide either action after a return.
   - The delete message states the full quantities that leave stock.
3. **The Out of stock chip copies the portal's filter.**
   - Send the same request the portal sends, with no extra parameter.
   - Made-to-order items, promotions and never-stocked products may appear, as they do on the portal.
4. **Build Activity and the scanner plainly now.**
   - Activity, on products and purchases, reuses the activity-log rows and detail sheet pattern (the Canvas 7 ActivityLogs style).
   - The scanner behind Scan on the purchase form is a full-screen camera with Close, the torch and a frame. It matches a product's or variant's `code`, never `barcode`.
5. **Changing a product's pricing on Edit is allowed silently, as on the portal.**
   - No warning under the pricing choice.
   - The opening-stock prompt after saving stays.
6. **Purchase attachments keep Files.**
   - Add a document picker package next to Camera and Photos.
   - It asks for no new permissions.
7. **New product preselects no pricing, as on the portal.**
   - The user picks Fixed, Variable or Portion before saving.
   - Saving without a choice asks for one inline, with no toast.

### Owner, 2/12 (after the review)
8. **Movement delete wording is neutral, like the portal.** Every entry, whatever its status, gets "Enter your passcode to delete it." (`movDeleteBody`). There is no stock sentence and no status branch.
9. **Pending's empty card follows the count.**
   - "No pending purchases" shows only when the global count is 0 or the period is already Any day.
   - Otherwise it shows "Nothing received in this period" with Show any day.
10. **Edit purchase keeps a portal fraction.** A line's fractional quantity is sent as it is until the user changes that line, and it shows "Saved as 1.5 kg" under the stepper.

### Everything else
Everything else in `critic.md` is adopted as recommended. In particular:
- **Scan and crate presets:** scan exists only on the purchase form, and there are no crate presets.
- **Discard refusals:** a refused draft discard is a 400, and a 409 means the draft was already completed.
- **Labels:** no label printing, and the leftover "label" wording is removed.
- **Hub:**
  - one flat list gated from the MENU tree;
  - four quick actions with + badges;
  - Orders' "N open" as in M3.
- **Add your products:** Home's "Add your products" now opens New product.
- **Forms:**
  - full-screen forms slide up and cover the tab bar;
  - their back chevron acts as Cancel, and they close back to whatever opened them;
  - drill-downs keep the tab bar.
- **Fields:** one solid field style with a #71717A border. The board's #A1A1AA fails 3:1.
- **Open-bottle weights:** whole grams.
- **Full-record updates:** product and purchase PUTs send the whole record. `isForSale` is always sent.
- **Incomplete responses:** create, update and the for-sale switch return incomplete records, so read the record again after them.
- **Retries:** creates the server doesn't dedupe are never retried automatically.
- **Preview:** the purchase preview is the server's multi-page A4 PDF.
- **Periods:** one preset set for Purchases and Supplier returns. The movement lists keep their four presets, with a Sunday-start week.
- **List refresh:** one signal (`inventoryChanged`) refreshes lists after stock changes. Feature units never import each other's providers.

## Build rules (as in M3)
- **Ownership:**
  - Each unit owns only the files listed for it in `units.json`.
  - When it needs a change in another unit's file, it says so in its report and doesn't make it.
- **Codegen:** no `build_runner` except in `core-plumbing`. Every other unit writes its Riverpod providers by hand.
- **Strings:**
  - `core-plumbing` adds every M4 ARB key up front: en verbatim from the canvas, fr and rw as drafts.
  - Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`.
  - Deletions go in `<unit>_remove.json`.
- **Product rules:**
  - Money in full; names wrap and are never truncated.
  - 48 pt targets, Semantics, the largest text size and Reduce Motion.
  - Show only what the portal shows, except where an owner decision above says otherwise.
  - Printed slips and receipts stay English.
- **Working rules:**
  - Load the `anthropic-skills:apple-hig` skill before UI work.
  - Temporary tests go only in a scratch copy and are deleted after.
  - Don't run the app and don't commit.
  - Run `dart format` only on the files you edit.
  - `flutter analyze <your files>` must be clean, except for undefined `AppLocalizations` getters on fragment keys.
  - Board PNG rendering is broken on this Mac, so read the markup, `inv.css` and `renderVals`.
- **Reuse M2 and M3's shared pieces** rather than duplicating them:
  - PagedController, CountRequest, the gates;
  - TabRootScaffold and PushedScaffold `.slivers`, PagedCardSliver, text tabs, the search field, filter button, chips and sheet, the picker sheet, record rows, detail rows;
  - the export kit, lookups, WholeWordsText, the core fields and KeyboardBar;
  - PasscodeSheet, the date picker and PeriodButton, the business switch.
