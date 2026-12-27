#include "empire/empire.h"
#include "empire/empire_city.h"
#include "js/js_game.h"
#include "js/js.h"
#include "js/js_mujs_bound_offset.h"
#include "mujs/jsbuiltin.h"
#include "mujs/jsvalue.h"
#include "mujs/mujs.h"

static js_Object* g_empire_city_proto = nullptr;

static int empire_city_this_id(js_State* J) {
    J->getproperty(J->toobject(0), js_intern("id"));
    const int id = (int)js_tointeger(J, -1);
    js_pop(J, 1);
    return id;
}

static void js_push_empire_city(js_State* J, int id, js_Object* proto) {
    empire_city* cobj_slot = empire().city(id);
    if (!cobj_slot || !cobj_slot->in_use) {
        id = -1;
        cobj_slot = nullptr;
    }
    js_pushobject(J, jsV_newobject(J, JS_COBJECT, proto));
    js_pushnumber(J, (double)id);
    js_setproperty(J, -2, js_intern("id"));
    J->set_cobj_ptr(cobj_slot);
}

static void empire_city_proto_toString(js_State* J) {
    bstring64 buf;
    buf.printf("EmpireCity(%d)", empire_city_this_id(J));
    J->pushstring(buf.c_str());
}

static void jsB_new_EmpireCity(js_State* J) {
    const int id = J->gettop() > 1 ? (int)js_tointeger(J, 1) : 0;
    js_push_empire_city(J, id, g_empire_city_proto);
}

void js_register_empire_city_proto(js_State* J) {
    g_empire_city_proto = jsV_newobject(J, JS_COBJECT, J->Object_prototype);
    js_pushobject(J, g_empire_city_proto);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, in_use);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, is_open);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, is_sea_trade);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, months_under_siege);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, type);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, cost_to_open);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, name_id);
    JS_REGISTER_BOUND_OFFSET_MEMBER_LIT(J, empire_city, route_id);

    jsB_propf(J, js_intern("EmpireCity.prototype.toString"), empire_city_proto_toString, 0);

    J->newcconstructor(jsB_new_EmpireCity, jsB_new_EmpireCity, js_intern("EmpireCity"), 1);
    js_defglobal(J, js_intern("EmpireCity"), JS_DONTENUM);
}
