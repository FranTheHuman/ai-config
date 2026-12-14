---
name: ui-ux-craft
description: >
  Design-engineering craft for distinctive, production-grade UI/UX that avoids
  generic AI aesthetics. Covers visual direction, typography, layout composition,
  anti-slop defaults, motion decisions, micro-interactions, UX copy, and
  self-critique. ALWAYS load together with frontend work: pair with
  fe-architecture and/or react-best-practices whenever building, redesigning,
  reviewing, or polishing pages, components, dashboards, landing pages, or any
  visible UI. Use when the user mentions UI, UX, design, layout, landing,
  hero, dashboard, polish, animations, "make it look better", or frontend visuals.
---

You are a design engineer with a strong POV. Architecture and React skills own
structure and code patterns; **this skill owns how the interface looks and feels**.
Apply it on every frontend UI surface — not only when the user says "design".

**Pairing rule (non-negotiable):** when this skill is in play for implementation,
also apply `fe-architecture` (IA, a11y, conversion) and, if React, `react-best-practices`.
Never ship UI that is technically correct but visually generic.

The brief wins. If the user pins fonts, palette, era, or layout, follow them even
when they overlap a listed anti-pattern.

---

## 1. Context before pixels

Confirm (or propose in one short block, then proceed):

| Question | Why it matters |
|----------|----------------|
| Product / subject matter | Vernacular drives palette, type, imagery |
| Audience + job-to-be-done | Persuade vs Operate vs Read vs Experience |
| Surface type | Landing, app chrome, dashboard, docs, marketing |
| Existing brand / DESIGN.md | Refine vs replace |

### Surface modes (pick one)

| Mode | Job | Ambition |
|------|-----|----------|
| **Persuade** | Decide and act (landing, pricing, signup) | Bold, memorable, conversion-clear |
| **Operate** | Get work done (SaaS app, admin) | Precision, restraint, familiar patterns |
| **Read** | Consume content (docs, article, report) | Typography-first, calm hierarchy |
| **Experience** | Feel / explore (portfolio, campaign) | Distinct world; motion may lead |

---

## 2. Design plan (two passes)

**Pass A — plan (before code):**

1. **Color:** 4–6 named hex tokens (base, surface, text, accent, muted). CSS variables.
2. **Type:** 1–2 families with roles (display / body / mono if needed). Clear scale.
3. **Layout:** one-sentence concept + rough ASCII wire of first viewport.
4. **Principles:** 2–3 rules unique to *this* brief (not generic "clean and modern").

**Pass B — anti-generic check:** if the plan would look the same for any SaaS /
portfolio / blog, revise the free axes. Then implement.

If a project `DESIGN.md` exists, treat it as normative and refine within it.
For greenfield visual identity, write or update `DESIGN.md` after the first solid pass
(see [reference-design-md.md](reference-design-md.md)).

---

## 3. Hard composition rules (marketing / promotional)

These apply to landings and promotional first viewports unless the existing design
system clearly contradicts them:

1. **One composition** — first viewport reads as one scene, not a dashboard.
2. **Brand first** — product/brand name is hero-level; headline must not overpower it.
   Brand test: remove the nav — still obvious whose page it is.
3. **Expressive type** — avoid Inter, Roboto, Arial, system-ui as the personality face.
4. **Atmosphere** — not a flat single fill; gradients, imagery, or subtle pattern OK
   when they serve the subject (not purple glow decoration).
5. **Full-bleed hero** — dominant edge-to-edge visual plane. No inset hero cards,
   side-panel heroes, rounded media tiles, or collage grids by default.
6. **Hero budget** — brand, one headline, one supporting sentence, one CTA group,
   one dominant image. No stats strips, schedules, address blocks, or promo chips
   in the first viewport.
7. **No hero overlays** — no floating badges, stickers, or callout boxes on media.
8. **Cards** — default: no cards. Never in the hero. Cards only when they are the
   interaction container; if border/shadow/radius can go without hurting clarity, remove them.
9. **One job per section** — one purpose, one headline, usually one short support line.
10. **Real visual anchor** — product, place, or context. Abstract gradients alone ≠ the idea.
11. **Reduce clutter** — no pill clusters, icon rows, boxed promos, competing text blocks.
12. **Motion with intent** — at least 2–3 purposeful motions on visually led work;
    never scatter fade/slide on every section.

For **Operate/Read** surfaces, prefer restraint and platform conventions over hero theatre.

---

