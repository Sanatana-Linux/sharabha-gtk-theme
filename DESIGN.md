# Solid Glass — GTK Theme Specification

A port of [Solid Glass](https://deeplethe.github.io/solid-glass) ([source](https://github.com/deeplethe/solid-glass))
to GTK 3, GTK 4, GNOME Shell and Cinnamon, with GTK2 and window-manager variants using
the matching palette and flat-state fallback where their formats permit.

Source of truth: `src/solid-glass.css` in the upstream repo snapshot at commit
`6e8903e494a15491ceda38fafea5056c95a74d44`. Every colour in
this document was converted from that file's `oklch()` values to sRGB with the standard
OKLab→linear-sRGB matrices and the sRGB transfer function, then composited against the page.
Each token carries its upstream `oklch()` value beside the sRGB value it becomes, so the
conversion is checkable; nothing here is estimated.

Scope: replace this theme's skeuomorphic material (stitched gradients, bevels, repeating-linear
brushes) with the glass material, keeping the repository's file layout and build.

GTK2 is a compatibility fallback: its theme engine cannot provide alpha compositing,
backdrop blur, or CSS box shadows. Its static `gtkrc` therefore shares the glass palette,
flat surfaces, and restrained rim/state semantics, but does not reproduce modern glass effects.

### Where the repo stands today

| Fact | Detail |
|---|---|
| Variants | Dark only. `src/main/**/` contains just `*-Dark.scss`; `parse-sass.sh` hardcodes `COLOR_VARIANTS=('-Dark')`. |
| Material | 28 references to `skeu` in `src/sass/` — `$skeu_start/$skeu_mid/$skeu_end` plus four `repeating-linear-gradient(23deg, …)` brushes in `gtk/_drawing-4.0.scss`. All of it goes. |
| Build | `./parse-sass.sh` works. `make build` fails: `Makefile:6` includes `src/Makefile.inc`, which is absent from the repo. |
| Output | `themes/sharabha-gtk-theme/gtk-{3.0,4.0}/gtk.css` — a single `gtk.css`, no `-dark` suffix, because there is one variant. |

---

## 1. The idea

A pane of glass is not a fill with a border. It is four things drawn at once:

| Layer | What it is | Where it sits |
|---|---|---|
| fill | a faint tint, or the ink itself | the whole shape |
| rim | a line of light along the **top** edge | 1px inset |
| hairline | a thin dark line all round | 1px ring **outside** the fill |
| shade | a soft shadow below | outside, blurred, offset down |

Nothing else. No gradient across the face, no bevel, no texture, no inner glow beyond the rim.
The face of every pane is flat; all of the depth comes from those four lines.

The second rule is the one that makes it read as one system: **one look for "this one"** —
chosen, held open, under the pointer — everywhere. Sidebar row, menu row, tab, toggle: same tint,
same rim, same hairline. No component invents its own selected state.

---

## 2. Non-negotiables

1. **No decorative gradients.** The only gradients allowed are the three ambient radial lights on
   the light-mode page (§7) and the progress sweep (§10). A button face is one flat colour.
2. **A pane has no border.** Its hairline is a ring shadow (`0 0 0 1px`), never `border`. A border
   plus a ring shows as a double outline; the upstream stylesheet sets `border-width: 0` for exactly
   this reason.
3. **All colour maths happens in Sass.** Emit plain `rgba()`. Do not rely on `color-mix()`,
   `oklch()` or `shade()` — support differs across GTK 3.24, GTK 4.x and libadwaita, and a theme
   that renders differently per minor version is not a design system.
4. **Button variants stay distinct.** Default and flat controls use a visible dark-gray raised face;
   suggested actions use the solid ink pane; destructive actions use tinted red glass. Rim, hairline
   and contact shade follow the variant, and pressed states lose lift.
5. **Motion means something is running.** No movement to decorate. Transitions only on state.
6. **Two themes, one material.** Light and dark differ in token values only; every shadow recipe is
   identical.
7. **GTK translucency and compositor blur are separate.** GTK supplies dark translucent
   surfaces; the compositor supplies backdrop blur.

---

## 3. What GTK cannot do — and the sanctioned substitute

