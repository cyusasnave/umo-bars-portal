---
name: kanda-onboarding-reference
description: "The user's Kanda app is their liked reference for splash and onboarding feel; where it lives and what to borrow"
metadata:
  node_type: memory
  type: reference
  originSessionId: 1c805d48-15bc-40cb-a275-7aad0d070db7
  modified: 2026-11-28T11:32:17.904Z
---

The user built **Kanda** (a keypad-first MTN MoMo assistant, Flutter) at `~/Desktop/Workspace/Personal/projects/kanda`, from the design artifact https://claude.ai/artifact/Lz9FYZZgeYr2LdYQ1G9YUa. On 2026-11-28 they said they like its onboarding and splash and want Umo apps to have the same sense while keeping the Umo family look.

What to borrow:
- Splash: `flutter_native_splash.yaml` (brand colour + mark), then `lib/screens/splash_screen.dart` (mark springs in: scale 0.5→1, −90°→0, fade over the first third, 0.9 s, `Cubic(0.2, 1.35, 0.4, 1)`, hand-off at 1.1 s, Reduce Motion = static).
- Onboarding: `lib/screens/onboarding/onboarding_screen.dart`: full-bleed brand welcome with wordmark, language text button, floating circles dropping in; one question per screen; big 60 pt input card (radius 18, 2 pt accent border); live status line; sticky 56 pt CTA; step slide 32 pt + fade.
- Motion constants `lib/config/motion.dart`; press behaviour `lib/widgets/pressable.dart` (KButton); keypad `lib/widgets/keypad.dart`.

Used by [[umo-bars-portal-decisions]].
