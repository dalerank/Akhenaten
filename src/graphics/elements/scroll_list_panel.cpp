#include "scroll_list_panel.h"

#include "core/string.h"
#include "core/log.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/ui_imgui.h"
#include "core/vfs/vfs.h"
#include "panel.h"
#include <cstring>
#include <cstdlib>
#include <functional>

#include <algorithm>
#include <cassert>

void scrollable_list::select(const char* button_text) {
    return select_entry(get_entry_idx(button_text));
}
void scrollable_list::select_by_button_id(int button_id) {
    return select_entry(button_id - 1 + scrollbar.scroll_position);
}
void scrollable_list::select_entry(int entry_idx) {
    selected_entry_idx = entry_idx;
}
void scrollable_list::unselect() {
    selected_entry_idx = -1;
}
void scrollable_list::unfocus() {
    focus_button_id = 0;
}
int scrollable_list::get_focused_button_id() {
    return focus_button_id;
}
int scrollable_list::get_selected_button_id() {
    return selected_entry_idx + 1 + scrollbar.scroll_position;
}
int scrollable_list::get_focused_entry_idx() {
    return focus_button_id - 1 + scrollbar.scroll_position;
}
int scrollable_list::get_selected_entry_idx() {
    return selected_entry_idx;
}
int scrollable_list::items_count() {
    return _items_count;
}
const xstring scrollable_list::get_entry_text_by_idx(int index, int filename_syntax) {
    if (index < 0 || index > _items_count - 1) {
        return "";
    }

    if (ui_params.use_file_finder) {
        switch (filename_syntax) {
        case FILE_FULL_PATH: {
                xstring result;
                result.printf( "%s%s", ui_params.files_dir.c_str(), file_finder->files[index]);
                return result;
            }

        case FILE_WITH_EXT:
            return file_finder->files[index];

        case FILE_NO_EXT: {
                if (ui_params.file_ext == "folders") {
                    return file_finder->files[index];
                }
                vfs::path result( file_finder->files[index] );
                result.remove_extension();
                return result.c_str();
            }

        default:
            assert(false);
            return "";
        }
    } else {
        return manual_entry_list[index].text;
    }
}

bstring256 scrollable_list::get_entry_draw_text(int index) {
    if (index < 0 || index >= _items_count) {
        return {};
    }
    if (ui_params.use_file_finder) {
        vfs::path no_ext(file_finder->files[index]);
        no_ext.remove_extension();
        return no_ext.c_str();
    }
    return manual_entry_list[index].text.c_str();
}

const xstring scrollable_list::get_selected_entry_text(int filename_syntax) {
    return get_entry_text_by_idx(get_selected_entry_idx(), filename_syntax);
}

int scrollable_list::get_entry_idx(pcstr button_text) {
    if (!button_text || !*button_text) {
        return -1;
    }
    for (int i = 0; i < _items_count; ++i) {
        const xstring txt = get_entry_text_by_idx(i, FILE_NO_EXT);
        if (string_compare_case_insensitive(txt.c_str(), button_text) == 0) {
            return i;
        }
    }
    return -1;
}

bool scrollable_list::has_entry(const char* button_text) {
    return (get_entry_idx(button_text) > -1);
}

void scrollable_list::set_file_finder_usage(bool use) {
    ui_params.use_file_finder = use;
    refresh_file_finder();
}

void scrollable_list::clear_entry_list() {
    if (ui_params.use_file_finder) {
        return;
    }
    _items_count = 0;
    unfocus();
    unselect();
    refresh_scrollbar();
    manual_entry_list.clear();
}

void scrollable_list::add_entry(xstring entry_text, uintptr_t user_data) {
    if (manual_entry_list.full()) {
        return;
    }
    manual_entry_list.push_back({ entry_text, user_data });
    _items_count++;
    refresh_scrollbar();
}

void scrollable_list::change_file_path(xstring dir, xstring ext) {
    ui_params.files_dir = dir;
    ui_params.file_ext = ext;
    refresh_file_finder();
}

void scrollable_list::append_files_with_extension(xstring dir, xstring extension) {
    file_finder = vfs::dir_append_files_with_extension(dir.c_str(), extension.c_str());
    _items_count = file_finder->num_files;
    refresh_scrollbar();
}

static int filename_startswith_ci(pcstr name, pcstr prefix) {
    if (!name || !prefix) {
        return 0;
    }
    while (*prefix) {
        char a = *name;
        char b = *prefix;
        if (a >= 'A' && a <= 'Z') {
            a = (char)(a - 'A' + 'a');
        }
        if (b >= 'A' && b <= 'Z') {
            b = (char)(b - 'A' + 'a');
        }
        if (!a || a != b) {
            return 0;
        }
        ++name;
        ++prefix;
    }
    return 1;
}

