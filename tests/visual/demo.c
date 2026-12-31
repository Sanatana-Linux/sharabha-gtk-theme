/*
 * Widget reference window for visual confirmation of the sharabha-gtk-theme.
 * Compiled twice: once against GTK3, once against GTK4.
 *
 *   cc demo.c -o demo-gtk3 $(pkg-config --cflags --libs gtk+-3.0)
 *   cc -DGTK4 demo.c -o demo-gtk4 $(pkg-config --cflags --libs gtk4)
 *
 * The window is a fixed 1440x900 so screenshots compare cleanly between runs.
 */

#include <gtk/gtk.h>

static GtkWidget *focus_entry;
static GtkWidget *tooltip_target;
static GtkWidget *menu_target;

static void noop_action(GSimpleAction *action, GVariant *parameter, gpointer data) {
  (void)action;
  (void)parameter;
  (void)data;
}

static void add_class(GtkWidget *w, const char *name) {
#if GTK_MAJOR_VERSION >= 4
  gtk_widget_add_css_class(w, name);
#else
  gtk_style_context_add_class(gtk_widget_get_style_context(w), name);
#endif
}

static void container_add(GtkWidget *parent, GtkWidget *child) {
#if GTK_MAJOR_VERSION >= 4
  if (GTK_IS_BOX(parent))
    gtk_box_append(GTK_BOX(parent), child);
  else if (GTK_IS_SCROLLED_WINDOW(parent))
    gtk_scrolled_window_set_child(GTK_SCROLLED_WINDOW(parent), child);
  else if (GTK_IS_FRAME(parent))
    gtk_frame_set_child(GTK_FRAME(parent), child);
  else if (GTK_IS_LIST_BOX(parent))
    gtk_list_box_append(GTK_LIST_BOX(parent), child);
  else if (GTK_IS_LIST_BOX_ROW(parent))
    gtk_list_box_row_set_child(GTK_LIST_BOX_ROW(parent), child);
  else if (GTK_IS_WINDOW(parent))
    gtk_window_set_child(GTK_WINDOW(parent), child);
  else
    g_warning("container_add: unsupported parent %s", G_OBJECT_TYPE_NAME(parent));
#else
  gtk_container_add(GTK_CONTAINER(parent), child);
#endif
}

static void toggle_set_active(GtkWidget *w, gboolean active) {
#if GTK_MAJOR_VERSION >= 4
  if (GTK_IS_CHECK_BUTTON(w))
    gtk_check_button_set_active(GTK_CHECK_BUTTON(w), active);
  else
    gtk_toggle_button_set_active(GTK_TOGGLE_BUTTON(w), active);
#else
  gtk_toggle_button_set_active(GTK_TOGGLE_BUTTON(w), active);
#endif
}

static void entry_set_text(GtkWidget *e, const char *text) {
#if GTK_MAJOR_VERSION >= 4
  gtk_editable_set_text(GTK_EDITABLE(e), text);
#else
  gtk_entry_set_text(GTK_ENTRY(e), text);
#endif
}

static void menu_button_set_icon(GtkMenuButton *button, const char *icon) {
#if GTK_MAJOR_VERSION >= 4
  gtk_menu_button_set_child(button, gtk_image_new_from_icon_name(icon));
#else
  gtk_button_set_image(GTK_BUTTON(button),
                       gtk_image_new_from_icon_name(icon, GTK_ICON_SIZE_MENU));
#endif
}

static GtkWidget *icon_button_new(const char *icon) {
#if GTK_MAJOR_VERSION >= 4
  return gtk_button_new_from_icon_name(icon);
#else
  return gtk_button_new_from_icon_name(icon, GTK_ICON_SIZE_BUTTON);
#endif
}

static void header_set_title_widget(GtkHeaderBar *hb, GtkWidget *w) {
#if GTK_MAJOR_VERSION >= 4
  gtk_header_bar_set_title_widget(hb, w);
#else
  gtk_header_bar_set_custom_title(hb, w);
#endif
}