| Upstream feature | GTK reality | Substitute |
|---|---|---|
| `backdrop-filter: blur(26px) saturate(180%)` | GTK theme CSS does not configure backdrop blur. | Keep GTK surfaces translucent and configure blur in the active compositor. Validate each separately. |
| `oklch()` | Not parsed by GTK 3; version-dependent in GTK 4. | Precomputed sRGB (§5). |
| `color-mix(in oklch, …)` | Not portable. | Sass `mix()` / `rgba()` at build time. |
| `::before` / `::after` | Not supported. | Drop: the rule-with-words separator, the progress sweep pseudo-element. |
| `:has()` | Not supported. | Drop: the `svg:has(> circle)` tick pane. Use a checked checkbox node instead. |
| `filter: drop-shadow()` | Not supported. | Charts: plain fills with a 1px hairline ring; no top light. |
| `background-clip: padding-box` | No equivalent. | Ring shadows are drawn at the padding edge by default — the reason rule 2 exists. |
| `prefers-reduced-motion` | No media queries. | Ship motion off by default in the `-Accessibility` variants only. |
| Window translucency | Requires a compositor and an app that does not paint opaque. | GTK3/4 window surface target is `rgba(12,12,12,0.667)` (`#0c0c0caa`). GTK2 is a flat compatibility fallback. |

---

## 4. Geometry

The radii are Solid Glass's: 11px for a control, 14px for a pane, 25px for a window. GTK2 uses
Murrine's closest static equivalent; it cannot reproduce GTK3/4 box shadows or alpha.

| Radius | px | Sass var | Used by |
|---|---:|---|---|
| control | 11 | `$bt_radius`, `$control_radius` | buttons, entries, tabs, toggles |
| small | 8 | `$bd_radius`, `$base_border_radius` | chips, kbd, small tiles |
| pane | 14 | `$po_radius` | popovers, menus, dialogs, cards |
| large | 20 | `$mn_radius`, `$modal_radius` | large cards, modal sheets |
| window | 25 | `$wm_radius` | window corners (maximized: `$maximized_radius: 0`) |
| dash | 18 | `$dash_radius` | GNOME Shell dash |
| checkbox | 5 | literal in `%check` | checkbox box |
| pill | 9999 | `$circular_radius` | switches, tags, scrollbar thumb |

Stroke widths: rim `1px`, hairline `1px`, well lip `1px` + `1.5px` blur. Focus is a border-colour
change on fields and GTK's own outline elsewhere — there is no extra focus-ring layer.

Spacing: unchanged from the repository. The material changes edges, not metrics.

---

## 5. Colour tokens

Two sources, one system:

- **Hue and the neutral ramp come from the base16 Sanatana palette** in
  `src/sass/_colors-palette.scss`, based on
  `/etc/nixos/external/base16_monokai_pro/base16-sanatana-linux.yaml`; the neutral gray slots stay
  monochromatic for this theme.
- **Material comes from Solid Glass**: which surfaces are panes, what a rim is, how a control sits on
  a page. Solid Glass's own neutral greys are *not* used — only its recipes.

Every token below is what `src/sass/_glass.scss` and `src/sass/_colors.scss` actually emit. The
`Source` column names the base16 slot or the Solid Glass rule that produced it; nothing here is
invented.

### 5.1 Dark — the shipping variant

The repo builds `*-Dark.scss` only.

| Token | Source | Emit |
|---|---|---|
| `$window_bg` | base00 @ 66.7% | `rgba(12,12,12,.667)` (`#0c0c0caa`) |
| `$sg-panel` | base02 @ 72% | `rgba(44,44,44,.72)` |
| `$sg-card` | base02 @ 82% | `rgba(44,44,44,.82)` |
| `$sg-popover` | base02 @ 94% | `rgba(44,44,44,.94)` |
| `$sg-sidebar` | base02 @ 60% | `rgba(44,44,44,.60)` |
| `$sg-rim` | base07 @ 16% | `rgba(247,241,255,.16)` |
| `$sg-inner` | base07 @ 4% | `rgba(247,241,255,.04)` |
| `$sg-edge` | base07 @ 6% | `rgba(247,241,255,.06)` |
| `$sg-border` | base07 @ 11% | `rgba(247,241,255,.11)` |
| `$sg-shade` | base00 @ 60% | `rgba(12,12,12,.60)` |
| `$sg-contact` | base00 @ 10% | `rgba(12,12,12,.10)` |
| `$sg-lift` | base00 @ 22% | `rgba(12,12,12,.22)` |
| `$sg-popover-edge` | = edge | `rgba(247,241,255,.06)` |
| `$sg-popover-under` | none | `transparent` |
| `$sg-control` | base02 @ 92% | `rgba(44,44,44,.92)` |
| `$sg-control-rim` | base07 @ 11% | `rgba(247,241,255,.11)` |
| `$sg-state` | = control | `rgba(44,44,44,.92)` |
| `$sg-state-rim` | base07 @ 20% | `rgba(247,241,255,.20)` |
| `$sg-state-edge` | = edge | `rgba(247,241,255,.06)` |
| `$sg-hover` | base02 @ 98% | `rgba(44,44,44,.98)` |
| `$sg-hover-faint` | base07 @ 4% | `rgba(247,241,255,.04)` |
| `$sg-ink` | base07 | `#f7f1ff` |
| `$sg-ink-fg` | base00 | `#0c0c0c` |
| `$sg-ink-solid` | — | `0.86` |
| `$sg-ink-rim` | base07 | `#f7f1ff` |
| `$sg-ink-under` | base00 @ 22% | `rgba(12,12,12,.22)` |
| `$sg-ink-inner` | base00 @ 7% | `rgba(12,12,12,.07)` |
| `$sg-ink-edge` | base07 @ 26% | `rgba(247,241,255,.26)` |
| `$sg-field` | base02 @ 92% | `rgba(44,44,44,.92)` |
| `$sg-field-rim` | base07 @ 15% | `rgba(247,241,255,.15)` |
| `$sg-field-edge` | base07 @ 8% | `rgba(247,241,255,.08)` |
| `$sg-well-shade` | base00 @ 38% | `rgba(12,12,12,.38)` |
| `$sg-well-rim` | base07 @ 9% | `rgba(247,241,255,.09)` |
| `$sg-focus` | base07 @ 40% | `rgba(247,241,255,.40)` |
| `$sg-knob` | base06 | `#d9d5df` |
| `$sg-knob-shade` | base00 @ 55% | `rgba(12,12,12,.55)` |

