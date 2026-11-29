---
name: umo-bars-portal-api-only
description: "umo-bars-portal mockups may only show data and actions the API returns or the portal already has — no invented totals, filters or fields"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 1c805d48-15bc-40cb-a275-7aad0d070db7
  modified: 2026-11-29T08:56:57.850Z
---

Every figure, filter, field and action on a umo-bars-portal canvas must exist in the umo-pos-service API or already be on the portal (user, 2026-11-28, Canvas 4 Inventory: "insure to not add things that we don't have in api").

**Why:** the app is a phone front end for the existing back office; anything not backed by the API is a promise the build can't keep, and backend changes are out of scope ([[bars-app-ui-only-no-api-changes]]).

**How to apply:** before adding a number, check the endpoint returns it. Counts are fine via `size=1` → `pagination.totalElements` with the list's own filters; sums are not unless a `metadata` total exists (inventory lists have none). Use the API's own unit names (e.g. "pc", so "1 pc + 1,100 g", not "bottles"). No filters the endpoint lacks (Products has category, stock level, for sale, missing opening stock, created dates — no type filter). UI-only behaviour (a confirmation, layout, arithmetic on returned values) is fine. Work from the latest portal origin/main, not the local checkout.

Stricter, 2026-11-29 (Canvas 5 Finance): screens follow what the portal SHOWS, not just what the API can return. The user had me drop a Balances tab built from `/core/ledger/accounts` ("under financial accounts we don't have balances, show things that are on portal only") and remove journal vouchers completely because the portal's menu doesn't offer them, even though `/transaction/journal` routes and endpoints exist. The coverage source is the portal's live sidebar (screenshots), and its menu order is the hub order. Same for Reports: Sales was removed because the sidebar doesn't list it, though /reports/sales and its /reports card exist. Ask for a sidebar screenshot at the start of each canvas rather than trusting routes or in-code links. Balance shown inside forms is fine because the portal shows "Current balance" there. Related: [[umo-bars-portal-decisions]].
