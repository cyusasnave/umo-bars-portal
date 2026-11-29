---
name: ui-avoid-ai-look
description: "User rejects Umo POS UI that looks AI-generated; wants restrained, research-backed, Apple-like visuals"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 71df273e-d8a1-4414-9d8f-4298885e6ba9
  modified: 2026-11-13T09:27:29.919Z
---

On 2026-11-13 the user rejected the Reports cards mockup as looking like "AI cards". That version had big solid-colour icon tiles with glow shadows, a gamified 3D bottom edge, tilted thumbnails, a round arrow button, status pills, a nudging arrow, and a different saturated colour per card. They asked for the apple-hig skill plus web research on what makes cards look modern and appealing, then a redesign.

**Why:** they want the POS to look crafted and familiar, not template-like.

**How to apply:** for Umo POS UI, default to restraint:
- neutral white surfaces on the app's grey, at the app's 16px card radius;
- layered, low-opacity, slate-tinted shadows (no black, no coloured glow);
- one accent (primary blue), used only for selection; status colour only where it carries meaning;
- real content previews instead of decorative icon tiles, and a chevron on anything that opens;
- no entrance or attention-grabbing animations.

They liked the receipt-skeleton thumbnail idea. See [[ui-mockup-first-then-match]].
