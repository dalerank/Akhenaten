#include "text_file.h"

#include "core/config_registry.h"
#include "core/log.h"

#include <algorithm>
#include <cstdlib>

const text_value* text_value::find(std::string_view key) const {
    for (size_t i = keys.size(); i > 0; --i) {
        if (keys[i - 1] == key) {
            return &items[i - 1];
        }
    }
    return nullptr;
}

int text_value::r_int(std::string_view key) const {
    const text_value* value = find(key);
    return value ? value->number : 0;
}

xstring text_value::r_string(std::string_view key) const {
    const text_value* value = find(key);
    return value ? xstring(value->text.c_str()) : xstring("");
}

vec2i text_value::r_vec2i(std::string_view key) const {
    const text_value* value = find(key);
    if (!value || value->kind != kind_list || value->items.size() < 2) {
        return {0, 0};
    }
    return {value->items[0].number, value->items[1].number};
}

const std::unordered_map<std::string_view, int>& text_file_t::constants() {
    static std::unordered_map<std::string_view, int> names;
    if (names.empty()) {
        const auto add = [](int id, pcstr name) {
            if (name && *name) {
                names.insert_or_assign(name, id);
            }
        };
        for (config::EnumIterator* it = config::EnumIterator::tail; it; it = it->next) {
            it->func({add});
        }
    }
    return names;
}

bool text_file_t::at_name() const {
    const char c = peek();
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
}

bool text_file_t::line_begins() const {
    return _data.substr(_line_start, _pos - _line_start).find_first_not_of(" \t") == std::string_view::npos;
}

int text_file_t::indent() const {
    constexpr int tab_size = 4;
    int width = 0;
    for (size_t i = _line_start; i < _pos; ++i) {
        width += _data[i] == '\t' ? tab_size : 1;
    }
    return width;
}

bool text_file_t::at_next_row() const {
    if (!_rows_checked || !line_begins()) {
        return false;
    }
    if (_row_indent < 0) {
        return peek() == '{';
    }
    const std::string_view line = _data.substr(_pos, _data.find_first_of("\r\n", _pos) - _pos);
    const size_t last = line.find_last_not_of(" \t");
    return at_name() && indent() <= _row_indent && last != std::string_view::npos && line[last] == '{';
}

bool text_file_t::fail(int line, std::string text) {
    _issues.push_back({line, std::move(text)});
    return false;
}

bool text_file_t::fail_here(pcstr expected) {
    std::string text = std::string("expected ") + expected + ", found ";
    if (at_end()) {
        return fail(_line, text + "the end of the file");
    }
    const size_t end = _data.find_first_of("\r\n", _pos);
    constexpr size_t shown = 30;
    std::string found(_data.substr(_pos, std::min(shown, end == std::string_view::npos ? shown : end - _pos)));
    while (!found.empty() && (found.back() & 0x80)) {
        found.pop_back();
    }
    return fail(_line, found.empty() ? text + "a letter outside of a string" : text + found);
}

void text_file_t::next_line() {
    const size_t end = _data.find('\n', _pos);
    _pos = end == std::string_view::npos ? _data.size() : end + 1;
    _line_start = _pos;
    ++_line;
}

void text_file_t::skip_space() {
    while (!at_end()) {
        const char c = peek();
        if (c == '\n') {
            next_line();
        } else if (c == ' ' || c == '\t' || c == '\r') {
            ++_pos;
        } else if (_data.substr(_pos, 2) == "//") {
            next_line();
        } else if (_data.substr(_pos, 2) == "/*") {
            const size_t end = _data.find("*/", _pos + 2);
            const size_t after = end == std::string_view::npos ? _data.size() : end + 2;
            while (_data.find('\n', _pos) < after) {
                next_line();
            }
            _pos = after;
        } else {
            return;
        }
    }
}

void text_file_t::skip_separators() {
    skip_space();
    while (peek() == ',' || peek() == ';') {
        ++_pos;
        skip_space();
    }
}

