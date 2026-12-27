#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building_artisans_guild.h"
#include "building/building_bazaar.h"
#include "building/building_bridge.h"
#include "building/building_burning_ruin.h"
#include "building/building_conservatory.h"
#include "building/building_farm.h"
#include "building/building_ferry.h"
#include "building/building_fishing_wharf.h"
#include "building/building_food_mill.h"
#include "building/building_gatehouse.h"
#include "building/building_granary.h"
#include "building/building_guild_carpenters.h"
#include "building/building_house.h"
#include "building/building_irrigation_ditch.h"
#include "building/building_ship_bridge.h"
#include "building/building_shipyard.h"
#include "building/building_static_params.h"
#include "building/building_temple_complex.h"
#include "building/building_water_lift.h"
#include "building/construction/build_planner.h"
#include "building/construction/construction_warnings.h"
#include "city/labor_category.h"
#include "core/animation.h"
#include "core/image_groups.h"
#include "core/log.h"
#include "das/das_config_calls.h"
#include "das/das_types.h"
#include "das/das_value.h"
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
#include "game/resource.h"
#include "graphics/img_flags.h"
#include "overlays/city_overlay.h"
#include "scenario/event_phrases.h"
#include "scenario/mission_config.h"
#include "scenario/mission_timeline.h"
#include "scenario/scenario_invasion.h"

#include <map>
#include <set>
#include <string>
#include <typeindex>

using overlay_anims_t = std::unordered_map<xstring, building_overlay_anim>;
using int8_list = svector<int8_t, 6>;
using vec2i_list = decltype(building_granary::static_params::res_image_offsets);
using farm_tile_list = decltype(building_farm::farm_params_t::tile_offsets);
using month_list = decltype(building_farm::farm_params_t::month_harvest);
using pick_limits = decltype(building_bazaar::static_params::pick_food_below);
using figure_type_list = decltype(figure_constable::static_params::chased_animals);
using corpse_frame_list = decltype(figure_plagued_citizen::static_params::corpse_frames);
using cycle_list = svector<uint8_t, 4>;
using temple_type_list = decltype(figure_priest::god_params::temples);
using celebrant_type_list = decltype(figure_festival_priest::celebrant_group_t::buildings);
using celebrant_group_list = decltype(figure_festival_priest::static_params::celebrant_groups);
using counts_as_list = decltype(figure_festival_priest::static_params::active_counts_as);
using look_list = decltype(figure_festival_priest::static_params::looks);
using sled_image_list = decltype(figure_sled::static_params::resource_images);
using layout_row_list = decltype(formation_layouts_t::rows);
using army_figure_list = decltype(enemy_properties_t::figure_types);
using attack_target_list = svector<e_building_type, 100>;
using invader_warning_list = std::array<e_phrase_message, 5>;
using speed_cycle_list = decltype(enemy_warship_rules_t::speed_cycles);
using ram_divisor_list = decltype(enemy_ship_ram_divisor_row_t::own);
using ram_divisor_row_list = decltype(enemy_warship_rules_t::ram_divisors);
using speech_file_list = decltype(figure_speech_phrases_t::files);
using speech_sound_list = decltype(figure_speech_t::sounds);
using speech_phrase_list = decltype(figure_speech_t::phrases);
using building_list_64 = decltype(construction_warnings_t::static_params::road_access_exempt);
using auto_cycle_list = decltype(planner_auto_cycles_t::cycles);
using warning_road_area_list = decltype(construction_warnings_t::static_params::road_access_area);
using warning_requirement_list = decltype(construction_warnings_t::static_params::requires_building);
using warning_stock_list = decltype(construction_warnings_t::static_params::requires_stock);
using warning_school_list = decltype(construction_warnings_t::static_params::venue_schools);
using warning_material_list = decltype(construction_warnings_t::static_params::raw_materials);
using warning_two_inputs_list = decltype(construction_warnings_t::static_params::two_inputs);
using warning_finished_good_list = decltype(construction_warnings_t::static_params::finished_goods);
using gatehouse_part_list = decltype(building_decorative_gatehouse::static_params::parts);
using gatehouse_view_list = decltype(building_decorative_gatehouse::static_params::views);
using gatehouse_order_list = decltype(gatehouse_view::order);
using gatehouse_tower_list = decltype(building_decorative_gatehouse::static_params::towers);

DAS_BASE_BIND_ENUM_FACTORY(e_phrase_message, "PhraseMessage")
DAS_BASE_BIND_ENUM_CAST(e_phrase_message, "PhraseMessage")
DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")
using overlay_walker_list = decltype(city_overlay_params::walkers);
using overlay_building_list = decltype(city_overlay_params::buildings);

