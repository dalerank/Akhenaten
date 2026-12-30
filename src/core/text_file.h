#pragma once

#include "core/core.h"
#include "core/vec2i.h"
#include "core/xstring.h"

#include <functional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

struct text_value {
    enum e_kind : uint8_t { kind_none, kind_number, kind_real, kind_bool, kind_string, kind_list, kind_object };

    e_kind kind = kind_none;
    int line = 0;
    int number = 0;
    double real = 0;
    std::string text;
    std::vector<std::string> keys;
    std::vector<text_value> items;

    const text_value* find(std::string_view key) const;
    int r_int(std::string_view key) const;
    xstring r_string(std::string_view key) const;
    vec2i r_vec2i(std::string_view key) const;
};

class text_file_t {
public:
    struct issue_t {
        int line;
        std::string text;
    };

    using row_callback = std::function<pcstr(const std::string& key, const text_value& row)>;

    bool read(std::string_view data, std::string_view table, const row_callback& on_row);
    bool read(std::string_view data, std::string_view table, text_value& out);
    void log_issues(pcstr path) const;
    const std::vector<issue_t>& issues() const { return _issues; }

private:
    static const std::unordered_map<std::string_view, int>& constants();

    bool at_end() const { return _pos >= _data.size(); }
    char peek() const { return at_end() ? '\0' : _data[_pos]; }
    bool at_name() const;
    bool line_begins() const;
    int indent() const;
    bool at_next_row() const;

    bool fail(int line, std::string text);
    bool fail_here(pcstr expected);

    void next_line();
    void skip_space();
    void skip_separators();
    void skip_broken_row(int row_line);

    std::string read_name();
    bool read_key(std::string& key);
    bool read_value(text_value& out);
    bool read_string(std::string& out);
    bool read_number(text_value& out);
    bool read_constant(text_value& out);
    bool read_list(text_value& out);
    bool read_object(text_value& out);
    bool read_call();
    void read_rows(const row_callback* on_row);
    void read_values(text_value& out);
    bool find_table(std::string_view data, std::string_view table, const std::function<void(bool)>& read_found);

    std::string_view _data;
    size_t _pos = 0;
    size_t _line_start = 0;
    int _line = 1;
    int _row_indent = -1;
    bool _rows_checked = true;
    std::vector<issue_t> _issues;
};
