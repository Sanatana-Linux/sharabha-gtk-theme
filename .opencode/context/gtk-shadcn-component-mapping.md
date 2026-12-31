# GTK mapping for Solid Glass and shadcn/ui

This is a theme coverage map, not a claim that GTK implements shadcn components.
shadcn/ui components are React/Radix building blocks; GTK themes style toolkit
CSS nodes exposed by native GTK applications. The mapping is semantic and only
applies where a native widget has a comparable role.

## Complete upstream component inventory

The pinned shadcn documentation has `base`, `aria`, and `radix` component
routes. The inventory below deduplicates those routes by component name; each
entry has an explicit GTK treatment or a reason it is not a global theme
component. This is a styling map, not a claim that GTK implements the React
component’s composition or behavior.

| shadcn component(s) | GTK3 equivalent / scope | GTK4 equivalent / scope | Solid Glass treatment / boundary |
|---|---|---|---|
| `button`, `button-group`, `toggle`, `toggle-group` | `button`, `button.flat`, `button.image-button`, linked button groups | Same native button classes; GTK4 also has `buttoncontent`/`splitbutton` | Shared raised controls and semantic suggested/destructive variants; group layout and behavior remain app-owned. |
| `input`, `textarea`, `field`, `input-group` | `entry`, `textview`, labels and app-owned `box` composition | `entry > text`, `textview`, labels and app-owned `box` composition | Recessed field surface, focus border, selection; no HTML validation or form behavior. |
| `input-otp` | No standard GTK OTP node | No standard GTK OTP node | App-specific entry cells may reuse field recipes; no global selector or input behavior. |
| `native-select`, `select`, `combobox` | `combobox`, `entry`/`button` children, `menu` | `dropdown`, `combobox`, `popover.menu` | Native field and popup/menu surfaces; no browser select behavior. |
| `checkbox`, `radio-group`, `switch` | `checkbutton`, `radiobutton`, `switch` | `checkbutton`, `radiobutton`, `switch` | Recessed unchecked wells, visible checked marks, raised switch knob, disabled states. |
| `slider`, `progress`, `spinner` | `scale`, `progressbar`, `spinner` | `scale`, `progressbar`, `spinner` | Recessed trough, ink fill, light knob; determinate and indeterminate states remain distinct. |
| `calendar`, `date-picker` | `calendar` plus app-owned entry/dialog composition | `calendar` plus app-owned entry/popover composition | Calendar cells and states use native calendar selectors; no generic date-picker behavior. |
| `tabs`, `accordion`, `collapsible` | `notebook`, `stackswitcher`, `expander` | `notebook`, `stackswitcher`/`viewswitcher`, `expander` | Recessed tab tray, selected pane and native disclosure states; page/content behavior is app-owned. |
| `resizable`, `scroll-area` | `paned`, `scrolledwindow`, `scrollbar` | `paned`, `scrolledwindow`, `scrollbar` | Groove/knob and pane surfaces; resizing and scroll behavior are toolkit-owned. |
| `menu`, `context-menu`, `dropdown-menu`, `menubar`, `navigation-menu`, `command` | `menu`, `menuitem`, `menubar`, `combobox`; command palette has no standard node | `popover.menu`, `modelbutton`, `menubar`, `dropdown`; command palette has no standard node | Popover surface and shared selected/hover row treatment. No DOM portals, Radix placement, or generic command palette. |
| `popover`, `hover-card`, `tooltip` | `popover`, `tooltip` | `popover`, `tooltip` | Popover recipe; tooltip has compact native surface. No web hover timing or interactive-tooltip behavior. |
| `dialog`, `alert-dialog`, `sheet`, `drawer` | `dialog`, `messagedialog`, app-owned revealer/paned surfaces | `window.dialog`, `window.dialog.message`, app-owned revealer/paned surfaces | Modal/pane appearance only. CSS cannot provide modal semantics, focus management, portals, or responsive drawer behavior. |
| `alert`, `toast`, `sonner` | `infobar`, native notification/OSD surfaces | `infobar` (deprecated in GTK 4.10), native notification/OSD surfaces | Semantic tinted status surfaces; CSS does not create toast queues, timers, or notification policy. |
| `card`, `item`, `empty` | `.card`, `frame.card`, list rows; empty content is app-owned | `.card`, `frame.card`, `button.card`, `row`; empty content is app-owned | Pane material where a native card/row exists; no generic empty-state component. |
| `table`, `data-table` | `treeview`, `list`, `row` | `columnview`, `listview`, `gridview`, `row` | Shared surface, separators, selection and hover; no sortable model, virtualization, or table toolbar behavior. |
| `breadcrumb` | `pathbar` | `pathbar` | Native pathbar button states; not a generic breadcrumb. |
| `label`, `typography`, `kbd`, `separator` | `label`, text `selection`, `separator` | `label`, `text` selection, `separator` | Typography inherits theme text tokens; keycap styling is an app class (not a native `kbd` node); separators use the shared hairline. |
| `avatar`, `badge`, `attachment`, `aspect-ratio`, `marker` | No stable general-purpose component node | No stable general-purpose component node | App-owned image, label, attachment, ratio, or marker layouts; no global component behavior. |
| `bubble`, `message`, `message-scroller` | No standard chat/message node | No standard chat/message node | App-owned content surfaces can reuse pane recipes; no generic conversation behavior. |
| `carousel`, `chart`, `code-block`, `pagination`, `questionnaire`, `sidebar`, `trace` | No stable GTK theme component equivalent | No stable GTK theme component equivalent | Application-specific widget; style only through a narrow app rule when requested. |
| `direction` | Text direction is a GTK widget property, not a visual component | Same | No Solid Glass component surface. |
| `skeleton` | No native skeleton node | No native skeleton node | No global shimmer/loading animation; app owns loading placeholders. |

