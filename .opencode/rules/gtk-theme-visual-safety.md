# Safe GTK visual testing

- Never let GTK demo windows use the user's live Wayland display. The visual harness must run with `WAYLAND_DISPLAY` unset, `GDK_BACKEND=x11`, and its own Xvfb display. It must use a private D-Bus session for `GtkApplication` registration.
- Before changing `tests/visual/run.sh`, preserve that isolation. If environment inheritance changes, inspect the harness and logs before launching any GTK process.
- Do not open theme previews, GTK demos, browsers, or other GUI apps on the user's active VT/session. Prefer the repository's headless visual harness. If a test cannot be isolated, stop and ask before opening anything graphical.
- `make visual-test` renders and reports; it does not authorize replacing baselines. `make visual-baseline` is destructive to tracked reference images and requires an explicitly intentional visual change plus user authorization.
- A screenshot is evidence only after confirming a demo window exists on the harness display. An all-black screenshot is a failed capture, not proof that the stylesheet is black.
- Treat compositor-dependent effects, especially blur and alpha compositing, as separate from CSS parsing. Use pixel samples for measured colors and do not infer backdrop blur from a flat screenshot.