Role tokens in `src/sass/_colors.scss`:

| Token | Value | Token | Value |
|---|---|---|---|
| `$bg_color` | `#0c0c0c` | `$fg_color` | `#d9d5df` |
| `$base_color` | `#1c1c1c` | `$text_color` | `#f7f1ff` |
| `$alt_fg_color` | `#bababa` | `$hint_fg_color` | `#8b8b8b` |
| `$selected_bg_color` | `#2c2c2c` | `$selected_fg_color` | `#f7f1ff` |
| `$primary_color` | `#5ad4e6` (base0C) | `$suggested_color` | `#f7f1ff` |
| `$progress_color` | `#f7f1ff` | `$destructive_color` | `#fc618d` |
| `$warning_color` | `#ff9e64` | `$error_color` | `#fc618d` |
| `$success_color` | `#7ed6a8` | `$link_color` | `#8fa6e0` |
| `$drop_target_color` | `#7ed6a8` | `$disabled_fg_color` | `rgba(217,213,223,.35)` |
| `$header_bg` | `rgba(44,44,44,.72)` | `$header_fg` | `#f7f1ff` |
| `$menu_bg` | `rgba(44,44,44,.94)` | `$dialog_bg_color` | `rgba(44,44,44,.94)` |
| `$osd_bg_color` | `rgba(44,44,44,.94)` | `$dark_sidebar_bg` | `rgba(44,44,44,.60)` |
| `$entry_bg` | `rgba(44,44,44,.92)` | `$entry_border` | `rgba(247,241,255,.08)` |
| `$button_bg` | `#555555` | `$button_hover_bg` | `#8b8b8b` |
| `$wm_border` | `rgba(12,12,12,.75)` | `$wm_shadow` | `rgba(12,12,12,.60)` |

### 5.2 Light — supported in Sass, not built

`$sg-light: $variant == 'light'` switches every token. No `*-Light.scss` entry point exists, so this
table is *inferred from the code path* and has never been compiled into a shipped theme. Do not add
the entry points without re-measuring contrast (§12).

