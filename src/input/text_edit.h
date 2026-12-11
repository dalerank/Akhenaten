#pragma once

#include <cstdint>

struct text_edit_t {
    void attach(uint8_t* buffer, int max_length);
    void detach();
    void reload();

    bool insert(const uint8_t* value, int bytes, bool overwrite);
    bool erase();
    bool backspace();
    bool move_left();
    bool move_right();
    void move_home() { _cursor = 0; }
    void move_end() { _cursor = _length; }

    int char_bytes() const;
    bool is(const uint8_t* buffer) const { return _text == buffer; }
    const uint8_t* text() const { return _text; }
    int length() const { return _length; }
    int cursor() const { return _cursor; }

private:
    uint8_t* _text = nullptr;
    int _length = 0;
    int _cursor = 0;
    int _max_length = 0;
};
