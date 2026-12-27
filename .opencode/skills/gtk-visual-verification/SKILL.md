---
name: gtk-visual-verification
description: Use after a GTK3/GTK4 theme appearance change, for screenshot regressions, or when checking whether a control state actually renders as intended.
---

# GTK3/GTK4 visual verification

## Safe environment is mandatory

The visual demo must never map on the user's live Wayland session. `tests/visual/run.sh` is expected to:

- unset `WAYLAND_DISPLAY`;
- force `GDK_BACKEND=x11`;
- run the GTK application on its private Xvfb display;
- use a private D-Bus session for `GtkApplication`;
- clean up the demo and Xvfb processes after capture.

Never run the GTK demo directly with the user's inherited Wayland environment. If the harness no longer has those protections, fix/inspect the harness before running it.

## What the test covers

Read `tests/visual/README.md`. The harness builds and captures a widget gallery for GTK3 and GTK4, then compares each screenshot to its tracked PNG using normalized RMSE (default tolerance `0.0005`). It covers common controls and states, not GTK2, GNOME Shell, Cinnamon, XFWM4, or Metacity.

## Procedure

1. Run `make visual-test` only when the task authorizes testing.
2. Read both per-toolkit logs and confirm the demo window mapped on the harness display before interpreting screenshots.
3. Compare GTK3 and GTK4 RMSE independently. Investigate unexpected drift; do not equate an all-black/empty capture with a theme regression.
4. For exact color claims, sample a pixel known to be inside the target control and report its coordinates. Avoid text, edges, antialiasing, and focus outlines. For translucent fills, record that the observed pixel is composited over the harness background.
5. Separate GTK parser warnings, demo/layout warnings, and compositor-only effects.
6. Do not run `make visual-baseline` or replace baseline images unless the user explicitly authorizes an intentional visual baseline change.

## Limitations

Xvfb validates GTK rendering in a headless X11 server; it does not reproduce a real Wayland compositor, backdrop blur, desktop panel integration, or hardware-specific font rasterization. GTK CSS cannot blur a window backdrop.