MAKE_TYPE_FACTORY(xstring, xstring);
MAKE_TYPE_FACTORY(vec2i, vec2i);
MAKE_TYPE_FACTORY(image_desc, image_desc);
MAKE_TYPE_FACTORY(int_dcy, int_dcy);
MAKE_TYPE_FACTORY(int8_dcy, int8_dcy);
MAKE_TYPE_FACTORY(int16_dcy, int16_dcy);
MAKE_TYPE_FACTORY(int8_list, int8_list);
MAKE_TYPE_FACTORY(vec2i_list, vec2i_list);
MAKE_TYPE_FACTORY(farm_tile_list, farm_tile_list);
MAKE_TYPE_FACTORY(month_list, month_list);
MAKE_TYPE_FACTORY(pick_limits, pick_limits);
MAKE_TYPE_FACTORY(figure_type_list, figure_type_list);
MAKE_TYPE_FACTORY(corpse_frame_list, corpse_frame_list);
MAKE_TYPE_FACTORY(cycle_list, cycle_list);
MAKE_TYPE_FACTORY(temple_type_list, temple_type_list);
MAKE_TYPE_FACTORY(celebrant_type_list, celebrant_type_list);
MAKE_TYPE_FACTORY(celebrant_group_list, celebrant_group_list);
MAKE_TYPE_FACTORY(counts_as_list, counts_as_list);
MAKE_TYPE_FACTORY(look_list, look_list);
MAKE_TYPE_FACTORY(sled_image_list, sled_image_list);
MAKE_TYPE_FACTORY(layout_row_list, layout_row_list);
MAKE_TYPE_FACTORY(army_figure_list, army_figure_list);
MAKE_TYPE_FACTORY(attack_target_list, attack_target_list);
MAKE_TYPE_FACTORY(invader_warning_list, invader_warning_list);
MAKE_TYPE_FACTORY(speed_cycle_list, speed_cycle_list);
MAKE_TYPE_FACTORY(ram_divisor_list, ram_divisor_list);
MAKE_TYPE_FACTORY(ram_divisor_row_list, ram_divisor_row_list);
MAKE_TYPE_FACTORY(speech_file_list, speech_file_list);
MAKE_TYPE_FACTORY(speech_sound_list, speech_sound_list);
MAKE_TYPE_FACTORY(speech_phrase_list, speech_phrase_list);
MAKE_TYPE_FACTORY(building_list_64, building_list_64);
MAKE_TYPE_FACTORY(auto_cycle_list, auto_cycle_list);
MAKE_TYPE_FACTORY(warning_road_area_list, warning_road_area_list);
MAKE_TYPE_FACTORY(warning_requirement_list, warning_requirement_list);
MAKE_TYPE_FACTORY(warning_stock_list, warning_stock_list);
MAKE_TYPE_FACTORY(warning_school_list, warning_school_list);
MAKE_TYPE_FACTORY(warning_material_list, warning_material_list);
MAKE_TYPE_FACTORY(warning_two_inputs_list, warning_two_inputs_list);
MAKE_TYPE_FACTORY(warning_finished_good_list, warning_finished_good_list);
MAKE_TYPE_FACTORY(gatehouse_part_list, gatehouse_part_list);
MAKE_TYPE_FACTORY(gatehouse_view_list, gatehouse_view_list);
MAKE_TYPE_FACTORY(gatehouse_order_list, gatehouse_order_list);
MAKE_TYPE_FACTORY(gatehouse_tower_list, gatehouse_tower_list);
MAKE_TYPE_FACTORY(overlay_walker_list, overlay_walker_list);
MAKE_TYPE_FACTORY(overlay_building_list, overlay_building_list);
MAKE_TYPE_FACTORY(animations_t, animations_t);
MAKE_TYPE_FACTORY(overlay_anims_t, overlay_anims_t);
MAKE_TYPE_FACTORY(animation_t, animation_t);
MAKE_TYPE_FACTORY(building_overlay_anim, building_overlay_anim);
MAKE_TYPE_FACTORY(building_static_params, building_static_params);
MAKE_TYPE_FACTORY(model_house, model_house);
MAKE_TYPE_FACTORY(building_house_house_params_t, building_house::house_params_t);
MAKE_TYPE_FACTORY(figure_sounds_t, figure_sounds_t);
MAKE_TYPE_FACTORY(figure_sound_t, figure_sound_t);
MAKE_TYPE_FACTORY(building_conservatory_static_params, building_conservatory::static_params);
MAKE_TYPE_FACTORY(building_granary_static_params, building_granary::static_params);
MAKE_TYPE_FACTORY(building_fishing_wharf_static_params, building_fishing_wharf::static_params);
MAKE_TYPE_FACTORY(building_shipyard_static_params, building_shipyard::static_params);
MAKE_TYPE_FACTORY(building_ferry_static_params, building_ferry::static_params);
MAKE_TYPE_FACTORY(building_farm_grain_static_params, building_farm_grain::static_params);
MAKE_TYPE_FACTORY(building_irrigation_ditch_static_params, building_irrigation_ditch::static_params);
MAKE_TYPE_FACTORY(building_bazaar_static_params, building_bazaar::static_params);
MAKE_TYPE_FACTORY(building_food_mill_static_params, building_food_mill::static_params);
MAKE_TYPE_FACTORY(building_low_bridge_static_params, building_low_bridge::static_params);
MAKE_TYPE_FACTORY(building_ship_bridge_static_params, building_ship_bridge::static_params);
MAKE_TYPE_FACTORY(building_water_lift_static_params, building_water_lift::static_params);
MAKE_TYPE_FACTORY(building_carpenters_guild_static_params, building_carpenters_guild::static_params);
MAKE_TYPE_FACTORY(building_artisans_guild_static_params, building_artisans_guild::static_params);
MAKE_TYPE_FACTORY(building_burning_ruin_static_params, building_burning_ruin::static_params);
MAKE_TYPE_FACTORY(building_temple_complex_osiris_static_params, building_temple_complex_osiris::static_params);
MAKE_TYPE_FACTORY(building_temple_complex_bast_static_params, building_temple_complex_bast::static_params);
MAKE_TYPE_FACTORY(building_decorative_gatehouse_static_params, building_decorative_gatehouse::static_params);
MAKE_TYPE_FACTORY(figure_priest_static_params, figure_priest::static_params);
MAKE_TYPE_FACTORY(figure_priest_god_params, figure_priest::god_params);
MAKE_TYPE_FACTORY(figure_festival_priest_celebrant_group_t, figure_festival_priest::celebrant_group_t);
MAKE_TYPE_FACTORY(figure_festival_priest_counts_as_t, figure_festival_priest::counts_as_t);
MAKE_TYPE_FACTORY(figure_festival_priest_look_t, figure_festival_priest::look_t);
MAKE_TYPE_FACTORY(figure_sled_resource_image_t, figure_sled::resource_image_t);
MAKE_TYPE_FACTORY(formation_layout_row, formation_layout_row);
MAKE_TYPE_FACTORY(enemy_ship_speed_cycle_t, enemy_ship_speed_cycle_t);
MAKE_TYPE_FACTORY(enemy_ship_ram_divisor_row_t, enemy_ship_ram_divisor_row_t);
MAKE_TYPE_FACTORY(figure_speech_sound_t, figure_speech_sound_t);
MAKE_TYPE_FACTORY(figure_speech_phrases_t, figure_speech_phrases_t);
MAKE_TYPE_FACTORY(build_planner_auto_cycle, build_planner_auto_cycle);
MAKE_TYPE_FACTORY(construction_warning_road_area, construction_warning_road_area);
MAKE_TYPE_FACTORY(construction_warning_requirement, construction_warning_requirement);
MAKE_TYPE_FACTORY(construction_warning_stock, construction_warning_stock);
MAKE_TYPE_FACTORY(construction_warning_school, construction_warning_school);
MAKE_TYPE_FACTORY(construction_warning_material, construction_warning_material);
MAKE_TYPE_FACTORY(construction_warning_two_inputs, construction_warning_two_inputs);
MAKE_TYPE_FACTORY(construction_warning_finished_good, construction_warning_finished_good);
MAKE_TYPE_FACTORY(gatehouse_part, gatehouse_part);
MAKE_TYPE_FACTORY(gatehouse_view, gatehouse_view);
MAKE_TYPE_FACTORY(gatehouse_tower, gatehouse_tower);