static GtkWidget *menu_popover_from_model(GMenuModel *model) {
#if GTK_MAJOR_VERSION >= 4
  return gtk_popover_menu_new_from_model(model);
#else
  return gtk_popover_new_from_model(NULL, model);
#endif
}

static GtkWidget *box(GtkOrientation orientation, int spacing) {
  GtkWidget *b = gtk_box_new(orientation, spacing);
  gtk_widget_set_margin_start(b, 8);
  gtk_widget_set_margin_end(b, 8);
  gtk_widget_set_margin_top(b, 6);
  gtk_widget_set_margin_bottom(b, 6);
  return b;
}

static void add_row(GtkWidget *parent, GtkWidget *child) {
  container_add(parent, child);
}

static GtkWidget *section(const char *title, GtkWidget *content) {
  GtkWidget *frame = gtk_frame_new(NULL);
  add_class(frame, "card");
  GtkWidget *b = box(GTK_ORIENTATION_VERTICAL, 6);
  GtkWidget *label = gtk_label_new(title);
  gtk_label_set_xalign(GTK_LABEL(label), 0.0);
  add_class(label, "heading");
  add_row(b, label);
  add_row(b, content);
  container_add(frame, b);
  return frame;
}

static GtkWidget *button_row(void) {
  GtkWidget *b = box(GTK_ORIENTATION_HORIZONTAL, 12);
  GtkWidget *w;

  w = gtk_button_new_with_label("Default");
  add_row(b, w);

  w = gtk_button_new_with_label("Suggested");
  add_class(w, "suggested-action");
  add_row(b, w);

  w = gtk_button_new_with_label("Destructive");
  add_class(w, "destructive-action");
  add_row(b, w);

  w = gtk_button_new_with_label("Flat");
  add_class(w, "flat");
  add_row(b, w);

  w = gtk_button_new_with_label("Disabled");
  gtk_widget_set_sensitive(w, FALSE);
  add_row(b, w);

  w = gtk_button_new_with_label("Hovered");
  gtk_widget_set_state_flags(w, GTK_STATE_FLAG_PRELIGHT, FALSE);
  add_row(b, w);

  w = gtk_button_new_with_label("Pressed");
  gtk_widget_set_state_flags(w, GTK_STATE_FLAG_ACTIVE, FALSE);
  add_row(b, w);

  w = gtk_toggle_button_new_with_label("Toggle on");
  toggle_set_active(w, TRUE);
  add_row(b, w);

  w = gtk_toggle_button_new_with_label("Toggle off");
  add_row(b, w);

  w = gtk_toggle_button_new_with_label("Disabled checked");
  toggle_set_active(w, TRUE);
  gtk_widget_set_sensitive(w, FALSE);
  add_row(b, w);

  return b;
}

