---
name: gtk-theme-authoring
description: Use when changing or reviewing this repository's GTK desktop theme appearance, Sass tokens, controls, panels, application overrides, or GTK3/GTK4 theme CSS.
---

# GTK theme authoring in Sharabha

## Scope and sources of truth

This is a GTK theme repository, not an application UI project. The upstream GTK application-development skills found during discovery were not adopted wholesale: their C/Rust widget-building patterns and browser CSS examples do not define this theme's Sass architecture.

Read `DESIGN.md` first for visual intent and constraints. Then inspect the relevant sources:

- `src/sass/_glass.scss`: Solid Glass materials, tokens, and reusable Sass recipes.
- `src/sass/_variables.scss` and `src/sass/_colors*.scss`: theme variables, palette, and GTK color mappings.
- `src/sass/gtk/_drawing-{3,4}.0.scss`: toolkit drawing helpers.
- `src/sass/gtk/_common-{3,4}.0.scss`: shared GTK toolkit rules.
- `src/sass/gtk/apps/`: application-specific selectors/overrides.
- `src/main/gtk-{3,4}.0/gtk-Dark.scss`: GTK3/GTK4 Sass entrypoints.
- `themes/sharabha-gtk-theme/gtk-{3,4}.0/gtk.css`: packaged theme copies.

Use the existing source files as evidence; do not assume the filenames above are exhaustive. Track the actual import chain before editing.

## Workflow

1. **Locate the behavior.** Search for the widget selector, material recipe, state, or color token. Determine whether it is shared or GTK-version-specific and whether an app override wins later in cascade order.
2. **Read project intent.** Check the matching `DESIGN.md` section and existing recipe call sites. Preserve state behavior (normal, hover, active, checked, disabled, focus, backdrop) rather than fixing only one screenshot state.
3. **Choose the smallest source edit.** Prefer changing a central recipe/token when the intended effect is global; prefer a narrow GTK/app override when the request is local. Keep GTK3 and GTK4 aligned where supported, not by copying incompatible declarations.
4. **Validate syntax and output.** Sass source compiles to GTK CSS; do not confuse Sass functions with GTK CSS support. Use the isolated visual workflow for appearance changes. Never refresh baselines to conceal failures.
5. **Ship only when asked.** Generated CSS and packaged copies may be out of sync; update those only when the task asks to build/package/ship.

## Material and platform constraints

- GTK theme CSS cannot blur the content behind a window. Blur is compositor behavior; CSS translucency and compositor blur are separate features.
- Preserve the project's material model and named colors. Avoid introducing one-off colors, duplicated shadows, or stacked border-plus-hairline outlines when existing tokens/recipes cover the state.
- A GTK3 rule is not automatically valid in GTK4, and app CSS is not automatically theme CSS. Verify version-specific selector/property behavior in official GTK documentation or source when uncertain.
- Some libadwaita widgets paint their own surfaces. Do not add increasingly broad selectors to fight native widget surfaces; identify the actual node and narrow the override.
- GNOME Shell, Cinnamon, GTK2, XFWM4, and Metacity are separate outputs with their own constraints; do not infer their visual result from GTK widget screenshots.

## External skill discovery provenance

`pnpx skills find` surfaced Unity's `build-gtk` (Unity Graph Toolkit, unrelated), `gtk-ui-ux-engineer` (mostly application composition and UI code), `developing-gtk-apps` (application development), and a small number of GTK/libadwaita internals or GNOME HIG skills. They were reviewed as source material, not installed into this project. The current workflow is rewritten for this Sass-built theme and `DESIGN.md`.