namespace {

    struct das_config_bindings {
        static void assign_xstring(xstring& to, const char* value) {
            to = (value && *value) ? xstring(value) : xstring();
        }
        static void assign_vec2i(vec2i& to, das::int2 value) {
            to.x = value.x;
            to.y = value.y;
        }

        template <typename C>
        static C& values(C& list) {
            return list;
        }

        static svector<int, 5>& values(int_dcy& d) { return d.value; }
        static svector<int8_t, 5>& values(int8_dcy& d) { return d.value; }
        static svector<int16_t, 5>& values(int16_dcy& d) { return d.value; }
        static int32_t int8_dcy_get(const int8_dcy& d) { return d.get(); }

        template <typename C>
        static void push_number(C& list, int32_t number) {
            using item_t = typename C::value_type;
            if (list.full() || int32_t(item_t(number)) != number) {
                logs::error("[das] config value %d does not fit a list of %d", number, (int)list.capacity());
                return;
            }
            list.push_back(item_t(number));
        }

        template <typename C>
        static void assign(C& list, std::initializer_list<int32_t> items) {
            auto& v = values(list);
            v.clear();
            for (int32_t item : items) {
                push_number(v, item);
            }
        }

        static void cycles_assign(cycle_list& list, const das::TArray<int32_t>& numbers) {
            list.clear();
            for (uint32_t i = 0; i < numbers.size; i++) {
                push_number(list, ((const int32_t*)numbers.data)[i]);
            }
        }

        template <typename C>
        static void set1(C& l, int32_t a) {
            assign(l, {a});
        }
        template <typename C>
        static void set2(C& l, int32_t a, int32_t b) {
            assign(l, {a, b});
        }
        template <typename C>
        static void set3(C& l, int32_t a, int32_t b, int32_t c) {
            assign(l, {a, b, c});
        }
        template <typename C>
        static void set4(C& l, int32_t a, int32_t b, int32_t c, int32_t d) {
            assign(l, {a, b, c, d});
        }
        template <typename C>
        static void set5(C& l, int32_t a, int32_t b, int32_t c, int32_t d, int32_t e) {
            assign(l, {a, b, c, d, e});
        }
        template <typename C>
        static void set6(C& l, int32_t a, int32_t b, int32_t c, int32_t d, int32_t e, int32_t f) {
            assign(l, {a, b, c, d, e, f});
        }

        template <typename C>
        static void list_push(C& list, typename C::value_type value) {
            if (list.full()) {
                logs::error("[das] config list is full (%d)", (int)list.size());
                return;
            }
            list.push_back(value);
        }

        template <typename C>
        static typename C::value_type& row_add(C& list) {
            if (list.full()) {
                logs::error("[das] config list is full (%d)", (int)list.size());
                return list.back();
            }
            return list.emplace_back();
        }

        static figure_priest::god_params& priest_add_god(figure_priest::static_params& p, const char* name) {
            return p.add_god(xstring(name ? name : ""));
        }

        template <typename C>
        static void points_push(C& list, das::int2 point) {
            if (!list.full()) {
                list.push_back({point.x, point.y});
            }
        }

        static void months_push(month_list& list, e_month month) {
            if (!list.full()) {
                list.push_back(month);
            }
        }

        static void image_set(image_desc& image, e_pack pack, int32_t id, int32_t offset) {
            image = image_desc{(int16_t)pack, (int16_t)id, (int16_t)offset};
        }
        static void pick_limits_set(pick_limits& list, int32_t a, int32_t b, int32_t c, int32_t d) {
            list = {(uint16_t)a, (uint16_t)b, (uint16_t)c, (uint16_t)d};
        }

        static void speech_file_push(speech_file_list& list, const char* file) {
            list_push(list, xstring(file ? file : ""));
        }

        static void army_figures_set(army_figure_list& list, e_figure_type a, e_figure_type b, e_figure_type c) {
            list = {a, b, c};
        }

        static void invader_warnings_set(invader_warning_list& list, e_phrase_message a, e_phrase_message b,
          e_phrase_message c, e_phrase_message d, e_phrase_message e) {
            list = {a, b, c, d, e};
        }

