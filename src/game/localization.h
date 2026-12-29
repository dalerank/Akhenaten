#pragma once

#include "config/font_config.h"
#include "core/string.h"
#include "core/vfs/path.h"
#include "core/xstring.h"
#include "game/text_file.h"
#include "io/gamefiles/lang.h"

#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <vector>

struct game_language {
    xstring key;
    xstring lang;
    xstring caption;
    xstring base_table;
    xstring text_table;
    xstring message_table;
    xstring game_messages;
    xstring symbols;
    xstring font;
    bool is_bitmap_font = false;
    font_configs_t font_configs;

    void decode_symbols(font_utf8_symbols_t& out) const;
};

struct loc_base_textid {
    size_t id;
    xstring text;

    loc_base_textid(int group, int tid) { id = hash(group, tid); }

    static size_t hash(int group, int id) { return group * 1000 + id; }

    bool operator==(const loc_base_textid& other) const noexcept { return id == other.id; }
    bool operator!=(const loc_base_textid& other) const noexcept { return id != other.id; }
    bool operator<(const loc_base_textid& other) const noexcept { return id < other.id; }
};

template <>
struct std::hash<loc_base_textid> {
    std::size_t operator()(const loc_base_textid& k) const noexcept { return k.id; }
};

struct loc_textid {
    xstring key;
    uint16_t group;
    uint16_t id;
    xstring text;

    bool operator==(const loc_textid& other) const noexcept { return key == other.key; }
    bool operator!=(const loc_textid& other) const noexcept { return key != other.key; }
    bool operator<(const loc_textid& other) const noexcept { return key < other.key; }
};

template <>
struct std::hash<loc_textid> {
    std::size_t operator()(const loc_textid& k) const noexcept { return (size_t)k.key._get(); }
};

struct loc_message {
    uint16_t key;
    xstring text;

    bool operator==(const loc_message& other) const noexcept { return key == other.key; }
    bool operator!=(const loc_message& other) const noexcept { return key != other.key; }
    bool operator<(const loc_message& other) const noexcept { return key < other.key; }
};

template <>
struct std::hash<loc_message> {
    std::size_t operator()(const loc_message& k) const noexcept { return (size_t)k.key; }
};

struct event_language_changed {
    xstring lang;
};

class localization_t {
public:
    using text_table = std::unordered_map<xstring_hash, loc_textid>;
    using game_messages_table = std::unordered_map<xstring, lang_message>;

    void clear_languages();
    game_language& add_language(const xstring& lang);
    void load_config();
    bool set_language(const xstring& lang);

    const std::vector<game_language>& languages() const { return _languages; }
    const game_language& current_language() const { return _current; }

    pcstr get_string(int group, int index) const;
    pcstr get_string(textid text) const { return get_string(text.group, text.id); }
    xstring get_xstring(int group, int index) const { return xstring(get_string(group, index)); }

    pcstr text_from_key(pcstr key) const;
    xstring xtext_from_key(const xstring& key) const;
    xstring text_from_message(int id) const;
    pcstr month_name(int month) const;

    const lang_message& message(int id) const;
    const lang_message& message(xstring key) const;
    xstring message_key(int id) const;
    uint16_t message_uid(xstring key) const;

    static constexpr std::string_view text_folder = "localization/";
    static constexpr pcstr text_extension = "loc";
    static vfs::path file_of(const xstring& table);
    static bool in_text_folder(pcstr path);
    static bool is_text_file(pcstr path);
    static game_language english();
    bool read_table(const xstring& table, const text_file_t::row_callback& on_row, int* errors = nullptr) const;

private:
    struct tables_t {
        std::unordered_set<loc_base_textid> base;
        text_table texts;
        std::unordered_set<loc_message> event_messages;
        game_messages_table game_messages;
    };

    game_language resolve_language(const xstring& lang) const;
    bool load(const game_language& lang);
    bool read_tables(const game_language& lang, tables_t& out) const;
    void read_files(const game_language& lang, bool only_missing, tables_t& out) const;
    static lang_message read_message(const text_value& row);
    static void fill_missing(lang_message& message, const lang_message& english);
    static game_language with_tables(const xstring& lang);

    std::vector<game_language> _languages;
    game_language _current;
    tables_t _tables;
};

localization_t& localization();
