# DESIGN.md format

Capture durable visual decisions so agents stay on-brand. Tokens in YAML frontmatter
are normative; prose explains application.

## Canonical sections (omit unused; keep header names)

```markdown
---
# optional machine-readable tokens
color:
  bg: "#0F1115"
  surface: "#171A21"
  text: "#F3F4F6"
  muted: "#9CA3AF"
  accent: "#3D8BFF"
font:
  display: "Fraunces"
  body: "Satoshi"
radius:
  sm: "4px"
  md: "8px"
---

## Overview
One paragraph: product, audience, aesthetic POV.

## Colors
Roles + contrast notes (text on surface, accent on bg).

## Typography
Families, scale, weights, line-length guidance.

## Layout
Grid, max width, section rhythm, alignment defaults.

## Elevation & Depth
Shadows, borders, blur — when to use each.

## Shapes
Radius scale, squircle vs sharp, icon treatment.

## Components
Buttons, inputs, cards (if any), nav — states and don'ts.

## Do's and Don'ts
Project-specific anti-patterns (include any allowed "slop" exceptions).
```

## Refine vs replace

- **Refine:** keep identity; improve craft inside DESIGN.md.
- **Replace:** treat old look as anti-reference; rewrite DESIGN.md; don't blend half-and-half.
