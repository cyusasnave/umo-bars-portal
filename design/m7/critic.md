# M7 critic: Administration (Canvas 7)

This compares the six M7 extracts with the sources they were built from:
- the extracts: `canvas-hub-business-activity.json`, `canvas-employees.json`, `canvas-roles-permissions.json`, `contract-business-employees.json`, `contract-access.json`, `reuse.json`;
- the boards in `umo-canvas7/project` (9 prototypes, their dc-import state boards, `adm.css`, `Specs.dc.html`), Canvas 0, Canvas 8 `PermissionTypes`, Canvas 9 Spec;
- the Live app (`umo-live/project/admin`, `home`, `staff/PermissionTypes`);
- the owner's decisions (the 29/11 navigation bullets win over the Canvas 2 and Canvas 7 paragraphs), `umo-bars-portal-api-only.md`, BUILD_PLAN M7, and M4's `DESIGN.md` (the owner chose portal parity on all seven M4 questions);
- the portal (`e6a6044`), umo-pos-administration, umo-pos-service, the authentication and authorization services and the audit service (`activity-manager`) through `gh api`;
- the app on `feature/admin` (`d629f22`, M0–M4 merged).

Spot checks made for this review:
- Boards:
  - `Specs.dc.html`: "Who sees what" lists `/administration/business` and `/administration/roles`, and "UPDATE for edits, business access and switching scopes". The three open questions are business access removal, the Locked chip and the activity user filter. Rules: "the phone message says 7, so the app checks 7" and "A failure keeps everything typed". The Employees no-results line reads "No employees found".
  - `canvas.json`: 30 boards. Every Emp*, Role*, Perm*, Biz* and Act* board is a dc-import of its prototype with props.
- Portal:
  - `path-translations.ts`: `/administration/business-profile/new` and `/:id` map to `/administration/business-profile`; `/administration/employees/roles` and `/roles/details/:id` map to `/administration/employees`.
  - `PermissionPage.tsx`:
    - `<Authorizer permission="add_permission">` wraps only the `TabsList` (the Assign | Create switcher);
    - the Assign `TabsContent` and the scope `Checkbox` (disabled only while loading) sit outside any Authorizer;
    - the page loads `/access/resource` (the whole catalog), `/auth/role` and `/administration/user?size=1000000`.
- Backends:
  - administration `UserIntegrationService`: `roles-to-remove` is the env value `ROLES_TO_REMOVE`, empty by default, so which roles it hides is unknown.
  - Audit `ActivityLogDetailedDto`:
    - `operationTime` is a `LocalDateTime` written as "yyyy-MM-dd HH:mm:ss" in the service's `APPLICATION_TIMEZONE`;
    - `requestTime` is a `String?` (a duration), not a time.
  - umo-pos-service `ActivityEventService`: the duration comes from `threadExecutionTimeMs`.
- App:
  - `app_router.dart:293-303`: `showAdminTab` = `canReadUnder('/administration')`. The Admin root is still `PlaceholderTabRoot(titleAdministration)`. Full-screen forms are `_fullScreen` children inside the branch on the root navigator.
  - `period.dart`: `lists = [today, yesterday, thisWeek, thisMonth, allTime]`, with no All-first list.
  - `activity_requests.dart:117`: `requestAt: parseActivityTime(json['requestTime'])`. `activity_rows.dart:319` falls back to `log.at`, so "Request time" shows the operation time.
  - `gates.dart`: `_aliasGates` is private, with `OrdersGates` and `InventoryGates`. `pubspec`: `image_picker` and `file_picker 13.3.3` are present.
  - `lib/core/l10n/arb/fragments/` doesn't exist yet. `design/scripts/merge_fragments.py` exists.

Rendering boards to PNG is broken on this Mac, so every check was made on markup, `adm.css` and renderVals. The extracts did the same.

Each point gives the gap and a recommendation. Points marked **Owner** need the owner (questions at the end). Everything else is settled by the sources: where they disagree, the latest statement wins, then the show-only-what-the-portal-shows rule. An explicit rule on the approved Specs board counts as a later statement than the portal's code.

## A. Where the extracts disagree with each other