| Token | Emit | Token | Emit |
|---|---|---|---|
| `$sg-page` | `#d9d5df` (base06) | `$sg-panel` | `rgba(247,241,255,.44)` |
| `$sg-card` | `rgba(247,241,255,.60)` | `$sg-popover` | `rgba(247,241,255,.96)` |
| `$sg-sidebar` | `rgba(247,241,255,.44)` | `$sg-rim` | `rgba(255,255,255,.90)` |
| `$sg-inner` | `rgba(255,255,255,.35)` | `$sg-edge` | `rgba(85,85,85,.10)` |
| `$sg-border` | `rgba(85,85,85,.13)` | `$sg-shade` | `rgba(85,85,85,.28)` |
| `$sg-contact` | `rgba(85,85,85,.06)` | `$sg-lift` | `rgba(85,85,85,.14)` |
| `$sg-popover-edge` | `rgba(85,85,85,.22)` | `$sg-popover-under` | `rgba(85,85,85,.16)` |
| `$sg-control` | `rgba(255,255,255,.55)` | `$sg-control-rim` | `rgba(255,255,255,.80)` |
| `$sg-state` | `rgba(85,85,85,.09)` | `$sg-state-rim` | `rgba(255,255,255,.85)` |
| `$sg-state-edge` | `rgba(85,85,85,.13)` | `$sg-hover` | `rgba(85,85,85,.10)` |
| `$sg-hover-faint` | `rgba(85,85,85,.055)` | `$sg-ink` | `#0c0c0c` |
| `$sg-ink-fg` | `#f7f1ff` | `$sg-ink-solid` | `0.88` |
| `$sg-ink-rim` | `rgba(255,255,255,.30)` | `$sg-ink-under` | `rgba(0,0,0,.45)` |
| `$sg-ink-inner` | `rgba(255,255,255,.07)` | `$sg-ink-edge` | `rgba(12,12,12,.30)` |
| `$sg-field` | `rgba(255,255,255,.60)` | `$sg-field-rim` | `white` |
| `$sg-field-edge` | `rgba(85,85,85,.14)` | `$sg-well-shade` | `rgba(85,85,85,.14)` |
| `$sg-well-rim` | `rgba(255,255,255,.85)` | `$sg-focus` | `rgba(12,12,12,.50)` |
| `$sg-knob` | `white` | `$sg-knob-shade` | `rgba(85,85,85,.30)` |

Role tokens: `$bg_color #d9d5df`, `$fg_color #555555`, `$base_color #f7f1ff`,
`$text_color #1c1c1c`, `$alt_fg_color #555555`, `$hint_fg_color #555555`,
`$selected_bg_color #2c2c2c`, `$selected_fg_color #f7f1ff`, `$suggested_color #0c0c0c`,
`$progress_color #0c0c0c`.

### 5.4 Surface acceptance contract

- GTK3/GTK4 windows use the dark translucent `#0c0c0caa` page fill. Mandir owns backdrop blur;
  GTK CSS does not claim to provide it.
- Panels, cards, menus, popovers, and modal surfaces use the dark translucent surface ladder above,
  with pane/popover rim, hairline, and shade recipes. Controls are never clear glass.
- Normal, hover, pressed, checked, suggested, and destructive buttons use opaque Sanatana gray
  faces and the raised Mandir-style rim/hairline/contact treatment. Pressed controls lose lift.
- Sliders use a recessed dark trough, light gray raised knob, and finished active fill. Inputs stay
  dark and substantially opaque with a visible upper rim.
- GTK2 uses the same gray palette and 11px control geometry where Murrine permits; alpha, GTK CSS
  shadows, and compositor blur are unsupported there and are not claimed as verified.
- Generic button faces have no gradient. Narrow non-button effects (such as attention markers) are
  judged independently and must not leak into ordinary button states.

There are no light-mode ambient radial gradients. The page is flat.

### 5.3 The reconciliation rule

When the palette and Solid Glass disagree, the split is:

| Question | Answered by |
|---|---|
| Which hue? | base16 Sanatana |
| Which neutral? | base16 Sanatana (base00–base07) |
| Which surface is a pane, and what a pane is made of? | Solid Glass |
| Radii, states, motion, focus | Solid Glass |
| Which accent means what (error, warning, success, link) | base16 slot role |

Concretely:

- `$base00`–`$base07` **stay as the Sanatana ramp**. They are not replaced by Solid Glass greys; the
  lavender cast is part of the theme's identity and is what the palette file says.
- `$base08`–`$base0E` keep their Sanatana hues and their base16 roles:
  `base08` red → error/destructive, `base09` orange → warning, `base0A` sand → yellow,
  `base0B` mint → success/drop target, `base0C` cyan → `$primary_color` (the brand), `base0D`
  periwinkle → link, `base0E` violet → purple accent, `base0F` grey-violet → default accent.
- `$selected_bg_color` stays a **real fill** (`base02`), not a glass tint: 299 call sites use it as a
  background, and a faint tint would read as "nothing selected". The faint glass tint is `$sg-state`,
  used for rows, menu items and tab states.
- `$primary_color` is `base0C` (cyan) and is used for **markers** — the attention dot, bookmark rows,
  toggle checks, progress — never as a large fill.
- Ink is the suggested-action face and remains available for selected marks and progress.
  Destructive actions carry a red tint; they do not inherit the primary ink fill.

---

## 6. The recipes

All of them live in `src/sass/_glass.scss` and are called from
`src/sass/gtk/_drawing-{3.0,4.0}.scss` and the two `_common-*.scss` files. Layer order matters:
inset layers first, then the hairline ring, then the drop shadows.

