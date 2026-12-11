#include "input/text_edit.h"

#include "core/encoding.h"
#include "core/string.h"

#include <algorithm>
#include <cstring>

void text_edit_t::attach(uint8_t* buffer, int max_length) {
    _text = buffer;
    _max_length = max_length;
    reload();
}

void text_edit_t::detach() {
    _text = nullptr;
    _length = 0;
    _cursor = 0;
    _max_length = 0;
}

void text_edit_t::reload() {
    _length = _text ? string_length(_text) : 0;
    _cursor = _length;
}

int text_edit_t::char_bytes() const {
    if (_cursor >= _length) {
        return 0;
    }
    return std::min(encoding_get_utf8_character_bytes((char)_text[_cursor]), _length - _cursor);
}

bool text_edit_t::insert(const uint8_t* value, int bytes, bool overwrite) {
    const int replaced = overwrite ? char_bytes() : 0;
    if (_length - replaced + bytes >= _max_length) {
        return false;
    }
    if (replaced) {
        erase();
    }
    uint8_t* at = _text + _cursor;
    memmove(at + bytes, at, _length - _cursor + 1);
    memcpy(at, value, bytes);
    _length += bytes;
    _cursor += bytes;
    return true;
}

bool text_edit_t::erase() {
    const int bytes = char_bytes();
    if (!bytes) {
        return false;
    }
    uint8_t* at = _text + _cursor;
    memmove(at, at + bytes, _length - _cursor - bytes + 1);
    _length -= bytes;
    memset(_text + _length + 1, 0, bytes);
    return true;
}

bool text_edit_t::backspace() {
    return move_left() && erase();
}

bool text_edit_t::move_left() {
    if (_cursor <= 0) {
        return false;
    }
    _cursor--;
    while (_cursor > 0 && (_text[_cursor] & 0xC0) == 0x80) {
        _cursor--;
    }
    return true;
}

bool text_edit_t::move_right() {
    if (_cursor >= _length) {
        return false;
    }
    _cursor += char_bytes();
    return true;
}