static GtkWidget *input_grid(void) {
  GtkWidget *grid = gtk_grid_new();
  gtk_grid_set_row_spacing(GTK_GRID(grid), 10);
  gtk_grid_set_column_spacing(GTK_GRID(grid), 14);
  gtk_widget_set_margin_start(grid, 8);
  gtk_widget_set_margin_end(grid, 8);
  gtk_widget_set_margin_top(grid, 6);
  gtk_widget_set_margin_bottom(grid, 6);

  GtkWidget *entry = gtk_entry_new();
  entry_set_text(entry, "Entry text");
  gtk_entry_set_placeholder_text(GTK_ENTRY(entry), "Placeholder");
  focus_entry = entry;
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Entry"), 0, 0, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), entry, 1, 0, 1, 1);

  GtkWidget *pw = gtk_entry_new();
  gtk_entry_set_visibility(GTK_ENTRY(pw), FALSE);
  entry_set_text(pw, "hunter2");
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Password"), 0, 1, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), pw, 1, 1, 1, 1);

  GtkWidget *spin = gtk_spin_button_new_with_range(0, 100, 1);
  gtk_spin_button_set_value(GTK_SPIN_BUTTON(spin), 42);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Spin"), 0, 2, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), spin, 1, 2, 1, 1);

  GtkWidget *scale = gtk_scale_new_with_range(GTK_ORIENTATION_HORIZONTAL, 0, 100, 1);
  gtk_range_set_value(GTK_RANGE(scale), 68);
  gtk_widget_set_hexpand(scale, TRUE);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Scale"), 0, 3, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), scale, 1, 3, 1, 1);

#if GTK_MAJOR_VERSION >= 4
  GtkWidget *dropdown = gtk_drop_down_new_from_strings(
      (const char *[]){"Light", "Dark", "High contrast", NULL});
  gtk_drop_down_set_selected(GTK_DROP_DOWN(dropdown), 1);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Dropdown"), 0, 4, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), dropdown, 1, 4, 1, 1);
#else
  GtkWidget *combo = gtk_combo_box_text_new();
  gtk_combo_box_text_append_text(GTK_COMBO_BOX_TEXT(combo), "Light");
  gtk_combo_box_text_append_text(GTK_COMBO_BOX_TEXT(combo), "Dark");
  gtk_combo_box_text_append_text(GTK_COMBO_BOX_TEXT(combo), "High contrast");
  gtk_combo_box_set_active(GTK_COMBO_BOX(combo), 1);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Dropdown"), 0, 4, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), combo, 1, 4, 1, 1);
#endif

  GtkWidget *text = gtk_text_view_new();
  gtk_text_view_set_wrap_mode(GTK_TEXT_VIEW(text), GTK_WRAP_WORD_CHAR);
  gtk_widget_set_size_request(text, -1, 42);
  GtkTextBuffer *text_buffer = gtk_text_view_get_buffer(GTK_TEXT_VIEW(text));
  gtk_text_buffer_set_text(text_buffer, "Selected text is rendered by the GTK text-selection node.", -1);
  GtkTextIter text_start, text_end;
  gtk_text_buffer_get_iter_at_offset(text_buffer, &text_start, 0);
  gtk_text_buffer_get_iter_at_offset(text_buffer, &text_end, 14);
  gtk_text_buffer_select_range(text_buffer, &text_end, &text_start);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Selection"), 0, 5, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), text, 1, 5, 1, 1);

  return grid;
}

static GtkWidget *state_grid(void) {
  GtkWidget *grid = gtk_grid_new();
  gtk_grid_set_row_spacing(GTK_GRID(grid), 10);
  gtk_grid_set_column_spacing(GTK_GRID(grid), 14);
  gtk_widget_set_margin_start(grid, 8);
  gtk_widget_set_margin_end(grid, 8);
  gtk_widget_set_margin_top(grid, 6);
  gtk_widget_set_margin_bottom(grid, 6);

  GtkWidget *progress = gtk_progress_bar_new();
  gtk_progress_bar_set_fraction(GTK_PROGRESS_BAR(progress), 0.62);
  gtk_progress_bar_set_show_text(GTK_PROGRESS_BAR(progress), TRUE);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Progress"), 0, 0, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), progress, 1, 0, 1, 1);

  GtkWidget *level = gtk_level_bar_new();
  gtk_level_bar_set_value(GTK_LEVEL_BAR(level), 0.7);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Level"), 0, 1, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), level, 1, 1, 1, 1);

  GtkWidget *check = gtk_check_button_new_with_label("Checked");
  toggle_set_active(check, TRUE);
  gtk_grid_attach(GTK_GRID(grid), check, 0, 2, 1, 1);

  GtkWidget *check_off = gtk_check_button_new_with_label("Unchecked");
  gtk_grid_attach(GTK_GRID(grid), check_off, 1, 2, 1, 1);

#if GTK_MAJOR_VERSION >= 4
  GtkWidget *radio_a = gtk_check_button_new_with_label("Radio A");
  GtkWidget *radio_b = gtk_check_button_new_with_label("Radio B");
  gtk_check_button_set_group(GTK_CHECK_BUTTON(radio_b), GTK_CHECK_BUTTON(radio_a));
#else
  GtkWidget *radio_a = gtk_radio_button_new_with_label(NULL, "Radio A");
  GtkWidget *radio_b = gtk_radio_button_new_with_label_from_widget(GTK_RADIO_BUTTON(radio_a), "Radio B");
#endif
  toggle_set_active(radio_a, TRUE);
  gtk_grid_attach(GTK_GRID(grid), radio_a, 0, 3, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), radio_b, 1, 3, 1, 1);

  GtkWidget *sw_on = gtk_switch_new();
  gtk_switch_set_active(GTK_SWITCH(sw_on), TRUE);
  gtk_widget_set_halign(sw_on, GTK_ALIGN_START);
  gtk_grid_attach(GTK_GRID(grid), gtk_label_new("Switch"), 0, 4, 1, 1);
  gtk_grid_attach(GTK_GRID(grid), sw_on, 1, 4, 1, 1);

  return grid;
}