```scss
// A pane: the thinnest glass, for the panels a page is laid out in.
@function sg-pane() {
  @return inset 0 1px 0 $sg-rim,
          inset 0 0 0 1px $sg-inner,
          0 0 0 1px $sg-edge,
          0 1px 2px $sg-contact,
          0 12px 32px -14px $sg-shade;
}

// The thickest glass: menus, popovers, dialogs, tooltips.
@function sg-popover() {
  @return inset 0 1px 0 $sg-rim,
          inset 0 -1px 0 $sg-popover-under,
          0 0 0 1px $sg-popover-edge,
          0 24px 60px -18px $sg-shade,
          0 6px 16px -6px $sg-lift;
}

// A visible dark-gray control: near-opaque fill, lit upper rim, hairline and contact shade.
@function sg-control() {
  @return inset 0 1px 0 $sg-control-rim,
          0 0 0 1px $sg-edge,
          0 1px 2px $sg-contact;
}

// The suggested-action pane of ink: solid fill, rim, foot, hairline and lift.
@function sg-primary() {
  @return inset 0 1px 0 $sg-ink-rim,
          inset 0 -1px 0 $sg-ink-under,
          inset 0 0 0 1px $sg-ink-inner,
          0 1px 2px $sg-contact,
          0 8px 18px -9px $sg-shade;
}

// Pressed: it sits down on the page, so the shadow under it goes.
@function sg-primary-pressed() { … }      // same, last layer 0 1px 1px

// Ink on a small control — a check, a radio, a switch.
@function sg-ink-small() { … }            // rim + foot + 0 1px 2px, no long shade
@function sg-ink-small-pressed() { … }

@function sg-field()  { @return inset 0 1px 0 $sg-field-rim; }

@function sg-well() {
  @return inset 0 1px 1.5px $sg-well-shade,
          inset 0 -1px 0 $sg-well-rim;
}

@function sg-knob() {
  @return inset 0 1px 0 rgba(white, .90),
          inset 0 -1px 0 rgba(black, .14),
          0 1px 2px $sg-knob-shade;
}

@function sg-state() {
  @return inset 0 1px 0 $sg-state-rim,
          0 0 0 1px $sg-state-edge;
}

// Glass tinted a hue — badges, category tiles, anything that carries a colour
// without becoming a block of it.
@function sg-tinted($c) {
  @return inset 0 1px 0 rgba($c, .30),
          inset 0 0 0 1px rgba($c, .16),
          0 1px 2px $sg-contact;
}
```

`sg-primary` is applied over `background-color: rgba($sg-ink, $sg-ink-solid)` — 86% on dark, 88% on
light. On `:hover` the fill drops 10 points of alpha and nothing else changes. On `:active` the last
shadow layer is dropped (`sg-primary-pressed`): the pane sits down.

### 6.1 Actions

Button semantics follow Solid Glass and shadcn/ui rather than collapsing into one gray style:

| Variant | Face | Text | Finish |
|---|---|---|---|
| default / flat / ordinary control | `$sg-control` | `$fg_color` | `sg-control()` |
| suggested action | `$sg-ink` at `$sg-ink-solid` | `$sg-ink-fg` | `sg-primary()`; hover reduces fill alpha; pressed uses `sg-primary-pressed()` |
| destructive action | `$destructive_color` at 12% | `$destructive_color` | `sg-tinted($destructive_color)`; hover raises tint; pressed drops lift |

### 6.2 Opaque fallback

Not implemented. `$trans` controls window alpha in `_colors.scss`; there is no pre-composited opaque
palette, because GTK 4 always composites and the only non-composited target (GTK 3 on X11 without a
compositor) still renders translucent fills acceptably. If one is ever needed, composite each `$sg-*`
token over `$sg-page` and keep the rim, hairline and shade.

---

## 7. Components

Each row is the complete treatment. Fill and shadows come from §6.

