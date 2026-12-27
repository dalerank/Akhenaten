#include "building/building_bazaar.h"
#include "building/building_das.h"
#include "building/building_farm.h"
#include "building/building_gatehouse.h"
#include "building/building_granary.h"
#include "building/building_house.h"
#include "building/building_static_params.h"
#include "building/building_stonemason_guild.h"
#include "building/construction/build_planner.h"
#include "building/construction/construction_warnings.h"
#include "core/animation.h"
#include "core/archive.h"
#include "core/log.h"
#include "das/das_missions.h"
#include "das/das_vm.h"
#include "das/das_windows.h"
#include "figure/figure_speech.h"
#include "figure/figure_static_params.h"
#include "figure/formation_layout.h"
#include "figuretype/figure_constable.h"
#include "figuretype/figure_enemy_warship.h"
#include "figuretype/figure_festival_priest.h"
#include "figuretype/figure_plagued_citizen.h"
#include "figuretype/figure_priest.h"
#include "figuretype/figure_sled.h"
#include "game/difficulty.h"
#include "graphics/elements/ui_params.h"
#include "scenario/event_phrases.h"
#include "scenario/mission_script.h"
#include "scenario/scenario_invasion.h"

#include <algorithm>
#include <cstring>
#include <string>
#include <tuple>

namespace {

    using overlay_anims_t = std::unordered_map<xstring, building_overlay_anim>;
    using int8_list = svector<int8_t, 6>;
    using vec2i_list = decltype(building_granary::static_params::res_image_offsets);
    using farm_tile_list = decltype(building_farm::farm_params_t::tile_offsets);
    using month_list = decltype(building_farm::farm_params_t::month_harvest);
    using pick_limits = decltype(building_bazaar::static_params::pick_food_below);
    using staff_tier_list = decltype(building_stonemason_guild::static_params::staff_tiers);
    using figure_type_list = decltype(figure_constable::static_params::chased_animals);
    using corpse_frame_list = decltype(figure_plagued_citizen::static_params::corpse_frames);
    using warning_rules = construction_warnings_t::static_params;
    using gatehouse_params = building_decorative_gatehouse::static_params;

    struct config_compare_t {
        pcstr clsid;
        int diffs = 0;

        void report(const std::string& path, const std::string& das_value, const std::string& js_value) {
            diffs++;
            logs::info("[config-compare] %s%s: das=%s js=%s", clsid, path.c_str(), das_value.c_str(), js_value.c_str());
        }

        template <typename T>
        static std::string item_text(const T& item) {
            return std::to_string((int)item);
        }

        static std::string item_text(const vec2i& item) {
            return std::to_string(item.x) + "," + std::to_string(item.y);
        }

        static std::string item_text(const xstring& item) { return item.empty() ? "" : item.c_str(); }

        static std::string image_text(const image_desc& image) {
            return std::to_string(image.pack) + "/" + std::to_string(image.id) + "/" + std::to_string(image.offset)
                   + " " + item_text(image.path);
        }

        template <typename T>
        static std::string list_text(const T& list) {
            std::string text;
            for (const auto& item : list) {
                text += (text.empty() ? "" : " ") + item_text(item);
            }
            return "[" + text + "]";
        }

        template <typename T>
        void compare_rows(const T& a, const T& b, const std::string& path) {
            for (size_t i = 0; i < std::max(a.size(), b.size()); i++) {
                const std::string item = path + "[" + std::to_string(i) + "]";
                if (i >= a.size() || i >= b.size()) {
                    report(item, i < a.size() ? "present" : "missing", i < b.size() ? "present" : "missing");
                    continue;
                }
                compare(config_reflect::reflect<typename T::value_type>::template info<>(), (const uint8_t*)&a[i],
                  (const uint8_t*)&b[i], item);
            }
        }

        template <typename T>
        void compare_list(const T& a, const T& b, const std::string& path) {
            bool same = a.size() == b.size();
            for (size_t i = 0; same && i < a.size(); i++) {
                same = a[i] == b[i];
            }
            if (!same) {
                report(path, list_text(a), list_text(b));
            }
        }

