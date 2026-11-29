# M1 — Splash and auth: build design

> Paths: this file was written on the owner's machine. Read `…/scratchpad/m1spec/` as `design/m1/`, `…/scratchpad/umo-canvas1/project` as `design/umo-canvas1/project`, and the repo path as the repo root.

**Repo and branch:** the repo is `/Users/cyusasnave/Desktop/Workspace/Companies/MANERA/Umo POS/umo-bars-portal`, on branch `feature/auth`. The M0 foundation is already merged.

**Inputs in this folder** (`…/scratchpad/m1spec/`):
- `canvas-*.json`: per-screen specs extracted from the approved Canvas 1 boards. They give exact copy, sizes, colours, fields, motion and endpoints. Matching them is the goal.
  - The raw boards are in `…/scratchpad/umo-canvas1/project/*.dc.html`.
  - The mark art is in `…/scratchpad/umo-canvas1/assets` and is already shipped as `assets/brand/mark_letters.png`, `mark_sun.png`, `mark_horizon.png` (white letters, gold sun, gold horizon; each 960×726, layered).
- `contract.json`: the portal's real auth and onboarding API. Every request, body, response and error follows it.
- `reuse.json`: notes on umo-pos-app's auth widgets.
- `critic.md`: gaps between the two. Each is settled below.

## Settled decisions (these override the canvas where they differ)
1. **Refresh.** `POST /auth/user/refresh-token`, no body, refresh token as Bearer, both tokens rotate. This is already in `core/api/interceptors/refresh_token_interceptor.dart`, with a single in-flight refresh and one replay.
   - Proactive: the SessionController refreshes quietly 60 s before the access token's `exp`.
   - The "Still there?" sheet shows only if the **refresh** token is a JWT with `exp`, 60 s before that `exp`. Otherwise it never shows, and an expired refresh leads to Sign in.
2. **Default password.** As the portal does, compare the typed password with `Environment.defaultPassword` **before** calling login. If it matches, go to First sign-in with the phone carried over, and call `POST /auth/send-otp {emailOrUsername: phone}` on entry.
   - `userId` for `passcode/set` comes from `data.id` of `PATCH /auth/set-account-password/{otp}`.
3. **Sign-in failures.**
   - No response or timeout → the canvas "No connection" state.
   - HTTP 401 → the "Wrong password" state, using the server message if one is present.
   - Response or message showing the account is locked (`accountLocked`, or a message containing "lock") → Account locked.
   - Anything else → the generic error state with the server `message` (already translated through Accept-Language).
   - The same rule applies to OTP screens: 400/401 → "That code isn't right"; a message containing "expired" → the Code expired panel.
4. **Phone field.**
   - A value that contains a letter or `@` is a username or email: no phone validation, sent trimmed. This keeps staff and admin accounts working.
   - Otherwise strip spaces and dashes. A leading `+250` / `250` becomes `0`. It must match `^07[2389]\d{7}$`, with live guidance "Enter N more digits" → "Looks right".
   - Send the normalised digits.
5. **Routing is driven by the SessionController stage**; the router redirect owns it.
   - Splash:
     - No tokens → Welcome on first launch (prefs `seen_welcome` false), otherwise Sign in.
     - Tokens → refresh if the access token has expired → Unlock.
     - After Unlock, or after Sign in, or after passcode/set in First sign-in or Sign up → `loadConfigAndRoute()`.
   - `loadConfigAndRoute()`:
     1. `GET /auth/user/logged-in-user`; `accountLocked` → Account locked.
     2. `GET /administration/user/configuration`.
     3. `superAdministrator || supportStaff` → staff shell.
     4. No business and `canCreateConfigurations` → Setup.
     5. No business otherwise → No business.
     6. Business assigned but none active → call `GET /administration/business/user` and activate the first one, then Home. There is no picker in M1.
     7. Otherwise → Home.
     - A configuration call that fails shows the error card with Try again, on the splash or loading surface.
