#pragma once

#include <cstdint>
#include <memory>
#include <functional>

#include "core/custom_span.hpp"
#include "core/archive.h"
#include "core/variant.h"
#include "core/cstring.h"
#include "core/flat_map.h"
#include "core/xfunction.h"

#include "input/hotkey.h"
#include "graphics/elements/scroll_list_panel.h"
#include "graphics/elements/ui_scope_property.h"
#include "graphics/elements/generic_button.h"
#include "graphics/elements/image_button.h"
#include "graphics/elements/arrow_button.h"
#include "core/system_time.h"
#include "core/svector.h"
#include "graphics/elements/scrollbar.h"
#include "graphics/elements/rich_text.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/button.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/menu.h"
#include "graphics/image_groups.h"
#include "graphics/img_flags.h"
#include "graphics/font.h"
#include "core/hvector.h"
#include "graphics/screen.h"
#include "graphics/image.h"
#include "graphics/text.h"
#include "widget/input_box.h"
#include "game/game_environment.h"

struct mouse;
struct tooltip_context;

enum UiFlags_ {
    UiFlags_None = 0,
    UiFlags_Darkened = 1 << 1,
    UiFlags_Grayscale = 1 << 2,
    UiFlags_PanelInner = 1 << 3,
    UiFlags_LabelMultiline = 1 << 4,
    UiFlags_AlignYCentered = 1 << 5,
    UiFlags_NoBody = 1 << 6,
    UiFlags_Rich = 1 << 7,
    UiFlags_Selected = 1 << 8,
    UiFlags_AlignCentered = 1 << 9,
    UiFlags_NoScroll = 1 << 10,
    UiFlags_AlignLeft = 1 << 11,
    UiFlags_AlignXCentered = 1 << 12,
    UiFlags_Readonly = 1 << 13,
    UiFlags_NoBorder = 1 << 14,
    UiFlags_Outline = 1 << 15,
    UiFlags_SplitText = 1 << 16,
    UiFlags_PanelSmall = 1 << 17,
    UiFlags_PanelOuter = 1 << 18,
    UiFlags_ThinBorder = 1 << 19,
    UiFlags_Composite = 1 << 20,
    UiFlags_AllowRepeat = 1 << 21,
    UiFlags_Mirrored = 1 << 22,
};
using UiFlags = int;

struct input_box;

namespace ui {

    struct einput;
    struct eimg_queue;

    namespace opt {
        struct Pos {
            vec2i value;
        };
        struct Size {
            vec2i value;
        };
        struct ImageId {
            int value;
        };
        struct Mask {
            color value;
        };
        struct Scale {
            float value;
        };
        struct Font {
            e_font value;
        };
        struct TextColor {
            color value;
        };
        struct Flags {
            UiFlags value;
        };
        struct ImgFlagsTag {
            ImgFlags value;
            ImgFlagsTag(ImgFlag_ v) : value((ImgFlags)v) {}
        };
        struct Caption {
            pcstr value;
        };
        struct BoxWidth {
            int value;
        };
        struct Year {
            int value;
        };
        struct RichTextPtr {
            rich_text_t* value;
        };
        struct SdlTexture {
            void* value;
        };
    } // namespace opt

    struct cmd_t {
        enum e_type : uint8_t {
            none = 0,
            image,
            image_isometric,
            fill_rect,
            draw_rect,
            h_line,
            v_line,
            panel_outer,
            panel_inner,
            text,
            text_centered,
            text_multiline,
            text_multiline_centered,
            text_colored,
            text_rich,
            clip_set,
            clip_reset,
            rich_draw,
            rich_scrollbar,
            button_border,
            small_panel,
            shade_rect,
            large_label,
            cursor_insert,
            cursor_block,
            cursor_capture,
            cursor_consume,
            saved_texture,
            texture_icon,
            lang_text_year,
            background,
            panel_unbordered,
            panel_outer_exact,
            video,
            line,
            pixel,
        };

        e_type type = none;
        vec2i pos;
        vec2i size;
        int image_id = 0;
        int year = 0;
        color mask = COLOR_MASK_NONE;
        float scale = 1.f;
        e_font font = FONT_INVALID;
        color clr = 0;
        UiFlags flags = UiFlags_None;
        ImgFlags img_flags = ImgFlag_None;
        cstring str{frameAlloc()};
        int box_width = 0;
        rich_text_t* rt = nullptr;
        void* sdl_texture = nullptr;
        rich_text_t::margin_t margin;

        cmd_t() = default;
        explicit cmd_t(e_type t) : type(t) {}

        template <typename... Args>
        cmd_t(e_type t, const Args&... args) : type(t) {
            set_props(args...);
        }

        template <typename... Args>
        void set_props(const Args&... args) {
            (set_one(args), ...);
        }