        static void corpse_frames_add(corpse_frame_list& list, int32_t wait_ticks, int32_t frame) {
            list.push_back({(int16_t)wait_ticks, (uint8_t)frame});
        }

        static animation_t& animations_add(animations_t& anims, const char* key) {
            const xstring name(key ? key : "");
            animation_t& anim = anims.data[name];
            anim = animation_t{};
            anim.key = name;
            return anim;
        }

        static void animation_set_internal_offset(animation_t& anim, bool value) {
            anim.flags = value ? (anim.flags | ImgFlag_InternalOffset) : (anim.flags & ~ImgFlag_InternalOffset);
        }

        template <typename T>
        static typename T::static_params& class_params(building_static_params& p) {
            return static_cast<typename T::static_params&>(p);
        }

        static building_house::house_params_t& house_params(building_static_params& p) {
            return static_cast<building_house_crude_hut::static_params&>(p);
        }

        static figure_sound_t& sounds_add(figure_sounds_t& sounds, const char* key) {
            const xstring name(key ? key : "");
            const int order = (int)sounds.data.size();
            figure_sound_t& sound = sounds.data[name];
            sound = figure_sound_t{};
            sound.key = name;
            sound.order = order;
            return sound;
        }

        static const building_static_params& building_params(const building& b) { return b.params(); }

        static building_overlay_anim& overlay_anims_add(overlay_anims_t& anims, const char* key) {
            const xstring name(key ? key : "");
            building_overlay_anim& anim = anims[name];
            anim = building_overlay_anim{};
            anim.key = name;
            return anim;
        }
    };

} // namespace

namespace das {

    struct ConfigStructAnnotation : BasicStructureAnnotation {
        ConfigStructAnnotation(const config_reflect::struct_info& info, const string& name, ModuleLibrary& ml)
          : ConfigStructAnnotation(name, info.name, info.size, info.align, ml) {}
        ConfigStructAnnotation(const string& name, const string& cpp_name, size_t s, size_t a, ModuleLibrary& ml)
          : BasicStructureAnnotation(name, cpp_name, &ml), size(s), align(a) {}

        size_t getSizeOf() const override { return size; }
        size_t getAlignOf() const override { return align; }

        size_t size;
        size_t align;
    };

    struct XStringAnnotation : ManagedStructureAnnotation<xstring, false, false> {
        XStringAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("xstring", ml) {}
    };

    struct Vec2iAnnotation : ManagedStructureAnnotation<vec2i, false, false> {
        Vec2iAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("vec2i", ml) {
            addField<DAS_BIND_MANAGED_FIELD(x)>("x", "x");
            addField<DAS_BIND_MANAGED_FIELD(y)>("y", "y");
        }
    };

    struct ImageDescAnnotation : ManagedStructureAnnotation<image_desc, false, false> {
        ImageDescAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("image_desc", ml) {
            addField<DAS_BIND_MANAGED_FIELD(pack)>("pack", "pack");
            addField<DAS_BIND_MANAGED_FIELD(id)>("id", "id");
            addField<DAS_BIND_MANAGED_FIELD(offset)>("offset", "offset");
            addField<DAS_BIND_MANAGED_FIELD(path)>("path", "path");
        }
    };

    struct IntDcyAnnotation : ManagedStructureAnnotation<int_dcy, false, false> {
        IntDcyAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("int_dcy", ml) {}
    };

    struct Int8DcyAnnotation : ManagedStructureAnnotation<int8_dcy, false, false> {
        Int8DcyAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("int8_dcy", ml) {}
    };

    struct Int16DcyAnnotation : ManagedStructureAnnotation<int16_dcy, false, false> {
        Int16DcyAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("int16_dcy", ml) {}
    };

    struct Int8ListAnnotation : ManagedStructureAnnotation<int8_list, false, false> {
        Int8ListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("int8_list", ml) {}
    };

    struct Vec2iListAnnotation : ManagedStructureAnnotation<vec2i_list, false, false> {
        Vec2iListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("vec2i_list", ml) {}
    };

    struct FarmTileListAnnotation : ManagedStructureAnnotation<farm_tile_list, false, false> {
        FarmTileListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("farm_tile_list", ml) {}
    };

    struct MonthListAnnotation : ManagedStructureAnnotation<month_list, false, false> {
        MonthListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("month_list", ml) {}
    };

    struct PickLimitsAnnotation : ManagedStructureAnnotation<pick_limits, false, false> {
        PickLimitsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("pick_limits", ml) {}
    };

    struct FigureTypeListAnnotation : ManagedStructureAnnotation<figure_type_list, false, false> {
        FigureTypeListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("figure_type_list", ml) {}
    };

    template <typename T>
    struct ListAnnotation : ManagedStructureAnnotation<T, false, false> {
        ListAnnotation(const char* name, ModuleLibrary& ml) : ManagedStructureAnnotation<T, false, false>(name, ml) {}
    };

    struct CorpseFrameListAnnotation : ManagedStructureAnnotation<corpse_frame_list, false, false> {
        CorpseFrameListAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("corpse_frame_list", ml) {}
    };

    struct AnimationsAnnotation : ManagedStructureAnnotation<animations_t, false, false> {
        AnimationsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("animations_t", ml) {}
    };

    struct OverlayAnimsAnnotation : ManagedStructureAnnotation<overlay_anims_t, false, false> {
        OverlayAnimsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("overlay_anims_t", ml) {}
    };

    struct FigureSoundsAnnotation : ManagedStructureAnnotation<figure_sounds_t, false, false> {
        FigureSoundsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("figure_sounds_t", ml) {}
    };

    struct ConfigTypes {
        Module& module;
        ModuleLibrary& lib;
        std::map<string, ConfigStructAnnotation*> structs;
        std::map<std::type_index, TypeAnnotation*> custom;
        std::set<string> params_names;

