#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/building_house.h"
#include "city/map_crime.h"
#include "city/map_malaria_risk.h"
#include "core/calc.h"
#include "core/color.h"
#include "das/das_types.h"
#include "dev/debug.h"
#include "figure/figure.h"
#include "game/localization.h"
#include "graphics/elements/ui.h"
#include "graphics/font.h"
#include "graphics/screen.h"
#include "grid/basin.h"
#include "grid/bridge.h"
#include "grid/floodplain.h"
#include "grid/irrigation_value.h"
#include "grid/terrain.h"
#include "overlays/city_overlay.h"

#include <cstring>

using house_data = building_house::runtime_data_t;

MAKE_TYPE_FACTORY(xstring, xstring);
MAKE_TYPE_FACTORY(HouseData, house_data);
MAKE_TYPE_FACTORY(OverlayView, city_overlay_view);
DAS_BASE_BIND_ENUM_FACTORY(e_font, "Font")
DAS_BASE_BIND_ENUM_CAST(e_font, "Font")

namespace {

    struct das_overlay_bindings {
        template <auto Field>
        static int32_t house_value(const house_data& house) {
            return (int32_t)(house.*Field);
        }

        template <auto Field>
        static int32_t building_value(const building& b) {
            return (int32_t)(b.*Field);
        }

        static house_data* view_house(const city_overlay_view& view) {
            if (!view.b || !view.b->is_valid()) {
                return nullptr;
            }
            building_house* house = view.b->dcast_house();
            return house ? &house->runtime_data() : nullptr;
        }

        static void view_add_row(city_overlay_view& view, const char* label, const char* value) {
            view.rows.push_back({xstring(label ? label : ""), xstring(value ? value : "")});
        }

        static void view_draw_debug_text(const city_overlay_view& view, const char* text, uint32_t text_color) {
            ui::text_abs(text ? text : "", view.pixel + vec2i{15, 15}, FONT_SMALL_OUTLINED, text_color);
        }

        static void begin_widget(das::int2 pos) { ui::begin_widget({pos.x, pos.y}); }
        static void end_widget() { ui::end_widget(); }
        static void fill_rect(das::int2 pos, das::int2 size, uint32_t color) {
            ui::fill_rect({pos.x, pos.y}, {size.x, size.y}, color);
        }
        static void border(das::int2 pos, das::int2 size, uint32_t color) {
            ui::border({pos.x, pos.y}, {size.x, size.y}, color);
        }
        static void label_colored(const char* text, das::int2 pos, e_font font, uint32_t color) {
            ui::label_colored(text ? text : "", {pos.x, pos.y}, font, color);
        }

        static bool overlay_debug_text() { return debug_render_mode() == e_debug_render_overlay_add; }

        static bool building_valid(const building& b) { return b.is_valid(); }
        static bool building_placed(const building& b) { return b.is_placed(); }
        static bool building_has_plague(const building& b) { return b.has_plague; }
        static bool building_fire_proof(const building& b) { return !!b.fire_proof; }
        static e_building_type building_type(const building& b) { return b.type; }
        static building* building_main(const building& b) { return const_cast<building&>(b).main(); }
        static int32_t building_crime_influence(const building& b) { return b.params().crime.to_influence().value; }

        static int32_t building_house_good(const building& b, int32_t slot) {
            const building_house* house = const_cast<building&>(b).dcast_house();
            const bool known = house && slot >= 0 && slot < INVENTORY_MAX_GOOD - INVENTORY_MIN_GOOD;
            return known ? house->runtime_data().inventory[INVENTORY_MIN_GOOD + slot] : 0;
        }

        static int32_t building_tax_income_deben(const building& b) {
            building_house* house = const_cast<building&>(b).dcast_house();
            return house ? house->tax_income_deben() : 0;
        }

        static bool figure_valid(const figure& f) { return f.is_valid(); }
        static e_resource figure_resource(const figure& f) { return (e_resource)f.resource_id; }

        static building* placed_building(int32_t id) {
            building* b = id > 0 && id < (int32_t)MAX_BUILDINGS ? building_get(id) : nullptr;
            return b && b->is_placed() ? b : nullptr;
        }

