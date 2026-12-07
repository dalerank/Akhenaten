#include "js_constants.h"

#include "js_defines.h"
#include "js_game.h"
#include "input/hotkey.h"
#include "mujs/mujs.h"
#include "window/file_dialog_common.h"
#include "app/game.h"
#include "game/session.h"
#include "game/resource.h"
#include "game/mission.h"
#include "overlays/city_overlay.h"
#include "building/building.h"
#include "building/construction/build_planner.h"
#include "graphics/image_desc.h"
#include "graphics/image_groups.h"
#include "scenario/scenario.h"
#include "scenario/scenario_event_manager.h"
#include "graphics/font.h"
#include "graphics/screenshot.h"
#include "figure/figure.h"
#include "city/constants.h"
#include "city/city_kingdome_relations.h"
#include "sound/sound_city.h"
#include "game/gods.h"
#include "figuretype/figure_law_walker.h"
#include "figuretype/figure_physician.h"
#include "figuretype/figure_water_carrier.h"
#include "figuretype/figure_war_ship.h"
#include "figuretype/figure_transport_ship.h"
#include "figuretype/figure_worker.h"
#include "city/city_floods.h"
#include "grid/terrain.h"
#include "grid/water_supply.h"
#include "city/labor_category.h"
#include "graphics/color.h"
#include "input/keys.h"

e_advisor_tokens_t ANK_CONFIG_ENUM(e_advisor_tokens);
e_trade_status_tokens_t ANK_CONFIG_ENUM(e_trade_status_tokens);
e_labor_category_tokens_t ANK_CONFIG_ENUM(e_labor_category_tokens);
e_planner_rules_t ANK_CONFIG_ENUM(e_planner_rules);

