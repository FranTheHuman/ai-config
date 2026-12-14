# Motion craft reference

## Decision order (mandatory)

1. Should it animate? (frequency + keyboard gate)
2. Purpose in one word (feedback / spatial / state / anti-jar / explanation / delight)
3. Cheapest tool
4. Properties (`transform` / `opacity` first)
5. Curve + duration
6. Interrupt + exit behavior
7. `prefers-reduced-motion`

## Frequency gate

| Frequency | Decision |
|-----------|----------|
| 100+/day (shortcuts, command palette) | **No animation** |
| Tens/day (hover, list nav) | Near-imperceptible or none |
| Occasional (modal, drawer, toast) | Standard UI motion |
| Rare / first-time | Delight budget lives here |

**Never animate keyboard-initiated actions.**

## Curves

```css
--ease-out: cubic-bezier(0.23, 1, 0.32, 1);
--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);
--ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);
```

| Case | Curve |
|------|-------|
| Enter / exit UI | `--ease-out` |
| Move / morph on-screen | `--ease-in-out` |
| Hover / color | `ease` or short `--ease-out` |
| Continuous (marquee, indeterminate) | `linear` |
| Drawer / sheet | `--ease-drawer` |

**Never `ease-in` for entrances** — feels sluggish at the moment the user watches.

Keep most UI motion **≤ 300ms**. Drawers may go longer with `--ease-drawer`.

## Hard don'ts

- `transition: all`
- `transform: scale(0)` pops (use ~`0.95` + opacity)
- Animating layout properties (`top`, `height`, `width`) when transform works
- Installing a motion library for a fade
- Scattered section reveals that read as AI default

## Reduced motion

```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}
```

Prefer feature-local overrides when a global hammer is too blunt.

## Review table format

| Before | After | Why |
|--------|-------|-----|
| `transition: all 300ms` | `transition: transform 200ms var(--ease-out)` | Explicit properties; stronger ease-out |
| `ease-in` on dropdown | `var(--ease-out)` | Instant perceived response |
| No `:active` on button | `transform: scale(0.97)` on press | Tactile feedback |
| Popover `origin: center` | Origin toward trigger | Spatial consistency |
