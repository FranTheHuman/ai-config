# /fe:ui-craft — Visual UI/UX Craft Pass

Plan or critique distinctive UI that avoids generic AI aesthetics.
Always pairs with frontend architecture rules. Use for new surfaces, redesigns,
polish passes, and "make it look less AI" requests.

## Instructions

1. Read `.claude/skills/ui-ux-craft/SKILL.md` fully.
2. Skim `.claude/skills/fe-architecture/SKILL.md` sections 7–9 (UX, conversion, a11y)
   when the surface is user-facing product UI.
3. If React code is involved, also respect `.claude/skills/react-best-practices/SKILL.md`.
4. Identify surface mode: Persuade | Operate | Read | Experience.
5. Produce a short design plan (color / type / layout / principles) **before** code,
   then run the anti-slop check in `reference-anti-slop.md`.
6. Implement or review against hero/composition rules and motion decision order.
7. If refining an existing product, prefer updating `DESIGN.md` over inventing a parallel system.

## Output Structure

### Mode + brief
One line each: mode, audience, job-to-be-done, constraints.

### Design plan
- Color tokens (4–6)
- Typefaces + roles
- Layout concept (1–2 sentences + ASCII if helpful)
- Principles (2–3)

### Anti-slop delta
What you changed to avoid default AI clusters.

### Deliverable
Code and/or critique with `[CRITICAL]` / `[WARNING]` / `[SUGGESTION]`.

### Quick wins
Up to 3 craft fixes shippable in under a day.

## Arguments

Usage: `/fe:ui-craft [target]`

Examples:
- `/fe:ui-craft redesign the marketing hero`
- `/fe:ui-craft src/features/billing/BillingPage.tsx — feels generic`
- `/fe:ui-craft new landing for AI Config sync tool`
- `/fe:ui-craft polish dashboard empty states + motion`