js_State* js_vm_state();
#define _R(name)            \
    js_pushnumber(J, name); \
    js_setglobal(J, #name);
void js_register_game_constants(js_State* J) {
    _R(FILE_TYPE_SAVED_GAME)
    _R(FILE_TYPE_SCENARIO)
    _R(e_session_none)
    _R(e_session_mission)
    _R(e_session_save)
    _R(e_session_custom_map)
    _R(e_scenario_normal)
    _R(e_scenario_selected)
    _R(e_scenario_custom_map)
    _R(SCENARIO_NUBT)
    _R(GOD_UNKNOWN)

    // cause it vacant lot id also
    _R(BUILDING_HOUSE_VACANT_LOT)

    // coz it is eqaul to RESOURCE_MAX
    _R(RESOURCE_DEBEN)
    _R(RESOURCE_TROOPS)
    _R(RESOURCE_WATER)
    // NONE/INVALID = -1; rest via e_labor_category_tokens
    _R(LABOR_CATEGORY_NONE)

    _R(COLOR_FONT_RED)
    _R(COLOR_FONT_BLUE)
    _R(COLOR_FONT_YELLOW)
    _R(COLOR_FONT_ORANGE)
    _R(COLOR_FONT_ORANGE_LIGHT)
    _R(COLOR_FONT_LIGHT_GRAY)
    _R(COLOR_FONT_MEDIUM_GRAY)
    _R(COLOR_FONT_DARK_RED)
    _R(COLOR_FONT_SHITTY_BROWN)
    _R(COLOR_FONT_PLAIN)
    _R(COLOR_FONT_SHADOW)
    _R(COLOR_BLACK)
    _R(COLOR_BLUE)
    _R(COLOR_LIGHT_BLUE)
    _R(COLOR_RED)
    _R(COLOR_GREEN)
    _R(COLOR_YELLOW)
    _R(COLOR_WHITE)
    _R(COLOR_MASK_NONE)
    _R(COLOR_MASK_BLUE)
    _R(COLOR_MASK_GREEN)
    _R(COLOR_MASK_RED)
    _R(COLOR_MASK_RED_30)
    _R(COLOR_MASK_GREEN_30)
    _R(COLOR_MASK_AMBER)
    _R(COLOR_MASK_LEGION_HIGHLIGHT)
    _R(COLOR_TOOLTIP_FILL)
    _R(COLOR_TOOLTIP_BORDER)
    _R(COLOR_TOOLTIP_TEXT)

    _R(KEY_NONE)
    _R(KEY_ENTER)
    _R(KEY_ESCAPE)
    _R(HOTKEY_MAX_ITEMS)
    _R(KEY_MOD_NONE)
    _R(KEY_MOD_SHIFT)
    _R(KEY_MOD_CTRL)
    _R(KEY_MOD_ALT)
    _R(KEY_MOD_GUI)

    _R(CAN_PLACE)
    _R(CAN_NOT_PLACE)
    _R(CAN_NOT_BUT_GREEN)

    _R(SCREENSHOT_FULL_CITY)
    _R(SCREENSHOT_DISPLAY)
    _R(SCREENSHOT_MINIMAP)

    _R(BUILDING_SLOT_SERVICE)
    _R(BUILDING_SLOT_CARTPUSHER)
    _R(BUILDING_SLOT_MARKET_BUYER)
    _R(BUILDING_SLOT_LABOR_SEEKER)
    _R(BUILDING_SLOT_MARKET_BUYER_2)
    _R(BUILDING_SLOT_JUGGLER)
    _R(BUILDING_SLOT_DRUNKARD)
    _R(BUILDING_SLOT_MUSICIAN)
    _R(BUILDING_SLOT_DANCER)
    _R(BUILDING_SLOT_PRIEST)
    _R(BUILDING_SLOT_IMMIGRANT)
    _R(BUILDING_SLOT_HOMELESS)
    _R(BUILDING_SLOT_GOVERNOR)
    _R(BUILDING_SLOT_HUNTER)
    _R(BUILDING_SLOT_BOAT)
    _R(BUILDING_SLOT_BALLISTA)
    _R(BUILDING_SLOT_CARTPUSHER_2)

    _R(ACTION_8_RECALCULATE)
    _R(ACTION_10_ROAMER_GOING)
    _R(ACTION_125_ROAMER_ROAMING)
    _R(ACTION_126_ROAMER_RETURNING)
    _R(ACTION_60_PHYSICIAN_CREATED)
    _R(ACTION_70_LAW_WALKER_CREATED)
    _R(ACTION_72_WATER_CARRIER_ROAMING)
    _R(ACTION_9_WORKER_CREATED)
    _R(ACTION_8_LABORER_IDLE)
    _R(ACTION_9_LABORER_GOING_OUT)
    _R(ACTION_10_LABORER_TO_FARM)
    _R(ACTION_13_LABORER_RETURNING)
    _R(ACTION_15_LABORER_TO_STORAGE_YARD)
    _R(ACTION_16_LABORER_AT_STORAGE_YARD)
    _R(ACTION_17_LABORER_TO_PYRAMID)
    _R(ACTION_18_LABORER_CLIMB_RAMP)
    _R(ACTION_19_LABORER_TO_MASON)
    _R(ACTION_20_LABORER_WALK_TO_MASON)
    _R(ACTION_21_LABORER_TO_LEVEL_TILE)
    _R(ACTION_22_LABORER_LEVEL_WORK)
    _R(ACTION_29_LABORER_DELIVERED)
    _R(ACTION_30_LABORER_SLED_AT_RAMP)
    _R(ACTION_8_WARSHIP_WAITING)
    _R(ACTION_9_WARSHIP_STRAIGHT)
    _R(ACTION_10_WARSHIP_HUNTING)
    _R(ACTION_11_WARSHIP_SAILING)
    _R(ACTION_12_WARSHIP_EVADING)
    _R(ACTION_13_WARSHIP_GOING_TO_DOCK)
    _R(ACTION_15_WARSHIP_QUEUED_AT_DOCK)
    _R(ACTION_17_WARSHIP_GOING_TO_REQUEST)
    _R(ACTION_18_WARSHIP_AWAY_ON_REQUEST)
    _R(ACTION_19_WARSHIP_RETURNING_FROM_REQUEST)
    _R(ACTION_20_WARSHIP_DOCKED)
    _R(ACTION_23_WARSHIP_PATROLLING)
    _R(ACTION_24_WARSHIP_ATTACKING_SHIP)
    _R(ACTION_211_TRANSPORT_SHIP_WAITING)
    _R(ACTION_212_TRANSPORT_SHIP_GOING_TO_WHARF)
    _R(ACTION_213_TRANSPORT_SHIP_DOCKED)
    _R(ACTION_214_TRANSPORT_SHIP_SAILING)

    _R(FLOOD_STATE_IMMINENT)
    _R(FLOOD_STATE_FLOODING)
    _R(FLOOD_STATE_INUNDATED)
    _R(FLOOD_STATE_CONTRACTING)
    _R(FLOOD_STATE_RESTING)
    _R(FLOOD_STATE_FARMABLE)

    _R(CLIMATE_CENTRAL)
    _R(CLIMATE_NORTHERN)
    _R(CLIMATE_DESERT)

    _R(TERRAIN_NONE)
    _R(TERRAIN_TREE)
    _R(TERRAIN_ROCK)
    _R(TERRAIN_WATER)
    _R(TERRAIN_BUILDING)
    _R(TERRAIN_SHRUB)
    _R(TERRAIN_GARDEN)
    _R(TERRAIN_ROAD)
    _R(TERRAIN_GROUNDWATER)
    _R(TERRAIN_CANAL)
    _R(TERRAIN_ELEVATION)
    _R(TERRAIN_ACCESS_RAMP)
    _R(TERRAIN_MEADOW)
    _R(TERRAIN_RUBBLE)
    _R(TERRAIN_FOUNTAIN_RANGE)
    _R(TERRAIN_WALL)
    _R(TERRAIN_GATEHOUSE)
    _R(TERRAIN_FLOODPLAIN)
    _R(TERRAIN_FERRY_ROUTE)
    _R(TERRAIN_MARSHLAND)
    _R(TERRAIN_DIKE)
    _R(TERRAIN_ORE)
    _R(TERRAIN_DUNE)
    _R(TERRAIN_ROCK_NEAR_MONUMENT)
    _R(TERRAIN_DEEPWATER)
    _R(TERRAIN_UNK_02)

    _R(TERRAIN_IRRIGATION_RANGE)
    _R(TERRAIN_ROAD_BLOCKED)
    _R(TERRAIN_PLANER_FUTURE)
    _R(TERRAIN_NOT_CLEAR)
    _R(TERRAIN_ALL)

    _R(WELL_NECESSARY)
    _R(WELL_UNNECESSARY_FOUNTAIN)
    _R(WELL_UNNECESSARY_NO_HOUSES)

    _R(MAX_BUILDINGS)
    _R(BUILDING_MAX)

    _R(e_figure_draw_none)
    _R(e_figure_draw_overlay)
    _R(e_figure_draw_routing)
    _R(e_figure_draw_carry)
    _R(e_figure_draw_building)
    _R(e_figure_draw_festival)
    _R(e_figure_cross_country_move)

    for (config::EnumIterator* s = config::EnumIterator::tail; s; s = s->next) {
        s->func({});
    }
}

void js_register_token(int id, pcstr name) {
    if (!name || !*name) {
        return; // skip empty names
    }
    auto J = js_vm_state();
    js_pushnumber(J, id); // Use js_pushnumber instead of js_newnumber to create primitive number
    js_setglobal(J, name);
}

void js_register_menu(js_State* J) {
}