static int compare_prefix_then_lower(const void *va, const void *vb, pcstr prefix) {
    const char *a = *(const char *const *)va;
    const char *b = *(const char *const *)vb;
    const int pa = filename_startswith_ci(a, prefix);
    const int pb = filename_startswith_ci(b, prefix);
    if (pa != pb) {
        return pb - pa;
    }
    return string_compare_case_insensitive(a, b);
}

// qsort comparator needs static prefix for call duration.
static pcstr g_prioritize_prefix = nullptr;
static int compare_prioritize_prefix(const void *va, const void *vb) {
    return compare_prefix_then_lower(va, vb, g_prioritize_prefix ? g_prioritize_prefix : "");
}

void scrollable_list::prioritize_files_prefix(pcstr prefix) {
    if (!file_finder || !prefix || !*prefix || file_finder->num_files <= 1) {
        return;
    }
    dir_listing *listing = const_cast<dir_listing *>(file_finder);
    g_prioritize_prefix = prefix;
    qsort(listing->files, listing->num_files, sizeof(char *), compare_prioritize_prefix);
    g_prioritize_prefix = nullptr;
    refresh_scrollbar();
}

void scrollable_list::refresh_file_finder() {
    if (!ui_params.use_file_finder) {
        return;
    }

    unfocus();
    if (ui_params.file_ext == "folders") {
        file_finder = vfs::dir_find_all_subdirectories(ui_params.files_dir.c_str());
    } else {
        file_finder = vfs::dir_find_files_with_extension(ui_params.files_dir.c_str(), ui_params.file_ext);
    }
    _items_count = file_finder->num_files;
    refresh_scrollbar();
}

void scrollable_list::refresh_scrollbar() {
    scrollbar.init(0, _items_count - ui_params.view_items);
}

void scrollable_list::clamp_scrollbar_position() {
    if (_items_count <= 0) {
        scrollbar.scroll_position = 0;
        return;
    }

    while (scrollbar.scroll_position + ui_params.view_items >= _items_count) {
        --scrollbar.scroll_position;
    }

    if (scrollbar.scroll_position < 0)
        scrollbar.scroll_position = 0;
}

void scrollable_list::set_view_items(int view_items) {
    const int clamped_view_items = std::max(1, std::min(view_items, MAX_BUTTONS_IN_SCROLLABLE_LIST));
    if ((int)ui_params.view_items == clamped_view_items) {
        return;
    }

    ui_params.view_items = (uint8_t)clamped_view_items;
    refresh_scrollbar();
    clamp_scrollbar_position();
    if (focus_button_id > clamped_view_items) {
        unfocus();
    }
}

void scrollable_list::scroll_by(int lines) {
    scrollbar.scroll_position
      = std::clamp(scrollbar.scroll_position + lines, 0, std::max(0, scrollbar.max_scroll_position));
}

void scrollable_list::scroll_to_entry(int entry_idx) {
    if (entry_idx < 0 || entry_idx >= _items_count) {
        return;
    }
    if (entry_idx < scrollbar.scroll_position) {
        scrollbar.scroll_position = entry_idx;
    }
    const int last_visible = scrollbar.scroll_position + (int)ui_params.view_items - 1;
    if (entry_idx > last_visible) {
        scrollbar.scroll_position = entry_idx - (int)ui_params.view_items + 1;
    }
    clamp_scrollbar_position();
}

static void on_scroll(void) {
}

scrollable_list::entry_data scrollable_list::entry_at(int global_row) {
    if (ui_params.use_file_finder) {
        return {(file_finder && file_finder->files) ? get_entry_text_by_idx(global_row, FILE_NO_EXT) : xstring(), 0};
    }
    return global_row < (int)manual_entry_list.size() ? manual_entry_list[global_row] : entry_data{};
}

void scrollable_list::on_row_click(int row, bool left, bool double_click) {
    const int global_row = row + scrollbar.scroll_position;
    if (global_row >= _items_count) {
        if (!left) {
            return;
        }
        unselect();
        if (left_click_callback) {
            left_click_callback(-1, -1);
        }
        if (left_click_ex_callback) {
            left_click_ex_callback(nullptr);
        }
        return;
    }

    entry_data click_item = entry_at(global_row);
    if (!left) {
        if (right_click_ex_callback) {
            right_click_ex_callback(&click_item);
        } else if (right_click_callback) {
            right_click_callback(row, row);
        }
        return;
    }

    select_by_button_id(row + 1);
    if (left_click_callback) {
        left_click_callback(row, row);
    }
    if (left_click_ex_callback) {
        left_click_ex_callback(&click_item);
    }
    if (double_click) {
        if (double_click_callback) {
            double_click_callback(row, row);
        }
        if (double_click_ex_callback) {
            double_click_ex_callback(&click_item);
        }
    }
}