    private:
        void set_one(const ui::opt::Pos& x) { pos = x.value; }
        void set_one(const ui::opt::Size& x) { size = x.value; }
        void set_one(const ui::opt::ImageId& x) { image_id = x.value; }
        void set_one(const ui::opt::Mask& x) { mask = x.value; }
        void set_one(const ui::opt::Scale& x) { scale = x.value; }
        void set_one(const ui::opt::Font& x) { font = x.value; }
        void set_one(const ui::opt::TextColor& x) { clr = x.value; }
        void set_one(const ui::opt::Flags& x) { flags = x.value; }
        void set_one(const ui::opt::ImgFlagsTag& x) { img_flags = x.value; }
        void set_one(const ui::opt::Caption& x) { str = x.value; }
        void set_one(const ui::opt::BoxWidth& x) { box_width = x.value; }
        void set_one(const ui::opt::Year& x) { year = x.value; }
        void set_one(const ui::opt::RichTextPtr& x) { rt = x.value; }
        void set_one(const ui::opt::SdlTexture& x) { sdl_texture = x.value; }
    };

    struct img_button_offsets {
        int data[4] = {0, 1, 2, 3};
    };

    using button_onclick_cb = xfunction<void(int, int)>;
    using button_onclick_simple_cb = xfunction<void()>;

    const tooltip_context& get_tooltip();
    void set_tooltip(const xstring& text);
    void begin_frame();
    void end_frame();

    void push_cmd(cmd_t&& cmd);
    size_t command_mark();
    void move_commands_below(size_t from, size_t below);

    template <typename... Args>
    void push(cmd_t::e_type t, const Args&... args) {
        push_cmd(cmd_t(t, args...));
    }

    void flush_commands();
    void reset_ui_command_queue();
    void begin_widget(vec2i offset, bool relative = false);
    void end_widget();
    bool handle_mouse(const mouse* m);
    void clear_active_elements();
    void stop_active_input();
    void set_active_text_input(einput* w);

    int label(int group, int number, vec2i pos, e_font font = FONT_NORMAL_BLACK_ON_LIGHT, UiFlags flags = UiFlags_None,
      int box_width = 0);
    int label(pcstr, vec2i pos, e_font font = FONT_NORMAL_BLACK_ON_LIGHT, UiFlags flags = UiFlags_None,
      int box_width = 0);

    template <typename... Args>
    inline int label(vec2i offset, e_font font, int box_width, UiFlags flags, pcstr fmt, const Args&... args) {
        bstring1024 s;
        s.printf(fmt, args...);
        return label(s.c_str(), offset, font, flags, box_width);
    }

    int label_amount(int group, int number, int amount, vec2i pos, e_font font = FONT_NORMAL_BLACK_ON_LIGHT,
      pcstr postfix = "");
    int label_percent(int amount, vec2i pos, e_font font = FONT_NORMAL_BLACK_ON_LIGHT);
    int label_number(int value, char prefix, pcstr postfix, vec2i pos, e_font font = FONT_NORMAL_BLACK_ON_LIGHT);
    void label_number_centered(int value, char prefix, pcstr postfix, vec2i pos, int box_width,
      e_font font = FONT_NORMAL_BLACK_ON_LIGHT);
    int text(pcstr str, vec2i pos, e_font font, color clr = 0);
    int label_year(int year, vec2i pos, e_font font = FONT_NORMAL_BLACK_ON_LIGHT);
    int label_colored(textid tx, vec2i pos, e_font font, color color, int box_width = 0);
    int label_colored(pcstr tx, vec2i pos, e_font font, color color, int box_width = 0);
    const image_t* eimage(int imgid, vec2i pos);
    const image_t* eimage(int imgid, vec2i pos, UiFlags flags);
    const image_t* eimage(image_desc img, vec2i pos);
    void panel(vec2i pos, vec2i size, UiFlags flags);
    void button_border(vec2i pos, vec2i size, bool focused = false);
    void line(bool hline, vec2i npos, int size, color c);
    void border(vec2i pos, vec2i size, int type, color c, UiFlags flags);
    void rect(vec2i pos, vec2i size, int fill, int color, UiFlags flags);
    void icon(vec2i pos, e_resource img, UiFlags flags = UiFlags_None);
    int button_hover(const mouse* m);