        ConfigStructAnnotation* bind(const config_reflect::struct_info* info,
          const config_reflect::struct_info* base = nullptr, uint32_t base_offset = 0) {
            if (!info) {
                return nullptr;
            }
            const string name = das_config_type_name(info->name);
            if (auto it = structs.find(name); it != structs.end()) {
                return it->second;
            }
            auto* ann = new ConfigStructAnnotation(*info, name, lib);
            structs.emplace(name, ann);
            if (base) {
                add_fields(*ann, *base, base_offset);
            }
            add_fields(*ann, *info);
            module.addAnnotation(ann);
            return ann;
        }

        void add_fields(ConfigStructAnnotation& ann, const config_reflect::struct_info& info, uint32_t offset = 0) {
            for (const config_reflect::field_info& field : info.fields) {
                const char* name = das_field_name::to_das(field.name);
                TypeDeclPtr type = ann.fields.count(name) ? nullptr : field_type(field);
                if (type) {
                    ann.addFieldEx(name, field.name, field.offset + offset, type);
                }
            }
        }

        void bind_figures() {
            const config_reflect::struct_info* base = config_reflect::reflect<figure_static_params>::info<>();
            bind(base);
            for (int type = FIGURE_NONE + 1; type < FIGURE_MAX; type++) {
                const figure_config_model& model = figure_static_params::config_model((e_figure_type)type);
                bind(model.own_params, base, model.base_offset);
            }
        }

        TypeDeclPtr field_type(const config_reflect::field_info& field) {
            using namespace config_reflect;
            switch (field.kind) {
            case kind_bool:
                return new TypeDecl(Type::tBool, LineInfo());
            case kind_float:
                return new TypeDecl(field.size == 8 ? Type::tDouble : Type::tFloat, LineInfo());
            case kind_int:
                if (EnumerationPtr en = das_enum_for(*field.custom)) {
                    return en->makeEnumType();
                }
                return new TypeDecl(field.size == 1   ? Type::tInt8
                                    : field.size == 2 ? Type::tInt16
                                    : field.size == 8 ? Type::tInt64
                                                      : Type::tInt,
                  LineInfo());
            case kind_uint:
                if (EnumerationPtr en = das_enum_for(*field.custom)) {
                    return en->makeEnumType();
                }
                return new TypeDecl(field.size == 1   ? Type::tUInt8
                                    : field.size == 2 ? Type::tUInt16
                                    : field.size == 8 ? Type::tUInt64
                                                      : Type::tUInt,
                  LineInfo());
            case kind_struct:
                if (ConfigStructAnnotation* nested = bind(field.nested)) {
                    return handle(nested);
                }
                return nullptr;
            case kind_custom:
                if (auto it = custom.find(std::type_index(*field.custom)); it != custom.end()) {
                    return handle(it->second);
                }
                return field.container ? container_type(*field.custom, *field.container) : nullptr;
            }
            return nullptr;
        }

        TypeDeclPtr container_type(const std::type_info& type, const config_reflect::container_info& container) {
            const TypeDeclPtr item = field_type(container.item);
            if (!item) {
                return nullptr;
            }
            auto* ann = new ConfigStructAnnotation(container_name(container, *item), type.name(), container.size,
              container.align, lib);
            module.addAnnotation(ann);
            custom.emplace(std::type_index(type), ann);
            das_config_call::bind_list(module, ann, container, item);
            return handle(ann);
        }

        string container_name(const config_reflect::container_info& container, const TypeDecl& item) const {
            using namespace config_reflect;
            string name = item.annotation ? item.annotation->name
                          : item.enumType ? item.enumType->name
                                          : das_to_string(item.baseType);
            name += container.shape == shape_list    ? "_list"
                    : container.shape == shape_array ? "_array"
                    : container.shape == shape_keyed ? "_table"
                                                     : "_map";
            if (container.capacity && container.shape != shape_keyed) {
                name += "_" + to_string(container.capacity);
            }
            while (module.findAnnotation(name)) {
                name += "_";
            }
            return name;
        }

        void bind_class_params() {
            const config_reflect::struct_info* base = config_reflect::reflect<building_static_params>::info<>();
            const string suffix = "::static_params";
            const string prefix = "building_";
            for (int type = BUILDING_NONE + 1; type < BUILDING_MAX; type++) {
                const building_config_model& model = building_static_params::config_model((e_building_type)type);
                if (!model.own_params || model.own_params == base) {
                    continue;
                }
                string name = model.own_params->name;
                if (name.size() <= prefix.size() + suffix.size() || name.compare(0, prefix.size(), prefix) != 0
                    || name.compare(name.size() - suffix.size(), suffix.size(), suffix) != 0) {
                    continue;
                }
                name = name.substr(prefix.size(), name.size() - prefix.size() - suffix.size());
                if (params_names.insert(name).second) {
                    das_config_call::bind_params(module, name, handle(bind(base)), bind(model.own_params),
                      model.own_params, const_cast<void*>(model.values));
                }
            }
        }

        static TypeDeclPtr handle(TypeAnnotation* ann) {
            auto* type = new TypeDecl(Type::tHandle, LineInfo());
            type->annotation = ann;
            return type;
        }

        template <typename T>
        void add_list(const char* name) {
            auto* ann = new ListAnnotation<T>(name, lib);
            module.addAnnotation(ann);
            custom.emplace(std::type_index(typeid(T)), ann);
        }

        template <typename T, typename A>
        void add_custom() {
            auto* ann = new A(lib);
            module.addAnnotation(ann);
            custom.emplace(std::type_index(typeid(T)), ann);
        }
    };

