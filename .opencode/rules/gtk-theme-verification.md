# Theme verification and generated output

- Map edits to the narrowest affected output. GTK3 and GTK4 entrypoints are under `src/main/gtk-{3,4}.0/`; `parse-sass.sh` also builds GNOME Shell and Cinnamon.
- For GTK3/GTK4 visual work, use `make visual-test` and review both the reported difference and `tests/visual/run.sh` logs. The harness uses a normalized RMSE tolerance of `0.0005` by default.
- Update a baseline only when the user explicitly requests it or approves a known intentional visual change. Never use a baseline refresh to hide a failed capture, GTK parser warning, or unexplained pixel drift.
- Do not claim a build, render, pixel value, or installation was verified unless the command completed and the output supports that claim.
- Keep user-generated files, screenshots, test logs, and caches out of source commits. Report any GTK warnings separately from CSS parse errors.
- Source CSS and packaged theme CSS are separate copies. When asked to ship a theme change, verify both source outputs and `themes/sharabha-gtk-theme/gtk-{3,4}.0/gtk.css`; otherwise avoid touching generated or packaged files.
