#include "game_config.h"

#include "building/construction/build_planner.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "core/calc.h"
#include "core/script_native.h"
#include "core/profiler.h"
#include "widget/debug_console.h"
#include "scenario/invasion_auto_resolve.h"
#include "city/city_flood_basins.h"

#include <cstring>

namespace {

    void on_bool_feature_maybe_changed(xstring feature_name) {
        if (feature_name == "gameplay_enhanced_auto_resolve_invasions") {
            invasion_auto_resolve().on_feature_maybe_changed();
        }
        if (feature_name == "gameplay_enhanced_flood_basins") {
            flood_basins().rebuild();
            events::emit(event_building_menu_update{"apply_enhanced"});
        }
        if (feature_name == "gameplay_enhanced_food_mill" || feature_name == "gameplay_enhanced_industry_office") {
            events::emit(event_building_menu_update{"apply_enhanced"});
        }
    }

} // namespace

std::optional<bvariant> __game_feature_get(xstring feature_name) {
    auto feature = game_features::find(feature_name);
    if (feature) {
        switch (feature->type()) {
        case setting_bool:
            return bvariant(feature->to_bool());
        case setting_string:
            return bvariant(feature->to_string());
        case setting_float:
            return bvariant(feature->to_float());
        case setting_vec2i:
            return bvariant(feature->to_vec2i());
        default:
            break;
        }
    }
    return std::nullopt;
}
ANK_FUNCTION(__game_feature_get)

int __game_features_count() {
    return static_cast<int>(game_features::all().size());
}
ANK_FUNCTION(__game_features_count)

xstring __game_feature_name(int index) {
    auto all = game_features::all();
    if (index < 0 || index >= (int)all.size())
        return {};

    return all[index]->name;
}
ANK_FUNCTION(__game_feature_name)

xstring __game_feature_text(xstring feature_name) {
    auto feature = game_features::find(feature_name);
    return feature ? feature->text : xstring("<unknown>");
}
ANK_FUNCTION(__game_feature_text)

xstring __game_feature_tooltip(xstring feature_name) {
    auto feature = game_features::find(feature_name);
    if (!feature || feature->text.empty()) {
        return {};
    }

    xstring desc_key;
    desc_key.printf("%s_DESC", feature->text.c_str());
    pcstr desc = localization().text_from_key(desc_key.c_str());
    if (!strcmp(desc, desc_key.c_str())) {
        return {};
    }

    xstring tip;
    tip.printf("%s\n%s", localization().text_from_key(feature->text.c_str()), desc);
    return tip;
}
ANK_FUNCTION(__game_feature_tooltip)

void __game_feature_set(xstring feature_name, bvariant value) {
    auto feature = game_features::find(feature_name);
    if (feature) {
        switch (feature->type()) {
        case setting_bool: {
            // Convert value to bool - handle both bool and int types
            bool bool_value;
            if (value.is_bool()) {
                bool_value = value.as_bool();
            } else if (value.is_int32()) {
                bool_value = value.as_int32() != 0;
            } else if (value.is_uint32()) {
                bool_value = value.as_uint32() != 0;
            } else {
                // Default to false if type is unknown
                bool_value = false;
            }
            feature->set(bool_value);
            on_bool_feature_maybe_changed(feature_name);
            break;
        }
        case setting_string:
            feature->set(value.as_str());
            break;
        case setting_float: {
            float f = 0.f;
            if (value.is_float()) {
                f = value.as_float();
            } else if (value.is_int32()) {
                f = (float)value.as_int32();
            } else if (value.is_uint32()) {
                f = (float)value.as_uint32();
            } else {
                f = value.float_or_def(0.f);
            }
            feature->set(f);
            break;
        }
        case setting_vec2i:
            if (value.is_vec2i()) {
                feature->set(value.as_vec2i());
            }
            break;
        default:
            break;
        }
    }
}
ANK_FUNCTION(__game_feature_set)

int __game_feature_type(xstring feature_name) {
    auto feature = game_features::find(feature_name);
    return feature ? (int)feature->type() : (int)setting_none;
}
ANK_FUNCTION(__game_feature_type)

xstring __game_feature_type_name(int type) {
    pcstr name = e_setting_variant_type_tokens.name((setting_variant_type)type);
    return name ? xstring(name) : xstring("unknown");
}
ANK_FUNCTION(__game_feature_type_name)

std::optional<bvariant> __game_feature_default(xstring feature_name) {
    auto feature = game_features::find(feature_name);
    if (!feature) {
        return std::nullopt;
    }

    const setting_variant& def = feature->defaultv;
    if (std::holds_alternative<bool>(def)) {
        return bvariant(std::get<bool>(def));
    }
    if (std::holds_alternative<float>(def)) {
        return bvariant(std::get<float>(def));
    }
    if (std::holds_alternative<vec2i>(def)) {
        return bvariant(std::get<vec2i>(def));
    }
    if (std::holds_alternative<xstring>(def)) {
        return bvariant(std::get<xstring>(def));
    }
    return std::nullopt;
}
ANK_FUNCTION(__game_feature_default)

void __debug_feature_bool(xstring feature_name, xstring display_name) {
    auto feature = game_features::find(feature_name);
    if (!feature || feature->type() != setting_bool) {
        return;
    }

    bool current = feature->to_bool();
    bool saved = current;
    pcstr label = display_name.empty() ? feature->name.c_str() : display_name.c_str();
    game_debug_show_property(label, current);
    if (saved != current) {
        feature->set(current);
        on_bool_feature_maybe_changed(feature_name);
    }
}
ANK_FUNCTION(__debug_feature_bool)

int __game_feature_groups_count() {
    return (int)game_features::groups().size();
}
ANK_FUNCTION(__game_feature_groups_count)

xstring __game_feature_group_id(int group) {
    const auto& groups = game_features::groups();
    return (group >= 0 && group < (int)groups.size()) ? groups[group].id : xstring();
}
ANK_FUNCTION(__game_feature_group_id)

xstring __game_feature_group_title(int group) {
    const auto& groups = game_features::groups();
    return (group >= 0 && group < (int)groups.size()) ? groups[group].title : xstring();
}
ANK_FUNCTION(__game_feature_group_title)

int __game_feature_group_size(int group) {
    const auto& groups = game_features::groups();
    return (group >= 0 && group < (int)groups.size()) ? (int)groups[group].features.size() : 0;
}
ANK_FUNCTION(__game_feature_group_size)

xstring __game_feature_group_feature(int group, int index) {
    const auto& groups = game_features::groups();
    if (group < 0 || group >= (int)groups.size()) {
        return {};
    }
    const auto& features = groups[group].features;
    return (index >= 0 && index < (int)features.size()) ? features[index]->name : xstring();
}
ANK_FUNCTION(__game_feature_group_feature)