static GtkWidget *notebook(void) {
  GtkWidget *nb = gtk_notebook_new();

  GtkWidget *list = gtk_list_box_new();
  for (int i = 0; i < 4; i++) {
    GtkWidget *row = gtk_list_box_row_new();
    GtkWidget *label = gtk_label_new(i == 1 ? "Selected row" : "List row");
    gtk_label_set_xalign(GTK_LABEL(label), 0.0);
    gtk_widget_set_margin_start(label, 12);
    gtk_widget_set_margin_top(label, 8);
    gtk_widget_set_margin_bottom(label, 8);
    container_add(row, label);
    container_add(list, row);
  }
  gtk_list_box_select_row(GTK_LIST_BOX(list),
                          gtk_list_box_get_row_at_index(GTK_LIST_BOX(list), 1));
  gtk_notebook_append_page(GTK_NOTEBOOK(nb), list, gtk_label_new("List"));

  GtkWidget *l1 = gtk_label_new("Text page content\nSelection and caret live here.");
  gtk_notebook_append_page(GTK_NOTEBOOK(nb), l1, gtk_label_new("Page One"));

  GtkWidget *view = gtk_text_view_new();
  GtkTextBuffer *buf = gtk_text_view_get_buffer(GTK_TEXT_VIEW(view));
  gtk_text_buffer_set_text(buf,
                           "GtkTextView\n\nhl_color is used for selection.\nThe theme's ink colour is\nused for the caret and\nfor selected text.",
                           -1);
  GtkTextIter selection_start, selection_end;
  gtk_text_buffer_get_iter_at_offset(buf, &selection_start, 0);
  gtk_text_buffer_get_iter_at_offset(buf, &selection_end, 11);
  gtk_text_buffer_select_range(buf, &selection_end, &selection_start);
  gtk_notebook_append_page(GTK_NOTEBOOK(nb), view, gtk_label_new("Text"));

  gtk_notebook_set_current_page(GTK_NOTEBOOK(nb), 0);
  return nb;
}

static GtkWidget *sidebar(void) {
  GtkWidget *side = box(GTK_ORIENTATION_VERTICAL, 8);
  GtkWidget *search = gtk_search_entry_new();
  add_row(side, search);

  GtkWidget *list = gtk_list_box_new();
  const char *items[] = {"Overview", "Appearance", "Typography", "Windows", "Advanced"};
  for (int i = 0; i < 5; i++) {
    GtkWidget *row = gtk_list_box_row_new();
    GtkWidget *label = gtk_label_new(items[i]);
    gtk_label_set_xalign(GTK_LABEL(label), 0.0);
    gtk_widget_set_margin_start(label, 12);
    gtk_widget_set_margin_top(label, 9);
    gtk_widget_set_margin_bottom(label, 9);
    container_add(row, label);
    container_add(list, row);
  }
  GtkListBoxRow *first = gtk_list_box_get_row_at_index(GTK_LIST_BOX(list), 0);
  if (first)
    gtk_list_box_select_row(GTK_LIST_BOX(list), first);
  gtk_widget_set_vexpand(list, TRUE);
  add_row(side, list);
  return side;
}