6. **Cached profile**, secure storage, written at every sign-in:
   - `phone` (username as sent), `fullName` and `userId` from the JWT, `businessName` (`activeBusiness.name`).
   - Unlock reads it: "Welcome back, {firstName}", two-letter initials from `fullName`, business line, and the masked phone `0788 •••456`.
   - Signing out keeps only `phone`, used to prefill Sign in.
   - Signing in as a different phone wipes the profile and the lock-out counter.
7. **Unlock appears** on a cold start with saved tokens, and when the app returns after ≥5 minutes in the background while the stage is `ready` or `staff`. It also appears on "Lock now" (M2).
   - The passcode is checked with `POST /auth/passcode/verify/{userId}` `{passcode}` and needs network. A network failure shows the No connection card on Unlock, with Try again.
8. **Passcode lock-out.**
   - 5 wrong tries (counted in prefs `passcode_failures`, so it survives killing the app) → clear tokens and the profile except `phone`, then go to the canvas "locked out" state. Its button goes to Sign in with the phone filled.
   - A successful password sign-in resets the counter.
9. **Forgot passcode** (from Unlock):
   1. Refresh first if needed. If refresh fails → Sign in.
   2. `POST /auth/passcode/initiate-reset/{userId}` with `{}`.
   3. OTP.
   4. New passcode twice.
   5. `PATCH /auth/passcode/reset/{otp}` `{passcode}`.
   - Resend repeats initiate-reset.
   - The Unlock OTP step uses the same OtpStep widget as the other flows: resend after 30 s, checking state, expiry panel.
10. **Account locked flow:**
    1. "Send unlock code" → `POST /auth/send-otp {emailOrUsername: phone}`.
    2. OTP step → `POST /auth/validate-otp/{otp}`.
    3. `PATCH /auth/unlock-account/{otp}`.
    4. Toast "Account unlocked", then Sign in with the phone filled.
    - If the server refuses, show its message and keep the user on the panel.