    template <typename C, int N>
    static void add_list_setters(Module& module, ModuleLibrary& lib) {
        using B = das_config_bindings;
        const auto side = SideEffects::modifyArgument;
        addExtern<DAS_BIND_FUN(B::set1<C>)>(module, lib, "set", side, "set1")->args({"list", "a"});
        addExtern<DAS_BIND_FUN(B::set2<C>)>(module, lib, "set", side, "set2")->args({"list", "a", "b"});
        addExtern<DAS_BIND_FUN(B::set3<C>)>(module, lib, "set", side, "set3")->args({"list", "a", "b", "c"});
        addExtern<DAS_BIND_FUN(B::set4<C>)>(module, lib, "set", side, "set4")->args({"list", "a", "b", "c", "d"});
        addExtern<DAS_BIND_FUN(B::set5<C>)>(module, lib, "set", side, "set5")->args({"list", "a", "b", "c", "d", "e"});
        if constexpr (N >= 6) {
            addExtern<DAS_BIND_FUN(B::set6<C>)>(module, lib, "set", side, "set6")
              ->args({"list", "a", "b", "c", "d", "e", "f"});
        }
    }

    template <typename C>
    static void add_list_push(Module& module, ModuleLibrary& lib) {
        addExtern<DAS_BIND_FUN(das_config_bindings::list_push<C>)>(module, lib, "push", SideEffects::modifyArgument,
          "das_config_bindings::list_push")
          ->args({"list", "value"});
    }

    template <typename C>
    static void add_rows(ConfigTypes& types) {
        types.bind(config_reflect::reflect<typename C::value_type>::template info<>());
        addExtern<DAS_BIND_FUN(das_config_bindings::row_add<C>), SimNode_ExtFuncCallRef>(types.module, types.lib, "add",
          SideEffects::modifyArgument, "das_config_bindings::row_add")
          ->args({"list"});
    }

    struct ConfigTableAnnotation : FunctionAnnotation {
        ConfigTableAnnotation() : FunctionAnnotation("config_table") {}

        bool apply(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList& args, string& err) override {
            if (!args.empty()) {
                err = "config_table takes no arguments, the table is named after the function";
                return false;
            }
            func->exports = true;
            return true;
        }

        bool finalize(const FunctionPtr& func, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string& err) override {
            const das_config_table* table = das_config_table::find(func->name.c_str());
            if (!table) {
                err = "config_table: no table " + func->name;
                return false;
            }
            const string& type_name = types[table->name];
            if (!is_table_signature(*func, type_name)) {
                err = "config_table: " + func->name + " must be (var t : " + type_name + ") : void";
                return false;
            }
            return true;
        }

        bool apply(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, string& err) override {
            err = "config_table is not supported for blocks";
            return false;
        }

        bool finalize(ExprBlock*, ModuleGroup&, AnnotationArgumentList&, const AnnotationArgumentList&,
          string&) override {
            return true;
        }

        static bool is_table_signature(const Function& func, const string& type_name) {
            if (func.arguments.size() != 1 || (func.result && !func.result->isVoid())) {
                return false;
            }
            const TypeDeclPtr& type = func.arguments[0]->type;
            return type && type->baseType == Type::tHandle && !type->constant && type->annotation
                   && type->annotation->name == type_name;
        }

        std::map<string, string> types;
    };

    template <typename T>
    static void add_class_params(ConfigTypes& types, const char* name) {
        types.params_names.insert(name);
        types.bind(config_reflect::reflect<typename T::static_params>::template info<>());
        for (const string& function : {string(name), ".`" + string(name)}) {
            addExtern<DAS_BIND_FUN(das_config_bindings::class_params<T>), SimNode_ExtFuncCallRef>(types.module,
              types.lib, function.c_str(), SideEffects::modifyArgument, "das_config_bindings::class_params")
              ->args({"p"});
        }
    }

} // namespace das

das::string das_config_type_name(pcstr cpp_name) {
    das::string name = cpp_name;
    for (size_t at = name.find("::"); at != das::string::npos; at = name.find("::")) {
        name.replace(at, 2, "_");
    }
    return name;
}