void text_file_t::skip_broken_row(int row_line) {
    if (_line == row_line || !line_begins()) {
        next_line();
    }
    for (; !at_end(); next_line()) {
        while (peek() == ' ' || peek() == '\t') {
            ++_pos;
        }
        if (_row_indent < 0) {
            if (peek() == '{' || peek() == ']') {
                return;
            }
        } else if (indent() <= _row_indent) {
            if (peek() == '}' && indent() == _row_indent) {
                next_line();
                return;
            }
            if (peek() == '}' || at_next_row()) {
                return;
            }
        }
    }
}

std::string text_file_t::read_name() {
    const size_t start = _pos;
    while (at_name() || (peek() >= '0' && peek() <= '9')) {
        ++_pos;
    }
    return std::string(_data.substr(start, _pos - start));
}

bool text_file_t::read_key(std::string& key) {
    if (peek() == '"' || peek() == '\'') {
        if (!read_string(key)) {
            return false;
        }
    } else if (at_name()) {
        key = read_name();
    } else {
        return fail_here("a field name");
    }

    skip_space();
    if (peek() == ':') {
        ++_pos;
        skip_space();
        return true;
    }
    return peek() == '{' || peek() == '[' ? true : fail_here((std::string("':' after ") + key).c_str());
}

bool text_file_t::read_string(std::string& out) {
    const char quote = peek();
    ++_pos;
    out.clear();
    while (!at_end() && peek() != '\n') {
        char c = _data[_pos++];
        if (c == quote) {
            return true;
        }
        if (c == '\\' && !at_end() && peek() != '\n') {
            c = _data[_pos++];
            c = c == 'n' ? '\n' : c == 'r' ? '\r' : c == 't' ? '\t' : c;
        }
        out.push_back(c);
    }
    return fail(_line, "the text has no closing quote");
}

bool text_file_t::read_number(text_value& out) {
    const std::string digits(_data.substr(_pos, _data.find_first_not_of("+-0123456789abcdefABCDEFxX.", _pos) - _pos));
    const size_t sign = digits[0] == '-' ? 1 : 0;
    const bool hex = digits.compare(sign, 2, "0x") == 0;
    const bool whole = hex || digits.find_first_of(".eE") == std::string::npos;
    char* end = nullptr;
    out.real = whole ? (double)std::strtol(digits.c_str(), &end, hex ? 16 : 10) : std::strtod(digits.c_str(), &end);
    if (end == digits.c_str() || *end) {
        return fail_here("a number");
    }
    out.kind = whole ? text_value::kind_number : text_value::kind_real;
    out.number = (int)out.real;
    _pos += digits.size();
    return true;
}

bool text_file_t::read_constant(text_value& out) {
    out.text = read_name();
    if (out.text == "true" || out.text == "false") {
        out.kind = text_value::kind_bool;
        out.number = out.text == "true" ? 1 : 0;
        out.real = out.number;
        return true;
    }
    const auto it = constants().find(out.text);
    if (it == constants().end()) {
        return fail(_line, "unknown name " + out.text);
    }
    out.kind = text_value::kind_number;
    out.number = it->second;
    out.real = out.number;
    return true;
}

bool text_file_t::read_list(text_value& out) {
    out.kind = text_value::kind_list;
    ++_pos;
    for (skip_separators(); peek() != ']'; skip_separators()) {
        if (at_end() || at_next_row()) {
            return fail(out.line, "'[' is not closed");
        }
        if (!read_value(out.items.emplace_back())) {
            return false;
        }
    }
    ++_pos;
    return true;
}

bool text_file_t::read_object(text_value& out) {
    out.kind = text_value::kind_object;
    ++_pos;
    for (skip_separators(); peek() != '}'; skip_separators()) {
        if (at_end() || at_next_row()) {
            return fail(out.line, "'{' is not closed");
        }
        if (!read_key(out.keys.emplace_back()) || !read_value(out.items.emplace_back())) {
            return false;
        }
    }
    ++_pos;
    return true;
}