    inline fonts_vec fonts_def() {
        return {FONT_NORMAL_BLACK_ON_LIGHT, FONT_INVALID};
    }
    generic_button& button(pcstr label, vec2i pos, vec2i size, fonts_vec fonts = fonts_def(),
      UiFlags flags = UiFlags_None, button_onclick_cb cb = {});
    generic_button& link(pcstr label, vec2i pos, vec2i size, e_font font = FONT_NORMAL_WHITE_ON_DARK,
      UiFlags flags = UiFlags_None, button_onclick_cb cb = {});
    generic_button& large_button(pcstr label, vec2i pos, vec2i size, e_font font = FONT_NORMAL_BLACK_ON_LIGHT, UiFlags flags = UiFlags_None);
    generic_button& button(uint32_t id);
    struct button_state {
        bool hovered = false;
        bool clicked = false;
        bool rclicked = false;
    };
    button_state invisible_button(vec2i pos, vec2i size);
    button_state border_button(vec2i pos, vec2i size);
    void image_buttons(image_button* buttons, int count, vec2i pos = {0, 0});
    void arrow_buttons(arrow_button* buttons, int count, vec2i pos = {0, 0});
    void register_input_box(::input_box* box);
    pcstr button_tooltip(uint32_t id);
    image_button& img_button(image_desc desc, vec2i pos, vec2i size, const img_button_offsets offsets = {},
      UiFlags flags = UiFlags_None);
    image_button& imgok_button(vec2i pos, button_onclick_cb cb);
    image_button& imgcancel_button(vec2i pos, button_onclick_cb cb);
    arrow_button& arw_button(vec2i pos, bool down, bool tiny = false, UiFlags_ flags = UiFlags_AllowRepeat, int* external_repeats = nullptr);
    scrollbar_t& scrollbar(scrollbar_t& scrollbar, vec2i pos, int& value, vec2i size = {-1, -1});
    void fill_rect(vec2i offset, vec2i size, color c);
    void draw_rect(vec2i pos, vec2i size, color c);
    void image_abs(int image_id, vec2i abs_pos);
    void image_abs(int image_id, vec2i abs_pos, color mask);
    void panel_abs(vec2i pos, vec2i size_blocks, UiFlags flags = UiFlags_None);
    int text_abs(pcstr str, vec2i pos, e_font font, color clr = 0);
    void text_centered_abs(pcstr str, vec2i pos, int box_width, e_font font, color clr = 0);
    int number_abs(int value, char prefix, pcstr postfix, vec2i pos, e_font font, color clr = 0);
    void number_centered_abs(int value, char prefix, pcstr postfix, vec2i pos, int box_width, e_font font,
      color clr = 0);
    void text_multiline(pcstr text, vec2i pos, int width, e_font font, color clr);
    vec2i current_offset();

    // Cursor rendering helpers, used by text drawing code
    void cursor_capture(int cursor_position, int offset_start, int offset_end);
    void cursor_consume();
    void draw_cursor_insert(vec2i center_pos);
    void draw_cursor_block(vec2i pos, int width);

    template <typename T>
    inline void event(const T& ev);
    template <typename T>
    inline void event(const T& ev, xstring evname);
    template <typename T, typename... ES>
    inline void event(const T& ev, ES... es);

    pcstr str(int group, int id);
    pcstr str_from_key(pcstr key);

    template <typename... Args>
    pcstr str_from_key(pcstr fmt, Args... args) {
        bstring64 key;
        key.printf(fmt, args...);
        return str_from_key(key.c_str());
    }

    inline pcstr str(std::pair<int, int> r) {
        return str(r.first, r.second);
    }
    inline pcstr str(textid r) {
        return str(r.group, r.id);
    }
    pcstr resource_name(e_resource r);

    struct emenu_header;
    struct eimage_button;
    struct egeneric_button;
    struct escrollable_list;
    struct escrollbar;
    struct etext;

    template <typename T, typename R>
    void format(R& result, const T* o, std::string_view fmt) {
        if (fmt.empty()) {
            result = "";
            return;
        }

        struct kv {
            bstring64 key;
            bstring1024 value;
            pstr data() { return key.data(); }
            kv& operator=(pcstr v) {
                key = v;
                return *this;
            }
            void resize(size_t s) { key.resize(s); }
            pcstr c_str() const { return key.c_str(); }
        };
        svector<kv, 32> items;

        pcstr start = fmt.data();
        while ((start = strstr(start, "${")) != NULL) { // Find the start of "${"
            const char* end = ::strchr(start, '}');     // Find the closing '}'
            if (end != NULL) {
                const int length = end - start + 1;

                auto& item = items.emplace_back();
                item.key.ncat(start, length);

                // Move the pointer past the current block
                start = end + 1;
            } else {
                break; // Exit if no closing '}' is found
            }
        }

        for (auto& item : items) {
            if (strncmp(item.key, "${", 2) != 0) {
                continue;
            }

            pcstr scopeend = item.key.strchr('}');
            if (scopeend == nullptr) {
                continue;
            }

            item.key.resize(scopeend - item.key + 1);

            int group, id;
            uint32_t args_handled = sscanf(item.key.c_str(), "${%d.%d}", &group, &id);
            if (args_handled == 2) {
                item.value = ui::str(group, id);
                continue;
            }

            bstring128 loc("#");
            args_handled = sscanf(item.key.c_str(), "${loc.%[^}]}", loc.data() + 1);
            if (args_handled == 1) {
                item.value = ui::str_from_key(loc.c_str());
                continue;
            }

            bstring128 domain, prop;
            args_handled = sscanf(item.key.c_str(), "${%[^.].%[^}]}", domain.data(), prop.data());
            if (args_handled == 2) {
                bvariant bvar = o ? o->get_property(xstring(domain), xstring(prop)) : bvariant{};
                if (bvar.is_empty()) {
                    ui_scope_property dummy;
                    bvar = dummy.get_property(xstring(domain), xstring(prop));
                }

                if (!bvar.is_empty()) {
                    item.value = bvar.to_str();
                }
            }
        }

        result = fmt.data();
        for (const auto& item : items) {
            if (item.value.len()) {
                result.replace_str(item.key, item.value);
            }
        }
    }

