#pragma once

#include "core/xstring.h"

struct js_State;
void js_register_game_constants(js_State *J);
void js_register_menu(js_State *J);

void js_register_token(int id, pcstr name);

template <typename T>
bool js_register_tokens(const T& tokens, void (*sink)(int id, pcstr name) = nullptr) {
    auto put = sink ? sink : &js_register_token;
    for (const auto &btype : tokens.values) {
        put(btype.id, btype.name);
    }
    put(tokens.end_token().id, tokens.end_token().name);
    return true;
}