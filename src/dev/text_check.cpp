#include "dev/text_check.h"

#include "core/bstring.h"
#include "core/log.h"

#include <cstdlib>

std::set<std::string> text_check_t::placeholders(const std::string& text) {
    std::set<std::string> names;
    for (size_t start = text.find('['); start != std::string::npos; start = text.find('[', start + 1)) {
        const size_t end = text.find_first_not_of("abcdefghijklmnopqrstuvwxyz_", start + 1);
        if (end != std::string::npos && text[end] == ']' && end > start + 1) {
            names.insert(text.substr(start, end - start + 1));
        }
    }
    for (size_t start = text.find("${"); start != std::string::npos; start = text.find("${", start + 1)) {
        const size_t end = text.find('}', start);
        if (end != std::string::npos) {
            names.insert(text.substr(start, end - start + 1));
        }
    }
    return names;
}

void text_check_t::add(table_t& table, const std::string& name, entry_t entry) {
    const auto [it, added] = table.entries.insert({name, entry});
    if (!added) {
        logs::error("[texts] %s:%d: %s repeats line %d", table.file.c_str(), entry.line, name.c_str(), it->second.line);
        ++_errors;
        it->second = std::move(entry);
    }
}

text_check_t::table_t text_check_t::read_texts(const xstring& name) {
    table_t table;
    table.file = localization_t::file_of(name).c_str();
    const auto on_row = [&](const std::string&, const text_value& row) -> pcstr {
        const text_value* key = row.find("key");
        const text_value* text = row.find("text");
        entry_t entry;
        entry.line = row.line;
        entry.text = text ? text->text : "";
        std::string id;
        if (!key) {
            id = "group:" + std::to_string(row.r_int("group")) + ", id:" + std::to_string(row.r_int("id"));
            entry.row = id;
        } else {
            id = key->text;
            entry.row = key->kind == text_value::kind_string ? "key:\"" + id + "\"" : "key:" + id;
        }
        add(table, id, std::move(entry));
        return nullptr;
    };
    table.found = localization().read_table(name, on_row, &_errors);
    return table;
}

text_check_t::table_t text_check_t::read_messages(const xstring& name) {
    table_t table;
    table.file = localization_t::file_of(name).c_str();
    const auto on_row = [&](const std::string& key, const text_value& row) -> pcstr {
        entry_t message;
        message.line = row.line;
        message.id = row.r_int("id");
        add(table, key, std::move(message));
        for (pcstr part : {"title", "subtitle", "content"}) {
            const text_value* value = row.find(part);
            const text_value* text = value ? value->find("text") : nullptr;
            if (text && !text->text.empty()) {
                entry_t entry;
                entry.line = text->line;
                entry.text = text->text;
                table.entries.insert_or_assign(key + " " + part, std::move(entry));
            }
        }
        return nullptr;
    };
    table.found = localization().read_table(name, on_row, &_errors);
    return table;
}

text_check_t::tables_t text_check_t::read(const game_language& lang) {
    return {read_texts(lang.base_table), read_texts(lang.text_table), read_texts(lang.message_table),
      read_messages(lang.game_messages)};
}

std::string text_check_t::compare(const table_t& table, const table_t& english, bool list_missing) {
    int total = 0;
    int translated = 0;
    for (const auto& [name, original] : english.entries) {
        const auto it = table.entries.find(name);
        if (it != table.entries.end() && it->second.id && it->second.id != original.id) {
            logs::error("[texts] %s:%d: %s has id %d, the English one %d", table.file.c_str(), it->second.line,
              name.c_str(), it->second.id, original.id);
            ++_errors;
        }
        if (original.text.empty()) {
            continue;
        }
        ++total;
        if (it == table.entries.end() || it->second.text.empty()) {
            if (list_missing && table.found) {
                logs::info("[texts] %s: not translated { %s, text: \"%s\" }", table.file.c_str(),
                  original.row.empty() ? name.c_str() : original.row.c_str(), original.text.c_str());
            }
            continue;
        }
        ++translated;
        const std::set<std::string> present = placeholders(it->second.text);
        for (const std::string& placeholder : placeholders(original.text)) {
            if (!present.count(placeholder)) {
                logs::error("[texts] %s:%d: %s has lost %s", table.file.c_str(), it->second.line, name.c_str(),
                  placeholder.c_str());
                ++_errors;
            }
        }
    }
    for (const auto& [name, entry] : table.entries) {
        if (!english.entries.count(name)) {
            logs::info("[texts] %s:%d: %s is not in the English file", table.file.c_str(), entry.line, name.c_str());
        }
    }
    return std::to_string(translated) + "/" + std::to_string(total);
}

int text_check_t::run(pcstr lang) {
    const std::string_view wanted(lang);
    const tables_t english = read(localization_t::english());
    const bool all = wanted == "all";
    bool known = all || wanted == "en";
    std::string summary;
    for (const game_language& it : localization().languages()) {
        if (it.text_table == localization_t::english().text_table || (!all && wanted != it.lang.c_str())) {
            continue;
        }
        known = true;
        const int errors_before = _errors;
        const tables_t tables = read(it);
        const std::string base = compare(tables.base, english.base, !all);
        const std::string texts = compare(tables.texts, english.texts, !all);
        const std::string events = compare(tables.event_messages, english.event_messages, !all);
        const std::string messages = compare(tables.messages, english.messages, !all);
        bstring256 line;
        line.printf("%-5s original %s, new %s, events %s, messages %s, errors %d", it.lang.c_str(), base.c_str(),
          texts.c_str(), events.c_str(), messages.c_str(), _errors - errors_before);
        summary += std::string("\n") + line.c_str();
    }
    if (!known) {
        logs::error("[texts] unknown language %s", lang);
        return EXIT_FAILURE;
    }
    logs::info("[texts] translated texts:%s", summary.c_str());
    logs::info("[texts] %d errors", _errors);
    return _errors ? EXIT_FAILURE : EXIT_SUCCESS;
}