bool text_file_t::read_value(text_value& out) {
    out.line = _line;
    const char c = peek();
    if (c == '"' || c == '\'') {
        out.kind = text_value::kind_string;
        return read_string(out.text);
    }
    if (c == '{') {
        return read_object(out);
    }
    if (c == '[') {
        return read_list(out);
    }
    if (c == '-' || (c >= '0' && c <= '9')) {
        return read_number(out);
    }
    return at_name() ? read_constant(out) : fail_here("a value");
}

bool text_file_t::read_call() {
    ++_pos;
    for (skip_separators(); peek() != ')'; skip_separators()) {
        text_value argument;
        if (!read_value(argument)) {
            return false;
        }
    }
    ++_pos;
    return true;
}

void text_file_t::read_rows(const row_callback* on_row) {
    const int table_line = _line;
    const bool is_list = peek() == '[';
    const char close = is_list ? ']' : '}';
    ++_pos;
    for (skip_separators(); !at_end(); skip_separators()) {
        if (peek() == close) {
            ++_pos;
            return;
        }

        std::string key;
        text_value row;
        const int row_line = _line;
        _row_indent = is_list ? -1 : indent();
        bool ok = is_list || read_key(key);
        if (ok && peek() != '{') {
            ok = fail_here("'{'");
        }
        if (!ok || !read_value(row)) {
            skip_broken_row(row_line);
            continue;
        }
        if (pcstr problem = on_row ? (*on_row)(key, row) : nullptr) {
            fail(row_line, problem);
        }
    }
    fail(table_line, std::string("the table is not closed with '") + close + "'");
}

void text_file_t::read_values(text_value& out) {
    const int table_line = _line;
    const bool is_list = peek() == '[';
    const char close = is_list ? ']' : '}';
    out = {};
    out.kind = is_list ? text_value::kind_list : text_value::kind_object;
    out.line = table_line;
    ++_pos;
    for (skip_separators(); !at_end(); skip_separators()) {
        if (peek() == close) {
            ++_pos;
            return;
        }

        std::string key;
        text_value value;
        if ((!is_list && !read_key(key)) || !read_value(value)) {
            next_line();
            continue;
        }
        if (!is_list) {
            out.keys.push_back(std::move(key));
        }
        out.items.push_back(std::move(value));
    }
    fail(table_line, std::string("the table is not closed with '") + close + "'");
}

bool text_file_t::find_table(std::string_view data, std::string_view table,
  const std::function<void(bool)>& read_found) {
    constexpr std::string_view bom = "\xEF\xBB\xBF";
    _data = data.substr(0, data.find('\0'));
    _pos = _data.substr(0, bom.size()) == bom ? bom.size() : 0;
    _line_start = _pos;
    _line = 1;
    _issues.clear();

    bool found = false;
    for (skip_separators(); !at_end(); skip_separators()) {
        _row_indent = -1;
        std::string name = read_name();
        skip_space();
        if (name == "var") {
            name = read_name();
            skip_space();
        }
        if (!name.empty() && peek() == '(') {
            if (!read_call()) {
                next_line();
            }
            continue;
        }
        if (!name.empty() && peek() == '=') {
            ++_pos;
            skip_space();
        }
        if (name.empty() || (peek() != '[' && peek() != '{')) {
            fail_here("a table");
            next_line();
            continue;
        }
        const bool wanted = name == table;
        if (!wanted) {
            fail(_line, "table " + name + " is not read, only " + std::string(table));
        }
        read_found(wanted);
        found = found || wanted;
    }
    return found;
}

bool text_file_t::read(std::string_view data, std::string_view table, const row_callback& on_row) {
    _rows_checked = true;
    return find_table(data, table, [&](bool wanted) { read_rows(wanted ? &on_row : nullptr); });
}

bool text_file_t::read(std::string_view data, std::string_view table, text_value& out) {
    _rows_checked = false;
    return find_table(data, table, [&](bool wanted) {
        text_value skipped;
        read_values(wanted ? out : skipped);
    });
}

void text_file_t::log_issues(pcstr path) const {
    for (const issue_t& issue : _issues) {
        logs::warn("[data] %s:%d: %s", path, issue.line, issue.text.c_str());
    }
}