GTK3 and GTK4 node names are intentionally version-specific. GTK3 uses
`menuitem`, `treeview`, and `messagedialog`; GTK4 uses `modelbutton`, `listview`,
`columnview`, `gridview`, `dropdown`, and (where supported) `splitbutton`.
GTK4-only nodes must not be added to GTK3 selectors.

## State contract

For native interactive equivalents, preserve normal, hover, active/pressed,
checked/selected, disabled, keyboard-visible focus, and backdrop treatment
when the widget provides those states. A CSS theme cannot provide ARIA roles,
controlled state, keyboard interaction, focus management, focus traps,
portals, or application behavior. State styling is shared through `_glass.scss`
recipes and GTK3/GTK4 drawing/common Sass sources, without implying those
behaviors are implemented by CSS.

GTK CSS node names are toolkit-version-specific. GTK3 uses nodes such as
`menuitem`, `treeview`, `messagedialog`, and `viewswitcher`; GTK4 uses
`modelbutton`, `listview`, `columnview`, `gridview`, `dropdown`, and
`splitbutton` where applicable. GTK4-only nodes must not be added to GTK3
selectors. The Inkscape selectors in `gtk/apps/_misc.scss` are application
overrides for Inkscape's GTK3 UI; they are not a GTK4 component mapping.

GTK CSS supplies translucency only. Backdrop blur belongs to the compositor;
the GTK window fill remains `#0c0c0caa`. Do not infer that Solid Glass or this
mapping configures compositor blur.

## Inkscape scope

Inkscape-specific toolbar, toolbox, snap panel, and dialog-notebook rules stay
in `src/sass/gtk/apps/_misc.scss`; they reuse the common button and pane
recipes. Generic component work must not override these application-scoped
selectors.

## Visual verification coverage

`tests/visual/demo.c` exercises the ordinary control gallery with a focused
entry, visible text selection, warning infobar, and explicit hovered, pressed,
checked, disabled, and checked-disabled controls. The isolated harness also
captures separate open-menu, native-tooltip, and native-message-dialog samples.
The GTK4 info bar is retained as a version-specific sample even though the
widget is deprecated starting with GTK 4.10; it is not a recommendation for
new GTK4 application UI.

These screenshots demonstrate theme rendering only. They do not validate
keyboard interaction, accessibility semantics, modal/focus management,
application-owned notification behavior, or compositor blur.