void scrollable_list::draw() {
    if (ui_params.draw_paneling) {
        ui::panel(vec2i{0, 0}, { ui_params.blocks_x, ui_params.blocks_y }, UiFlags_PanelInner);
    }

    const int last_focused = focus_button_id;
    focus_button_id = 0;
    int clicked_row = -1;
    bool clicked_left = false;
    bstring256 text;
    for (int i = 0; i < ui_params.view_items; ++i) {
        e_font font = ui_params.font_asleep;
        const int current_index = i + scrollbar.scroll_position;

        int button_pos_x = ui_params.buttons_margin_x;
        int button_pos_y = ui_params.buttons_size_y * i + ui_params.buttons_margin_y;
        const ui::button_state row
          = ui::invisible_button({button_pos_x, button_pos_y}, {ui_params.buttons_size_x, ui_params.buttons_size_y});
        if (row.hovered) {
            focus_button_id = i + 1;
        }
        if (row.clicked || row.rclicked) {
            clicked_row = i;
            clicked_left = row.clicked;
        }

        const bool is_selected = (selected_entry_idx == current_index);
        const bool is_focused = row.hovered;
        if (is_selected) {
            font = ui_params.font_selected;
        } else if (is_focused) {
            font = ui_params.font_focus;
        }

        int text_pos_x = button_pos_x + ui_params.text_padding_x;
        int text_pos_y = button_pos_y + ui_params.text_padding_y;

        text = get_entry_draw_text(current_index);

        if (custom_text_render) {
            if (current_index < manual_entry_list.size()) {
                custom_text_render(current_index, (is_selected ? 1 : 0) + (is_focused ? 2 : 0), manual_entry_list[current_index], { text_pos_x, text_pos_y }, font);
            }
        } else {
            if (ui_params.text_max_width != -1) {
                text_ellipsize(text, font, ui_params.text_max_width);
            }
            ui::label(text.c_str(), vec2i{ text_pos_x, text_pos_y }, font, UiFlags_None, 0);
        }
    }

    scrollbar.pos.x = DEFAULT_BLOCK_SIZE * ui_params.blocks_x + scrollbar.scrollbar_offset.x + ui_params.scrollbar_margin_x;
    scrollbar.pos.y = ui_params.scrollbar_margin_top;
    scrollbar.height = DEFAULT_BLOCK_SIZE * ui_params.blocks_y - ui_params.scrollbar_margin_top - ui_params.scrollbar_margin_bottom;

    const vec2i list_offset = ui::current_offset();
    const vec2i list_size{scrollbar.pos.x + scrollbar_button_size().x, scrollbar.pos.y + scrollbar.height};
    ui::scrollbar_input(scrollbar, list_offset, ::rect{list_offset, list_offset + list_size});
    scrollbar_draw(ui::current_offset(), &scrollbar);

    if (last_focused != focus_button_id && focus_change_callback) {
        const int focus_row = focus_button_id - 1;
        const bool valid = focus_row >= 0 && focus_row + scrollbar.scroll_position < _items_count;
        focus_change_callback(valid ? focus_row : -1, valid ? focus_row : -1);
    }
    if (clicked_row >= 0) {
        on_row_click(clicked_row, clicked_left, clicked_left && ui::imgui_double_clicked());
    }
}

scrollable_list::scrollable_list(onclick_callback lmb,
                                 onclick_callback rmb,
                                 onclick_callback dmb,
                                 onclick_callback fcc,
                                 scrollable_list_ui_params params) {
    // gather the UI params
    ui_params = params;
    ui_params.view_items = (uint8_t)std::max(1, std::min((int)ui_params.view_items, MAX_BUTTONS_IN_SCROLLABLE_LIST));
    if (ui_params.buttons_size_x == -1) {
        ui_params.buttons_size_x = ui_params.blocks_x * DEFAULT_BLOCK_SIZE - ui_params.buttons_margin_x - 2;
    }

    if (ui_params.text_max_width == -1) {
        ui_params.text_max_width = ui_params.buttons_size_x - ui_params.text_padding_x;
    }

    // init dynamic button list
    _items_count = 0;
    left_click_callback = lmb;
    right_click_callback = rmb;
    double_click_callback = dmb;
    focus_change_callback = fcc;

    // init scrollbar
    scrollbar.thin = ui_params.thin_scrollbar;
    scrollbar.always_visible = ui_params.draw_scrollbar_always;
    scrollbar.dot_padding = ui_params.scrollbar_dot_padding;
    scrollbar.on_scroll_callback = on_scroll;
    scrollbar.init(0, _items_count - ui_params.view_items);

    change_file_path(ui_params.files_dir, ui_params.file_ext);
}

scrollable_list::~scrollable_list() {
}
