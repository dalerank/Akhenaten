#include "localization.h"

#include "core/vfs/vfs.h"
#include "core/app_module.h"
#include "core/encoding.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "js/js.h"
#include "js/js_register.h"

#include <algorithm>
#include <string_view>

localization_t& localization() {
    return xvalue<localization_t>::ref();
}

void ANK_REGISTER_APPLICATION_MODULE(register_localization_module) {
    textid::set_lookup([](int group, int index) { return localization().get_string(group, index); });
}

static das_table_reset reset_languages([] { localization().clear_languages(); });

void localization_t::clear_languages() {
    _languages.clear();
}

game_language& localization_t::add_language(const xstring& lang) {
    auto it
      = std::find_if(_languages.begin(), _languages.end(), [&](const game_language& l) { return l.lang == lang; });
    if (it == _languages.end()) {
        return _languages.emplace_back(with_tables(lang));
    }
    logs::warn("language %s is listed twice, the last row is used", lang.c_str());
    return *it = with_tables(lang);
}

void localization_t::load_config() {
    const xstring lang = !!_current.lang ? _current.lang : game_features::gameopt_language.to_string();
    load(resolve_language(lang));
}

void game_language::decode_symbols(font_utf8_symbols_t& out) const {
    if (symbols.empty()) {
        return;
    }

    // CJK packs carry a few thousand codepoints in the symbols list; the original 1024
    // capacity silently overflowed svector and corrupted the stack (crash on load).
    svector<bstring32, 8192> data_str;
    string_to_array_t(data_str, symbols.c_str(), ',');

    for (const auto& x : data_str) {
        const uint8_t* sym = (const uint8_t*)x.c_str();
        if (!*sym) {
            return;
        }
        int num_bytes = 0;
        out.push_back(encoding_utf8_decode(sym, &num_bytes));
    }
}

bool localization_t::set_language(const xstring& lang) {
    const game_language next = resolve_language(lang);
    if (!!_current.lang && next.lang == _current.lang) {
        return true;
    }

    return load(next);
}

bool localization_t::load(const game_language& lang) {
    tables_t tables;
    if (!read_tables(lang, tables)) {
        logs::error("Failed to load the texts of language %s", lang.lang.c_str());
        return false;
    }

    const bool changed = _current.lang != lang.lang;
    _tables = std::move(tables);
    _current = lang;
    if (changed) {
        events::emit(event_language_changed{lang.lang});
    }
    return true;
}

bool localization_t::in_text_folder(pcstr path) {
    const std::string_view name(*path == ':' ? path + 1 : path);
    return name.substr(0, text_folder.size()) == text_folder;
}

vfs::path localization_t::file_of(const xstring& table) {
    return vfs::path(text_folder.data(), table.c_str(), ".", text_extension);
}

bool localization_t::is_text_file(pcstr path) {
    if (in_text_folder(path) || vfs::file_has_extension(path, text_extension)) {
        return true;
    }
    const std::string_view name(*path == ':' ? path + 1 : path);
    const auto starts_with = [name](std::string_view prefix) { return name.substr(0, prefix.size()) == prefix; };
    return starts_with("localization_") || starts_with("game_messages_") || starts_with("eventmsg_");
}

bool localization_t::read_table(const xstring& table, const text_file_t::row_callback& on_row, int* errors) const {
    const vfs::path path = file_of(table);
    const js_script_file file = js_vm_open_script(vfs::path(":", path));
    if (!file.reader) {
        logs::info("[texts] there is no file %s", path.c_str());
        return false;
    }

    text_file_t text;
    const std::string_view data((pcstr)file.reader->data(), file.reader->size());
    const bool found = text.read(data, table.c_str(), on_row);
    for (const auto& issue : text.issues()) {
        logs::error("[texts] %s:%d: %s", file.path.c_str(), issue.line, issue.text.c_str());
    }
    if (!found) {
        logs::error("[texts] %s has no table %s", file.path.c_str(), table.c_str());
    }
    if (errors) {
        *errors += (int)text.issues().size() + (found ? 0 : 1);
    }
    return found;
}

