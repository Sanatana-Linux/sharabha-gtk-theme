# Visual confirmation tests

Renders the compiled theme in a real GTK3 and GTK4 process, screenshots both
windows, and compares them against `baseline/`. Catches CSS that parses but
renders wrong, and regressions an SCSS review would miss.

```sh
make visual-test       # render + report differences
make visual-baseline   # render + rewrite baseline/ (use after intentional changes)
```

`tests/visual/run.sh --check` exits non-zero when a screenshot drifts past
`VISUAL_TOLERANCE` (normalized RMSE, default `0.0005`).

## What it covers

| Area | Widgets |
|------|---------|
| Chrome | headerbar, title, icon buttons, `suggested-action` / `destructive-action` |
| Buttons | default, suggested, destructive, flat, disabled, toggle on/off, forced hover/pressed, checked-disabled |
| Inputs | focused entry, password entry, spin button, scale, dropdown |
| State | progress bar, level bar, check, radio, switch, visible text selection |
| Containers | notebook tabs, list rows (normal + selected), stack switcher |
| Surfaces | card-class frames, warning infobar, open native menu popover, native tooltip and message-dialog captures |
| Text | text view, selection colours |

Not covered: GTK2 (murrine), GNOME Shell, Cinnamon, XFWM4, Metacity. Those need a
live session or a shell harness, not a widget window.

`make surface-contract-test` checks the compiled GTK3/GTK4 CSS and GTK2 `gtkrc`
for the dark alpha, translucent pane/modal surfaces, opaque gray button states,
11px controls, and slider well/knob recipes. It complements screenshots: the
contract check catches missing selector/token output, while the isolated visual
harness catches rendered regressions.

## How it runs

1. `sassc` compiles `src/main/gtk-{3,4}.0/gtk-Dark.scss`.
2. The CSS is assembled into a throwaway `XDG_DATA_HOME` prefix as a theme named
   `sharabha-gtk-theme`.
3. `demo.c` is compiled twice — once against GTK3, once against GTK4.
4. Both run under a private Xvfb display with `GTK_THEME=sharabha-gtk-theme`, isolated
   `XDG_CONFIG_HOME`/`XDG_CACHE_HOME`, and the throwaway theme directory first in `XDG_DATA_DIRS`.
5. The harness requires a visible demo window, removes any prior screenshot, captures that window
   directly, and rejects a blank image; a failed mapping cannot reuse stale pixels. `magick -crop`
   trims the capture to 1440x900 so it does not depend on screen layout.

Output lands in `screenshots/` (git-ignored). `gtk3.png` and `gtk4.png` are the
gallery captures compared to tracked baselines. Additional `gtk{3,4}-{menu,
tooltip,dialog}.png` captures are visual review evidence and are not compared
against or copied over baselines by `make visual-test`.

## Determinism

Two things previously made captures differ run to run and are now pinned:

- The focused entry's blinking caret — focus is moved to a headerbar button.
- A running spinner — not animated.

Captures are byte-identical between runs on the same machine. Antialiasing and
font versions still differ across machines, so compare is RMSE-based and
tolerance-backed rather than exact.

## Adding a widget

Add it to the relevant builder in `demo.c` (guard GTK4-only or GTK3-only API
with `GTK_MAJOR_VERSION`), then `make visual-baseline`.
