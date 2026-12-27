#pragma once

#include "game/localization.h"

#include <map>
#include <set>
#include <string>

class text_check_t {
public:
    int run(pcstr lang);

private:
    struct entry_t {
        int line = 0;
        int id = 0;
        std::string text;
        std::string row;
    };

    struct table_t {
        std::string file;
        bool found = false;
        std::map<std::string, entry_t> entries;
    };

    struct tables_t {
        table_t base;
        table_t texts;
        table_t event_messages;
        table_t messages;
    };

    static std::set<std::string> placeholders(const std::string& text);
    void add(table_t& table, const std::string& name, entry_t entry);
    table_t read_texts(const xstring& name);
    table_t read_messages(const xstring& name);
    tables_t read(const game_language& lang);
    std::string compare(const table_t& table, const table_t& english, bool list_missing);

    int _errors = 0;
};