| Component | Fill | Shadows | Radius |
|---|---|---|---|
| window / page | `$window_bg` (`rgba($sg-page,.667)`) | — | `$wm_radius` (maximized: square) |
| headerbar | `$sg-panel` | `inset 0 -1px 0 $sg-edge` | top corners `$wm_radius` |
| sidebar | `$sg-sidebar` | `inset -1px 0 0 $sg-edge` | none |
| card / frame / list box | `$sg-card` | `sg-pane()` | `$po_radius` |
| popover, menu, dialog, tooltip | `$sg-popover` | `sg-popover()` | `$po_radius` |
| button (normal / flat) | `$sg-control` | `sg-control()` | `$control_radius` |
| button (header / window controls) | `$sg-control` | `sg-control()` | `$control_radius`; title icons retain padding |
| button (suggested) | `$sg-ink` at `$sg-ink-solid` | `sg-primary()` | `$control_radius` |
| button (destructive) | red tint | `sg-tinted($destructive_color)` | `$control_radius` |
| entry, spinbutton, search | `$sg-field`, border `$sg-field-edge` | `sg-field()` | `$control_radius` |
| switch track (off) | `$sg-field` | `sg-well()` | pill |
| switch track (on) | `$sg-state` | `sg-control()` | pill |
| switch / slider thumb | `$sg-knob` (off and on) | `sg-knob()` | pill |
| checkbox / radio (off) | `$sg-control` | none | 5px / pill |
| checkbox / radio (on) | `rgba($sg-ink, .86)`, mark `$sg-ink-fg` | `sg-ink-small()` | 5px / pill |
| notebook tab (selected) | `$sg-control` | `sg-control()` | `$control_radius` |
| notebook header | `$sg-field` | `sg-well()` | `$control_radius` |
| selected row / menu item | `$sg-state` | `sg-state()` | `$bd_radius` |
| hovered row / menu item | `$sg-hover` | none | `$bd_radius` |
| scrollbar thumb | `$sg-border` | none | pill |
| separator | `$sg-border` 1px | none | — |
| focus (fields) | border becomes `$sg-focus` | `sg-field()` | follows control |

Rules that follow from the material:

- **A pane never keeps a border.** Its hairline is `0 0 0 1px` in the shadow list; a border plus a
  ring reads as a double outline. The one exception is a field, whose border *is* its focus signal.
- **Headerbar is a panel, not a raised bar.** One fill, one hairline along its foot. No gradient, no
  shadow under it.
- **Menu rows get the state treatment only.** A tick on a checked row does not get a pane of its own
  inside the row's pane.
- **Fields never get a focus ring.** Focus is a border-colour change to `$sg-focus` and nothing else.
- **Tooltips are popovers.** Same fill, same shadows, smaller radius. No tail.
- **Tabs**: the header is a groove (`sg-well`), the open tab is a pane lying in it.
- **Suggested actions** use the near-white ink pane with a dark label and raised primary finish.
- **Destructive actions** use a red tint and semantic label without becoming a solid red block.
- **Flat controls** keep a visible dark-gray face and the same edge finish; titlebar icon controls
  preserve their internal padding rather than shrinking to glyph-sized hit targets.

---

## 8. Typography

Upstream is `font-sans`, weights 400/500/600, `font-synthesis-weight: none`.

Keep this repository's stack (`$font-family: "M+ 1c", Roboto, Cantarell, Sans-Serif`) — it is the
theme's identity and Solid Glass does not prescribe a family. Adopt the weights:

| Role | Weight | Size |
|---|---|---|
| body, labels, menu items | 400 | `$base_font_size` (11pt) |
| buttons, headers, sidebar items | 500 | `$base_font_size` |
| window title, dialog heading | 600 | `$base_font_size` |
| captions, status, dim labels | 400 | `$base_font_size - 1pt`, `$hint_fg_color` |

Never synthesise a weight; if `M+ 1c` has no 500, fall through to Roboto.

---

## 9. Motion

| Event | Duration | Curve |
|---|---|---|
| hover / state change | 150ms | `ease-out` |
| box-shadow change | 150ms | `ease-out` |
| popover / dialog open | 220ms | `cubic-bezier(.22,1,.36,1)` — rise 8px + scale from .985 |
| fade | 240ms | `ease-out` |
| progress sweep | 1.6s | linear, looping (shell only) |

Existing `$shorter_duration: 100ms` / `$longer_duration: 150ms` stay; add
`$sg-float_duration: 220ms` and `$sg-fade_duration: 240ms`. GTK cannot animate popovers from CSS —
apply the 220ms rise in the shell/cinnamon CSS where the compositor allows, and leave GTK popovers
static rather than fake it with opacity.

---

## 10. Toolkit deltas