1. **Who may assign roles and switch scopes on the portal. Owner.**
   - The extracts report the portal's gating differently:
     - `reuse.json` (AdminGates `permissionAssign = ADD_PERMISSION`, rules, open question 2) and `contract-business-employees.json` (`permissions.routes`: "ADD_PERMISSION / REMOVE_PERMISSION: Assign / unassign a scope") are wrong;
     - `contract-access.json` and `canvas-roles-permissions.json` are right.
   - Facts:
     - On the portal, Assign role and every scope checkbox need only READ on `/administration/permissions`. The `add_permission` Authorizer hides only the tab switcher to the staff "create scope" tab.
     - Neither the authorization service nor the auth service checks the caller.
     - Roles are global, so a switch changes access for every business on Umo.
   - Recommendation (question 1): the approved Specs, UPDATE on `/administration/permissions` for Assign and the switches. Without UPDATE, the subject screen shows the role details' read-only glyphs (check_circle `#15803D` / cancel `#A1A1AA`, spoken "On" / "Off") and no Assign button.
   - Fix `reuse.json`'s `permissionAssign` either way: it is `permissionsUpdate` (Specs) or `permissions` (parity), never `addPermission`.

2. **Feature folder.**
   - `contract-business-employees.json` says `lib/features/administration/`; every other extract says `lib/features/admin/`.
   - Use `lib/features/admin/{hub,business,employees,roles,permissions,activity_logs,shared}`.

3. **The Assign list's source. Owner (question 2).**
   - `canvas-roles-permissions.json` copies the portal's `GET /auth/role`: every role, unsorted, including the roles `ROLES_TO_REMOVE` hides.
   - `contract-access.json` recommends `GET /administration/user/role`: sorted, filtered, and the same list as Role permissions and the employee form.
   - Recommendation: the filtered list. An owner must never grant a menu to a role they can't see anywhere else in the app.

4. **What the lists' periods count from.**
   - `canvas-employees.json` anchors Employees on the business date T. `canvas-hub-business-activity.json` anchors Activity logs on the phone's calendar date.
   - Both servers filter by calendar date:
     - auth on the user's `createdOn`, in the request's timezone;
     - audit on `operation_time`, in its `APPLICATION_TIMEZONE`.
   - Between midnight and the cutoff, a T-based "Today" would ask for yesterday.
   - Recommendation: both Administration lists use the calendar date. Pass `today: DateUtils.dateOnly(DateTime.now())` to `showDatePickerSheet` and `rangeFor`. Every other list keeps T.

5. **How long a period lasts.**
   - `canvas-employees.json` resets the period and search each time the screen opens. M4 settled that each list keeps its period for the session per (user, business, scope), as M3's `ScreenPeriod` does.
   - Use the M4 rule for Employees and Activity logs, defaulting to All time. Search is cleared on each open, as on every other list.

6. **Page sizes.**
   - Employees takes 20 a page (`ListParams` default; the portal uses 10, and administration builds every page in memory).
   - Activity logs takes 10, because administration clamps the size to 1–10.
   - Roles, the menu tree and scopes are unpaged.

7. **String key prefixes.**
   - The extracts propose `admin…`, `biz…`, `roles…`/`role…`, `perm…` and `activity…`.
   - The build uses the agreed prefixes:
     - `adm…` for the hub and business profile;
     - `emp…` for employees and business access;
     - `role…` for roles;
     - `perm…` for permissions;
     - `act…` for new Activity logs keys.
   - M4's existing `activity*` keys (row, sheet, error, end) stay as they are and are reused, not duplicated.

8. **Shared models and requests.**
   - There is one `AdminRole {id, name, description?}` and one `adminRolesProvider` (`GET /administration/user/role`), used by the employee form's chips, the Role permissions list and the Assign sheet. `reuse.json` has `EmployeeRole` and `Role` as two types.
   - The admin unlock is `UnlockEmployeeAccountRequest`. `UnlockAccountRequest` is taken by the auth OTP flow.
   - The access tree gets a fuller model, `AccessResource` (id, name, alias, ordering, typeName, policy, grantedScopes, children). `MenuResource` stays the viewer's MENU tree.

9. **`requestTime`.**
   - `canvas-hub-business-activity.json` says `ActivityLog.fromJson` "already reads exactly these". `contract-business-employees.json` shows it parses `requestTime` as a date, and the audit DTO confirms it is a string duration ("120ms").
   - Fix it once in `record_activity`:
     - store `requestTime` as text and show it verbatim under SYSTEM › Request time;
     - leave the row out when it is missing, with no fallback to the operation time.
   - This corrects M4's record Activity too.

10. **Scope order.**
    - `canvas-roles-permissions.json` keeps API order. `contract-access.json` notes that `GET /access/scope/resource/{id}` has no ORDER BY, and sorts in a fixed order.
    - Undefined order makes switches jump between loads, so sort everywhere (role details chips and subject switches) in this order: READ, CREATE, UPDATE, DELETE, EXPORT, VIEW_ACTIVITY_LOGS, LOCK_AND_UNLOCK_ACCOUNTS, then the rest by name.

