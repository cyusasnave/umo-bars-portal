# M2 critic: Home and Settings (Canvas 2)

This compares the five M2 extracts (`canvas-home.json`, `canvas-settings.json`, `canvas-shared.json`, `contract.json`, `reuse.json`) with the boards, the Live app, the owner's decisions, the portal (`a583312`), umo-pos-service (`a31d158`) and the app on `origin/main` (`15a94f8`).

Spot checks made for this review:
- Canvas 2 `Main.dc.html` logic and markup;
- Canvas 2 `Specs.dc.html` data;
- Canvas 0 `DatePickerSpec` and `DatePicker`;
- the Live app's Home and staff gear links;
- the portal's `daily-report-summary.tsx` and header `Authorizer`;
- `DailyReport.java` ordering and server names;
- the app's `sessionRedirect`, `SessionController`, `top_bar.dart`, `umo_sheet.dart`, refresh interceptor, retry policy and timeouts.

Each point gives the gap and a recommendation. Points marked **Owner** need the owner's decision (see the end). Everything else is settled by the sources: where they disagree, the latest statement wins.

## A. What Home shows vs what the API returns

1. **Total sales is a different number from the portal's. Owner.**
   - Canvas 2 Specs bind the hero figure to `totals.sales`.
   - The portal's card is titled "Total" and shows `totals.total ?? totals.sales` (`daily-report-summary.tsx`). Since 21/11, `total` = sales + other income.
   - On a night with other income, the phone and the portal would show different totals.
   - Recommendation: bind `totals.total ?? totals.sales` and keep the approved label "Total sales" (question 1).

2. **Other income is missing from the breakdown sheets.**
   - Paid = `paid_with_loans`, which already includes `other_income`. So without the other-income lines, the Paid sheet's lines cannot add up to its total, whatever question 1 decides.
   - The portal adds each `other_income[]` line to both breakdowns.
   - Recommendation:
     - Paid sheet: categories, then "Credit payments", then the other-income lines.
     - Total sales sheet: add the same lines only if question 1 picks `totals.total`.

3. **The server row's "Credits RWF …" line has no field in normal mode. Owner.**
   - `servers[].credit` is sent only when `credit_category` is set. In by-items mode the API sends no per-server credit, and the portal's By Server table shows none.
   - `credit_holders[].credits[].server` uses the same `serverName()` as `servers[].name` (`DailyReport.java:539`). Summing credits by server name therefore gives the same "still owed" figure, as arithmetic on returned values.
   - One caveat: two servers with the identical full name would merge.
   - Recommendation: compute the line from `credit_holders` (question 2). The fallback is to drop the line in normal mode.

4. **Some figures and rows open sheets with nothing in them.**
   - On the canvas, Total sales, Paid and Credits always show a chevron.
   - The portal shows the breakdown button only when there is at least one line. Credits shows it only when `credit_holders` is not empty.
   - Recommendation:
     - When a figure's sheet would have no lines (for example Credits RWF 0), draw that figure plain, like Credit payments and the new-business board.
     - Payment-method rows in credit-category mode are an exception: Specs explicitly say "the sheet shows the total only". Keep their chevron and open a sheet with the period and total only.

5. **Server literals.**
   - In by-items mode a ledger's loan receipts arrive as the share `Recouvrement`. Map it to the app's "Credit payments" string in the payment-method sheet.
   - Leave `Other`, `Unknown server`, `Unknown account` and `Unknown client` as sent, as the portal does. A real category could be named "Other".

6. **Order.**
   - Specs say the Total sales breakdown is "sorted by amount". The board keeps data order.
   - The API returns:
     - categories and shares in category creation order, with Other last (`compareCategories`);
     - ledgers by amount;
     - servers by activity;
     - credit holders by debt.
   - Recommendation: API order everywhere. It matches the portal and the board.

7. **The Credits sheet with a single credit.** The portal leaves the line amount blank when a holder has one credit. The canvas shows it. Follow the canvas.

8. **Money format.**
   - Specs: "whole numbers without decimals, empty or NaN → CODE 0". The portal prints 2 decimals for fractional amounts, and the report can return them (category splits).
   - Recommendation:
     - Follow Specs (whole numbers). Rounded lines may then miss the total by 1; accept that.
     - Fix `formatMoney(NaN)`, which currently throws.
     - Use `−RWF 2,200` for a negative value (red negative Paid) and `− RWF 96,000` / `+ RWF 22,000` only on the credit-mode subtraction and addition lines, as drawn.