        static building* figure_home_building(const figure& f) { return placed_building(f.home_building_id); }
        static building* figure_destination_building(const figure& f) {
            return placed_building(f.destination_building_id);
        }

        static int32_t tile_crime(const tile2i& tile) { return crime().get(tile); }
        static int32_t tile_malaria_risk(const tile2i& tile) { return malaria_risk().get(tile); }
        static int32_t tile_irrigation(const tile2i& tile) { return irrigation_value().get(tile); }
        static int32_t tile_farm_fertility(const tile2i& tile) { return map_get_fertility_for_farm(tile); }
        static bool tile_is_bridge(const tile2i& tile) { return map_is_bridge(tile); }
        static bool tile_in_sealed_basin(const tile2i& tile) { return map_basin_is_sealed_at(tile); }
        static bool tile_near_basin(const tile2i& tile) { return map_basin_adjacent_id(tile) != 0; }

        static int32_t percentage(int32_t value, int32_t total) { return calc_percentage<int>(value, total); }
        static uint32_t green_to_red(int32_t percent) { return color_from_green_to_red(percent); }

        static char* loc_id(int32_t group, int32_t id, das::Context* ctx, das::LineInfoArg* at) {
            pcstr text = localization().get_string(group, id);
            return text ? ctx->allocateString(text, (uint32_t)strlen(text), at) : nullptr;
        }

        static char* loc_key(const char* key, das::Context* ctx, das::LineInfoArg* at) {
            const xstring text = localization().xtext_from_key(xstring(key ? key : ""));
            return ctx->allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), at);
        }
    };

} // namespace

namespace das {

    struct HouseDataAnnotation : ManagedStructureAnnotation<house_data, false, false> {
        HouseDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("HouseData", ml) {}
    };

    struct OverlayViewAnnotation : ManagedStructureAnnotation<city_overlay_view, false, false> {
        OverlayViewAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("OverlayView", ml) {
            addField<DAS_BIND_MANAGED_FIELD(b)>("building", "b");
            addField<DAS_BIND_MANAGED_FIELD(f)>("figure", "f");
            addField<DAS_BIND_MANAGED_FIELD(tile)>("tile", "tile");
            addField<DAS_BIND_MANAGED_FIELD(tooltip)>("tooltip", "tooltip");
        }
    };

    template <auto Field>
    static void add_house_value(Module& module, ModuleLibrary& lib, const char* name) {
        addExtern<DAS_BIND_FUN(das_overlay_bindings::house_value<Field>)>(module, lib, name, SideEffects::none,
          "das_overlay_bindings::house_value")
          ->args({"house"});
    }

    template <auto Field>
    static void add_building_value(Module& module, ModuleLibrary& lib, const char* name) {
        addExtern<DAS_BIND_FUN(das_overlay_bindings::building_value<Field>)>(module, lib, name,
          SideEffects::accessExternal, "das_overlay_bindings::building_value")
          ->args({"b"});
    }

} // namespace das

const std::array<das_hook_spec, DAS_OVERLAY_HOOKS> das_overlay_hook_specs = {{
  {"config", 0, "city_overlay_params"},
  {"tile_tooltip", 0},
  {"building_tooltip", 0},
  {"column_height", 0, nullptr, das::Type::tInt},
  {"column_color", 0, nullptr, das::Type::tInt},
  {"show_figure", 0, nullptr, das::Type::tBool},
  {"show_building", 0, nullptr, das::Type::tBool},
  {"building_mask", 0, nullptr, das::Type::tUInt},
  {"draw_custom_top", 0},
}};

const das_es_kind das_overlay_es = {2, "overlay", "OverlayView", "o", "overlay", "overlays", "OVERLAY_", OVERLAY_SIZE,
  [](int type) { return e_overlay_tokens.name((e_overlay)type); }, das_overlay_hook_specs.data(), DAS_OVERLAY_HOOKS,
  nullptr};