    template <size_t S, typename T>
    bstring<S> sformat(const T* o, std::string_view fmt) {
        bstring<S> r;
        format(r, o, fmt);
        return r;
    }

    struct margini {
        static constexpr int nomargin = -99999;
        int left = nomargin;
        int top = nomargin;
        int right = nomargin;
        int bottom = nomargin;
        int centerx = nomargin;
        int centery = nomargin;
    };

    struct element {
        using ptr = std::shared_ptr<element>;
        using items = hvector<ptr, 4>;
        using draw_callback = std::function<void(element*, UiFlags)>;

        int debug_tag;
        xstring id;
        xstring parent_id;
        vec2i scr_pos;
        vec2i pos;
        vec2i size;
        margini margin = {};
        bool readonly = false;
        bool enabled = true;
        uint8_t darkened = 0;
        draw_callback _draw_callback;
        bool fill_width = false;
        bool fill_height = false;
        bool _hover = false;

        /** JS registry refs by name (textfn, checkedfn, …). Max 6 entries. */
        flat_map<xstring, xstring, 6> _js_refs;
        flat_map<xstring, xstring, 8> _events;

        virtual ~element();

        virtual void draw(UiFlags flags) {}
        virtual void load(archive, element* parent, items& elems);
        virtual void text(pcstr) {}
        inline void text(textid t) { text(ui::str(t)); }
        virtual void tooltip(textid t) {}
        virtual void tooltip(const xstring& t) {}
        virtual int text_width() { return 0; }
        virtual vec2i pxsize() const {
            return vec2i{
              fill_width ? screen_width() : size.x,
              fill_height ? screen_height() : size.y,
            };
        }
        inline void text(int font, pcstr v) {
            this->font(font);
            this->text(v);
        }
        virtual void text_color(color) {}
        virtual color text_color() const { return 0; }
        virtual void image(int) {}
        virtual void image(const animation_t&) {}
        virtual void image(const image_desc&) {}
        virtual image_desc image() const { return {}; }
        virtual void font(int) {}
        virtual e_font font() const { return FONT_INVALID; }
        virtual e_font font_hover() const { return FONT_INVALID; }
        virtual void set_enabled(bool v) { enabled = v; }
        virtual void width(int v) { size.x = v; }
        virtual int value() const { return 0; }
        virtual void select(bool v) {}
        virtual bool selected() const { return false; }
        virtual bool hovered() const { return _hover; }
        virtual void max_value(int v) {}
        virtual const xstring& tooltip() const {
            static xstring dummy;
            return dummy;
        }
        virtual const xstring& format() const {
            static xstring dummy;
            return dummy;
        }
        virtual const xstring& text() const {
            static xstring dummy;
            return dummy;
        }
        virtual element& onclick(button_onclick_cb) { return *this; }
        virtual element& onclick(button_onclick_simple_cb f) { return *this; }
        virtual void onevent(std::function<void()>) {}
        virtual void add_entry(pcstr) {}
        virtual void clear() {}
        virtual element& onrclick(button_onclick_cb) { return *this; }
        virtual element& onrclick(button_onclick_simple_cb f) { return *this; }
        virtual void ondraw(draw_callback f) { _draw_callback = f; };

        void invoke_draw_callbacks(UiFlags flags);

        void set_ref(const xstring& key, const xstring& ref);
        const xstring& js_ref(const xstring& key) const;

        void set_event(const xstring& kind, const xstring& value);
        const xstring& event_name(const xstring& kind) const;

        virtual emenu_header* dcast_menu_header() { return nullptr; }
        virtual eimage_button* dcast_image_button() { return nullptr; }
        virtual egeneric_button* dcast_generic_button() { return nullptr; }
        virtual escrollable_list* dcast_scrollable_list() { return nullptr; }
        virtual escrollbar* dcast_escrollbar() { return nullptr; }
        virtual etext* dcast_etext() { return nullptr; }
        virtual einput* dcast_einput() { return nullptr; }
        virtual eimg_queue* dcast_img_queue() { return nullptr; }

        virtual pcstr get_value() const { return ""; }
        virtual void set_value(pcstr) {}

        static const xstring skind() { return "UIElement"; }
        virtual xstring kind() const { return element::skind(); }

        pcstr text_from_key(pcstr key);