9. **Out-of-stock button and sheet.**
   - The badge shows `pagination.totalElements`, not `count`, with "99+" above 99.
   - The board's row ellipsises product names, against the "never truncated" rule: let names wrap.
   - Variants arrive named by the variant only. No quantity is sent, so none is shown.
   - Visibility:
     - hidden while the CREATE scope check is pending;
     - hidden when the count is 0;
     - when the count call fails, Specs ("Bell stays; the sheet shows the error") win over the shell rule "only when > 0": show the button with no badge;
     - if items were restocked between the count and the tap, the sheet is empty: use the portal's meaning, "No out of stock products", in app copy.
   - Page with `size=10` and de-duplicate by `productId + productVariantId`.
   - Expose an `invalidateOutOfStock()` hook so M4 (purchases, returns, adjustments) and M3 (sale edit) can refresh it, as the portal does.

10. **Open tabs count.**
    - Not on the portal's Home. Use Canvas 3's Today rule so the count matches the list it opens: `GET /core/voucher/sales/draft?status=ORDER_PLACED&businessDateTo={T}&page=1&size=1` → `totalElements`. This counts earlier nights' open tabs too.
    - Hide the badge at 0, on error and for a new business.
    - Never send `size=0`: page or size below 1 is a 500 on core.

11. **The "New business, no sales yet" card has no trigger. Owner.**
    - The portal has no such state. The API cannot tell "never sold" from "nothing in this period".
    - "No sales yet today … Add your products" would show every evening before the first sale, which is wrong for an established bar.
    - Recommendation (question 3):
      - show the card whenever the chosen period has no sales;
      - the title follows the period ("No sales yet today" for Today, "No sales in this period" otherwise);
      - show "Add your products" only when `GET /core/product?page=1&size=1` returns `totalElements` 0 and the user has CREATE on products.

12. **Partial empties are not drawn.**
    - A credit-only night has servers but no ledgers. A night with only loan payments has ledgers but no servers.
    - Recommendation: keep the section and show one muted line in its card, using the portal's meaning: "No payments received in this period" or "No sales recorded in this period".

13. **The Switch business sheet's "Owner" / "Manager" subtitle has no source.**
    - `GET /administration/business/user` returns Business objects with no role. Roles are global JWT authorities, and the portal shows names only.
    - Recommendation: drop the subtitle. Keep the 40 pt tile, the name and the check, and keep the 68 pt row.

14. **The Settings header role line.**
    - "Business owner · 0788 123 456" comes from `authorities[0]` "in words". The full set of codes is unknown.
    - Recommendation:
      - map the known flags and codes (business owner, cashier, super administrator, support staff) to ARB words;
      - fall back to the portal's rule (`_` → space) in sentence case;
      - take the phone from `CachedProfile.phone` through `displayPhone`; show a username or email as stored.

15. **The business count "Active · 3 businesses".**
    - It needs `GET /administration/business/user`, fetched only when `assignedToMultipleBusinesses`.
    - Loading and error are not drawn. Recommendation:
      - show a one-line skeleton in the meta slot;
      - on failure, keep the row tappable with "Switch" and no count;
      - the sheet shows the error card with Try again.
    - For staff with no `activeBusiness`, hide the whole Business section.

## B. Period and business day

16. **Today must come from the server's business day.**
    - Specs say "worked out on the phone from cutoffTime and timezone, checked every 60 s". The app has no timezone database.
    - `timezone` is the user's JWT claim, not the business's, and it is the literal `Z` when the claim is missing.
    - Recommendation:
      - keep `currentBusinessDate` and `windowEnd` from `GET /core/business-day`;
      - re-check on a 60 s tick (paused in the background), on resume, on pull to refresh and after a business switch (the cutoff is per business);
      - refetch when `now ≥ windowEnd`;
      - Yesterday and the presets are plain date arithmetic on T.
    - Wait for business-day before the first report: the portal fires one with the calendar date first.
    - If business-day fails, call daily-report with no dates and read `start_date` back as T. The server defaults to its current business date.
    - A wrong device clock only shifts the rollover tick, never the dates.

17. **Preset dates and the period labels.**
    - This month and This year: Canvas 2 ends them at T, the portal at the end of the month or year. A finance receipt dated in the future would differ. Send the portal's dates for parity; the tiles still read "November" and "2026".
    - Wheels run from 1 Jan 2024 to T, with T as the business date, not the device date. The year wheel starts at 2024, so drop the board's 2022 and 2023: the decision and DatePickerSpec say so.
    - Custom period label:
      - Canvas 2 Main prints "Custom · 3/11 – 9/11". DatePickerSpec (29/11, later) says the trigger shows "3/11 – 9/11". Use the span only.
      - The a11y label becomes "Period: 3/11 – 9/11. Change period". The board's aria gives "Period: Custom, …".
    - The canvas-home open question on this is closed.

