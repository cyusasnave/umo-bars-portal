1. **The refresh call does not match.** The canvas says `GET /auth/user/refresh-token?rotateRefreshToken=true` (Unlock, Session ending, Splash). The portal sends `POST /auth/user/refresh-token` with no body, no query parameter, and the refresh token as Bearer. Check the method and the `rotateRefreshToken` parameter on the server before building.

2. **The canvas assumes a quiet background refresh that the portal does not have.** The "Still there?" sheet footnote says the app refreshes quietly, which the portal never does. The portal also has no retry on 401. The app needs:
   - one shared refresh call at a time, because with rotation a second parallel refresh on the old token fails and logs the user out;
   - one retry after a refresh on any 401;
   - the refresh token's lifetime. The sheet is meant to show "when the refresh itself is about to run out", but the portal times its modal on the access token's `exp`. Nobody has said whether the refresh token is a JWT with an `exp`, or whether rotation extends it. Without that, the 60 s trigger cannot be computed.

3. **"Confirming your payment" has nothing to poll.** Specs say "IremboPay status checks every 3 s, 2 min", but the contract has no invoice or payment status endpoint. The portal trusts only the inline.js callback (`!err`) and never checks `resp.status`. Also undefined:
   - what happens when the 2 minutes run out;
   - whether "we keep checking even if you close the app" is true. Today only the client calls `PATCH /process/{id}/complete`, so if the app closes after payment, nothing completes setup.

4. **IremboPay closing does not match.** The canvas sheet has a "Close" button and treats closing as "check the status". The portal hides IremboPay's close button with CSS, so the modal cannot be dismissed. The Flutter build also needs a WebView page that loads inline.js with `NEXT_PUBLIC_IREMBOPAY_PUBLIC_KEY` (a `pk_live_` key), the `invoiceNumber` and the locale, plus a JS channel back to Dart. Decide how closing maps to "Payment didn't go through · You weren't charged", which can be false if the user paid and closed before the callback arrived.

5. **Retrying or resuming payment can charge twice.**
   - "Try again · RWF [total]" and "Choose another plan" do not say whether to reuse the saved `invoiceNumber` or call `POST /administration/onboarding/process` again (which makes a new invoice and leaves the old one open).
   - On resume, the portal reopens IremboPay with the saved invoice without checking whether it was already paid, which contradicts "Don't pay again".

6. **There is no recovery when setup fails after payment.** "Payment received; setup didn't finish" with a "Try again" that retries only `PATCH /process/{id}/complete` is described in Specs but not drawn. More importantly, the server checks TIN and email across all businesses. If that rejection comes at complete time, after payment, retrying complete can never succeed, and there is no path to edit the business while keeping the payment.

