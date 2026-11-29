---
name: ui-mockup-first-then-match
description: "For Umo POS UI changes the user reviews an interactive mockup artifact first, then expects the app to match it closely"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 29be96fc-11b6-41cb-8d83-b2c40545b6e4
  modified: 2026-10-30T10:36:15.773Z
---

For UI redesigns in the Umo POS apps, the user wants a step-by-step interactive mockup artifact (a Design canvas with a connected prototype) to review and comment on before any code changes, and only implements after they confirm. Once implementing, they check the real app against the mockup in detail: icon set (outline), icon stroke weight, corner radii, spacing.

**Why:** On the responsive header / edit popovers work (2026-10-30) they iterated through artifact comments first, then asked twice for the app's icons and their boldness to match the mockup.

**How to apply:** Build the mockup with the app's real tokens (AppTheme colours, Inter, the bars app now uses Material Symbols Rounded at weight 400 via AppTheme.iconTheme) so what they approve is buildable as drawn; draw icons in the mockup the way the app renders them. See [[bars-app-verify-via-vm-service]] for checking the real app against it.
