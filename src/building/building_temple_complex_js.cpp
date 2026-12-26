#include "building_temple_complex.h"

#include "city/city_buildings.h"
#include "js/js_game.h"
#include "mujs/jsvalue.h"
#include "mujs/jsbuiltin.h"

static js_Object *g_temple_complex_proto = nullptr;

static int temple_complex_this_id(js_State *J) {
    J->getproperty(J->toobject(0), js_intern("id"));
    const int id = (int)js_tointeger(J, -1);
    js_pop(J, 1);
    return id;
}

static void temple_complex_proto_has_upgrade(js_State *J) {
    const int bid = temple_complex_this_id(J);
    const int upgrade = J->to<int>(1);
    auto *b = building_get_ex<building_temple_complex>(bid);
    J->push(b ? b->has_upgrade((e_temple_compex_upgrade)upgrade) : false);
}

static void temple_complex_proto_toString(js_State *J) {
    char buf[64];
    snprintf(buf, sizeof buf, "BuildingTempleComplex(%d)", temple_complex_this_id(J));
    J->pushstring(buf);
}

static void jsB_new_BuildingTempleComplex(js_State *J) {
    const int id = J->gettop() > 1 ? (int)js_tointeger(J, 1) : 0;
    building_temple_complex *complex = building_get_ex<building_temple_complex>(id);
    if (!complex) {
        js_pushnull(J);
        return;
    }
    js_pushobject(J, jsV_newobject(J, JS_COBJECT, g_temple_complex_proto));
    js_pushnumber(J, id);
    js_setproperty(J, -2, js_intern("id"));
}

void js_register_temple_complex_building(js_State *J) {
    js_Object *building_proto = js_get_building_prototype();
    g_temple_complex_proto = jsV_newobject(J, JS_COBJECT, building_proto);
    js_pushobject(J, g_temple_complex_proto);

    jsB_propf(J, js_intern("BuildingTempleComplex.prototype.has_upgrade"),          temple_complex_proto_has_upgrade,          1);
    jsB_propf(J, js_intern("BuildingTempleComplex.prototype.toString"),             temple_complex_proto_toString,             0);

    J->newcconstructor(jsB_new_BuildingTempleComplex, jsB_new_BuildingTempleComplex, js_intern("BuildingTempleComplex"), 1);
    js_defglobal(J, js_intern("BuildingTempleComplex"), JS_DONTENUM);
}