7. **Home can open before the business exists.** After complete, the backend creates the businesses. "Done · Home hand-off" assumes Home of the first business, but `GET /administration/user/configuration` may still say `assignedToBusiness: false` (sending the user to setup or You're not in a business yet). It may also say `/process` is completed with no business yet, while the portal sends `completed` to the dashboard. This needs a defined wait or retry, and a decision on which business becomes active.

8. **Detecting the default password does not work the way the canvas assumes.**
   - The portal compares the typed password with the bundled `NEXT_PUBLIC_DEFAULT_PASSWORD` and makes no API call. Anyone who types that value, even after changing it, lands in "First sign-in".
   - The splash routing table lists "Password is the default one an admin set" as a splash route, but at splash the app has no password, so this can only be detected at Sign in.
   - Decide: bundle the secret (through build config, not source), or call `POST /auth/login` first and compare only when it succeeds. Or ask the server for a "must change password" flag.
   - The First sign-in step 1 copy says "We sent a 6-digit code", but the portal sends no OTP before navigating. The app must call `POST /auth/send-otp {emailOrUsername: phone}` on entry and carry the phone over from Sign in (the portal drops it).
   - The `userId` for `POST /auth/passcode/set/{userId}` must come from `data.id` of `PATCH /auth/set-account-password/{otp}`, because no login happened.

9. **Sign in cannot tell its failures apart.** The canvas routes a 401 to Error – Wrong password and a lock to "Your account is locked". The portal never branches on status and shows `error.message`. The server's status codes or error codes are needed for:
   - wrong password;
   - account locked (too many tries vs locked by the business);
   - unknown number (no screen exists for it);
   - registered but not activated (no screen or route exists for it).
   
   The same applies to:
   - OTP wrong vs expired on every code screen (the canvas has separate "That code isn't right" and "Code expired" states);
   - `POST /auth/register/user` duplicate number vs `PASSWORD_REGEX` failure vs anything else.

10. **The phone rules conflict.**
    - Canvas: Sign in, Forgot password step 1 and Sign-up step 2 accept only `^07[2389]\d{7}$`.
    - Portal: accepts any digits, `+`, spaces and hyphens, and sends them as typed.
    - Accounts stored as `+250…`, or with email or non-phone usernames (super admin, support staff, admin-created users), cannot sign in at all with the canvas field. Decide whether to normalise, relax the field, or accept those users being locked out.

11. **Super admin and support staff have no route.** The portal sends `superAdministrator` or `supportStaff` straight into the dashboard whatever their business state. The canvas routing table (Splash hand-off, Sign in) has no row for them.

12. **The splash routes cannot all be decided at splash.** First launch, saved session and no session can be decided from local storage. No business, Business setup, Account locked and the active business all need `GET /auth/user/logged-in-user` and `GET /administration/user/configuration`. In addition, `POST /auth/passcode/verify/{userId}` needs a valid access token. So the order must be stated: refresh if expired, then Unlock, then the config routing, which happens after Unlock rather than at splash. Also undefined: the Unlock loading state when the 3 s cap is passed, and offline launch with a saved session (verify needs the network and no "No connection" state exists on Unlock).

13. **Cached identity has no defined source.** Unlock shows "Welcome back, Aimable", the initials, and "Kigali Heights Lounge · your POS passcode". It also needs `userId` for verify and the masked phone in the Reset passcode sheet. None of this has a defined source when signed out of the network. Options: cache logged-in-user and `activeBusiness` at sign-in, or decode the JWT claims `id` and `fullName`.
    - Logged-in-user does not return a phone, so the masked "0788 •••456" on Account locked, Unlock and the code screens, and Setup's "Business phone: filled from the account", must come from a locally stored sign-in number.
    - Avatar initials differ: the canvas shows "AN" (two letters), the portal uses the first letter only.

14. **Accounts with no passcode and abandoned sign-ups have no route.** The Sign in note says "existing accounts already have one". These cases break that:
    - Killed after `POST /auth/register/user` but before `PATCH /auth/activate-account/{otp}`: the user can neither sign in nor sign up ("This number already has an Umo account"), and there is no "verify your account" path.
    - Killed after activation but before `POST /auth/passcode/set`: the `userId` is lost, no tokens exist, and the account has no passcode.
    
    How to detect "no passcode" after sign-in is not defined.

15. **Account locked has no flow after its first screen.** "Send unlock code" has no handler. The code entry, success and failure screens for `POST /auth/send-otp` → `POST /auth/validate-otp/{otp}` → `PATCH /auth/unlock-account/{otp}` are not drawn. Also open:
    - what the user sees when the business locked them and the code is refused;
    - the portal silently logs out when logged-in-user returns `accountLocked: true`. Decide whether the app shows "Your account is locked" in that case (it needs the phone), and where unlock success leads (Sign in with the number filled in?).

16. **Forgot passcode has gaps.**
    - `POST /auth/passcode/initiate-reset/{userId}` needs a valid access token (the portal reads `userId` from the JWT and blocks with "please sign in first to continue"). Unlock must refresh first, and has no state for refresh failing.
    - The Unlock OTP step has no resend, no "Checking the code", no live expiry and no step bars, unlike Recovery and First sign-in.
    - Resend should call `initiate-reset/{userId}` with `{}`. The portal wrongly collects a phone and posts `{emailOrUsername}` there.
    - "4 digits you haven't used here before" promises a no-reuse rule. `PATCH /auth/passcode/reset/{otp}` does not enforce one, and the server rule is unknown.

17. **The passcode lock-out needs decisions.** Specs ask about the 5 wrong tries and the question is still open ("OK?"). Undecided:
    - whether the counter and "the passcode is off until you sign in with your password" survive killing the app;
    - whether lock-out clears tokens;
    - what re-enables the passcode after a password sign-in;
    - whether "Use password" and "Sign in with password" keep or wipe the session and cache. Signing in as another user must clear the cached profile, the lock-out counter and setup drafts.
    - The server's own passcode limits and error codes (wrong passcode vs expired token vs network) are unknown.

18. **Sign up skips the routing check.** Sign up step 5 "Enter it again" goes straight to Business setup. The portal stores the tokens from `passcode/set`, then runs the configuration check, which sends to `/complete-setup` only if `canCreateConfigurations` is true and otherwise to No business. The app must run logged-in-user and configuration after passcode/set (and after First sign-in 3b) rather than hard-wiring Setup or Home.

19. **No business picker exists for "several businesses, none active".** "Business picker – not designed" assumes `activeBusiness` is always set when the user has businesses. Define what happens when `assignedToBusiness` is true but `hasActiveBusiness` is false or `activeBusiness` is null. One option: auto-call `POST /administration/business/activate/{id}` with the first result of `GET /administration/business/user`.

20. **The business payload does not match the portal.**
    - **MoMo:** optional in the canvas, required (min 1) in the portal for `momoCode` and `momoName`. Confirm the server rule.
    - **TIN:** the canvas strips non-digits (max 12), but RDB registration numbers may contain letters. The portal's `registrationNumber` accepts any characters (min 3).
    - **Currency:** the payload needs `currencyId` from `GET /core/lookup/currency` (`{id, name, code}`). The "More" chip does nothing in the board, no full picker is designed, and there is no loading or failure state for the lookup. The default RWF must map to its id.
    - **businessType:** `'BAR'` must be sent. The canvas never mentions it.
    - **contactPhone:** send digits only, without the display spaces.
    - **Logo:** `POST /storage/upload` (multipart field `file`, returns `data.fileUrl`) has no uploading, failed or too-large state. The board shows an initials stand-in instead of the uploaded image. Whether the app resizes to fit "Up to 2 MB" is not specified.

21. **When the business list is saved is unclear.** "Couldn't save the business" implies each "Save business" calls `POST /process/with-step` (or `PUT /process/step/{id}` once a step exists) with the whole list. The portal saves once. Not specified:
    - whether "Remove this business" and Undo also send a PUT, and when (after the 5 s toast?);
    - that `GET /process` needs the `query` header (`{"filters":[{"field":"identifier","operator":"EQUALS","value":userId}]}`) and must wait for the user id (the portal fires it once with `""`).

22. **The initiate call is incomplete in Specs.** Specs show `POST /administration/onboarding/process {planId, isFreeTrial, quantity}`, but the portal also sends `processId` and `stepName: 'SUBSCRIPTION_SELECTION'`. Route on the response's `continueToPayment`, not on which plan was chosen: `false` leads to `PATCH /process/{id}/complete`, `true` leads to IremboPay. The step between "Start free trial" or "Pay RWF [total]" and IremboPay opening has no loading or error state.

23. **"Choose a plan" leaves data questions open.**
    - Every card shows a total, but `GET /subscription/plan/{id}/balance?quantity=N` is per plan, and the portal fetches it only for the selected plan. Decide between N calls and computing from `pricingTiers` (min/max quantity, unit price).
    - Plan prices are hard-coded "RWF", but plans carry a `currency` field.
    - Plans with `basePrice` 0 must be hidden, and the rest sorted by `ordering`.
    - `features[]`, `isHighlighted` and the struck-through `basePrice` are not designed.
    - "[Trial end date]" has no server source; it would be computed from `trialPeriodDays`.
    - There is no empty, loading or error state for the plans list or for the balance.

24. **Resuming setup has no screens.** The portal's resume rules:
    - a saved business payload fills the form and jumps to plans;
    - a subscription payload with `isFreeTrial` triggers `PATCH complete`;
    - a payload with `invoiceNumber` reopens IremboPay.
    
    Specs say "resuming any saved step", but no screen shows which step the user lands on, or what they see before IremboPay reopens or complete runs on their own.

25. **Password rules differ everywhere.**
    - Portal: sign-up min 8 (its message wrongly says 4); set and reset password min 4 with no match check; change password no minimum.
    - Canvas: only non-empty plus "Both passwords match", with the server's `PASSWORD_REGEX` and `INVALID_PASSWORD_MESSAGE` still unknown.
    
    Pick a client minimum per flow. The flow 3 "Save password" and Recovery "Save new password" buttons have no loading state, and there is no error state for a server rejection.

26. **Code expiry and resend are not fully defined.**
    - The Sign-up and Recovery code timers stop at 0:00 without switching to the "Code expired" panel. Decide whether they switch automatically.
    - If the code expires while the user is on the new password or new passcode step, the PATCH fails, and there is no screen to get a fresh code.
    - Resend endpoints are not named for every flow:
      - Sign up: `POST /auth/send-otp`
      - Forgot password: `POST /auth/initiate-password-reset` again, or `send-otp`?
      - First sign-in and Account locked: `send-otp`
      - Forgot passcode: `initiate-reset/{userId}`
    - There is no state for a rate-limited request or a failed SMS send.
    - The board unlocks resend after 29 s; Specs say 30 s.

27. **Sign up needs product decisions:**
    - send `<phone>@gmail.com` as the email (portal behaviour) or leave it empty (open Specs question);
    - the Terms of Service and Privacy Policy URLs;
    - "Number already has an account" comes back from step 3's `POST /auth/register/user` but is drawn on step 2. Define the jump back, and whether the passwords are kept;
    - step 4 (code) has no back button and no "change number", so a wrong number becomes an unactivated account holding that number.

28. **Session expiry endings are not defined.**
    - The route for an expired session is "Sign in, phone number filled in", but no Sign in variant with a "session expired" notice exists (the portal shows a banner on `?reason=session_expired`).
    - Where "Sign out" goes from the "Still there?" sheet is undefined (Welcome or Sign in?).
    - There is no logout endpoint, and nothing on the server cancels refresh tokens. So "Password changed"'s "Other phones signed in to this account will be asked to sign in again" may be false; the backend needs to confirm.
    - Decide whether the sheet and the quiet refresh run during Setup and IremboPay. The portal has neither on `/complete-setup`, so tokens can expire mid-onboarding.

29. **Missing error and loading states:**
    - No connection on every flow except Sign in: Unlock, Recovery, Sign up, First sign-in, Setup plans and checkout;
    - generic 5xx and timeouts;
    - failures of `passcode/set`, `passcode/reset`, `activate-account` and `register` (other than duplicate);
    - a failed configuration load (the portal just shows the dashboard);
    - "Check again" on "You're not in a business yet": no loading state and no "still not added" feedback (it should re-call `GET /administration/user/configuration`);
    - "Opening {business}" when the route is not Home;
    - the Unlock verify request (no spinner after the 220 ms delay);
    - an invalid JWT from login (the portal shows "we could not start your session").

30. **Language is incomplete.**
    - Every request must send `Accept-Language: en|fr|rw`, so server messages come back translated. The canvas uses its own error copy instead, which again needs error codes.
    - The language picker exists only on Welcome. Decide the default (device locale?) and how to change language later.
    - IremboPay's locale must map from the app language.
    - All canvas auth copy still needs rw and fr strings (printed slips stay English).

31. **When Unlock appears is not defined.** It could be cold start only, or also after time in the background (idle lock). Face ID or fingerprint is not mentioned either way.

32. **Minor inconsistencies to settle:**
    - the splash storyboard (horizon at 150 ms, letters from 96%) disagrees with the Main CSS (0 ms, letters from 0.94);
    - the Sign in phone hint says "live count of digits left" but the board computes it and never shows it;
    - the phone return key is "Next" on Sign in but "Done" on Forgot password;
    - the "Sign out" link colour is #2563EB on the session sheet but #1D4ED8 elsewhere;
    - the prototype delays (220, 600, 700, 800 ms) are not real timings.

33. **Implementation notes Specs leave out:**
    - payloads live under `body.data`;
    - error text comes from `body.message`;
    - filtered GETs use the `query` header;
    - `NEXT_PUBLIC_SECRET_KEY` (sent as `?secretKey=` on `passcode/set`) and the default password must come from build-time config.
    - Portal flows with no Canvas 1 screen: change password (`PATCH /auth/user/update-password`), change passcode (`PATCH /auth/user/update-passcode`) and business switching. These need to land on Canvas 2.