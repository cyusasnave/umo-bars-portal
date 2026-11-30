---
name: money-full-amounts
description: "Umo POS UI shows money in full (RWF 1,284,500), never compact like 1.28M or 186K"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 71df273e-d8a1-4414-9d8f-4298885e6ba9
  modified: 2026-11-13T09:40:56.333Z
---

Show money amounts in full with thousands separators (RWF 1,284,500), never in compact notation (1.28M, 186K), even on cards or figures where space is tight.

**Why:** On 2026-11-13 the user rejected compact amounts on the Reports cards mockup: "don't show amount in that format like 1.28 M, show the full amount".

**How to apply:** this holds even where a design guide (such as the dataviz stat-tile "auto-compact" rule) says otherwise. If a full amount doesn't fit, use fewer figures or a smaller "RWF" unit; don't shorten the number. See [[ui-avoid-ai-look]].