18. **The period after a business switch.**
    - The board keeps the same period after switching. Specs say "stays for the session, per business".
    - Recommendation: keep an in-memory map from business id to period. A business opened for the first time starts on Today. Nothing is written to disk.
    - Orders keeps its own period (Canvas 3).

19. **Localised date names.**
    - `intl` has no `rw` date symbols, and `DateFormat(…, 'rw')` throws.
    - The bars app's rw weekdays are all "kuwa", so they can't be copied.
    - Put weekday and month names in the ARBs (en from the canvases, fr from the POS ARB, rw as drafts for the owner).
    - Presets are compared by id, never by label.

## C. Contradictions between boards, Live app, decisions and extracts

20. **Where Sign out lands.**
    - Canvas 2 Specs and the Live app (approved 29/11) say Welcome.
    - M1's router sends any signed-out user who has seen Welcome to Sign in, and `reuse.json` notes this.
    - Recommendation: an explicit Sign out goes to Welcome once, through a one-shot flag on `SessionState`. Get started then opens Sign in with the kept phone.
    - Session expiry and "Use password" keep M1's Sign in landing.

21. **Settings covers the tab bar, but Canvas 9 says drill-downs keep it.**
    - The board, the Live app and the shared staff gear all show Settings over the tab bar.
    - The specific board wins over the general motion rule. Put `/settings` and `/settings/change-password` on the root navigator.
    - Two follow-ups:
      - `sessionRedirect` sends staff from any non-`/staff` path to `/staff/home`, so exempt the `/settings` prefix.
      - The staff Home placeholder has no gear, so staff cannot reach Sign out or Lock now until M8. Add the gear to the staff Home placeholder in M2.

22. **Where Unlock returns after Lock now.**
    - The board's placeholder returns to Settings; the Live app and M1's router go to Home.
    - Use Home: no change to M1. Never ship the board's "Unlock (prototype)" or "Back to Home (prototype)" layers.

23. **Language changes and server text.**
    - `canvas-settings.json` says server messages "arrive in the new language from then on". This is wrong: core, administration and auth ignore `Accept-Language`, so server messages are always English.
    - Recommendation:
      - map known errors (status plus message) to app strings;
      - show the raw server text only for unknown messages, such as the env `INVALID_PASSWORD_MESSAGE`;
      - show the toast "Umo now shows in {language}" for every real change, English included, written in the new language. Not showing it for English is a prototype quirk.

24. **Sheet chrome differences.**
    - The close disc is #F4F4F5 on Canvas 2 and #E4E4E7 on Canvas 0 `app.css` and Canvases 3–8. Use #E4E4E7 app-wide: it is one shared component.
    - The grabber is #D4D4D8.
    - Ignore the detents in SheetSpec and Canvas 9. Every sheet hugs its content and stops 64 pt from the top.

25. **"Payment methods" vs the glossary.**
    - Canvas 0's glossary says "Payment mode" everywhere, and Specs repeat it.
    - The Home board's title and a11y say "Payment methods" / "By payment method", drawn after the glossary.
    - Keep the board's English. Use the glossary's translated term in fr and rw.

26. **Server rows.** The board keeps only one row open at a time, and opening another closes the first. Build that. All rows start collapsed; the credit board opens Jean only to show the state.

27. **Change password rules.**
    - The canvas shows only "Both passwords match". M1 rule 13 settled "a client minimum of 8 everywhere" and applied it to Canvas 1's password steps, which drew the same single line.
    - Apply the same rule list here (`PasswordRulesList`, length plus match) so every password form in the app agrees.
    - Leaving with typed input: follow Canvas 0's rule and ask "Discard changes" / "Keep editing". The board has no prompt, but it is the app-wide rule.

28. **Toasts.** Use Canvas 9's timing: 200 ms in, 2.8 s hold, 200 ms out. Keep the board's 104 pt offset on Home and Settings, and 114 pt on Change password above its bar.

29. **Stale lines on Canvas 2 Specs.** All three extracts list these and the builder must ignore them:
    - "Welcome to" title;
    - 32 pt figure tiles;
    - bare-white-icon header buttons and the red dot;
    - #F1F5F9 tiles;
    - the phone's own date picker;
    - the "hero card, mode bar, rows" skeleton.