void das_bind_config(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;

    ConfigTypes types{module, lib};
    types.custom.emplace(std::type_index(typeid(tile2i)), (TypeAnnotation*)module.findAnnotation("Tile"));
    types.add_custom<xstring, XStringAnnotation>();
    types.add_custom<vec2i, Vec2iAnnotation>();
    types.add_custom<image_desc, ImageDescAnnotation>();
    types.add_custom<int_dcy, IntDcyAnnotation>();
    types.add_custom<int8_dcy, Int8DcyAnnotation>();
    types.add_custom<int16_dcy, Int16DcyAnnotation>();
    types.add_custom<int8_list, Int8ListAnnotation>();
    types.add_custom<vec2i_list, Vec2iListAnnotation>();
    types.add_custom<farm_tile_list, FarmTileListAnnotation>();
    types.add_custom<month_list, MonthListAnnotation>();
    types.add_custom<pick_limits, PickLimitsAnnotation>();
    types.add_custom<figure_type_list, FigureTypeListAnnotation>();
    types.add_custom<corpse_frame_list, CorpseFrameListAnnotation>();
    types.add_list<cycle_list>("cycle_list");
    types.add_list<temple_type_list>("temple_type_list");
    types.add_list<celebrant_type_list>("celebrant_type_list");
    types.add_list<celebrant_group_list>("celebrant_group_list");
    types.add_list<counts_as_list>("counts_as_list");
    types.add_list<look_list>("look_list");
    types.add_list<sled_image_list>("sled_image_list");
    types.add_list<layout_row_list>("layout_row_list");
    types.add_list<army_figure_list>("army_figure_list");
    types.add_list<attack_target_list>("attack_target_list");
    types.add_list<invader_warning_list>("invader_warning_list");
    types.add_list<speed_cycle_list>("speed_cycle_list");
    types.add_list<ram_divisor_list>("ram_divisor_list");
    types.add_list<ram_divisor_row_list>("ram_divisor_row_list");
    types.add_list<speech_file_list>("speech_file_list");
    types.add_list<speech_sound_list>("speech_sound_list");
    types.add_list<speech_phrase_list>("speech_phrase_list");
    types.add_list<building_list_64>("building_list_64");
    types.add_list<auto_cycle_list>("auto_cycle_list");
    types.add_list<warning_road_area_list>("warning_road_area_list");
    types.add_list<warning_requirement_list>("warning_requirement_list");
    types.add_list<warning_stock_list>("warning_stock_list");
    types.add_list<warning_school_list>("warning_school_list");
    types.add_list<warning_material_list>("warning_material_list");
    types.add_list<warning_two_inputs_list>("warning_two_inputs_list");
    types.add_list<warning_finished_good_list>("warning_finished_good_list");
    types.add_list<gatehouse_part_list>("gatehouse_part_list");
    types.add_list<gatehouse_view_list>("gatehouse_view_list");
    types.add_list<gatehouse_order_list>("gatehouse_order_list");
    types.add_list<gatehouse_tower_list>("gatehouse_tower_list");
    types.add_list<overlay_walker_list>("overlay_walker_list");
    types.add_list<overlay_building_list>("overlay_building_list");
    types.add_custom<animations_t, AnimationsAnnotation>();
    types.add_custom<overlay_anims_t, OverlayAnimsAnnotation>();
    types.add_custom<figure_sounds_t, FigureSoundsAnnotation>();
    const auto loop = config_reflect::field<animation_t>("loop", &animation_t::loop);
    types.bind(config_reflect::reflect<animation_t>::info<>())
      ->addFieldEx(loop.name, loop.name, loop.offset, types.field_type(loop));
    types.bind(config_reflect::reflect<building_overlay_anim>::info<>());
    const auto terrain = config_reflect::field<building_static_params>("guild_worker_terrain",
      &building_static_params::guild_worker_terrain);
    types.bind(config_reflect::reflect<building_static_params>::info<>())
      ->addFieldEx(terrain.name, terrain.name, terrain.offset, types.field_type(terrain));
    types.bind(config_reflect::reflect<building_house::house_params_t>::info<>());

    add_class_params<building_conservatory>(types, "conservatory");
    addExtern<DAS_BIND_FUN(das_config_bindings::animation_set_internal_offset)>(module, lib, "set_internal_offset",
      SideEffects::modifyArgument, "das_config_bindings::animation_set_internal_offset")
      ->args({"anim", "value"});

    add_class_params<building_granary>(types, "granary");
    add_class_params<building_fishing_wharf>(types, "fishing_wharf");
    add_class_params<building_shipyard>(types, "shipyard");
    add_class_params<building_ferry>(types, "ferry");
    add_class_params<building_farm_grain>(types, "farm");
    add_class_params<building_irrigation_ditch>(types, "irrigation_ditch");
    add_class_params<building_bazaar>(types, "bazaar");
    add_class_params<building_food_mill>(types, "food_mill");
    add_class_params<building_low_bridge>(types, "low_bridge");
    add_class_params<building_ship_bridge>(types, "ship_bridge");
    add_class_params<building_water_lift>(types, "water_lift");
    add_class_params<building_carpenters_guild>(types, "carpenters_guild");
    add_class_params<building_artisans_guild>(types, "artisans_guild");
    add_class_params<building_burning_ruin>(types, "burning_ruin");
    add_class_params<building_temple_complex_osiris>(types, "temple_complex");
    add_class_params<building_temple_complex_bast>(types, "temple_complex_bast");
    add_class_params<building_decorative_gatehouse>(types, "decorative_gatehouse");
    types.bind_class_params();

    types.bind(config_reflect::reflect<figure_sound_t>::info<>());
    types.bind_figures();
    types.bind(config_reflect::reflect<figure_priest::god_params>::info<>());
    types.bind(config_reflect::reflect<city_overlay_params>::info<>());
    types.bind(config_reflect::reflect<mission_config_t>::info<>());
    types.bind(config_reflect::reflect<mission_timeline_t>::info<>());
    types.bind(config_reflect::reflect<mission_raid_states_t>::info<>());
    auto* table_types = new ConfigTableAnnotation();
    for (const das_config_table* table = das_config_table::tail; table; table = table->next) {
        table_types->types[table->name] = types.field_type(table->type())->annotation->name;
    }
    module.addAnnotation(table_types);
    add_rows<celebrant_group_list>(types);
    add_rows<counts_as_list>(types);
    add_rows<look_list>(types);
    add_rows<sled_image_list>(types);
    add_rows<layout_row_list>(types);
    add_rows<speed_cycle_list>(types);
    add_rows<ram_divisor_row_list>(types);
    add_rows<speech_sound_list>(types);
    add_rows<speech_phrase_list>(types);
    add_rows<auto_cycle_list>(types);
    add_rows<warning_road_area_list>(types);
    add_rows<warning_requirement_list>(types);
    add_rows<warning_stock_list>(types);
    add_rows<warning_school_list>(types);
    add_rows<warning_material_list>(types);
    add_rows<warning_two_inputs_list>(types);
    add_rows<warning_finished_good_list>(types);
    add_rows<gatehouse_part_list>(types);
    add_rows<gatehouse_view_list>(types);
    add_rows<gatehouse_tower_list>(types);
    add_list_push<figure_type_list>(module, lib);
    add_list_push<temple_type_list>(module, lib);
    add_list_push<celebrant_type_list>(module, lib);
    add_list_push<cycle_list>(module, lib);
    addExtern<DAS_BIND_FUN(das_config_bindings::cycles_assign)>(module, lib, "=", SideEffects::modifyArgument,
      "das_config_bindings::cycles_assign")
      ->args({"to", "numbers"});
    add_list_push<attack_target_list>(module, lib);
    add_list_push<ram_divisor_list>(module, lib);
    add_list_push<building_list_64>(module, lib);
    add_list_push<gatehouse_order_list>(module, lib);
    addExtern<DAS_BIND_FUN(das_config_bindings::speech_file_push)>(module, lib, "push", SideEffects::modifyArgument,
      "das_config_bindings::speech_file_push")
      ->args({"list", "file"});
    addExtern<DAS_BIND_FUN(das_config_bindings::army_figures_set)>(module, lib, "set", SideEffects::modifyArgument,
      "das_config_bindings::army_figures_set")
      ->args({"list", "a", "b", "c"});
    addExtern<DAS_BIND_FUN(das_config_bindings::invader_warnings_set)>(module, lib, "set", SideEffects::modifyArgument,
      "das_config_bindings::invader_warnings_set")
      ->args({"list", "a", "b", "c", "d", "e"});
    add_list_push<overlay_walker_list>(module, lib);
    add_list_push<overlay_building_list>(module, lib);
    addExtern<DAS_BIND_FUN(das_config_bindings::priest_add_god), SimNode_ExtFuncCallRef>(module, lib, "add_god",
      SideEffects::modifyArgument, "das_config_bindings::priest_add_god")
      ->args({"p", "name"});

    addExtern<DAS_BIND_FUN(das_config_bindings::building_params), SimNode_ExtFuncCallRef>(module, lib, "params",
      SideEffects::accessExternal, "das_config_bindings::building_params")
      ->args({"b"});

    addExtern<DAS_BIND_FUN(das_config_bindings::assign_xstring)>(module, lib, "=", SideEffects::modifyArgument,
      "das_config_bindings::assign_xstring")
      ->args({"to", "value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::assign_vec2i)>(module, lib, "=", SideEffects::modifyArgument,
      "das_config_bindings::assign_vec2i")
      ->args({"to", "value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::set1<int_dcy>)>(module, lib, "=", SideEffects::modifyArgument, "set1")
      ->args({"to", "value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::set1<int8_dcy>)>(module, lib, "=", SideEffects::modifyArgument, "set1")
      ->args({"to", "value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::set1<int8_list>)>(module, lib, "=", SideEffects::modifyArgument, "set1")
      ->args({"to", "value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::set1<int16_dcy>)>(module, lib, "=", SideEffects::modifyArgument, "set1")
      ->args({"to", "value"});
    add_list_setters<int_dcy, 5>(module, lib);
    add_list_setters<int8_list, 6>(module, lib);
    add_list_setters<int8_dcy, 5>(module, lib);
    add_list_setters<int16_dcy, 5>(module, lib);
    addExtern<DAS_BIND_FUN(das_config_bindings::int8_dcy_get)>(module, lib, "get", SideEffects::accessExternal,
      "das_config_bindings::int8_dcy_get")
      ->args({"value"});
    addExtern<DAS_BIND_FUN(das_config_bindings::house_params), SimNode_ExtFuncCallRef>(module, lib, "house_params",
      SideEffects::modifyArgument, "das_config_bindings::house_params")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(das_config_bindings::house_params), SimNode_ExtFuncCallRef>(module, lib, ".`house_params",
      SideEffects::modifyArgument, "das_config_bindings::house_params")
      ->args({"p"});
    addExtern<DAS_BIND_FUN(das_config_bindings::points_push<vec2i_list>)>(module, lib, "push",
      SideEffects::modifyArgument, "das_config_bindings::points_push")
      ->args({"list", "point"});
    addExtern<DAS_BIND_FUN(das_config_bindings::points_push<farm_tile_list>)>(module, lib, "push",
      SideEffects::modifyArgument, "das_config_bindings::points_push")
      ->args({"list", "point"});
    addExtern<DAS_BIND_FUN(das_config_bindings::months_push)>(module, lib, "push", SideEffects::modifyArgument,
      "das_config_bindings::months_push")
      ->args({"list", "month"});
    addExtern<DAS_BIND_FUN(das_config_bindings::image_set)>(module, lib, "set", SideEffects::modifyArgument,
      "das_config_bindings::image_set")
      ->args({"image", "pack", "id", "offset"});
    addExtern<DAS_BIND_FUN(das_config_bindings::pick_limits_set)>(module, lib, "set", SideEffects::modifyArgument,
      "das_config_bindings::pick_limits_set")
      ->args({"list", "a", "b", "c", "d"});
    addExtern<DAS_BIND_FUN(das_config_bindings::corpse_frames_add)>(module, lib, "add", SideEffects::modifyArgument,
      "das_config_bindings::corpse_frames_add")
      ->args({"list", "wait_ticks", "frame"});
    addExtern<DAS_BIND_FUN(das_config_bindings::animations_add), SimNode_ExtFuncCallRef>(module, lib, "add",
      SideEffects::modifyArgument, "das_config_bindings::animations_add")
      ->args({"anims", "key"});
    addExtern<DAS_BIND_FUN(das_config_bindings::sounds_add), SimNode_ExtFuncCallRef>(module, lib, "add",
      SideEffects::modifyArgument, "das_config_bindings::sounds_add")
      ->args({"sounds", "key"});
    addExtern<DAS_BIND_FUN(das_config_bindings::overlay_anims_add), SimNode_ExtFuncCallRef>(module, lib, "add",
      SideEffects::modifyArgument, "das_config_bindings::overlay_anims_add")
      ->args({"anims", "key"});
}
