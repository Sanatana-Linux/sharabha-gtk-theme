---
name: gtk-build-and-package
description: Use when compiling, packaging, installing, or tracing generated GTK3/GTK4, GNOME Shell, or Cinnamon theme outputs in this repository.
---

# Build and package Sharabha

## Output map

- `make build` invokes `bash parse-sass.sh`.
- `parse-sass.sh` compiles GTK3, GTK4, GNOME Shell, and Cinnamon from `src/main/` with `sassc`.
- Packaged GTK CSS copies live in `themes/sharabha-gtk-theme/gtk-3.0/gtk.css` and `gtk-4.0/gtk.css`.
- `make install` copies theme directories under `$(DESTDIR)$(PREFIX)/share/themes`.
- `make visual-test` separately compiles and renders GTK3/GTK4 tests; it is not a complete package build.

## Safe build procedure

1. Inspect `parse-sass.sh`, Make targets, and available dependencies before running anything.
2. Important: if `sassc` is missing, `parse-sass.sh` may invoke a system package manager with `sudo`. Do not run that side effect implicitly. Prefer the visual test's Nix dev shell for GTK3/GTK4 checks or ask before any host dependency installation.
3. Run the narrowest build/test target that answers the task. Do not run `make install` or any system-wide command unless the user explicitly requests installation.
4. Inspect `git diff --stat` and confirm only expected generated outputs changed.
5. Update packaged CSS copies only when a task explicitly asks to ship/build the theme; avoid making generated files appear current when their source was not built.

## Boundaries

- Build/test success does not prove the theme is installed or active.
- GTK3/GTK4 output does not verify GNOME Shell, Cinnamon, GTK2, XFWM4, or Metacity.
- A successful build does not prove visual correctness; pair it with `gtk-visual-verification` for appearance work.
- Avoid releases, tags, pushes, or system changes unless specifically requested.