        void compare_unlisted(const animation_t& a, const animation_t& b, const std::string& path) {
            if (a.loop != b.loop) {
                report(path + ".loop", std::to_string(a.loop), std::to_string(b.loop));
            }
            if (a.flags != b.flags) {
                report(path + ".flags", std::to_string(a.flags), std::to_string(b.flags));
            }
            if (a.duration != b.duration) {
                report(path + ".duration", std::to_string(a.duration), std::to_string(b.duration));
            }
        }

        void compare_unlisted(const figure_sound_t& a, const figure_sound_t& b, const std::string& path) {
            if (a.order != b.order) {
                report(path + ".order", std::to_string(a.order), std::to_string(b.order));
            }
        }

        template <typename V, typename M>
        void compare_map(const M& a, const M& b, const std::string& path) {
            for (const auto& [key, value] : a) {
                const std::string item = path + "[" + key.c_str() + "]";
                const auto it = b.find(key);
                if (it == b.end()) {
                    report(item, "present", "missing");
                    continue;
                }
                compare(config_reflect::reflect<V>::template info<>(), (const uint8_t*)&value,
                  (const uint8_t*)&it->second, item);
                compare_unlisted(value, it->second, item);
            }
            for (const auto& [key, value] : b) {
                const bool js_shorthand = !strcmp(key.c_str(), "_pack");
                if (!js_shorthand && a.find(key) == a.end()) {
                    report(path + "[" + key.c_str() + "]", "missing", "present");
                }
            }
        }

        template <typename... T>
        bool compare_lists(const std::type_info& type, const uint8_t* a, const uint8_t* b, const std::string& path) {
            return ((type == typeid(T) && (compare_list(*(const T*)a, *(const T*)b, path), true)) || ...);
        }

        template <typename... T>
        bool compare_tables(const std::type_info& type, const uint8_t* a, const uint8_t* b, const std::string& path) {
            return ((type == typeid(T) && (compare_rows(*(const T*)a, *(const T*)b, path), true)) || ...);
        }

        void compare_container(const config_reflect::field_info& f, const uint8_t* a, const uint8_t* b,
          const std::string& path) {
            using namespace config_reflect;
            if (!f.container) {
                diffs++;
                logs::info("[config-compare] %s%s: not compared (%s)", clsid, path.c_str(), f.custom->name());
                return;
            }

            const container_info& list = *f.container;
            if (list.shape == shape_map) {
                struct pass_t {
                    config_compare_t& self;
                    const container_info& list;
                    const uint8_t* other;
                    const std::string& path;
                    bool das_side;
                } das_pass{*this, list, b, path, true}, js_pass{*this, list, a, path, false};
                const auto visit = [](void* context, pcstr key, const void* item) {
                    const pass_t& pass = *(const pass_t*)context;
                    const std::string item_path = pass.path + "[" + key + "]";
                    const void* other = pass.list.find(pass.other, key);
                    if (!other) {
                        pass.self.report(item_path, pass.das_side ? "present" : "missing",
                          pass.das_side ? "missing" : "present");
                    } else if (pass.das_side) {
                        pass.self.compare_field(pass.list.item, (const uint8_t*)item, (const uint8_t*)other, item_path);
                    }
                };
                list.each(a, &das_pass, visit);
                list.each(b, &js_pass, visit);
                return;
            }

            const size_t das_count = list.count(a);
            const size_t js_count = list.count(b);
            if (das_count != js_count) {
                report(path + ".size", std::to_string(das_count), std::to_string(js_count));
            }
            for (size_t i = 0; i < std::min(das_count, js_count); i++) {
                compare_field(list.item, (const uint8_t*)list.at((void*)a, i), (const uint8_t*)list.at((void*)b, i),
                  path + "[" + std::to_string(i) + "]");
            }
        }