        inline void operator=(pcstr t) { text(t); }
        inline void operator=(const bstring512& t) { text(t); }
        inline void operator=(const xstring& t) { text(t.c_str()); }
        inline void operator=(const textid& t) { text(ui::str(t.group, t.id)); }
        inline void operator=(const image_desc& t) { image(t); }
        inline void operator=(const animation_t& t) { image(t); }
        void update_pos(const margini& r);
        vec2i screen_pos() const;

        template <class T>
        void preformat_text(T& str) {
            T result;
            bool inSubstr = false;
            bstring128 replacement;

            pcstr ptr = str.c_str();
            for (; *ptr != '\0'; ++ptr) {
                if (*ptr == '#') {
                    inSubstr = true;
                    replacement.append(*ptr);
                    continue;
                }

                if (inSubstr) {
                    if (*ptr == ' ') {
                        inSubstr = false;
                        result.append(text_from_key(replacement.c_str()));
                        replacement.clear();
                    } else {
                        replacement.append(*ptr);
                    }
                }

                if (!inSubstr) {
                    result.append(*ptr);
                }
            }

            if (inSubstr) {
                result.append(text_from_key(replacement.c_str()));
            }

            str = result;
        }

        template <class... Args>
        inline void text_var(pcstr fmt, const Args&... args) {
            bstring512 formated_text;
            formated_text.printf(fmt, args...);
            preformat_text(formated_text);
            text(formated_text);
        }

        static const xstring TEXTFN;
        static const xstring CHECKEDFN;
        static const xstring ONINPUT;
        static const xstring ONDRAW;
        static const xstring ONDRAW_EVENT;
        static const xstring ONCLICK_EVENT;
        static const xstring ONRCLICK_EVENT;
        static const xstring ONHOVER_EVENT;
        static const xstring ONUNHOVER_EVENT;
        static const xstring ONDOUBLECLICK_EVENT;
        static const xstring ONINPUT_EVENT;
        static const xstring ONACCEPT_EVENT;
        static const xstring ONRENDER_ITEM;
        static const xstring EMPTY_JS_REF;
    };

    struct eimg : public element {
        image_desc img_desc;
        bool isometric;
        vec2i centering;
        // When set (with a non-zero `size`), shrink the image to fit within the
        // size box, preserving aspect ratio (never enlarges). Used for variable-
        // sized mission preview thumbnails so large maps don't overflow the panel.
        bool fit = false;
        xstring _tooltip;

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual void image(const image_desc& image) override;
        virtual void image(const animation_t& image) override;
        virtual void image(int image) override;
        virtual image_desc image() const override { return img_desc; }
        virtual void tooltip(textid t) override { _tooltip = ui::str(t); }
        virtual void tooltip(const xstring& t) override { _tooltip = t; }
        virtual const xstring& tooltip() const override { return _tooltip; }

        static const xstring skind() { return "UIImage"; }
        virtual xstring kind() const override { return eimg::skind(); }
    };

    // Crossfades through queued textures. Assigning `.image` / calling `enqueue`
    // queues a target; draw() advances the transition automatically.
    struct eimg_queue : public element {
        static constexpr size_t MAX_QUEUE = 8;

        image_desc showing;
        image_desc incoming;
        svector<image_desc, MAX_QUEUE> pending;
        bool fading = false;
        bool fit = false;
        bool upscale = false; // with fit: also enlarge images smaller than the box
        // When true (default), a new enqueue replaces pending targets so hover stays snappy.
        bool coalesce = true;
        int fade_ms = 280;
        time_millis fade_start_ms = 0;

        void enqueue(const image_desc& desc);
        void clear_queue();

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual void image(const image_desc& image) override;
        virtual void image(const animation_t& image) override;
        virtual void image(int image) override;
        virtual image_desc image() const override { return showing; }
        virtual eimg_queue* dcast_img_queue() override { return this; }

        static const xstring skind() { return "UIImageQueue"; }
        virtual xstring kind() const override { return eimg_queue::skind(); }

    private:
        void update_fade();
        void begin_next();
        void draw_one(image_desc desc, color mask) const;
    };

    struct ebackground : public element {
        image_desc img_desc;
        float scale = 1.f;
        bool fit = true;

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual image_desc image() const override { return img_desc; }
    };

    struct eborder : public element {
        int border;
        color colori;

        virtual void load(archive elem, element* parent, items& elems) override;
        virtual void draw(UiFlags flags) override;
    };

    struct einput : public element {
        input_box _box;
        bstring<8192> _buffer;
        bstring<8192> _last_buffer;
        bool _started = false;
        int _allow_punctuation = 1;
        bool _multiline = false;

        void stop_input();
        bool handle_accept();

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual pcstr get_value() const override;
        virtual void set_value(pcstr utf8) override;
        static const xstring skind() { return "UITextInput"; }
        virtual xstring kind() const override { return einput::skind(); }
        virtual einput* dcast_einput() override { return this; }
    };

    struct eresource_icon : public element {
        e_resource res;
        xstring prop;

