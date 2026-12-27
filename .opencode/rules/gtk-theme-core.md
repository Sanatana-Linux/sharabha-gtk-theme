# Sharabha GTK theme authoring

- Treat `DESIGN.md` as the visual specification and `src/sass/` as the editable source of truth. Read the relevant section before changing a material, token, component, or toolkit behavior.
- Keep GTK3 and GTK4 behavior aligned where each toolkit supports the same feature, but do not force identical declarations when GTK versions differ. Make version-specific changes in the corresponding `src/sass/gtk/_common-{3,4}.0.scss`, `_drawing-{3,4}.0.scss`, or versioned app files.
- Reuse the existing Sass variables and recipes. Central material tokens and helpers live in `src/sass/_glass.scss`; palette and GTK named-color mappings live in the other `src/sass/_*.scss` files. Do not replace the established system with one-off literals without a demonstrated need.
- Preserve the format and role of each target: GTK CSS, GNOME Shell CSS, Cinnamon CSS, GTK2 `gtkrc`, and window-manager theme files are not interchangeable.
- `parse-sass.sh` writes generated CSS and may try to install `sassc` using a system package manager when it is missing. Do not run it blindly on a host. Prefer the Nix visual-test dev shell or a known available compiler.
- GTK CSS cannot blur pixels behind a window. Backdrop blur is compositor behavior; theme CSS may provide translucency but must not claim to configure compositor blur.
- Make the smallest source change that fulfills the requested appearance. Never edit files outside `.opencode/` unless the user’s current task explicitly asks for theme source changes.
