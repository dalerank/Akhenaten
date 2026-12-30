#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "empire/empire.h"
#include "empire/empire_map.h"
#include "empire/empire_markers.h"
#include "empire/empire_object.h"
#include "empire/empire_traders.h"
#include "core/color.h"
#include "graphics/elements/ui.h"
#include "graphics/image.h"
#include "input/input.h"
#include "input/scroll.h"
#include "scenario/distant_battle.h"
#include "scenario/empire.h"

DAS_BASE_BIND_ENUM_FACTORY(e_empire_city, "EmpireCity")
DAS_BASE_BIND_ENUM_CAST(e_empire_city, "EmpireCity")
DAS_BASE_BIND_ENUM_FACTORY(e_empire_object, "EmpireObject")
DAS_BASE_BIND_ENUM_CAST(e_empire_object, "EmpireObject")
DAS_BASE_BIND_ENUM_FACTORY(e_empire_marker_kind, "EmpireMarkerKind")
DAS_BASE_BIND_ENUM_CAST(e_empire_marker_kind, "EmpireMarkerKind")

MAKE_TYPE_FACTORY(TradeCity, empire_city);
MAKE_TYPE_FACTORY(EmpireMapObject, full_empire_object);
MAKE_TYPE_FACTORY(EmpireTrader, empire_trader);
MAKE_TYPE_FACTORY(EmpireMarker, empire_marker_t);
MAKE_TYPE_FACTORY(DistantBattle, distant_battles_t::battle_state_t);

namespace {

    struct das_empire_bindings {
        static das::int2 to_das(vec2i p) { return {p.x, p.y}; }

        static char* copy(const xstring& text, das::Context* ctx, das::LineInfoArg* at) {
            return text.empty() ? nullptr : ctx->allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), at);
        }

        static int32_t map_object_count() { return empire_t::MAX_MAP_OBJECTS; }
        static const full_empire_object& map_object(int32_t index) {
            static const full_empire_object none{};
            const full_empire_object* object = empire().ref_full_object(index);
            return object ? *object : none;
        }
        static bool object_in_use(const full_empire_object& o) { return o.in_use != 0; }
        static e_empire_object object_kind(const full_empire_object& o) { return (e_empire_object)o.obj.type; }
        static int32_t object_travel_months(const full_empire_object& o) { return o.obj.distant_battle_travel_months; }
        static das::int2 object_pos(const full_empire_object& o) {
            return to_das(scenario_empire_is_expanded() ? o.obj.expanded_pos : o.obj.pos);
        }
        static int32_t object_image(const full_empire_object& o) {
            return scenario_empire_is_expanded() ? o.obj.expanded_image_id : o.obj.image_id;
        }
        static int32_t object_name_id(const full_empire_object& o) { return o.city_name_id; }
        static char* object_text_key(const full_empire_object& o, das::Context* ctx, das::LineInfoArg* at) {
            return copy(o.text_key, ctx, at);
        }

        static const empire_city& trade_city(int32_t id) {
            static const empire_city none{};
            const empire_city* city = empire().city(id);
            return city ? *city : none;
        }
        static void open_trade_route(int32_t id) {
            empire_city* city = empire().city(id);
            if (!city || !city->in_use) {
                return;
            }
            city->is_open = true;
            if (full_empire_object* object = empire().ref_full_object(city->empire_object_id)) {
                object->trade_route_open = 1;
            }
        }
        static int32_t object_city(int32_t object) { return empire().get_city_for_object(object); }
        static das::int2 city_pos(int32_t id) {
            const empire_city* city = empire().city(id);
            const empire_object* object = city ? city->get_empire_object() : nullptr;
            return object ? to_das(object->pos) : das::int2(0, 0);
        }
        static bool city_in_use(const empire_city& c) { return c.in_use != 0; }
        static int32_t city_name_id(const empire_city& c) { return c.name_id; }
        static int32_t city_open_cost(const empire_city& c) { return c.cost_to_open; }
        static bool city_sieged(const empire_city& c) { return c.is_sieged(); }
        static bool city_can_trade(const empire_city& c) { return c.can_trade(); }
        static int32_t city_image(const empire_city& c) {
            return empire_city_images.image_id(c.type, scenario_empire_is_expanded());
        }
        static bool city_buys(const empire_city& c, e_resource r) { return c.buys_resource[r]; }
        static bool city_sells(const empire_city& c, e_resource r) { return c.sells_resource[r]; }
        static int32_t city_trade_limit(const empire_city& c, e_resource r) { return c.get_route().limit(r); }
        static int32_t city_traded(const empire_city& c, e_resource r) { return c.get_route().traded(r); }

        static int32_t trader_count() { return (int32_t)empire_traders().traders.size(); }
        static const empire_trader& trader(int32_t index) { return empire_traders().traders[index]; }
        static das::int2 trader_pos(const empire_trader& t) { return to_das(t.current_position); }
        static bool trader_faces_left(const empire_trader& t) { return t.faces_left(); }

        static const empire_marker_t& marker(int32_t index) { return empire_markers().markers[index]; }
        static das::int2 marker_pos(const empire_marker_t& m) { return to_das(m.pos); }

        static const distant_battles_t::battle_state_t& distant_battle() { return distant_battles().battle; }
        static das::int2 dispatched_army_pos() { return to_das(distant_battles().dispatched_army.pos); }
        static bool army_dispatched() {
            return distant_battles().dispatched_army.state != dispatched_army_t::state_inactive;
        }

        static das::int3 image_animation(int32_t image) {
            const image_t* img = image_get(image);
            return img ? das::int3(img->animation.speed_id, img->animation.sprite_offset.x,
                           img->animation.sprite_offset.y)
                       : das::int3(0, 0, 0);
        }

        static das::int2 mouse_pos() { return to_das(input::mouse_pos()); }
        static bool mouse_is_touch() { return input::is_touch(); }
        static bool mouse_down(int32_t button) { return input::down((input::mouse_button)button); }
        static bool mouse_pressed(int32_t button) { return input::pressed((input::mouse_button)button); }
        static bool mouse_released(int32_t button) {
            return input::released((input::mouse_button)button) && !input::taken_by_ui((input::mouse_button)button);
        }
        static int32_t drag_min_delta() { return scroll_state().config.drag_min_delta; }
    };

} // namespace