## D. States the canvas does not draw

30. **A refresh fails with figures on screen.**
    - Specs say "keep them and show an inline notice with Try again", but no board draws it.
    - Use Canvas 0's inline notice:
      - #FEF2F2, radius 12, padding 12 16;
      - `error` icon 22 pt #B91C1C;
      - 15/20 text and a Try again link.
    - Place it between the period row and the sales card. Never replace the figures (the portal does; Specs list this as "not copied").

31. **The out-of-stock sheet has no drawn states.**
    - Needed: loading (skeleton rows), first-page error (compact error card with Try again), "Loading more", later-page error with Retry, and empty.
    - Use the app's pieces, with the portal's meanings.

32. **Business switch failure.**
    - The portal shows a hard-coded English "Error activating business".
    - Recommendation:
      - keep the current business;
      - stop the skeleton and show an error toast (needs a new string);
      - if activate succeeded but re-reading the configuration failed, see point 38.

33. **Change password errors.**
    - `PATCH /auth/user/update-password` returns 400 "Wrong current password" → the canvas copy under Current password.
    - Any other 400 (`INVALID_PASSWORD_MESSAGE`) → the server text under New password.
    - Offline or timeout → M1's "Your new password isn't saved yet. Check Wi-Fi or mobile data, then try again." above the bar.
    - Success keeps the tokens (the server revokes nothing) → toast, then the Done button.
    - Autofocus Current password after the push (Canvas 9: "keyboard opens with the first field").

34. **Change passcode server states.**
    - The board closes at once. Recommendation:
      - after "Enter it again": keys disabled and M1's busy line "Saving your passcode";
      - success: success haptic, close, toast;
      - 400 "Wrong current passcode": back to step "current", entry cleared, shake, app copy (new string);
      - offline: stay on "confirm" with M1's no-connection line;
      - new = current: refused on the phone as the portal does, back to "new" (new string, owner to word).
    - Keep the current passcode in state across steps. The board's `pc` state drops it.
    - A wrong current passcode here does not count toward Unlock's 5-try lock-out.
    - Expect a 500 "Failed to derive PBKDF2 hash" for legacy passcodes stored without a salt. Show a generic "Couldn't change your passcode" in that case.

35. **No internet vs couldn't load.**
    - `ApiExceptionMapper` returns `NetworkException` for decoder failures and unexpected statuses, so a parsing bug in the daily-report models would show "No internet connection".
    - Add `isOfflineError` (true only for connection errors with no response, and timeouts) and use it in `ErrorStateView` and on Home.

## E. Permissions

36. **The gating table for M2** (hidden, never dimmed):
    - **Bell, out-of-stock sheet and Purchase:** CREATE on `/inventory/purchases`. Hidden while the check is pending. Specs chose to fail closed; the portal fails open.
    - **"All client loans":** READ on `/reports/client-loans`.
    - **Quick actions:** the decision is "buttons follow portal permission scopes", so this is settled with no question:
      - Open tabs: READ `/orders`;
      - New purchase: CREATE `/inventory/purchases`;
      - Payment made: CREATE `/finance/payments-made`;
      - Client loans: READ `/reports/client-loans`.
      - `QuickActionsRow` centres fewer than four. Hide the whole row if none remain.
    - **"Add your products":** CREATE on products.
    - **Admin tab:** READ under `/administration`, otherwise four tabs. Keep the five branches, hide the tab item, map visible indexes to branches, and redirect `/admin*` to Home. Preload the menu tree during `loadConfigAndRoute` so the bar does not jump from 4 to 5 tabs.
    - **Settings rows:** not gated (Specs: password and passcode rows work for every role).
    - Route scopes are invalidated on a switch. Keep the previous value while they reload so the bell and quick actions do not flicker away.

## F. Risky technical points

37. **The active business is server state, per user.**
    - `POST /administration/business/activate/{id}` makes one assignment active for the user everywhere.
    - Switching on the phone switches the portal tab too. If the owner switches on the portal, the phone's next fetch silently returns the other business's figures under the old name and currency.
    - Recommendation: re-read `/administration/user/configuration` on resume and on pull to refresh. If `activeBusiness.id` changed, run the same in-place reload as a switch.