lang_message localization_t::read_message(const text_value& row) {
    const auto part = [&row](std::string_view name) {
        const text_value* value = row.find(name);
        return value ? lang_message::ltext{value->r_string("text"), value->r_vec2i("pos")} : lang_message::ltext{};
    };

    lang_message message{};
    message.title = part("title");
    message.subtitle = part("subtitle");
    message.video = part("video");
    message.content = part("content");
    if (const text_value* image = row.find("image")) {
        message.image.pos = image->r_vec2i("pos");
        message.image.pack = (int16_t)image->r_int("pack");
        message.image.id = (int16_t)image->r_int("id");
        message.image.offset = (int16_t)image->r_int("offset");
    }
    message.advisor = (uint8_t)row.r_int("advisor");
    message.size = row.r_vec2i("size");
    message.pos = row.r_vec2i("pos");
    message.type = (e_message_arch)row.r_int("type");
    message.message_type = (e_message_category)row.r_int("message_type");
    message.help_link = row.r_string("help_link");
    message.id = (uint16_t)row.r_int("id");
    message.urgent = row.r_int("urgent") != 0;
    return message;
}

void localization_t::fill_missing(lang_message& message, const lang_message& english) {
    const auto fill = [](auto& value, const auto& original) {
        if (value == std::decay_t<decltype(value)>{}) {
            value = original;
        }
    };
    const auto fill_text = [](xstring& text, const xstring& original) {
        if (text.empty()) {
            text = original;
        }
    };

    fill(message.id, english.id);
    fill(message.type, english.type);
    fill(message.message_type, english.message_type);
    fill(message.advisor, english.advisor);
    fill(message.urgent, english.urgent);
    fill(message.size, english.size);
    fill(message.pos, english.pos);
    fill(message.title.pos, english.title.pos);
    fill(message.content.pos, english.content.pos);
    if (message.image.id == 0 && message.image.pack == 0) {
        message.image = english.image;
    }
    if (message.video.text.empty()) {
        message.video = english.video;
    }
    fill_text(message.title.text, english.title.text);
    fill_text(message.content.text, english.content.text);
    fill_text(message.help_link, english.help_link);
}

void localization_t::read_files(const game_language& lang, bool only_missing, tables_t& out) const {
    read_table(lang.base_table, [&out](const std::string&, const text_value& row) -> pcstr {
        if (!row.find("group") || !row.find("id")) {
            return "the text has no group or id";
        }
        loc_base_textid item(row.r_int("group"), row.r_int("id"));
        item.text = row.r_string("text");
        out.base.insert(item);
        return nullptr;
    });

    read_table(lang.text_table, [&out, only_missing](const std::string&, const text_value& row) -> pcstr {
        const loc_textid item{
          row.r_string("key"), (uint16_t)row.r_int("group"), (uint16_t)row.r_int("id"), row.r_string("text")};
        if (item.key.empty()) {
            return "the text has no key";
        }
        if (only_missing) {
            out.texts.insert({str_hash(item.key), item});
        } else {
            out.texts.insert_or_assign(str_hash(item.key), item);
        }
        return nullptr;
    });

    read_table(lang.message_table, [&out](const std::string&, const text_value& row) -> pcstr {
        if (!row.find("key")) {
            return "the text has no key";
        }
        out.event_messages.insert({(uint16_t)row.r_int("key"), row.r_string("text")});
        return nullptr;
    });

    read_table(lang.game_messages, [&out, only_missing](const std::string& key, const text_value& row) -> pcstr {
        const lang_message message = read_message(row);
        const auto [it, added] = out.game_messages.insert({xstring(key.c_str()), message});
        if (!added && only_missing) {
            fill_missing(it->second, message);
        } else {
            it->second = message;
        }
        return nullptr;
    });
}