11. **Where the record-activity code lives.** `reuse.json` wants the global list to share `record_activity`. That is right: one unit owns `lib/core/widgets/record_activity/*` and makes three changes there:
    - extracts `ActivityLogSlivers`;
    - adds `ActivityLogsRequest`;
    - makes the `requestTime` fix (9) and the URL preview (27).

## B. What the canvas shows vs what the API and portal return

12. **Aliases.**
    - Every extract agrees that the Specs board's `/administration/business` and `/administration/roles` don't exist.
    - The real aliases are:
      - `/administration/business-profile` for the profile and its form;
      - `/administration/employees` for employees and roles;
      - `/administration/permissions`;
      - `/administration/activity-logs`.
    - Route segments mirror them (`/admin/business-profile`, `/admin/employees`, `/admin/employees/roles`, `/admin/permissions`, `/admin/activity-logs`).

13. **The business PUT replaces the record.**
    - `PUT /administration/business/{id}` writes null for any nullable field it doesn't get: logo, MoMo code and name, businessType, creditCategoryId.
    - Build the body from the loaded `Business` plus the edits, every time:
      - send `businessType: 'BAR'` as the portal does;
      - send `cutoffTime` exactly as `HH:mm`;
      - send `creditCategoryId` as null for None.
    - Re-read `GET /administration/business/active` after a 2xx (the response's `creditCategoryName` is a formula and may be stale).
    - The id is the one loaded from `/active`, never the session's.

14. **Duplicate TIN or email.**
    - The server answers 500 with SQL text. Don't show it.
    - When a 5xx message contains `duplicate key`, show "This TIN or email is already used by another business." (new copy, `admBizDuplicate`). Otherwise show the generic save failure.

15. **A stale credit category.**
    - When `creditCategoryId` is set but `creditCategoryName` is null (the category was deleted), the profile shows "None", as the portal does (`creditCategoryName ?? 'None'`).
    - The form preselects None and sends null unless the user picks a category. That matches what the profile shows. The portal resends the dead id, so its form can't save.

16. **The business phone rule.** The Specs board says explicitly "the phone message says 7, so the app checks 7".
    - Check at least 7 digits, with "Phone number must be at least 7 digits long.".
    - Send the phone as typed, trimmed (the portal's update doesn't strip it).

17. **A failed logo upload.**
    - The Specs board says "A failure keeps everything typed".
    - On an upload failure, save nothing. Keep the form and the picked image, and show "Couldn't upload the logo. Nothing was saved.".
    - Upload only a newly picked image, on Save, before the PUT. Keep the returned URL so a second Save doesn't upload again.

18. **Employee email.**
    - Create builds `{username}@gmail.com`, as the portal does; the API needs a unique email.
    - Edit first reads `GET /auth/user/{id}` and sends that email unchanged, as the Specs board says. The auth service refuses any change on a verified account.
    - That response carries `tfaSecret`: never log, cache or persist it (see 66).

19. **Employee search.**
    - The search is case-sensitive, and the auth service drops the date range whenever a search is sent.
    - Portal parity: send both and show what comes back. The no-results card reads the query.
    - Report both to the backend.

20. **Two-factor turned off by an edit.** Omitting `tfaEnabled` turns two-factor off; sending true would make a new secret. Portal parity: omit it. Report it to the backend.

21. **A create that fails after the account exists.**
    - The 500 "User created but business assignment failed: …" leaves an account with the phone taken and no business.
    - Don't show the raw text. Show "The account was created but couldn't be added to this business. Contact Umo support." (new copy, `empCreatePartial`), reload the list, and report it.

22. **Role server errors.**
    - Role create, update and delete return 500 with SQL for:
      - a duplicate name (`uk_role_name`): "A role with this name already exists.";
      - a name over 45 characters: prevented by `maxLength` 45 on the field;
      - a role still held by any user, even a deleted employee (`fk_role_user_role`): "This role is given to employees, so it can't be deleted. Remove it from them first.".
    - Anything else shows the generic failure. Never show a 5xx body verbatim.

23. **Orphan grants after a role is deleted.**
    - A deleted role's grants stay in the authorization service. `GET /access/resource/{id}/permission` then answers 404 for every menu it held, and a deleted employee's user-policy grants do the same.
    - Show the resource screen's error card with Try again: not the portal's silent empty list, and no clean-up of our own.
    - Report the missing cascade to the backend.

24. **Scope descriptions.** The subject screen's second line is `scope.description` from the API ("Read a record"), or nothing when it is empty. The canvas lines ("Open the page and see its data") are samples.

25. **What the activity logs contain.**
    - Only services that publish activity events appear, which is the core service.
    - Business profile edits, employee and role changes, permission switches and sign-ins are never logged.
    - Search matches the user name, email, service name and a generic description, never a product name.
    - Nothing to build. The integration review must not treat "my edit isn't in the list" as an app bug.

26. **Activity errors that look empty.**
    - Administration turns any audit failure into an empty 200 page, so the app can only show "No activity logs found". The error card is for non-2xx and connection failures.
    - `contract-business-employees.json` also suspects audit's `(:userIds IS NULL OR a.user_id IN (:userIds))` fails for businesses with two or more users, so owners would always see an empty list.
    - The integration review checks this on dev with a business that has 2+ users and reports it. No app workaround: calling audit directly would skip the per-business scoping.

27. **URL change values.**
    - The portal shows a "Preview {Field}" link for a change value that is a URL (a new logo, attachments). Canvas 7 and M4 show the URL as wrapping text.
    - Portal parity: inside `ActivityValuePill`, an http(s) value shows a "Preview" text button (48 pt target) that opens it with M4's `openAttachment`. Show it in both Activity screens.

28. **The portal's activity date bug.** The portal sends `toISOString()` dates, one day early in Kigali. Don't copy it: send local `yyyy-MM-dd`.

29. **No user filter.** The Specs open question ("Report it?"): administration has no `userId` parameter. Build without the filter and report it to the backend, together with 26.

30. **Business access is add-only.**
    - The Specs open question: there is no unassign endpoint.
    - Build the drawn sheet, with assigned businesses as fixed "Has access" rows and Save enabled only after a new pick. Send only the new ids (same server effect as the portal's full list).
    - Report the missing endpoint. Deleting the employee is the only way to cut access, and it cuts every business.

31. **The Locked chip. Owner (question 4).**
    - The Specs ask "Keep it?".
    - Facts:
      - `accountLocked` is in every row;
      - the portal shows the lock state in every row through its lock button's icon and tooltip ("Locked" / "Unlocked");
      - the chip also catches accounts the auth service auto-locked after failed sign-ins (unlock doesn't reset the counter).
    - Recommendation: keep it. It is the phone's way of showing the state the portal's row icon shows.

32. **The Inactive chip.** Inactive means `accountEnabled` false: the employee hasn't set a password yet. A new employee shows as Inactive until their first sign-in.

## C. Contradictions between boards, Live app, decisions and BUILD_PLAN

33. **When the Admin tab shows.**
    - BUILD_PLAN says "The Admin tab needs any `/administration` READ", and the code uses `canReadUnder('/administration')`. That also matches staff-only aliases (`/administration/plans-billing`, `/administration/system-settings`).
    - The portal sidebar also hides a child whose parent menu lacks READ.
    - Recommendation:
      - show the tab when any of the four hub aliases is readable and every ancestor menu of it is readable;
      - add `MenuTree.canReadPath(alias)` (ancestors included) and `MenuTree.canReadAnyPath(aliases)` in `menu_resource.dart`;
      - use them for the Admin tab and the Admin hub rows only.
    - Leave `canRead` and `canReadUnder` unchanged for other hubs, so M5, M6 and M8 aren't surprised. Report the ancestor difference so M9 can align the rest.

34. **The permissions tree.**
    - BUILD_PLAN says "roles and the permissions tree". Canvas 7 and the portal show role details as a view-only tree (check or cross, scope chips, children indented), and change permissions one scope switch at a time on Permissions.
    - The API has no bulk save (`PUT /access/resource/role/{id}` doesn't exist). The portal's tri-state `tree.tsx` isn't imported anywhere.
    - Build no tri-state tree and no "save the tree". The integration review rewords BUILD_PLAN M7.

35. **Per-record activity.** BUILD_PLAN's "plus per-record `/audit/activity-log/...`" was built in M4. M7 builds only the global list.

36. **Settings.** Decisions (Canvas 2 and Live paragraphs) still say Settings links to Administration; the 29/11 bullet removed it. The code already has no such row. Nothing to change.

37. **Board transitions and tab bars.**
    - The boards slide forms in from the right and draw no tab bar.
    - M4's settled rules win:
      - full-screen forms (Update business profile, New employee, Update employee) slide up over the tab bar, their chevron acts as Cancel, and they close back to whatever opened them;
      - every drill-down keeps the tab bar with Admin selected.
    - Role form, Assign role, Manage business access, Day ends at, Period and Filter are sheets.

38. **New employee from the hub.** In the Live app it goes back to the Employees list. The app goes back to the hub, with the toast shown there (M4 rule 5).

39. **Employees no-results copy.** The Specs say "No employees found … Clear search"; the drawn `EmpNoResults` reads "No results for "…"" / "No employees in this period" with "Clear search and period". Build the drawn state. With no search and no period, the title "No employees yet" appears alone (rare: the viewer is listed).

40. **"Edit employee" vs "Edit".** The Specs row says "Edit employee"; the board's action row says "Edit". Build "Edit", with the screen-reader label "Edit {name}".

41. **Period tile order.**
    - Canvas 6 and 7 boards put All time first; Canvas 0 and `PeriodPreset.lists` put it last.
    - Add `PeriodPreset.allFirst = [allTime, today, yesterday, thisWeek, thisMonth]` in `period.dart` (core-plumbing), for Employees and Activity logs.
    - M6 (Reports) needs the same list and is being built in parallel. Whichever milestone merges second reuses the first one's constant instead of adding a twin. The integration review checks this.

42. **"Forgot passcode?"** The Live app links it to the Canvas 1 Unlock screen. The shipped M3 and M4 passcode actions pass no `onForgot`. Do the same here, so every passcode confirm looks alike; wire it everywhere at once later if the owner wants.

43. **Canvas 9's "New items arrive".** It lists Activity logs, but neither the portal nor Canvas 7 polls them. Leave it out; pull to refresh reloads page 1.

44. **Hub content.**
    - Four rows in the portal menu's order: Business profile, Employees, Permissions, Activity logs.
    - Two centred quick actions: New employee (with the + badge) and Edit business.
    - No Roles row, no Add business, no New role or Activity quick action.

## D. States the canvas does not draw

45. **Hub.**
    - Quick actions and rows stay hidden while scopes load (failing closed), using the Inventory hub's `_open` / `_retryFailedScopes` pattern.
    - When the scopes request fails: an InlineNotice with Try again.
    - With no readable row (possible only before 33 lands): the no-access card "You don't have access to Administration" + body.

46. **Business profile and form.**
    - Profile:
      - loading skeleton (header + 8 rows), error card ("Couldn't load the business profile" + Try again), offline card;
      - logo: shown when present, initial on load failure, TIN chip hidden when empty;
      - pencil hidden without UPDATE or without a business.
    - Form:
      - the current currency chip shows at once from `business.currency`, and the other chips appear when the lookup loads;
      - if the currency or category lookup fails, an inline retry inside its chip row. Save stays enabled, because the current values are already known;
      - saving: CTA spinner, inputs locked, logo tile shows upload progress, no second tap;
      - Day ends at: a saved odd value ("05:30") appears on the wheel in order.

47. **Employees.**
    - List:
      - skeleton, error, offline, load-more failure;
      - the stale-row case: 400 "Account is already locked/unlocked" shows the server text and reloads the list;
      - 404 on edit, lock or delete: "This employee was removed." (new `empGone`), then the list reloads and the sheet closes.
    - Form:
      - the role chips' loading row, and an inline retry when they fail;
      - no roles at all: the chips' place shows "No roles yet. Add one in Role permissions." and Save stays blocked with "Pick at least one role.".
    - Business access sheet:
      - skeleton cards while either list loads, and an inline retry when one fails;
      - when every business is already assigned, all rows are fixed and Save stays off.

48. **Roles.**
    - List: empty ("No roles yet") and error states.
    - Role details:
      - the tree's skeleton and error states;
      - an empty tree reads "No permissions yet." (`roleTreeEmpty`);
      - a deleted role (404) reads "This role no longer exists." (`roleGone`), and the ⋯ button is hidden.
    - The FK refusal message from 22.

49. **Permissions.**
    - Menu: empty and error states.
    - Resource screen:
      - a resource with neither role nor user policy shows "This menu has no role or user policy yet." (new `permNoPolicy`; the portal's key is missing from its en.json);
      - the 404 orphan case from 23;
      - all roles already assigned: "All roles have been assigned.".
    - Subject screen:
      - a resource with no scopes shows `permNoScopes`;
      - a switch failure flips back with a toast;
      - Assign on a resource with no scopes: "No scopes available for this menu." and nothing is sent.

50. **Activity logs.** M4's states (skeleton, error, offline, notice on a failed refresh, end footer) through `ActivityLogSlivers`, with the global list's own empty card:
    - title alone when nothing is applied;
    - "Try another word, filter or period." + "Clear search and filters" otherwise.

## E. Permissions

51. **Gates per route and action.** Everything is hidden, never dimmed, and fails closed while loading. The server checks none of these.

| Where | Gate |
|---|---|
| Admin tab | MENU READ on any of the four hub aliases, with every ancestor readable (33) |
| Hub row Business profile / Employees / Permissions / Activity logs | `menuCanReadPath` of `/administration/business-profile`, `/administration/employees`, `/administration/permissions`, `/administration/activity-logs` |
| `/admin/business-profile` | READ business-profile |
| Pencil, hub Edit business, `/admin/business-profile/edit` | UPDATE business-profile (+ READ for the quick action) |
| `/admin/employees`, the Role permissions row, `/admin/employees/roles/**` | READ employees (the portal's Role Permissions button has no scope of its own) |
| person_add, hub New employee, `/admin/employees/new` | READ + CREATE employees |
| Edit, `/admin/employees/:id/edit` | UPDATE employees |
| Manage business access | UPDATE employees, viewer not superAdministrator or supportStaff, viewer's `assignedToMultipleBusinesses` |
| Lock / Unlock account | LOCK_AND_UNLOCK_ACCOUNTS employees |
| Delete employee | DELETE employees |
| + New role / Edit role / Delete role | CREATE / UPDATE / DELETE employees; ⋯ only when at least one row would show |
| Change permissions (role ⋯) | READ permissions |
| `/admin/permissions/**` | READ permissions |
| Assign role, scope switches | Owner question 1 (recommended: UPDATE permissions) |
| Canvas 8 "Only on {resource}" slot | ADD_PERMISSION / REMOVE_PERMISSION on permissions: an empty slot in M7, built by M8 |
| `/admin/activity-logs` | READ activity-logs (not VIEW_ACTIVITY_LOGS, which stays on M4's per-record Activity) |

`adminRedirect`, chained after `inventoryRedirect`:
- a pushed `/admin/*` route without READ goes to `/admin`;
- a form route without its scope goes to its list or profile.

52. **Who may see Permissions.**
    - Anyone with READ on `/administration/permissions`, as on the portal.
    - M7 builds none of the staff-only parts, whatever scopes a business viewer holds:
      - the Resources tab (MANAGE_UI_ELEMENTS);
      - create and delete scope (ADD_PERMISSION / REMOVE_PERMISSION);
      - resource edit, delete and policy switch.
    - The subject screen exposes a `below` slot under the switch card for M8.
    - Staff use their own shell (Canvas 8) and don't reach these screens in M7.

53. **The app's gates are the only guard.** Report to the backend as one security note, with no app change:
    - auth lets any signed-in user lock, unlock, edit or delete any user id;
    - `GET /auth/user/{id}` returns `tfaSecret`;
    - administration's business PUT and business assignment accept any id without an ownership check;
    - `/access/**` and `/auth/role/**` check no caller scope.

54. **Business access uses the viewer's own config.** The Manage business access gate reads the signed-in user's `UserConfig` (superAdministrator, supportStaff, assignedToMultipleBusinesses), as the portal does, never the employee's.

55. **After a grant, revoke or role change.**
    - Invalidate `menuTreeProvider(currentOwner)` and every `routeScopesProvider`, so the editor's own tabs, rows and buttons follow if they hold the edited role.
    - A `permissionsChanged` signal reloads a role details screen lower in the stack when it shows again.
    - If the viewer loses READ on a screen they are on, the redirect sends them to `/admin` with "You no longer have access to this screen." (new `admAccessLost`).
    - Other users see the change at their next sign-in or business switch (and other authz instances lag up to 60 s). Accepted.

## F. Forms, sheets and saving

56. **Business form.**
    - `FullScreenFormScaffold`, 7 solid fields with the `#71717A` border (the board's `#A1A1AA` fails 3:1).
    - Operation currency and Credit category as one-row chip scrollers. Day ends at as a PickerField opening the hour wheel sheet, whose "Use HH:00" button shows from the start, as drawn.
    - Errors show under each field after the first Save, on trimmed values. One PUT per tap; never re-sent on focus (portal behaviour not copied).
    - After a 2xx:
      - toast "Business info updated successfully.";
      - `recheckConfig()` (name, logo and currency in Home, Settings and the money prefix);
      - invalidate `businessDayProvider` (the cutoff moves T), `myBusinessesProvider` and the profile.

57. **Logo.**
    - A source sheet with Camera, Photos and Files. Camera and Photos pick one image with `image_picker` (maxWidth 1024, quality 85, as Setup). Files uses `file_picker` limited to jpg, jpeg and png, so the portal can render whatever the phone uploads.
    - The 2 MB cap (`maxUploadBytes`) shows the `fileTooBig` toast. There is no Remove, because the portal can't remove a logo either.
    - The upload uses the existing `UploadFileRequest`, with the mime type from the extension.
    - `Info.plist` already names the business logo (M4).

58. **Employee form.**
    - First and last name side by side (stacked at large text sizes), with a 150-character cap.
    - Phone: trimmed text must match `^[+]?[\d\s-]+$`; send it with spaces and hyphens removed, and with no country code added. See question 7 for `+250`.
    - Role chips: multi-select, at least one, in API order.
    - Edit seeds from the row, then re-reads `GET /auth/user/{id}`: the current email, plus roles the picker can't show (question 5).
    - New and Edit both close to their opener with the toast.

59. **Sheets and passcodes.**
    - Role form: a white sheet with Role name (max 45) and Description (max 255), both trimmed and required. It seeds from the role on screen; `GET /auth/role/{id}` is used only for a deep link.
    - One passcode sheet per destructive action (lock, unlock, delete employee, delete role), through `verifyPasscodeThen`, with no sheet on a sheet:
      - lock and unlock return to the employee sheet with the chip flipped;
      - delete closes it and the row leaves the list;
      - Cancel on delete role returns to the ⋯ sheet.
    - Creates the server doesn't dedupe (employee, role) are never retried automatically. Grants are safe to retry (duplicates are skipped).

## G. Risky technical points

60. **How permission changes save.**
    - There is no tree save. Each switch is one `POST …/permission [{subjectId, scopeId}]` (a bare JSON array) or one `DELETE …/permission/{permissionId}`.
    - Run one call at a time per subject screen. The tapped switch flips at once and shows a spinner; the other switches stay inactive until the call settles. Then re-fetch the subjects and settle every switch from that answer. On failure, flip back and show the toast.
    - This avoids two refetches racing each other and a revoke being sent with a `permissionId` that is already stale.
    - Assign grants only the scope whose name contains "read", else the first scope, as the portal does.

61. **Locking yourself out, and shared roles. Owner (question 3).**
    - Roles are global, and other services look several of them up by name: Business Owner, System Administrator, Customer Support, Cashier, and the default account role. Renaming or deleting one breaks owner setup, staff detection or sign-up for every business. Turning off READ on `/administration/permissions` for Business Owner removes it from every owner, the editor included.
    - Nothing stops either, on the portal or on the server.
    - Recommendation:
      - hide Edit and Delete on those four role names for business viewers;
      - before turning off a scope on a role the viewer holds, show an alert: "You have this role. Turning this off removes it from you and from everyone with this role in every business." with Turn off / Cancel;
      - report both to the backend.

62. **Locking or deleting the signed-in user or the owner. Owner (question 6).**
    - The viewer appears in the Employees list, and the portal lets them lock or delete themselves. Their session then dies at the next refresh, and they can't sign in again.
    - Recommendation: hide Lock and Delete on the viewer's own row.
    - After the viewer edits themselves, `recheckConfig()` and invalidate the menu tree and route scopes (their roles may have changed).

63. **Switching business while editing.**
    - The full-screen forms and the employee, business access, role form, passcode, assign, period and filter sheets close on a switch (`FullScreenFormScaffold`'s variant and `showWhileSameBusiness`).
    - Employees, the business profile and Activity logs reload for the new business and stay open. Activity logs doesn't pop, unlike the per-record screen.
    - Role permissions, role details and Permissions are global: they stay and re-fetch.
    - A business PUT already in flight keeps its loaded id, so it updates the business it was opened for.

64. **cutoffTime and time zones.**
    - The wheel offers 00:00–23:00, plus a saved odd value. Send `HH:mm`; `HH:mm:ss` is a 400.
    - The server stores the time with the account timezone's current offset and returns `HH:mm` in the caller's timezone.
    - Show the API's string verbatim on the profile and the form, and never convert it with the phone's zone. Kigali has no DST.
    - Parse odd or `HH:mm:ss` values defensively (`parseCutoffHour`).
    - After saving, refresh T (56). Home and the period sheets then move to the new day end.

65. **Activity times.**
    - `operationTime` is a `LocalDateTime` in audit's `APPLICATION_TIMEZONE`. M4 parses it as local wall-clock time.
    - The integration review compares a fresh change's time on dev. If it is 2 h off (audit running in UTC), fix `parseActivityTime` once, for both Activity screens.

66. **Sensitive response.**
    - `GET /auth/user/{id}` carries `tfaSecret`. Read only the needed fields into the form; never keep the raw map.
    - Make sure the Dio logger, in debug too, doesn't print bodies for `/auth/user/` paths (redact it in the API core).

67. **List cost.**
    - Administration fetches every auth user 100 at a time for each Employees page.
    - Debounce 300 ms, cancel older requests, and fetch no counts beyond the list's own `totalElements`.
    - If the session has no active business, Employees isn't offered: the server would return every account on the platform.

68. **Shared providers to refresh.**
    - After an employee create, edit or delete: invalidate `sellersProvider` (Orders' Server filter) and the employees list.
    - After a role change: invalidate `adminRolesProvider` (list, form chips, assign).

69. **Largest text size.**
    - Hub quick actions: 2 → 1 column.
    - Employee rows: the name wraps, and the chips drop under the meta line.
    - Business access cards grow in height.
    - Role tree: chips wrap.
    - Subject switches: title and description wrap, with the switch aligned to the top.
    - Hour wheel: cells keep their 36 pt pitch, with text capped at 1.4×, and the "Use HH:00" button wraps.
    - The employee form's name fields stack. Passcode titles with long names wrap.
    - Period tiles: 2 → 1 column.
    - Sticky CTAs wrap to two lines and never truncate.
    - Every row, chip, switch and text link has a 48 pt target.
    - Reduce Motion: the shared 150 ms fade.
    - Screen-reader labels:
      - "Edit {name}", "Lock {name}'s account";
      - scope switches "{scope}, on/off", tree rows "{menu}, can open, Create, Update";
      - role chips as checkboxes.

## H. Parallel build hygiene

70. **Shared files with the other milestones.** `app_router.dart` (+ `.g`), `placeholder_screens.dart`, `gates.dart`, `menu_resource.dart`, `period.dart`, `lookups.dart` and the ARB files are also touched by M5, M6 and M8 in other worktrees.
    - `core-plumbing` keeps its edits small and in one block per file:
      - an `// Administration (M7)` group of Routes;
      - one Admin branch block;
      - `AdminGates` after `InventoryGates`;
      - `allFirst` after `movements`;
      - ARB keys in one block, prefixed `adm…`, `emp…`, `role…`, `perm…`, `act…`.
    - It reuses existing keys (`tabAdmin`, `titleAdministration`, `periodApplyFilters`, `activity*`, `deleting`, `tryAgain`, `backTo`, `deleteNameTitle`).

71. **Strings.**
    - `core-plumbing` adds every M7 key up front: en verbatim from the boards and this critic's new copy, fr and rw as drafts, ICU plurals for employees, roles, permissions and changes.
    - Later units add keys only through `lib/core/l10n/arb/fragments/<unit>_{en,fr,rw}.json`, and deletions through `<unit>_remove.json`.
    - `integration-review` merges them with `design/scripts/merge_fragments.py`.

72. **Code generation.** Only `core-plumbing` runs `build_runner` (router providers) and `gen-l10n`. Every other unit writes Riverpod providers by hand.

73. **Cross-unit calls.**
    - Feature units never import each other's presentation files.
    - `core-plumbing` creates every screen stub with primitive parameters, plus the signature stub `Future<bool?> showBusinessAccessSheet(BuildContext, WidgetRef, {required String employeeId, required String employeeName})`.
    - Shared admin models, requests and providers live in `admin-shared`.
    - Temporary tests live only in a scratch copy and are deleted after they pass.

## Questions for the owner

1. **Who may change a role's access on the Permissions screen** (assign a role to a menu and turn its permissions on or off)?
   - Roles are shared by every business on Umo, so each change reaches every bar. The server checks nothing.
   - Options:
     - only people with the "Update" permission on Permissions, as the approved Specs say; others see the switches read-only (recommended);
     - anyone who can open Permissions, as the portal does;
     - "Add permission" to assign or turn on, "Remove permission" to turn off.

2. **Which roles the "Assign role" sheet offers.**
   - The portal's list also includes roles hidden from business owners everywhere else (for example staff roles).
   - Options:
     - only the roles shown on Role permissions (recommended);
     - every role, as the portal does.

3. **Protecting the shared built-in roles.**
   - Renaming or deleting Business Owner, System Administrator, Customer Support or Cashier breaks sign-up or owner setup for every business. Turning off a permission on your own role also removes it from you and every other owner.
   - Options:
     - hide Edit and Delete on those four roles, and ask "You have this role…" before turning off a permission on a role you hold (recommended);
     - only hide Edit and Delete on those four roles;
     - allow everything, as the portal does.

4. **The red "Locked" chip on employees.**
   - The portal shows only Active or Inactive in words, and shows the lock state through each row's lock icon.
   - Options:
     - keep the chip, as drawn (recommended);
     - drop it and show only Active or Inactive.

5. **Editing an employee who holds a role you can't see** (roles hidden from business owners).
   - The portal silently removes that role when the employee is saved.
   - Options:
     - keep it: send it back unchanged (recommended);
     - remove it, as the portal does.

6. **Locking or deleting your own account from Employees.**
   - The portal allows it. You are then signed out at once and can't sign back in.
   - Options:
     - hide Lock and Delete on your own row (recommended);
     - allow it, as the portal does.

7. **Employee phone numbers typed with +250.**
   - The portal saves "+250788…" as the sign-in name. The app's sign-in turns "+250" into "0", so that employee could never sign in on the app.
   - Options:
     - save it as 0788… on this form, the same way sign-in reads it (recommended);
     - save it as typed, as the portal does, and report it.