namespace das {

    struct TradeCityAnnotation : ManagedStructureAnnotation<empire_city, false, false> {
        TradeCityAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("TradeCity", ml) {
            addField<DAS_BIND_MANAGED_FIELD(type)>("kind", "type");
            addField<DAS_BIND_MANAGED_FIELD(route_id)>("route_id", "route_id");
            addField<DAS_BIND_MANAGED_FIELD(is_open)>("is_open", "is_open");
            addField<DAS_BIND_MANAGED_FIELD(is_sea_trade)>("is_sea_trade", "is_sea_trade");
        }
    };

    struct EmpireMapObjectAnnotation : ManagedStructureAnnotation<full_empire_object, false, false> {
        EmpireMapObjectAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EmpireMapObject", ml) {}
    };

    struct EmpireTraderAnnotation : ManagedStructureAnnotation<empire_trader, false, false> {
        EmpireTraderAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EmpireTrader", ml) {
            addField<DAS_BIND_MANAGED_FIELD(is_ship)>("is_ship", "is_ship");
            addField<DAS_BIND_MANAGED_FIELD(is_active)>("is_active", "is_active");
        }
    };

    struct EmpireMarkerAnnotation : ManagedStructureAnnotation<empire_marker_t, false, false> {
        EmpireMarkerAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EmpireMarker", ml) {
            addField<DAS_BIND_MANAGED_FIELD(event_id)>("event_id", "event_id");
            addField<DAS_BIND_MANAGED_FIELD(kind)>("kind", "kind");
            addField<DAS_BIND_MANAGED_FIELD(by_sea)>("by_sea", "by_sea");
        }
    };

    struct DistantBattleAnnotation : ManagedStructureAnnotation<distant_battles_t::battle_state_t, false, false> {
        DistantBattleAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("DistantBattle", ml) {
            addField<DAS_BIND_MANAGED_FIELD(city)>("city", "city");
            addField<DAS_BIND_MANAGED_FIELD(months_until_battle)>("months_until_battle", "months_until_battle");
            addField<DAS_BIND_MANAGED_FIELD(egyptian_months_to_travel_forth)>("months_to_travel_forth",
              "egyptian_months_to_travel_forth");
            addField<DAS_BIND_MANAGED_FIELD(egyptian_months_to_travel_back)>("months_to_travel_back",
              "egyptian_months_to_travel_back");
            addField<DAS_BIND_MANAGED_FIELD(egyptian_months_traveled)>("months_traveled", "egyptian_months_traveled");
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_empire_read(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args) {
        addExtern<FuncT, fn>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

    template <typename FuncT, FuncT fn>
    static void add_empire_ref(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

} // namespace das

void das_bind_empire(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_empire_bindings;

    module.addAnnotation(new TradeCityAnnotation(lib));
    module.addAnnotation(new EmpireMapObjectAnnotation(lib));
    module.addAnnotation(new EmpireTraderAnnotation(lib));
    module.addAnnotation(new EmpireMarkerAnnotation(lib));
    module.addAnnotation(new DistantBattleAnnotation(lib));

    addConstant(module, "MOUSE_LEFT", (int32_t)input::mouse_button::left);
    addConstant(module, "MOUSE_RIGHT", (int32_t)input::mouse_button::right);
    addConstant(module, "MOUSE_MIDDLE", (int32_t)input::mouse_button::middle);
    addConstant(module, "DRAG_TOUCH", (int32_t)scroll_t::drag_source::touch);
    addConstant(module, "DRAG_MIDDLE_MOUSE", (int32_t)scroll_t::drag_source::middle_mouse_pan);
    addConstant(module, "UI_MIRRORED", (int32_t)UiFlags_Mirrored);
    addConstant(module, "UI_OUTLINE", (int32_t)UiFlags_Outline);
    addConstant(module, "COLOR_FONT_DARK_RED", (uint32_t)COLOR_FONT_DARK_RED);
    addConstant(module, "COLOR_FONT_SHITTY_BROWN", (uint32_t)COLOR_FONT_SHITTY_BROWN);

    add_empire_read<DAS_BIND_FUN(B::map_object_count)>(module, lib, "empire_object_count", {});
    add_empire_ref<DAS_BIND_FUN(B::map_object)>(module, lib, "empire_object", {"index"});
    add_empire_read<DAS_BIND_FUN(B::object_in_use)>(module, lib, ".`in_use", {"o"});
    add_empire_read<DAS_BIND_FUN(B::object_kind)>(module, lib, ".`kind", {"o"});
    add_empire_read<DAS_BIND_FUN(B::object_travel_months)>(module, lib, ".`travel_months", {"o"});
    add_empire_read<DAS_BIND_FUN(B::object_pos)>(module, lib, ".`pos", {"o"});
    add_empire_read<DAS_BIND_FUN(B::object_image)>(module, lib, ".`image", {"o"});
    add_empire_read<DAS_BIND_FUN(B::object_name_id)>(module, lib, ".`name_id", {"o"});
    add_empire_read<DAS_BIND_FUN(B::object_text_key)>(module, lib, ".`text_key", {"o", "context", "at"});

    add_empire_ref<DAS_BIND_FUN(B::trade_city)>(module, lib, "trade_city", {"id"});
    addExtern<DAS_BIND_FUN(B::open_trade_route)>(module, lib, "open_trade_route", SideEffects::modifyExternal,
      "B::open_trade_route")
      ->args({"city"});
    add_empire_read<DAS_BIND_FUN(B::object_city)>(module, lib, "empire_object_city", {"index"});
    add_empire_read<DAS_BIND_FUN(B::city_pos)>(module, lib, "empire_city_pos", {"id"});
    add_empire_read<DAS_BIND_FUN(B::city_in_use)>(module, lib, ".`in_use", {"c"});
    add_empire_read<DAS_BIND_FUN(B::city_name_id)>(module, lib, ".`name_id", {"c"});
    add_empire_read<DAS_BIND_FUN(B::city_open_cost)>(module, lib, ".`cost_to_open", {"c"});
    add_empire_read<DAS_BIND_FUN(B::city_sieged)>(module, lib, ".`is_sieged", {"c"});
    add_empire_read<DAS_BIND_FUN(B::city_can_trade)>(module, lib, ".`can_trade", {"c"});
    add_empire_read<DAS_BIND_FUN(B::city_image)>(module, lib, ".`image", {"c"});
    add_empire_read<DAS_BIND_FUN(B::city_buys)>(module, lib, "buys", {"c", "resource"});
    add_empire_read<DAS_BIND_FUN(B::city_sells)>(module, lib, "sells", {"c", "resource"});
    add_empire_read<DAS_BIND_FUN(B::city_trade_limit)>(module, lib, "trade_limit", {"c", "resource"});
    add_empire_read<DAS_BIND_FUN(B::city_traded)>(module, lib, "traded", {"c", "resource"});

    add_empire_read<DAS_BIND_FUN(B::trader_count)>(module, lib, "empire_trader_count", {});
    add_empire_ref<DAS_BIND_FUN(B::trader)>(module, lib, "empire_trader", {"index"});
    add_empire_read<DAS_BIND_FUN(B::trader_pos)>(module, lib, ".`pos", {"t"});
    add_empire_read<DAS_BIND_FUN(B::trader_faces_left)>(module, lib, ".`faces_left", {"t"});

    add_empire_ref<DAS_BIND_FUN(B::marker)>(module, lib, "empire_marker", {"index"});
    add_empire_read<DAS_BIND_FUN(B::marker_pos)>(module, lib, ".`pos", {"m"});

    add_empire_ref<DAS_BIND_FUN(B::distant_battle)>(module, lib, "distant_battle", {});
    add_empire_read<DAS_BIND_FUN(B::army_dispatched)>(module, lib, "army_dispatched", {});
    add_empire_read<DAS_BIND_FUN(B::dispatched_army_pos)>(module, lib, "dispatched_army_pos", {});

    add_empire_read<DAS_BIND_FUN(B::image_animation)>(module, lib, "image_animation", {"image"});
    add_empire_read<DAS_BIND_FUN(B::mouse_pos)>(module, lib, "mouse_pos", {});
    add_empire_read<DAS_BIND_FUN(B::mouse_is_touch)>(module, lib, "mouse_is_touch", {});
    add_empire_read<DAS_BIND_FUN(B::mouse_down)>(module, lib, "mouse_down", {"button"});
    add_empire_read<DAS_BIND_FUN(B::mouse_pressed)>(module, lib, "mouse_pressed", {"button"});
    add_empire_read<DAS_BIND_FUN(B::mouse_released)>(module, lib, "mouse_released", {"button"});
    add_empire_read<DAS_BIND_FUN(B::drag_min_delta)>(module, lib, "drag_min_delta", {});
}