11. **Sign up**, 5 steps:
    1. Name.
    2. Phone.
    3. Password, at least 8 characters, with the terms line **as plain text, no links** (user's decision 29/11): "By continuing you agree to the Terms of Service and Privacy Policy." `POST /auth/register/user` with the portal body (email `<phone>@gmail.com`, as the portal sends). A duplicate-number error jumps back to step 2 with the canvas error and keeps the password.
    4. Verify: `PATCH /auth/activate-account/{otp}`; resend is `send-otp`; a "Change number" text button goes back to step 2.
    5. Passcode twice → `POST /auth/passcode/set/{userId}?secretKey=` → tokens → `loadConfigAndRoute()`. It is never hard-wired to Setup.
12. **OTP timers** count down to 0:00 and then switch to the Code expired panel automatically. Resend unlocks after 30 s.
    - Resend endpoints:
      - Sign up, First sign-in and Account locked: `send-otp`.
      - Forgot password: `initiate-password-reset`.
      - Forgot passcode: `initiate-reset/{userId}`.
    - If a later step's PATCH says the code expired, go back to the OTP step with the expired panel.
13. **Passwords:** a client minimum of 8 everywhere, plus the "Both passwords match" check. A server rejection shows its message under the field. Every Save/Continue has a loading state.
14. **Session expired** (refresh failed, or SessionEvents.expired) → Sign in with the phone filled and a notice "Your session ended. Sign in again."
    - "Sign out" on the Still there? sheet → Sign in with the phone filled.
15. **Setup.**
    - **Business payload:**
      - `businessType: 'BAR'`;
      - `momoCode` and `momoName` are **required**, as the portal validates (min 1);
      - `registrationNumber` accepts any characters, min 3;
      - `contactPhone` is digits only;
      - `currencyId` comes from `GET /core/lookup/currency`, default RWF, and the More chip opens a currency sheet;
      - logo: image_picker with maxWidth 1024, quality 85, then `POST /storage/upload` (multipart `file`) → `data.fileUrl`. Show uploading and failed states.
    - **Process save:** happens once, on "Continue to plans": `POST /process/with-step` the first time, or `PUT /process/step/{id}` if the step exists. "Couldn't save the business" is that call's error.
      - `GET /process` uses the `query` header filter `identifier EQUALS userId` and waits for `userId`.
    - **Plans:**
      - hide `basePrice` 0, sort by `ordering`, use each plan's `currency`;
      - totals come from `GET /subscription/plan/{id}/balance?quantity=N`, called in parallel for every visible plan, with skeletons while loading;
      - trial end = today + `trialPeriodDays`.
    - **Initiate:** `POST /administration/onboarding/process {processId, stepName:'SUBSCRIPTION_SELECTION', planId, isFreeTrial, quantity}`.
      - `continueToPayment == false` → `PATCH /process/{id}/complete` → activation progress.
      - `true` → IremboPay with the returned `invoiceNumber`.
    - **IremboPay:** a full-height sheet with a WebView loading a local HTML string that includes IremboPay's inline.js. It calls `IremboPay.initiate({publicKey: Environment.iremboPayPublicKey, invoiceNumber, locale, callback})`, mapping locale en/fr/rw to IremboPay's (rw → 'rw', fr → 'fr', else 'en'). A JS channel `UmoPay` posts the callback.
      - Success → "Confirming your payment" → `PATCH complete` → activation.
      - Error → "Payment didn't go through".
      - Closing the sheet with no callback → back to "Review and pay" with the copy "Payment not confirmed. If you paid, wait a minute and tap Pay to check again." No polling (no status endpoint exists).
      - "Try again" **reuses the saved invoiceNumber**. "Choose another plan" calls initiate again.
    - **Resume** (on entering Setup):
      - saved business payload → prefill, then go to Choose a plan;
      - a subscription payload with `isFreeTrial` → run complete → activation;
      - a payload with `invoiceNumber` → Review and pay showing that invoice; tapping Pay opens it. It never auto-opens.
    - **After complete:**
      - poll `loadConfigAndRoute()` up to 5 times, 2 s apart, until a business is active;
      - then the canvas "Done · Home hand-off" with its toast;
      - if it is still not ready, show the activation step's error with Try again.
16. **Language default:** the device locale if it is en, fr or rw, otherwise en. It can be changed on Welcome (language sheet) and later in Settings (M2).
17. **Copy:** English verbatim from the canvas. fr and rw are drafts for the user's review; mark nothing in the UI.
18. **Not in M1:** change password and change passcode screens (M2 Settings), business switcher UI (M2), idle-lock settings, Face ID.

## Architecture and ownership

### Foundation (one agent, first; may run build_runner)
- `lib/features/auth/data/auth_models.dart`: TokenPair, LoggedInUser, OnboardingProcess/ProcessStep, BusinessDraft, Plan/PricingTier, CurrencyOption, InitiateResult. Field names exactly as in `contract.json`.
- `lib/features/auth/data/auth_requests.dart` and `onboarding_requests.dart`: one `ApiRequest` subclass per endpoint, using `core/api/envelope.dart` decoders and `ListQuery` for `/process` and `/subscription/plan`.
- `lib/features/auth/data/auth_repository.dart`: `AuthRepository`, using `apiClient.run(...)`. Methods:
  - `login`, `loggedInUser`, `userConfiguration`, `businessesForUser`, `activateBusiness`
  - `sendOtp`, `validateOtp`, `setAccountPassword` (returns userId), `setPasscode` (returns TokenPair)
  - `initiatePasswordReset`, `resetPassword`, `initiatePasscodeReset`, `resetPasscode`, `verifyPasscode`
  - `registerUser` (returns userId), `activateAccount`, `unlockAccount`, `updatePassword`, `updatePasscode`
  - Plus providers `authRepositoryProvider` and `onboardingRepositoryProvider`.
- `lib/features/auth/data/onboarding_repository.dart`: `findOnboardingProcess(userId)`, `saveBusinessStep(...)`, `currencies()`, `plans()`, `planBalance(planId, quantity)`, `initiate(...)`, `completeProcess(processId)`, `uploadLogo(XFile)`.
- `lib/core/session/cached_profile.dart` (secure storage) and `lib/core/session/passcode_lockout.dart` (prefs).
- `lib/core/session/session_controller.dart`: `@Riverpod(keepAlive: true) class SessionController`.
  - State: `SessionState {SessionStage stage; CachedProfile? profile; UserConfig? config; LoggedInUser? user; bool splashDone; String? notice; Object? error}`.
  - `SessionStage { booting, signedOut, locked, loadingConfig, accountLocked, needsSetup, noBusiness, ready, staff }`.
  - Methods: `bootstrap()`, `markSplashDone()`, `signIn(username, password) → SignInOutcome`, `completeWithTokens(TokenPair, {required String username})`, `unlock(passcode) → UnlockOutcome`, `loadConfigAndRoute()`, `recheckConfig()`, `activateBusiness(id)`, `lockNow()`, `signOut({bool expired = false})`, `markWelcomeSeen()`.
  - It also handles the proactive refresh timer, the SessionEvents.expired listener and the app-lifecycle relock. SignInOutcome and UnlockOutcome are sealed classes.
- `lib/core/router/app_router.dart`: add the auth routes, a redirect from the session stage (rule 5), and `refreshListenable` bridged from the provider.
  - Routes: `/splash`, `/welcome`, `/sign-in`, `/first-sign-in`, `/forgot-password`, `/sign-up`, `/unlock`, `/account-locked`, `/no-business`, `/setup`.
  - While signed out, the allowed routes are welcome, sign-in, sign-up, forgot-password, first-sign-in and account-locked.
- Shared auth widgets in `lib/features/auth/presentation/widgets/`:
  - `auth_scaffold.dart`: the light auth layout from the canvas, with back button, step bars, title and subline, and a sticky CTA that rides above the keyboard.
  - `brand_background.dart`
  - `step_bars.dart`
  - `big_input_field.dart`: the 60 pt input card, radius 18, 2 pt accent border when focused.
  - `guidance_line.dart`
  - `otp_step.dart`: 6 boxes, paste fills them, autofill oneTimeCode, submits on the 6th digit, resend timer, expired panel, wrong-code state.
  - `passcode_pad.dart`: round keys, 4 dots, spring pop, Shake on error, error haptic.
  - `phone_rules.dart`, `password_rules.dart`, `masked_phone.dart`
- Stub screen files, each with the exact class the router uses (`SplashScreen`, `WelcomeScreen`, `SignInScreen`, `FirstSignInFlow`, `ForgotPasswordFlow`, `SignUpFlow`, `UnlockScreen`, `AccountLockedScreen`, `NoBusinessScreen`, `SetupFlow`) and a placeholder body. The flow agents replace them.
- Common auth strings go directly into `lib/core/l10n/arb/app_{en,fr,rw}.arb`.

### Flow agents (in parallel, after the foundation)
- Each one owns only its files, listed in its task. It must not edit shared files; if a change is needed there, it says so in its report.
- No `build_runner` and no codegen providers: use hand-written `NotifierProvider.autoDispose`/`AsyncNotifierProvider` for flow state.
- New strings go in `lib/core/l10n/arb/fragments/<flow>_{en,fr,rw}.json` as flat maps. Keys are camelCase and prefixed with the flow name. ICU placeholders get `@key` metadata in the en file. Use them in code as `context.l10n.<key>`.
- `flutter analyze <own files>` must be clean, except undefined getters on `AppLocalizations` for the fragment keys.

### Integration (one agent, after the flows)
- Merge the fragments into the ARBs, run `flutter gen-l10n`, run `build_runner`, and get `flutter analyze` clean for the whole project. It may touch any file.

## Visual conventions (from M0 core)
- Tokens: `UmoColors`, `UmoType`, `UmoRadius`, `UmoSpace`, `UmoShadow`.
- Motion: `UmoMotion`, with `UmoMotion.reduced(context)` fallbacks to a 150 ms fade.
- Haptics: `UmoHaptic`.
- Widgets: `Pressable`, `UmoButton`, `UmoBackButton`, `UmoCard`, `StateCard`, `ErrorStateView`, `showUmoToast`, `showUmoSheet`.
- Icons: `Symbols.<name>_rounded` from `material_symbols_icons`.
- Money: `formatMoney`.
- Auth screens follow the canvas exactly, which can differ from the app shell (brand blue on welcome and splash, light pages for forms).
- Respect the 48 pt targets, screen-reader labels and the Reduce Motion fallbacks.