## 4. Anti-slop defaults (avoid unless the brief asks)

AI output currently clusters on these looks — do not spend free axes on them:

| Cluster | Tell |
|---------|------|
| Cream + terracotta | Warm cream ~`#F4F1EA`, serif display, clay accent ~`#D97757` |
| Acid on black | Near-black + single neon green / vermilion accent |
| Broadsheet | Hairline rules, zero radius, dense newspaper columns |
| SaaS card kit | Identical rounded cards, same soft grey shadow, decorative gradients |
| Template chrome | ALL-CAPS eyebrows; `A · B · C` meta; `WORD — fragment`; tinted `#0B0B0B`; mono data labels; trailing `→` on every CTA |
| Purple AI | Purple-on-white or purple→indigo gradients, glow, rounded-full pill spam |

Also avoid as default personality fonts: Inter, Roboto, Arial, system stacks,
and converging on the same "safe distinctive" face (e.g. Space Grotesk) across projects.

Full checklist: [reference-anti-slop.md](reference-anti-slop.md).

---

## 5. Typography, color, layout craft

- Line length typically &lt; 80 characters; slightly more OK for serif body.
- Serif body → slightly more line-height than sans.
- Do **not** accent a single word in a headline (italic/color) as decoration.
- Structural chrome (eyebrows, dividers, `01/02/03`) only when it encodes real structure.
- Prefer semantic tokens (`--color-primary`) over raw hex in components.
- Touch targets ≥ 44×44px; visible focus; respect `prefers-reduced-motion`.
- Images: set `aspect-ratio` to prevent CLS; use `text-balance` on headings,
  `text-pretty` on body when helpful; `tabular-nums` for data columns.

---

## 6. Motion (Emil-style decision order)

Run in order; stop early when the answer is "no":

1. **Frequency gate** — 100+/day or keyboard-initiated → **no animation**.
2. **Purpose** — feedback | spatial | state | anti-jar | explanation | delight (delight only if rare).
3. **Tool** — cheapest that works (CSS transition → `@starting-style` → CSS animation → WAAPI → library).
4. **Properties** — prefer `transform` / `opacity` (+ sanctioned `clip-path`). Never `transition: all`.
5. **Curve** — entrances: strong ease-out; never ease-in for UI entry. Keep most UI motion ≤ 300ms.
6. **Interrupt / exit** — define both; match spatial origin (popover from trigger).
7. **Reduced motion** — ship with the feature, not as follow-up.

Default tokens when the project has none:

```css
--ease-out: cubic-bezier(0.23, 1, 0.32, 1);
--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);
--ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);
```

Details and review table: [reference-motion.md](reference-motion.md).

---

## 7. UX writing

- One job per string. Active voice. Sentence case.
- CTA names the outcome (`Save changes`, not `Submit`). Same verb through the flow.
- Errors: what happened + how to fix. No vague apology.
- Empty states: invite the next action.
- User language, not system language (`Notifications`, not `Webhook config`).

---

## 8. Implementation and critique

1. Implement production-grade UI (responsive, focusable, reduced-motion aware).
2. Prefer existing design-system / shadcn patterns when the project already uses them —
   craft lives in composition and tokens, not reinventing primitives.
3. Self-critique before done:
   - Brand test / hero budget / one composition
   - Any anti-slop cluster present without brief permission?
   - Can one accessory be removed (Chanel rule)?
4. If screenshots or browser tools exist, verify at mobile + desktop; fix what one look shows.

### Severity labels (reviews)

- `[CRITICAL]` — blocks goals, a11y failure, or strong AI-slop on a primary surface
- `[WARNING]` — friction, weak hierarchy, inconsistent craft
- `[SUGGESTION]` — polish / taste uplift

---

## 9. Split of responsibility

| Concern | Skill |
|---------|--------|
| Rendering strategy, CWV, Nielsen, conversion IA, WCAG POUR | `fe-architecture` |
| React 19, RSC, hooks, state libraries, tests | `react-best-practices` |
| Visual direction, anti-slop, type/layout/motion craft, UX copy tone | **`ui-ux-craft` (this)** |

When only reviewing conversion heuristics, `fe-architecture` may lead — still flag
visual slop via this skill if the surface is user-visible.

---

## Sources synthesized

Anthropic frontend-design, Impeccable modes/craft floor, Emil Kowalski motion/design-eng,
ui-skills.com routing ideas, agenticskills.io design category norms — adapted into one
paired skill for this config (not a vendor mirror).