static GtkWidget *menu_button(void) {
  GtkWidget *button = gtk_menu_button_new();
  menu_target = button;
  menu_button_set_icon(GTK_MENU_BUTTON(button), "open-menu-symbolic");

  GMenu *menu = g_menu_new();
  GMenu *section = g_menu_new();
  g_menu_append(section, "New Window", "app.new");
  g_menu_append(section, "Preferences", "app.prefs");
  g_menu_append_section(menu, NULL, G_MENU_MODEL(section));
  GMenu *section2 = g_menu_new();
  g_menu_append(section2, "About", "app.about");
  g_menu_append_section(menu, NULL, G_MENU_MODEL(section2));

  GtkWidget *popover = menu_popover_from_model(G_MENU_MODEL(menu));
  gtk_menu_button_set_popover(GTK_MENU_BUTTON(button), popover);
  return button;
}

static GtkWidget *info_bar(void) {
  GtkWidget *bar = gtk_info_bar_new();
  gtk_info_bar_set_message_type(GTK_INFO_BAR(bar), GTK_MESSAGE_WARNING);
  GtkWidget *label = gtk_label_new("A native warning infobar uses a tinted semantic surface.");
  gtk_label_set_xalign(GTK_LABEL(label), 0.0);
#if GTK_MAJOR_VERSION >= 4
  gtk_info_bar_add_child(GTK_INFO_BAR(bar), label);
#else
  container_add(gtk_info_bar_get_content_area(GTK_INFO_BAR(bar)), label);
#endif
  gtk_info_bar_add_button(GTK_INFO_BAR(bar), "Dismiss", GTK_RESPONSE_CLOSE);
  return bar;
}

static gboolean report_tooltip_position(gpointer data) {
  GtkWidget *window = GTK_WIDGET(data);
  double x = 0, y = 0;
#if GTK_MAJOR_VERSION >= 4
  graphene_point_t origin = GRAPHENE_POINT_INIT(
      gtk_widget_get_width(tooltip_target) / 2.0,
      gtk_widget_get_height(tooltip_target) / 2.0);
  graphene_point_t translated;
  if (gtk_widget_compute_point(tooltip_target, window, &origin, &translated)) {
    x = translated.x;
    y = translated.y;
  }
#else
  int tx = 0, ty = 0;
  gtk_widget_translate_coordinates(tooltip_target, window,
      gtk_widget_get_allocated_width(tooltip_target) / 2,
      gtk_widget_get_allocated_height(tooltip_target) / 2, &tx, &ty);
  x = tx;
  y = ty;
#endif
  g_print("TOOLTIP_AT=%.0f,%.0f\n", x, y);
  fflush(stdout);
  return G_SOURCE_REMOVE;
}

static gboolean activate_menu(gpointer data) {
  gtk_widget_activate(GTK_WIDGET(data));
  return G_SOURCE_REMOVE;
}