38. **The switch sequence and its races.** Order:
    1. Selection haptic. Close the sheet and pop Settings. Set the Home state to switching, which shows the skeleton.
    2. `POST activate`.
    3. `recheckConfig()`: the new name, currency and flags.
    4. Invalidate every business-scoped provider: business-day, report, stock, open count, scopes and menu.
    5. Refetch.
    6. Toast "Now showing {name}" once the figures arrive.
    - Cancel in-flight requests. A report requested just before activate can return the old business's data after it.
    - Key business data by `activeBusinessId`, and keep nothing alive across a switch.
    - If activate succeeds but `recheckConfig` fails, the server is on B while the app still says A. Never show A's name over B's figures: retry the config and keep the skeleton, or show the Home error card until it loads.
    - `SessionController.activateBusiness` today only invalidates menu and scopes, and has no switching state.

39. **Keeping figures while the period changes.**
    - A Riverpod family keyed by period has no previous value for a new key, so a period change would show the skeleton instead of the drawn 70% dim.
    - Hold the last shown report in a Home controller with a pending period. Use a generation counter or cancel token so a slow old response never overwrites a newer one.
    - Show the skeleton only on first load and on a business switch.

40. **Pull to refresh and resume.**
    - A refresh covers business-day, the report, the stock count, the open count and the configuration check (point 37).
    - The list needs always-scrollable physics so pull works on the offline and error cards (Specs: "pull to refresh works in every state").
    - Resume after less than 5 minutes refreshes in place. After 5 minutes or more, M1 shows Unlock and Home rebuilds, so don't fire both.
    - Light haptic at the threshold (Canvas 9).

41. **Timeouts and retries.**
    - The connect timeout is 15 s, and `apiRetryPolicy` retries network and timeout errors twice. On a hanging connection the offline card can take about 45 s to appear.
    - "This year" and "Last year" reports are single unpaged queries that can hit the 30 s receive timeout and then be retried, tripling the load.
    - Recommendation: no retry on `TimeoutException` for daily-report, a longer receive timeout for that request, and a check that Riverpod's provider retry does not stack on top of the client retry.

42. **M0 drift to fix before building screens:**
    - `UmoTopBar`'s 100 pt side columns overflow by 4 px with bell + gear. Use 104 pt, or centre the title in a Stack.
    - `showUmoSheet` sets `useSafeArea` and also adds 64 pt of top padding, so tall sheets stop about 118 pt from the top. The period sheet with a wheel open (about 784 pt) gets cut.
    - Toasts stack instead of replacing one another.
    - The count badge is inside the circle in #DC2626 with a white ring. The board has it at −3/−3, #EF4444, with a page-colour ring.
    - `Pressable` releases in 250 ms; Canvas 9 says 150 ms.
    - `StateCard` uses the 56 pt button; Home draws a 48 pt compact one.
    - `QuickAction` labels are `maxLines: 1` with no wrap, so fr and rw labels get clipped.

43. **Passcode verify returns 401 (for the shared `PasscodeSheet`, used from M3 on).**
    - A wrong passcode is a 401, so the refresh interceptor rotates the tokens and replays once before the error surfaces.
    - It works: a second 401 does not sign the user out. But every wrong try costs a refresh.
    - Change passcode uses only `update-passcode`, which returns 400, so M2 is not affected.

44. **Accessibility details the extracts leave open:**
    - each wheel column is one adjustable control (only the centre value is exposed);
    - the business switcher and the period button need 48 pt hit areas around their drawn 40 and 44 pt;
    - the bell label carries the count;
    - the greeting is the page header;
    - at the largest text size, server names wrap above the amount instead of squeezing it.

45. **Parallel build hygiene.**
    - ARB files, `app_router.dart` and `session_controller.dart` are shared hot spots. Give each one exactly one owner.
    - Add every M2 ARB key up front: en from the canvas, fr and rw marked as drafts.
    - Run `build_runner` and `gen-l10n` one unit at a time.
    - Create stub screens and sheet entry points with fixed signatures first, so units can compile in parallel.

## Questions for the owner

1. **Total sales figure.** Bind `totals.total` like the portal (sales plus other income, with other-income lines in the sheet) and keep the "Total sales" label? Or rename it "Total" like the portal? Or keep `totals.sales`, which differs from the portal on nights with other income? Recommended: `totals.total` with the "Total sales" label.

2. **The Credits line under each server.** Compute it from the credit list grouped by server name? It is the same money the Credits sheet already shows, but two servers with the same full name would merge. Or drop the line when the business has no credit category? Recommended: compute it.

3. **When Home shows "No sales yet".** Recommended:
   - show the card whenever the chosen period has no sales, with a period-aware title;
   - show "Add your products" only when the business has no products.

   The alternatives are to show the card only for businesses with no products, or never, keeping zero figures and empty sections.