bool localization_t::read_tables(const game_language& lang, tables_t& out) const {
    const game_language en = english();
    const bool translated = lang.text_table != en.text_table;
    if (translated) {
        read_files(lang, false, out);
    }
    read_files(en, translated, out);
    return !out.base.empty();
}

game_language localization_t::english() {
    return with_tables("en");
}

game_language localization_t::with_tables(const xstring& lang) {
    game_language language;
    language.lang = lang;
    language.base_table.printf("localization_base_%s", lang.c_str());
    language.text_table.printf("localization_%s", lang.c_str());
    language.message_table.printf("eventmsg_%s", lang.c_str());
    language.game_messages.printf("game_messages_%s", lang.c_str());
    return language;
}

game_language localization_t::resolve_language(const xstring& lang) const {
    if (_languages.empty()) {
        logs::error("no language is defined in the scripts, falling back to the built-in English tables");
        return english();
    }

    auto find_lang
      = std::find_if(_languages.begin(), _languages.end(), [&lang](const game_language& l) { return l.lang == lang; });

    if (find_lang == _languages.end()) {
        return _languages.front();
    }

    return *find_lang;
}

pcstr localization_t::get_string(int group, int index) const {
    if (group < 0 || index < 0) {
        return nullptr;
    }

    // textid {0,0} means "no string" — not a missing localization entry.
    if (group == 0 && index == 0) {
        return "";
    }

    loc_base_textid key(group, index);
    auto it = _tables.base.find(key);

    if (it != _tables.base.end() && !it->text.empty()) {
        return it->text.c_str();
    }

    xstring missing;
    missing.printf("#%d.%d", group, index);
    return missing.c_str();
}

pcstr localization_t::text_from_key(pcstr key) const {
    if (!key) {
        return "";
    }

    auto it = _tables.texts.find(str_hash(key));
    if (it != _tables.texts.end()) {
        if (!it->second.text.empty()) {
            return it->second.text.c_str();
        }

        return get_string(it->second.group, it->second.id);
    }

    return key;
}

xstring localization_t::xtext_from_key(const xstring& key) const {
    if (!key) {
        return "";
    }

    auto it = _tables.texts.find(str_hash(key));
    if (it != _tables.texts.end()) {
        if (!it->second.text.empty()) {
            return it->second.text;
        }

        return xstring(get_string(it->second.group, it->second.id));
    }

    return key;
}

xstring localization_t::text_from_message(int id) const {
    static const xstring dummy("#message_table_of_contents");
    auto it = _tables.event_messages.find({(uint16_t)id});
    return (it != _tables.event_messages.end() ? it->text : dummy);
}

pcstr localization_t::month_name(int month) const {
    static const char* keys[] = {
      "#month_jan",
      "#month_feb",
      "#month_mar",
      "#month_apr",
      "#month_may",
      "#month_jun",
      "#month_jul",
      "#month_aug",
      "#month_sep",
      "#month_oct",
      "#month_nov",
      "#month_dec",
    };
    if (month < 0 || month > 11) {
        month = 0;
    }
    return text_from_key(keys[month]);
}

uint16_t localization_t::message_uid(xstring key) const {
    auto it = _tables.game_messages.find(key);
    if (it != _tables.game_messages.end()) {
        return it->second.id;
    }

    return 0;
}

xstring localization_t::message_key(int id) const {
    for (const auto& it : _tables.game_messages) {
        if (it.second.id == id) {
            return it.first;
        }
    }

    return "unknow_message";
}

const lang_message& localization_t::message(xstring key) const {
    auto it = _tables.game_messages.find(key);
    if (it != _tables.game_messages.end()) {
        return it->second;
    }

    static lang_message dummy{};
    return dummy;
}

const lang_message& localization_t::message(int id) const {
    for (const auto& it : _tables.game_messages) {
        if (it.second.id == id) {
            return it.second;
        }
    }

    static lang_message dummy{};
    return dummy;
}
