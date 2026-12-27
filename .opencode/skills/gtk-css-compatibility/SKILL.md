---
name: gtk-css-compatibility
description: Use when diagnosing GTK3 versus GTK4 CSS parsing, selector matching, CSS-node styling, libadwaita interactions, or toolkit-specific rendering differences in this theme.
---

# GTK CSS compatibility

## Keep toolkit contracts separate

The Sass tree emits multiple CSS dialects and targets. Classify each rule before reasoning:

| Target | Main source | Important boundary |
| --- | --- | --- |
| GTK3 | `src/main/gtk-3.0/gtk-Dark.scss` and `src/sass/gtk/*3.0*` | GTK 3.24 CSS and widget-node behavior |
| GTK4 | `src/main/gtk-4.0/gtk-Dark.scss` and `src/sass/gtk/*4.0*` | GTK4 CSS and widget-node behavior |
| GNOME Shell | `src/main/gnome-shell/` | Shell CSS is not GTK widget CSS |
| Cinnamon | `src/main/cinnamon/` | Cinnamon stylesheet target is not GTK widget CSS |

Both GTK entrypoints use `sassc`; Sass accepting an expression proves only that it compiles, not that GTK accepts or applies the emitted declaration.

## Investigation steps

1. Reproduce the issue in the relevant toolkit only, preferably in the private Xvfb visual harness.
2. Find the matching Sass rule and inspect the compiled `gtk-Dark.css` at that selector. Look for later app overrides and state-specific selectors.
3. Verify that the selector maps to the target toolkit's CSS node/tree. Use GTK Inspector or official widget/CSS-node documentation only in an isolated session; never launch an inspector on the user's active display.
4. Check the actual toolkit version and official CSS property documentation. Do not assume browser CSS syntax, browser custom properties, media queries, filters, or selector behavior work in GTK.
5. Make the narrowest fix, compile again, then verify both GTK3 and GTK4 if the rule is shared.

## Reporting evidence

For each difference, give:

- target and GTK version;
- source Sass path/selector and emitted CSS declaration;
- whether the problem is compile-time, parse-time, cascade, node matching, or compositor behavior;
- the source of any toolkit contract claim;
- the check performed and what it did not cover.

Do not treat GTK warnings about baseline/layout as CSS parse errors. Do not replace a supported GTK3 construct based on an unverified assumption about GTK4, or vice versa.

## Useful repository references

- `DESIGN.md` §10 documents toolkit deltas relevant to material rendering.
- `.opencode/context/research/gtk4-css-overview/2026-08-03.md`
- `.opencode/context/research/gtk4-css-properties/2026-08-03.md`
- `.opencode/context/research/gnome-gtk-css-styling/2026-08-03.md`

The checked-in research is useful for orientation but dated; consult current official documentation for version-sensitive claims.