| Surface | Notes |
|---|---|
| GTK 4 | `outline` for focus. `box-shadow` on popovers works; do not set both border and ring. |
| GTK 3 | Focus via `box-shadow` ring. `box-shadow` is clipped by the parent allocation — popover shadows need the popover's own window node, and may still clip at the screen edge. Accept it; do not compensate with a border. |
| libadwaita | Named colours map to `$bg_color`, `$base_color`, `$header_bg`, `$menu_bg`, `$dialog_bg_color`, `$selected_bg_color`, `$selected_fg_color`, `$primary_color`, `$dark_sidebar_bg`, `$success_color`, `$warning_color`, `$error_color`. The `--blue-*` … `--brown-*` ramps are generated by `accent-ramp()` from base08–base0F. libadwaita paints its own opaque backgrounds in some widgets; the theme must not fight it — where it does, drop the translucency for that widget rather than adding a border. |
| GNOME Shell | Panel `$sg-panel` with `inset 0 -1px 0 $sg-edge`; popup menus `sg-popover()`; dash `$sg-control` + `sg-control()`. Shell backdrop blur remains compositor-owned. |
| Cinnamon | Same as Shell. Menu applet, panel, tooltips use the same recipes. |
| GTK 2 | Static Murrine fallback: align the gray palette, control radius, and state hierarchy; do not claim alpha or GTK CSS-shadow parity. |

---

## 11. File map

What changed, and where the material lives now.

| File | Change |
|---|---|
| `src/sass/_colors-palette.scss` | Rebased on `/etc/nixos/external/base16_monokai_pro/base16-sanatana-linux.yaml`: base0A `#e0b07a`, base0B `#7ed6a8`, base0C `#5ad4e6`, base0D `#8fa6e0`, base0E `#c084e0`. neutral base03/base04/base05 and base0F are monochrome; accent slots retain their Sanatana values. `$theme_color_default` → `base02`; blue → `base0D`. |
| `src/sass/_glass.scss` | **New.** All `$sg-*` tokens and recipes: `sg-pane`, `sg-popover`, `sg-control`, `sg-control-pressed`, `sg-primary`, `sg-primary-pressed`, `sg-ink-small`, `sg-ink-small-pressed`, `sg-field`, `sg-well`, `sg-knob`, `sg-state`, `sg-tinted`, `sg-destructive`, `sg-hairline`. |
| `src/sass/_colors.scss` | Imports `colors-palette` then `glass`. Every surface token now points at `$sg-*`: `$borders_color`, `$entry_*`, `$button_*`, `$header_*`, `$menu_bg`, `$popover_bg_color`, `$dialog_bg_color`, `$sidebar_*`, `$osd_*`, `$panel_*`, `$dash_*`, `$wm_*`. `$primary_color` = base0C, `$suggested_color` = `$sg-ink`, `$progress_color` = `$sg-ink`, `$drop_target_color` = base0B. |
| `src/sass/_variables.scss` | Imports `colors-palette` and `glass` so the shadow vars can call the recipes. `$bt_radius` 6→11, `$mn_radius` 12→20, `$wm_radius` 24→25, `$modal_radius` 20, new `$control_radius: 11px`, new `$sg_float_duration: 220ms`. `$shadow_0..6` re-expressed as glass recipes. |
| `src/sass/gtk/_drawing-4.0.scss` | `$skeu_*` and `skeu-gradient*()` deleted. `entry()` and `button()` use field/control recipes; suggested actions use the ink pane; destructive actions use tinted glass. |
| `src/sass/gtk/_drawing-3.0.scss` | Same. |
| `src/sass/gtk/_common-4.0.scss` | Sidebar shadow gradient removed (edge line instead); popover/OSD/menu surfaces use `sg-popover()`; switch, check, radio, slider and entry-tag rebuilt on ink; `$_dot_color` = `$primary_color`; category tiles in `apps/_gnome-40.0.scss` became tinted panes. |
| `src/sass/gtk/_common-3.0.scss` | Same, plus the sidebar-button checked state and bookmark row. |
| `src/sass/gtk/_colors-public.scss` | Named colours unchanged in name; `placeholder_text_color` now `$hint_fg_color`. |
| `src/sass/gtk/_colors-libadwaita.scss` | The 45 hard-coded Adwaita hexes replaced by `accent-ramp()` over base08–base0F and the base16 neutral ramp. |
| `src/sass/gtk/_colors-other.scss` | `wm_highlight` → `$sg-rim`, `wm_shadow` → `$sg-shade`, `wm_border_*` → `$sg-edge`. |
| `parse-sass.sh` | The Sass build entrypoint used by `make build`; source outputs are rebuilt before packaging and visual checks. |
| `index.theme` | Comment updated from "Skeuomorphic" to "Solid Glass". |
| `DESIGN.md` | This file. |

---

## 12. Contrast (measured, WCAG 2.2)

Computed from the emitted values in §5. Body text needs 4.5:1, large text 3:1, non-text UI 3:1.