        void compare_custom(const config_reflect::field_info& f, const uint8_t* a, const uint8_t* b,
          const std::string& path) {
            const std::type_info& type = *f.custom;
            if (type == typeid(xstring)) {
                const xstring& xa = *(const xstring*)a;
                const xstring& xb = *(const xstring*)b;
                if (xa != xb && !(xa.empty() && xb.empty())) {
                    report(path, item_text(xa), item_text(xb));
                }
            } else if (type == typeid(vec2i)) {
                const vec2i& va = *(const vec2i*)a;
                const vec2i& vb = *(const vec2i*)b;
                if (va.x != vb.x || va.y != vb.y) {
                    report(path, std::to_string(va.x) + "," + std::to_string(va.y),
                      std::to_string(vb.x) + "," + std::to_string(vb.y));
                }
            } else if (type == typeid(tile2i)) {
                const tile2i& ta = *(const tile2i*)a;
                const tile2i& tb = *(const tile2i*)b;
                if (ta != tb) {
                    report(path, item_text(vec2i{ta.x(), ta.y()}), item_text(vec2i{tb.x(), tb.y()}));
                }
            } else if (type == typeid(image_desc)) {
                const image_desc& ia = *(const image_desc*)a;
                const image_desc& ib = *(const image_desc*)b;
                if (ia.pack != ib.pack || ia.id != ib.id || ia.offset != ib.offset || ia.path != ib.path) {
                    report(path, image_text(ia), image_text(ib));
                }
            } else if (type == typeid(int_dcy)) {
                compare_list(((const int_dcy*)a)->value, ((const int_dcy*)b)->value, path);
            } else if (type == typeid(int8_dcy)) {
                compare_list(((const int8_dcy*)a)->value, ((const int8_dcy*)b)->value, path);
            } else if (type == typeid(int16_dcy)) {
                compare_list(((const int16_dcy*)a)->value, ((const int16_dcy*)b)->value, path);
            } else if (type == typeid(int8_list)) {
                compare_list(*(const int8_list*)a, *(const int8_list*)b, path);
            } else if (type == typeid(vec2i_list)) {
                compare_list(*(const vec2i_list*)a, *(const vec2i_list*)b, path);
            } else if (type == typeid(farm_tile_list)) {
                compare_list(*(const farm_tile_list*)a, *(const farm_tile_list*)b, path);
            } else if (type == typeid(month_list)) {
                compare_list(*(const month_list*)a, *(const month_list*)b, path);
            } else if (type == typeid(figure_type_list)) {
                compare_list(*(const figure_type_list*)a, *(const figure_type_list*)b, path);
            } else if (type == typeid(corpse_frame_list)) {
                compare_rows(*(const corpse_frame_list*)a, *(const corpse_frame_list*)b, path);
            } else if (type == typeid(staff_tier_list)) {
                compare_rows(*(const staff_tier_list*)a, *(const staff_tier_list*)b, path);
            } else if (type == typeid(pick_limits)) {
                compare_list(*(const pick_limits*)a, *(const pick_limits*)b, path);
            } else if (type == typeid(animations_t)) {
                compare_map<animation_t>(((const animations_t*)a)->data, ((const animations_t*)b)->data, path);
            } else if (type == typeid(overlay_anims_t)) {
                compare_map<building_overlay_anim>(*(const overlay_anims_t*)a, *(const overlay_anims_t*)b, path);
            } else if (type == typeid(figure_sounds_t)) {
                compare_map<figure_sound_t>(((const figure_sounds_t*)a)->data, ((const figure_sounds_t*)b)->data, path);
            } else if (
              !compare_lists<decltype(enemy_ship_speed_cycle_t::ticks), decltype(figure_priest::god_params::temples),
                decltype(figure_festival_priest::look_t::buildings),
                decltype(figure_festival_priest::celebrant_group_t::buildings),
                decltype(enemy_properties_t::figure_types), svector<e_building_type, 100>,
                std::array<e_phrase_message, 5>, decltype(enemy_ship_ram_divisor_row_t::own),
                decltype(figure_speech_phrases_t::files), decltype(build_planner_auto_cycle::types),
                decltype(warning_rules::road_access_exempt), decltype(gatehouse_view::order),
                decltype(ui::window_params::related_buildings), decltype(ui::window_params::related_figures),
                decltype(ui::window_params::related_terrain), decltype(ui::window_params::open_sounds)>(type, a, b,
                path)
              && !compare_tables<decltype(figure_festival_priest::static_params::celebrant_groups),
                decltype(figure_festival_priest::static_params::active_counts_as),
                decltype(figure_festival_priest::static_params::looks),
                decltype(figure_sled::static_params::resource_images), decltype(formation_layouts_t::rows),
                decltype(enemy_warship_rules_t::speed_cycles), decltype(enemy_warship_rules_t::ram_divisors),
                decltype(figure_speech_t::sounds), decltype(figure_speech_t::phrases),
                decltype(planner_auto_cycles_t::cycles), decltype(warning_rules::road_access_area),
                decltype(warning_rules::requires_building), decltype(warning_rules::requires_stock),
                decltype(warning_rules::venue_schools), decltype(warning_rules::raw_materials),
                decltype(warning_rules::two_inputs), decltype(warning_rules::finished_goods),
                decltype(gatehouse_params::parts), decltype(gatehouse_params::views),
                decltype(gatehouse_params::towers)>(type, a, b, path)) {
                compare_container(f, a, b, path);
            }
        }