void das_bind_overlays(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_overlay_bindings;
    const auto read = SideEffects::accessExternal;

    module.addAnnotation(new HouseDataAnnotation(lib));
    module.addAnnotation(new OverlayViewAnnotation(lib));

    addConstant(module, "COLUMN_NONE", (int32_t)COLUMN_TYPE_NONE);
    addConstant(module, "COLOR_MASK_NONE", (uint32_t)COLOR_MASK_NONE);
    addConstant(module, "COLOR_LIGHT_BLUE", (uint32_t)COLOR_LIGHT_BLUE);
    addConstant(module, "COLOR_LIGHT_GREEN", (uint32_t)COLOR_LIGHT_GREEN);
    addConstant(module, "COLOR_LIGHT_RED", (uint32_t)COLOR_LIGHT_RED);
    addConstant(module, "COLOR_YELLOW", (uint32_t)COLOR_YELLOW);
    addConstant(module, "COLOR_TOOLTIP_FILL", (uint32_t)COLOR_TOOLTIP_FILL);
    addConstant(module, "COLOR_TOOLTIP_BORDER", (uint32_t)COLOR_TOOLTIP_BORDER);
    addConstant(module, "COLOR_TOOLTIP_TEXT", (uint32_t)COLOR_TOOLTIP_TEXT);
    addConstant(module, "TERRAIN_ACCESS_RAMP", (int32_t)TERRAIN_ACCESS_RAMP);

    add_house_value<&house_data::population>(module, lib, ".`population");
    add_house_value<&house_data::booth_juggler>(module, lib, ".`booth_juggler");
    add_house_value<&house_data::bandstand_juggler>(module, lib, ".`bandstand_juggler");
    add_house_value<&house_data::bandstand_musician>(module, lib, ".`bandstand_musician");
    add_house_value<&house_data::pavillion_musician>(module, lib, ".`pavillion_musician");
    add_house_value<&house_data::pavillion_dancer>(module, lib, ".`pavillion_dancer");
    add_house_value<&house_data::senet_player>(module, lib, ".`senet_player");
    add_house_value<&house_data::zookeeper>(module, lib, ".`zookeeper");
    add_house_value<&house_data::magistrate>(module, lib, ".`magistrate");
    add_house_value<&house_data::school>(module, lib, ".`school");
    add_house_value<&house_data::library>(module, lib, ".`library");
    add_house_value<&house_data::academy>(module, lib, ".`academy");
    add_house_value<&house_data::education>(module, lib, ".`education");
    add_house_value<&house_data::entertainment>(module, lib, ".`entertainment");
    add_house_value<&house_data::apothecary>(module, lib, ".`apothecary");
    add_house_value<&house_data::dentist>(module, lib, ".`dentist");
    add_house_value<&house_data::mortuary>(module, lib, ".`mortuary");
    add_house_value<&house_data::physician>(module, lib, ".`physician");
    add_house_value<&house_data::health>(module, lib, ".`health");
    add_house_value<&house_data::temple_osiris>(module, lib, ".`temple_osiris");
    add_house_value<&house_data::temple_ra>(module, lib, ".`temple_ra");
    add_house_value<&house_data::temple_ptah>(module, lib, ".`temple_ptah");
    add_house_value<&house_data::temple_seth>(module, lib, ".`temple_seth");
    add_house_value<&house_data::temple_bast>(module, lib, ".`temple_bast");
    add_house_value<&house_data::num_gods>(module, lib, ".`num_gods");
    add_house_value<&house_data::bazaar_access>(module, lib, ".`bazaar_access");
    add_house_value<&house_data::crime_risk>(module, lib, ".`crime_risk");
    add_house_value<&house_data::tax_coverage>(module, lib, ".`tax_coverage");

    add_building_value<&building::common_health>(module, lib, ".`common_health");
    add_building_value<&building::disease_days>(module, lib, ".`disease_days");
    add_building_value<&building::malaria_risk>(module, lib, ".`malaria_risk");
    add_building_value<&building::houses_covered>(module, lib, ".`houses_covered");
    addExtern<DAS_BIND_FUN(B::building_valid)>(module, lib, ".`valid", read, "B::building_valid")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_placed)>(module, lib, ".`placed", read, "B::building_placed")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_has_plague)>(module, lib, ".`has_plague", read, "B::building_has_plague")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_fire_proof)>(module, lib, ".`fire_proof", read, "B::building_fire_proof")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_type)>(module, lib, ".`building_type", read, "B::building_type")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_main)>(module, lib, ".`main", read, "B::building_main")->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_crime_influence)>(module, lib, ".`crime_influence", read,
      "B::building_crime_influence")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::building_house_good)>(module, lib, "house_good", read, "B::building_house_good")
      ->args({"b", "slot"});
    addExtern<DAS_BIND_FUN(B::building_tax_income_deben)>(module, lib, ".`tax_income_deben", read,
      "B::building_tax_income_deben")
      ->args({"b"});

    addExtern<DAS_BIND_FUN(B::figure_valid)>(module, lib, ".`valid", read, "B::figure_valid")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_resource)>(module, lib, ".`resource", read, "B::figure_resource")->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_home_building)>(module, lib, ".`home_building", read, "B::figure_home_building")
      ->args({"f"});
    addExtern<DAS_BIND_FUN(B::figure_destination_building)>(module, lib, ".`destination_building", read,
      "B::figure_destination_building")
      ->args({"f"});

    addExtern<DAS_BIND_FUN(B::view_house)>(module, lib, ".`house", read, "B::view_house")->args({"o"});
    addExtern<DAS_BIND_FUN(B::view_add_row)>(module, lib, "add_row", SideEffects::modifyArgument, "B::view_add_row")
      ->args({"o", "label", "value"});
    addExtern<DAS_BIND_FUN(B::view_draw_debug_text)>(module, lib, "draw_debug_text", SideEffects::modifyExternal,
      "B::view_draw_debug_text")
      ->args({"o", "text", "color"});
    addExtern<DAS_BIND_FUN(B::overlay_debug_text)>(module, lib, "overlay_debug_text", read, "B::overlay_debug_text");

    const auto draw = SideEffects::modifyExternal;
    addExtern<DAS_BIND_FUN(B::begin_widget)>(module, lib, "begin_widget", draw, "B::begin_widget")->args({"pos"});
    addExtern<DAS_BIND_FUN(B::end_widget)>(module, lib, "end_widget", draw, "B::end_widget");
    addExtern<DAS_BIND_FUN(B::fill_rect)>(module, lib, "fill_rect", draw, "B::fill_rect")
      ->args({"pos", "size", "color"});
    addExtern<DAS_BIND_FUN(B::border)>(module, lib, "border", draw, "B::border")->args({"pos", "size", "color"});
    addExtern<DAS_BIND_FUN(B::label_colored)>(module, lib, "label_colored", draw, "B::label_colored")
      ->args({"text", "pos", "font", "color"});
    addExtern<DAS_BIND_FUN(screen_height)>(module, lib, "screen_height", read, "screen_height");

    addExtern<DAS_BIND_FUN(B::tile_crime)>(module, lib, "crime", read, "B::tile_crime")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_malaria_risk)>(module, lib, "malaria_risk", read, "B::tile_malaria_risk")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_irrigation)>(module, lib, "irrigation", read, "B::tile_irrigation")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_farm_fertility)>(module, lib, "farm_fertility", read, "B::tile_farm_fertility")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_is_bridge)>(module, lib, "is_bridge", read, "B::tile_is_bridge")->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_in_sealed_basin)>(module, lib, "in_sealed_basin", read, "B::tile_in_sealed_basin")
      ->args({"tile"});
    addExtern<DAS_BIND_FUN(B::tile_near_basin)>(module, lib, "near_basin", read, "B::tile_near_basin")->args({"tile"});

    addExtern<DAS_BIND_FUN(B::percentage)>(module, lib, "calc_percentage", SideEffects::none, "B::percentage")
      ->args({"value", "total"});
    addExtern<DAS_BIND_FUN(B::green_to_red)>(module, lib, "color_from_green_to_red", SideEffects::none,
      "B::green_to_red")
      ->args({"percent"});
    addExtern<DAS_BIND_FUN(B::loc_id)>(module, lib, "loc", read, "B::loc_id")->args({"group", "id", "context", "at"});
    addExtern<DAS_BIND_FUN(B::loc_key)>(module, lib, "loc", read, "B::loc_key")->args({"key", "context", "at"});
}