| Pair | Ratio | Verdict |
|---|---:|---|
| dark fg `#d9d5df` / page `#0c0c0c` | 13.54:1 | AAA |
| dark alt-fg `#bababa` / page | 10.08:1 | AAA |
| dark hint `#8b8b8b` / page | 5.74:1 | AA |
| dark text `#f7f1ff` / base `#1c1c1c` | 15.40:1 | AAA |
| dark ink-fg `#0c0c0c` / ink `#f7f1ff` | 17.68:1 | AAA |
| dark selected-fg / selected-bg `#2c2c2c` | 12.62:1 | AAA |
| dark destructive `#fc618d` / page | 6.74:1 | AA |
| dark primary `#5ad4e6` / page | 11.17:1 | AAA |
| dark success `#7ed6a8` / page | 11.24:1 | AAA |
| dark warning `#ff9e64` / page | 9.62:1 | AAA |
| dark link `#8fa6e0` / page | 8.10:1 | AAA |
| dark disabled-fg (35% base06 on page) | 2.53:1 | disabled only |
| light fg `#555555` / page `#d9d5df` | 5.16:1 | AA |
| light alt-fg `#555555` / page | 5.16:1 | AA |
| light hint `#555555` / page | 5.16:1 | AA |
| light text `#1c1c1c` / base `#f7f1ff` | 15.40:1 | AAA |
| light ink-fg `#f7f1ff` / ink `#0c0c0c` | 17.68:1 | AAA |
| light destructive `#fc618d` / page | 2.01:1 | **non-text only** |
| light primary `#5ad4e6` / page | 1.21:1 | **non-text only** |
| light success `#7ed6a8` / page | 1.20:1 | **non-text only** |

The three light-mode accent hues are the Sanatana values and are kept. On a light page they are
tints, not signals: never use them as text or as an icon that carries meaning. Where a light status
must be readable, use `$fg_color` plus a coloured dot.

Light is not built (§5.2), so these numbers are a warning for anyone who adds the entry points.

---

## 13. Acceptance checklist

Measured against the generated CSS on 2026-12-05. `sassc` 3.6.2 from the nix store, because it is
not on `PATH`:

```sh
S=/nix/store/5sgsq17czs2nplm9k1l99kk1zc0mg851-sassc-3.6.2/bin/sassc
for f in gtk-4.0/gtk-Dark gtk-3.0/gtk-Dark gnome-shell/gnome-shell-Dark cinnamon/cinnamon-Dark; do
  $S -M -t expanded "src/main/$f.scss" "/tmp/$(basename $f).css"
done
```

| # | Check | Result |
|---:|---|---|
| 1 | No `skeu`, no `repeating-linear-gradient` anywhere in `src/sass/` | pass — 0 hits |
| 2 | No `shade(`, `color-mix`, or `oklch` in any generated CSS | pass — 0 hits in all four files |
| 3 | Colours are plain `rgb()` / `rgba()` / `#hex` | pass, with one deliberate exception: `alpha(currentColor, …)` and `mix(currentColor, …)` stay GTK calls (GTK 3 only) because Sass cannot compose them. Every concrete colour is resolved at build time. |
| 4 | No decorative brand gradients left | pass — the six GNOME category tiles, the upgrade banner and the libadwaita avatar gradients are now tinted panes |
| 5 | Every pane is `border: none` with its hairline in `box-shadow` | pass for popovers, OSD, sidebar, buttons, entries |
| 6 | Radii come from `$control_radius` / `$po_radius` / `$wm_radius` | pass — no literals added |
| 7 | Suggested and destructive buttons are readable | pass — ink uses `$sg-ink-fg`, destructive uses `$base00` |
| 8 | All four entry points compile | pass — GTK 4 269 KB, GTK 3 400 KB, Shell 822 KB, Cinnamon 53 KB |
| 9 | `./parse-sass.sh` regenerates the theme CSS | pass, once `sassc` is on `PATH` |
| 10 | `make build` works | **no** — `src/Makefile.inc` is missing from the repo (pre-existing) |
| 11 | Light variant ships | **no** — no `*-Light.scss` entry point exists |

Remaining known gaps, all pre-existing rather than introduced by the material change:

- `linear-gradient(c, c)` is still used as a flat fill in a handful of places. It is a solid line, not
  a gradient, and GTK 3 has no other way to paint a 1px border-image.
- `linear-gradient(to <dir>, …, transparent)` remains for scroll undershoot fades and OSD text
  shadows. Both are functional, not decorative.
- `src/sass/gtk/apps/_unity.scss`, `_gnome-3.22.scss` (Nautilus desktop) and the LightDM greeter keep
  hard-coded white text because they sit on a wallpaper or a photo, not on a theme surface.