        void compare(const config_reflect::struct_info* info, const uint8_t* a, const uint8_t* b,
          const std::string& path) {
            for (const config_reflect::field_info& f : info->fields) {
                compare_field(f, a + f.offset, b + f.offset, path + "." + f.name);
            }
        }

        void compare_field(const config_reflect::field_info& f, const uint8_t* a, const uint8_t* b,
          const std::string& path) {
            using namespace config_reflect;
            switch (f.kind) {
            case kind_int:
            case kind_uint:
            case kind_bool:
            case kind_float:
                if (memcmp(a, b, f.size) != 0) {
                    int64_t va = 0;
                    int64_t vb = 0;
                    memcpy(&va, a, f.size);
                    memcpy(&vb, b, f.size);
                    report(path, std::to_string(va), std::to_string(vb));
                }
                break;
            case kind_struct:
                compare(f.nested, a, b, path);
                if (*f.custom == typeid(animation_t)) {
                    compare_unlisted(*(const animation_t*)a, *(const animation_t*)b, path);
                }
                break;
            case kind_custom:
                compare_custom(f, a, b, path);
                break;
            }
        }

        static void keep_presence(ui::window_params& params) {
            const auto mark = [](xstring& fn) { fn = fn.empty() ? "" : "function"; };
            mark(params.check_fn);
            for (ui::element_params& element : params.elements) {
                ui::element_callbacks& fns = element.callbacks;
                for (xstring* fn : {&fns.textfn, &fns.checkedfn, &fns.ondraw, &fns.oninput, &fns.onrender_item}) {
                    mark(*fn);
                }
            }
        }

        static bool same_event(const event_ph_t& a, const event_ph_t& b) {
            const auto fields = [](const event_ph_t& e) {
                return std::tie(e.type, e.item.value, e.item.f_fixed, e.item.f_min, e.item.f_max, e.amount.value,
                  e.amount.f_fixed, e.amount.f_min, e.amount.f_max, e.time.year, e.time.month, e.location_fields,
                  e.route_fields, e.reasons, e.on_completed_action, e.on_refusal_action, e.on_too_late_action,
                  e.on_defeat_action, e.event_trigger_type, e.tag_id, e.months_initial, e.phrase_var,
                  e.invasion_attack_target, e.data.earthquake.delay, e.sender_faction, e.subtype, e.city_id);
            };
            return fields(a) == fields(b);
        }

        void compare_missions(const mission_script_t& a, const mission_script_t& b) {
            compare(config_reflect::reflect<mission_config_t>::info<>(), (const uint8_t*)&a.config,
              (const uint8_t*)&b.config, "");
            if (a.enable_scenario_events != b.enable_scenario_events || a.events.size() != b.events.size()) {
                report(".events", std::to_string(a.events.size()), std::to_string(b.events.size()));
            }
            for (size_t i = 0; i < std::min(a.events.size(), b.events.size()); i++) {
                if (!same_event(a.events[i], b.events[i])) {
                    report(".events[" + std::to_string(i) + "]", "other event", "other event");
                }
            }
            settings_vars_t das_vars;
            settings_vars_t js_vars;
            das_vars.insert(a.vars);
            js_vars.insert(b.vars);
            js_vars.foreach_vars([&](xstring var, const setting_variant& value) {
                if (!das_vars.is_defined(var)) {
                    report(std::string(".vars.") + var.c_str(), "missing", "present");
                } else if (das_vars.get(var) != value) {
                    report(std::string(".vars.") + var.c_str(), "other value or type", "other value or type");
                }
            });
            das_vars.foreach_vars([&](xstring var, const setting_variant&) {
                if (!js_vars.is_defined(var)) {
                    report(std::string(".vars.") + var.c_str(), "present", "missing");
                }
            });
        }