static void activate(GtkApplication *app, gpointer data) {
  (void)data;
  const char *scenario = g_getenv("SHARABHA_VISUAL_SCENARIO");
  if (g_strcmp0(scenario, "dialog") == 0) {
    GtkWidget *dialog = gtk_message_dialog_new(
        NULL, GTK_DIALOG_DESTROY_WITH_PARENT, GTK_MESSAGE_INFO,
        GTK_BUTTONS_OK, "A native GTK message dialog surface.");
    gtk_window_set_application(GTK_WINDOW(dialog), app);
    gtk_window_set_title(GTK_WINDOW(dialog), "Dialog visual sample");
    gtk_window_set_default_size(GTK_WINDOW(dialog), 520, 220);
#if GTK_MAJOR_VERSION >= 4
    gtk_window_present(GTK_WINDOW(dialog));
#else
    gtk_widget_show_all(dialog);
#endif
    return;
  }

  GtkWidget *win = gtk_application_window_new(app);
  gtk_window_set_title(GTK_WINDOW(win), "Sharabha visual reference");
  gtk_window_set_default_size(GTK_WINDOW(win), 1440, 900);

  GtkWidget *header = gtk_header_bar_new();
  GtkWidget *title = gtk_label_new("Sharabha — visual reference");
  add_class(title, "title");
  header_set_title_widget(GTK_HEADER_BAR(header), title);

  GtkWidget *hb_start = box(GTK_ORIENTATION_HORIZONTAL, 6);
  GtkWidget *icon_button = icon_button_new("go-previous-symbolic");
  add_class(icon_button, "flat");
  add_row(hb_start, icon_button);
  add_row(hb_start, menu_button());
  gtk_header_bar_pack_start(GTK_HEADER_BAR(header), hb_start);

  GtkWidget *hb_end = box(GTK_ORIENTATION_HORIZONTAL, 6);
  GtkWidget *cancel = gtk_button_new_with_label("Cancel");
  add_row(hb_end, cancel);
  GtkWidget *apply = gtk_button_new_with_label("Apply");
  add_class(apply, "suggested-action");
  add_row(hb_end, apply);
  gtk_header_bar_pack_end(GTK_HEADER_BAR(header), hb_end);

  gtk_window_set_titlebar(GTK_WINDOW(win), header);

  GtkWidget *root = box(GTK_ORIENTATION_HORIZONTAL, 0);

  GtkWidget *side = sidebar();
  gtk_widget_set_size_request(side, 260, -1);
  add_row(root, side);

  GtkWidget *sep = gtk_separator_new(GTK_ORIENTATION_VERTICAL);
  add_row(root, sep);

  GtkWidget *content = box(GTK_ORIENTATION_VERTICAL, 10);
  gtk_widget_set_hexpand(content, TRUE);

  GtkWidget *stack = gtk_stack_new();
  GtkWidget *switcher = gtk_stack_switcher_new();
  gtk_stack_switcher_set_stack(GTK_STACK_SWITCHER(switcher), GTK_STACK(stack));
  add_row(content, switcher);

  GtkWidget *page = box(GTK_ORIENTATION_VERTICAL, 10);
  add_row(page, section("Buttons", button_row()));
  GtkWidget *inputs = input_grid();
  tooltip_target = focus_entry;
  gtk_widget_set_tooltip_text(focus_entry,
      "Native tooltip surface — no web tooltip behavior implied.");
  add_row(page, section("Inputs", inputs));
  add_row(page, section("State", state_grid()));
  add_row(page, section("Alert / infobar", info_bar()));

  gtk_stack_add_titled(GTK_STACK(stack), page, "controls", "Controls");
  gtk_stack_add_titled(GTK_STACK(stack), gtk_label_new("Second page"),
                       "second", "Second");

  gtk_widget_set_vexpand(stack, TRUE);
  add_row(content, stack);

  GtkWidget *nb = notebook();
  gtk_widget_set_size_request(nb, -1, 260);
  add_row(content, nb);

  add_row(root, content);
  container_add(win, root);

#if GTK_MAJOR_VERSION >= 4
  gtk_window_present(GTK_WINDOW(win));
#else
  gtk_widget_show_all(win);
#endif
  GtkSettings *settings = gtk_settings_get_default();
  if (settings)
    g_object_set(settings, "gtk-cursor-blink", FALSE, NULL);
  gtk_window_set_focus(GTK_WINDOW(win), focus_entry);
  g_timeout_add(500, report_tooltip_position, win);
  if (g_strcmp0(scenario, "menu") == 0)
    g_timeout_add(500, activate_menu, menu_target);
}

int main(int argc, char **argv) {
  GtkApplication *app = gtk_application_new("org.sharabha.visualtest",
                                            G_APPLICATION_DEFAULT_FLAGS);
  const char *action_names[] = {"new", "prefs", "about"};
  for (gsize i = 0; i < G_N_ELEMENTS(action_names); i++) {
    GSimpleAction *action = g_simple_action_new(action_names[i], NULL);
    g_signal_connect(action, "activate", G_CALLBACK(noop_action), NULL);
    g_action_map_add_action(G_ACTION_MAP(app), G_ACTION(action));
    g_object_unref(action);
  }
  g_signal_connect(app, "activate", G_CALLBACK(activate), NULL);
  int status = g_application_run(G_APPLICATION(app), argc, argv);
  g_object_unref(app);
  return status;
}