        virtual void draw(UiFlags flags) override;
        virtual void image(int image) override;
        virtual void text(pcstr) override;
        virtual const xstring& format() const override { return prop; }
        virtual void load(archive elem, element* parent, items& elems) override;
    };

    struct eouter_panel : public element {
        virtual void draw(UiFlags flags) override;
        virtual vec2i pxsize() const override { return size * 16; }
        virtual void load(archive elem, element* parent, items& elems) override;
    };

    struct einner_panel : public element {
        virtual void draw(UiFlags flags) override;
        virtual vec2i pxsize() const override { return size * 16; }
        virtual void load(archive elem, element* parent, items& elems) override;
    };

    struct elabel : public element {
        xstring _text;

        xstring _tooltip;
        xstring _format;
        // Own buffer: ellipsize must not write into the xstring intern pool.
        bstring512 _draw_caption;

        rich_text_t::margin_t _text_margin;

        e_font _font;
        e_font _font_hover;
        e_font _font_link;
        vec2i _body;
        color _color;
        color _shadow_color;
        UiFlags _flags;
        int _wrap;
        bool _clip_area;

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual void text(pcstr) override;
        virtual void text_color(color) override;
        virtual void font(int) override;
        virtual void tooltip(textid t) override { _tooltip = ui::str(t); }
        virtual void tooltip(const xstring& t) override { _tooltip = t; }
        virtual e_font font_hover() const override { return _font_hover; }
        virtual e_font font() const override { return _font; }
        virtual const xstring& tooltip() const override { return _tooltip; }
        virtual const xstring& format() const override { return _format; }
        virtual const xstring& text() const override { return _text; }
        virtual void width(int) override;

        static const xstring skind() { return "UILabel"; }
        virtual xstring kind() const override { return elabel::skind(); }
    };

    struct etext : public elabel {
        // here need todo rich_text_pool
        std::unique_ptr<rich_text_t> rich_text;

        static std::shared_ptr<etext> acquire();

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual etext* dcast_etext() override { return this; }

        void reset_scroll();
    };

    struct escrollbar : public element {
        scrollbar_t scrollbar;

        static const xstring skind() { return "UIScrollbar"; }
        virtual xstring kind() const override { return escrollbar::skind(); }
        virtual escrollbar* dcast_escrollbar() override { return this; }

        virtual int value() const override { return scrollbar.scroll_position; }
        virtual void max_value(int v) override { scrollbar.max_scroll_position = v; }
        virtual void onevent(std::function<void()> func) override { scrollbar.onscroll(func); }
        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
    };

    struct escrollable_list : public element {
        using entry_data = scrollable_list::entry_data;
        using entry_data_vec = std::vector<entry_data>;
        using refill_callback = std::function<void(entry_data_vec&)>;
        using onclick_callback = scrollable_list::onclick_callback;
        using onclick_ex_callback = scrollable_list::onclick_ex_callback;
        using onclick_double_ex_callback = scrollable_list::onclick_double_ex_callback;
        using custom_text_render_func = scrollable_list::custom_text_render_func;

        scrollable_list_ui_params params;
        std::unique_ptr<scrollable_list> panel;

        void ensure_panel();

        refill_callback _refill_cb;
        onclick_callback _onclick_cb;
        onclick_ex_callback _onclick_ex_cb;
        onclick_double_ex_callback _ondoubleclick_item_cb;
        custom_text_render_func _custom_render_cb;
        virtual void draw(UiFlags flags) override;

        virtual void load(archive elem, element* parent, items& elems) override;
        virtual ~escrollable_list();

        static const xstring skind() { return "UIScrollableList"; }
        virtual xstring kind() const override { return escrollable_list::skind(); }

        virtual void clear() override;

        void add_item(pcstr item, uintptr_t user_data = 0);
        void select_item(pcstr item);
        void select_entry(int index);
        void refresh_file_finder();
        void set_use_file_finder(bool use);
        void change_file_path(const xstring& dir, const xstring& ext);
        void append_files_with_extension(pcstr dir, pcstr ext);
        void prioritize_files_prefix(pcstr prefix);
        void scroll_to_selected();
        xstring selected_entry_text(int filename_syntax = 0) const;
        int items_count() const;
        int view_items() const;
        void view_items(int value);
        void onclick_item(onclick_callback lmb) { _onclick_cb = lmb; }
        void onclick_ex_item(onclick_ex_callback lmb) { _onclick_ex_cb = lmb; }
        void onclick_double_item(onclick_double_ex_callback lmb) { _ondoubleclick_item_cb = lmb; }
        void onrender_item(custom_text_render_func f) { _custom_render_cb = f; }
        void onrefill(refill_callback f) { _refill_cb = f; }
        void on_render_item(int index, int flags, const scrollable_list::entry_data& entry, vec2i pos, e_font font);
        void on_dblclick_item(const scrollable_list::entry_data* entry);
        void refill();