        void compare_windows(ui::window_params& a, ui::window_params& b) {
            keep_presence(a);
            keep_presence(b);
            compare(config_reflect::reflect<ui::window_params>::info<>(), (const uint8_t*)&a, (const uint8_t*)&b, "");
            std::string das_order;
            std::string js_order;
            for (const ui::element_params& element : a.elements) {
                const std::string item = std::string(".") + element.name.c_str();
                if (const ui::element_params* other = b.find(element.name)) {
                    das_order += item;
                    compare(config_reflect::reflect<ui::element_params>::info<>(), (const uint8_t*)&element,
                      (const uint8_t*)other, item);
                } else {
                    report(item, "present", "missing");
                }
            }
            for (const ui::element_params& element : b.elements) {
                const std::string item = std::string(".") + element.name.c_str();
                if (a.find(element.name)) {
                    js_order += item;
                } else {
                    report(item, "missing", "present");
                }
            }
            if (das_order != js_order) {
                report(" order", das_order, js_order);
            }
        }
    };

} // namespace

int das_vm_t::config_compare(pcstr name) {
    const bool all = !strcmp(name, "all");
    int differing = 0;
    int compared = 0;
    for (int i = BUILDING_NONE + 1; i < BUILDING_MAX; i++) {
        const e_building_type type = (e_building_type)i;
        const building_static_params& das_params = building_static_params::get(type);
        if (!has_building_config(type) || !das_params.name) {
            continue;
        }
        const pcstr es_section = building_js_section(type);
        const pcstr js_name = (es_section && *es_section) ? es_section : das_params.name;
        if (!all && strcmp(das_params.name, name) && strcmp(js_name, name)) {
            continue;
        }

        static building_static_params js_params;
        js_params = building_static_params{};
        if (!g_config_arch.r(js_name, js_params)) {
            logs::info("[config-compare] %s: no JS config to compare with", das_params.name);
            continue;
        }
        js_params.initialize();

        config_compare_t cmp{das_params.name};
        cmp.compare(config_reflect::reflect<building_static_params>::info<>(), (const uint8_t*)&das_params,
          (const uint8_t*)&js_params, "");
        if (das_params.guild_worker_terrain != js_params.guild_worker_terrain) {
            cmp.report(".guild_worker_terrain", std::to_string(das_params.guild_worker_terrain),
              std::to_string(js_params.guild_worker_terrain));
        }
        const building_config_model& model = building_static_params::config_model(type);
        if (model.own_params && model.own_params != config_reflect::reflect<building_static_params>::info<>()) {
            if (const void* js_own = model.read_script()) {
                cmp.compare(model.own_params, (const uint8_t*)model.values, (const uint8_t*)js_own, "");
            }
        }
        if (das_params.flags.is_house) {
            building_house::house_params_t js_house;
            g_config_arch.r(js_name, js_house);
            const building_house::house_params_t& das_house
              = static_cast<const building_house_crude_hut::static_params&>(das_params);
            cmp.compare(config_reflect::reflect<building_house::house_params_t>::info<>(), (const uint8_t*)&das_house,
              (const uint8_t*)&js_house, "");
        }
        logs::info("[config-compare] %s: %d difference(s)", das_params.name, cmp.diffs);
        compared++;
        differing += cmp.diffs ? 1 : 0;
    }

    for (int i = FIGURE_NONE + 1; i < FIGURE_MAX; i++) {
        const e_figure_type type = (e_figure_type)i;
        const figure_static_params& das_params = figure_static_params::get(type);
        if (!has_figure_config(type) || !das_params.name || (!all && strcmp(das_params.name, name))) {
            continue;
        }

        const figure_config_model& model = figure_static_params::config_model(type);
        const figure_static_params* js_params = model.read_script ? model.read_script() : nullptr;
        if (!js_params) {
            logs::info("[config-compare] %s: no JS config to compare with", das_params.name);
            continue;
        }

        config_compare_t cmp{das_params.name};
        cmp.compare(config_reflect::reflect<figure_static_params>::info<>(), (const uint8_t*)&das_params,
          (const uint8_t*)js_params, "");
        if (model.own_params) {
            cmp.compare(model.own_params, model.own_data(das_params), model.own_data(*js_params), "");
        }
        if (type == FIGURE_PRIEST) {
            const auto& das_gods = ((const figure_priest::static_params&)das_params).gods;
            const auto& js_gods = ((const figure_priest::static_params*)js_params)->gods;
            for (size_t god = 0; god < std::max(das_gods.size(), js_gods.size()); god++) {
                if (god >= das_gods.size() || god >= js_gods.size() || das_gods[god].config != js_gods[god].config) {
                    cmp.report(".gods[" + std::to_string(god) + "]", "other god", "other god");
                    continue;
                }
                for (const auto* info : {config_reflect::reflect<figure_static_params>::info<>(),
                       config_reflect::reflect<figure_priest::god_params>::info<>()}) {
                    cmp.compare(info, (const uint8_t*)&das_gods[god], (const uint8_t*)&js_gods[god],
                      std::string(".") + das_gods[god].name);
                }
            }
        }
        logs::info("[config-compare] %s: %d difference(s)", das_params.name, cmp.diffs);
        compared++;
        differing += cmp.diffs ? 1 : 0;
    }

    for (const das_config_table* table = das_config_table::tail; table; table = table->next) {
        if (!all && strcmp(table->name, name)) {
            continue;
        }
        const void* js_values = table->script_values(table->name);
        if (!js_values) {
            logs::info("[config-compare] %s: no JS config to compare with", table->name);
            continue;
        }
        config_compare_t cmp{table->name};
        cmp.compare_field(table->type(), (const uint8_t*)table->das_values(table->name), (const uint8_t*)js_values, "");
        logs::info("[config-compare] %s: %d difference(s)", table->name, cmp.diffs);
        compared++;
        differing += cmp.diffs ? 1 : 0;
    }

    for (const xstring& section : das_windows().sections()) {
        if (!all && strcmp(section.c_str(), name)) {
            continue;
        }
        ui::window_params js_params;
        if (!g_config_arch.r_section(section.c_str(), [&](archive arch) { js_params.read(arch); })) {
            logs::info("[config-compare] %s: no JS config to compare with", section.c_str());
            continue;
        }
        ui::window_params das_params;
        das_windows().config(*das_windows().find(section), das_params);
        config_compare_t cmp{section.c_str()};
        cmp.compare_windows(das_params, js_params);
        logs::info("[config-compare] %s: %d difference(s)", section.c_str(), cmp.diffs);
        compared++;
        differing += cmp.diffs ? 1 : 0;
    }
    for (const int id : das_missions().ids()) {
        const std::string mission = "mission_" + std::to_string(id);
        if (!all && mission != name) {
            continue;
        }
        const mission_script_t::ptr das_script = das_missions().script(id);
        if (!das_script) {
            logs::error("[config-compare] %s: the das file has errors, see above", mission.c_str());
            differing++;
            continue;
        }
        mission_script_t js_script;
        if (!js_script.read_js(id)) {
            logs::info("[config-compare] %s: no JS config to compare with", mission.c_str());
            continue;
        }
        config_compare_t cmp{mission.c_str()};
        cmp.compare_missions(*das_script, js_script);
        logs::info("[config-compare] %s: %d difference(s)", mission.c_str(), cmp.diffs);
        compared++;
        differing += cmp.diffs ? 1 : 0;
    }
    logs::info("[config-compare] %d config(s) compared, %d differ", compared, differing);
    return differing;
}
