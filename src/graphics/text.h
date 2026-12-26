#pragma once

#include "core/color.h"
#include "graphics/font.h"
#include "graphics/view/view.h"
#include "core/bstring.h"
#include "core/system_time.h"

#include <stdint.h>

struct painter;

class text_cursor_t {
public:
    void capture(int cursor_position, int offset_start, int offset_end);
    void draw(bool is_insert, vec2i base_screen_pos);
    bool capture_active() const { return _capture; }
    void consume_capture();
    int x_offset() const { return _x_offset; }
    int y_offset() const { return _y_offset; }
    int width() const { return _width; }

    void clip_to_capture(const uint8_t*& str, int& length) const;
    void on_glyph(int glyph_width, int x_offset);
    void advance(int num_bytes) { _position += num_bytes; }
    void finish_line(int x_offset);

private:
    bool _capture = false;
    bool _seen = false;
    int _position = 0;
    int _cursor_position = 0;
    int _width = 0;
    bool _visible = false;
    time_millis _updated = 0;
    int _x_offset = 0;
    int _y_offset = 0;
    int _text_offset_start = 0;
    int _text_offset_end = 0;
};

text_cursor_t& text_cursor();

int text_get_width(const uint8_t* str, e_font font);
inline int text_get_width(pcstr str, e_font font) { return text_get_width((const uint8_t*)str, font); }
uint32_t text_get_max_length_for_width(const uint8_t* str, int length, e_font font, unsigned int requested_width, int invert);
void text_ellipsize(uint8_t* str, e_font font, int requested_width);

int text_draw(painter &ctx, const uint8_t* str, int x, int y, e_font font, color color, float scale = 1.f);
int text_draw(const uint8_t* str, int x, int y, e_font font, color color);
inline int text_draw(pcstr str, int x, int y, e_font font, color color) { return text_draw((const uint8_t*)str, x, y, font, color); }
void text_draw_centered(const uint8_t* str, int x, int y, int box_width, e_font font, color color);
inline void text_draw_centered(pcstr str, int x, int y, int box_width, e_font font, color color) { text_draw_centered((const uint8_t*)str, x, y, box_width, font, color); }
inline void text_draw_centered(xstring str, int x, int y, int box_width, e_font font, color color) { text_draw_centered((const uint8_t*)str.c_str(), x, y, box_width, font, color); }
int text_draw_left(pcstr str, int x, int y, e_font font, color color);

int text_draw_number(int value, char prefix, const char* postfix, int x_offset, int y_offset, e_font font);
int text_draw_number_colored(int value, char prefix, const char* postfix, int x_offset, int y_offset, e_font font,
  color color);

int text_draw_multiline(xstring str, vec2i offset, int box_width, e_font font, uint32_t color);
int text_draw_multiline_centered(xstring str, vec2i offset, int box_width, e_font font, uint32_t color);
int text_measure_multiline(pcstr str, int box_width, e_font font);
int text_multiline_height(pcstr str, int box_width, e_font font);
bool text_multiline_cursor_screen_pos(pcstr utf8_full, int cursor_utf8_byte, vec2i text_offset_screen, int box_width, e_font font, vec2i* out_screen);