        virtual escrollable_list* dcast_scrollable_list() override { return this; }

        scrollable_list* get_panel() { return panel.get(); }
        const scrollable_list* get_panel() const { return panel.get(); }

    };

    struct emenu_header_item_proxy : public element {
        menu_item* impl = nullptr;
        xstring _onclick_js;
        xstring _textfn_js;

        ~emenu_header_item_proxy();

        virtual void text(pcstr text) override {
            if (impl) {
                impl->text = text;
            }
        }
        virtual void set_enabled(bool v) override {
            if (impl) {
                impl->hidden = !v;
                enabled = v;
            }
        }
    };

    struct emenu_header : public element {
        menu_header impl;
        mutable xstring _tooltip;
        xstring _tooltip_format;
        xstring _text_format;
        e_font _font;

        xstring _onclick_js;
        xstring _textfn_js;

        ~emenu_header();

        virtual void load(archive elem, element* parent, items& elems) override;
        void load_items(archive elem, xstring section, element::items& elements);
        virtual void draw(UiFlags flags) override;
        virtual void font(int v) override { _font = (e_font)v; }
        virtual void text(pcstr text) override { impl.text = text; }
        virtual const xstring& tooltip() const override;
        virtual int text_width() override;
        menu_item& item(int i) {
            static menu_item dummy;
            return i < impl.items.size() ? impl.items[i] : dummy;
        }
        menu_item& item(pcstr key);
        void onclick(std::function<void(menu_item&)> f) { impl._onclick = f; }
        virtual emenu_header* dcast_menu_header() override { return this; }
    };

    struct egeneric_button : public elabel {
        int mode = 0;
        int param1 = 0;
        int param2 = 0;
        button_onclick_cb _func, _rfunc;
        button_onclick_simple_cb _sfunc, _srfunc;
        xstring _tooltip;
        uint8_t _border;
        bool _hbody;
        bool _split;
        bool _selected = false;
        bool _hover_prev = false;

        virtual void draw(UiFlags flags) override;
        virtual void load(archive arch, element* parent, items& elems) override;
        virtual void tooltip(textid t) override { _tooltip = ui::str(t); }
        virtual void tooltip(const xstring& t) override { _tooltip = t; }
        virtual void select(bool v) override { _selected = v; }

        virtual element& onclick(button_onclick_cb func) override {
            _func = func;
            return *this;
        }
        virtual element& onclick(button_onclick_simple_cb func) override {
            _sfunc = func;
            return *this;
        }
        virtual element& onrclick(button_onclick_cb func) override {
            _rfunc = func;
            return *this;
        }
        virtual element& onrclick(button_onclick_simple_cb func) override {
            _srfunc = func;
            return *this;
        }

        static const xstring skind() { return "UIButton"; }
        virtual xstring kind() const override { return egeneric_button::skind(); }
        virtual egeneric_button* dcast_generic_button() override { return this; }
    };

    struct echeckbox : public egeneric_button {
        bool _checked = false;
        xstring _checked_text = "X";
        xstring _unchecked_text = "";

        static const xstring skind() { return "UICheckbox"; }
        virtual xstring kind() const override { return echeckbox::skind(); }

        virtual void draw(UiFlags flags) override;
        virtual void load(archive arch, element* parent, items& elems) override;
        virtual void select(bool v) override { _checked = v; }
        virtual bool selected() const override { return _checked; }
    };

    struct earrow_button : public element {
        bool down;
        bool tiny;
        bool allow_repeat = true;
        /// Step index for hold-to-repeat; passed to arw_button (survives between frames).
        int repeats = 0;
        int param1 = 0;
        int param2 = 0;
        bool _hover_prev = false;

        button_onclick_cb _func;
        button_onclick_simple_cb _sfunc;

        virtual void load(archive elem, element* parent, items& elems) override;
        virtual void draw(UiFlags flags) override;
        virtual element& onclick(button_onclick_cb func) override {
            _func = func;
            return *this;
        }
        virtual element& onclick(button_onclick_simple_cb func) override {
            _sfunc = func;
            return *this;
        }
    };

    struct eimage_button : public element {
        float scale = 1.f;
        bool dimmed = false;
        image_desc img_desc;
        xstring icon_texture;
        int param1 = 0;
        int param2 = 0;
        img_button_offsets offsets;
        bool _selected = false;
        uint8_t border = 0;
        uint8_t composite = 0;
        int texture_id = -1;
        xstring _tooltip;
        bool _hover_prev = false;

        button_onclick_cb _func, _rfunc;
        button_onclick_simple_cb _sfunc, _srfunc;

        virtual void load(archive elem, element* parent, items& elems) override;
        virtual void select(bool v) override { _selected = v; }
        virtual bool selected() const override { return _selected; }
        virtual void draw(UiFlags flags) override;

        virtual element& onclick(button_onclick_cb func) override {
            _func = func;
            return *this;
        }
        virtual element& onclick(button_onclick_simple_cb func) override {
            _sfunc = func;
            return *this;
        }
        virtual element& onrclick(button_onclick_cb func) override {
            _rfunc = func;
            return *this;
        }
        virtual element& onrclick(button_onclick_simple_cb func) override {
            _srfunc = func;
            return *this;
        }
        virtual void tooltip(textid t) override { _tooltip = ui::str(t); }
        virtual void tooltip(const xstring& t) override { _tooltip = t; }
        virtual void image(const image_desc& d) override { img_desc = d; offsets.data[0] = d.offset; }
        virtual void image(const animation_t& d) override;
        virtual void image(int v) override { img_desc.offset = v; offsets.data[0] = v; }

        virtual eimage_button* dcast_image_button() override { return this; }

        static const xstring skind() { return "UIImageButton"; }
        virtual xstring kind() const override { return eimage_button::skind(); }
    };

    struct widget {
        vec2i pos;
        bool check_errors;
        e_font default_font = FONT_INVALID;
        element::items elements;
        widget& ui;
        g_archive_section io;

        virtual void draw(UiFlags flags = UiFlags_None);
        virtual void archive_load(archive arch);
        void load(xstring section);

        widget() : ui(*this) {}

        bool contains(const xstring& id) const;
        element& operator[](const xstring& id);
        inline element& operator[](const bstring32& id) { return (*this)[xstring(id)]; }
        inline element& operator[](pcstr id) { return (*this)[xstring(id)]; }

        template <typename... Args>
        int label(const Args... args) {
            return ui::label(args...);
        }
        template <typename... Args>
        generic_button& button(const Args... args) {
            return ui::button(args...);
        }
        template <typename... Args>
        void icon(const Args... args) {
            return ui::icon(args...);
        }
        template <typename... Args>
        void img_button(const Args... args) {
            return ui::img_button(args...);
        }
        template <typename... Args>
        arrow_button& arw_button(const Args... args) {
            return ui::arw_button(args...);
        }
        inline void image(image_desc img, vec2i pos) { ui::eimage(img, pos); }
        inline void icon(vec2i pos, e_resource img) { ui::icon(pos, img); }

        template <typename T>
        inline void event(const T& ev);
        template <typename T, typename... Args>
        inline void event(const T& ev, Args... args);
        template <typename T>
        inline void event(const T& ev, xstring evname);

        void event(xstring evname, const bvariant_map& js_j);

        void begin_widget(vec2i offset, bool relative = false);
        void end_widget();
        void set_clip_rectangle(vec2i pos, vec2i size);
        void set_clip_rectangle(const element& e);
        void reset_clip_rectangle();
        virtual void begin_frame() { ui::begin_frame(); }
        void line(bool hline, vec2i pos, int size, color c = COLOR_BLACK);
        inline void hline(vec2i pos, int size, color c = COLOR_BLACK) { line(true, pos, size, c); }
        inline void vline(vec2i pos, int size, color c = COLOR_BLACK) { line(false, pos, size, c); }
        void rect(vec2i pos, vec2i size, int fill, int color, UiFlags flags = UiFlags_None) {
            ui::rect(pos, size, fill, color, flags);
        }

        bool handle_mouse(const mouse* m) { return ui::handle_mouse(m); }

        template <typename T>
        void format_all(const T* o) {
            for (auto& w : elements) {
                bstring1024 formated_text;
                format(formated_text, o, w->format());
                if (!formated_text.empty()) {
                    w->text(formated_text);
                }
            }
        }

        /** Script/autoconfig window id; empty if this root widget was never load()'d. */
        virtual xstring section() const { return io.name; }
        virtual xstring get_section() const { return section(); }
    };

    widget* get_current_widget();

    /** Dispatch payload to JS handlers registered as [es=(section_id, sub_event)]. */
    void dispatch_autoconfig_es_event(widget* root, xstring sub_event, const bvariant_map& payload);

} // namespace ui

ANK_CONFIG_STRUCT(rich_text_t::margin_t, left, top, right, bottom)

void ui_widget_load_elements(archive arch, pcstr section, ui::element* parent, ui::element::items& elements);

template <>
inline void archive::r<ui::widget>(pcstr name, ui::widget& v) {
    v.elements.clear();
    v.pos = r_vec2i("pos");
    e_font default_font = r_type<e_font>("default_font", FONT_NORMAL_BLACK_ON_LIGHT);

    ui_widget_load_elements(*this, name, nullptr, v.elements);

    for (auto& e : v.elements) {
        if (e->font() == FONT_INVALID) {
            e->font(default_font);
        }
    }
}
ANK_CONFIG_STRUCT(ui::widget, pos)

extern void (*graphics_draw_background)(painter&, int image_id, float scale, vec2i offset, bool fit);
extern void (*button_border_draw)(vec2i, vec2i, bool);
extern void (*large_label_draw)(vec2i, int, int);
