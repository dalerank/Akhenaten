#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_migration.h"
#include "city/city_sentiment.h"
#include "core/settings_vars.h"
#include "das/das_types.h"
#include "figure/enemy_army.h"
#include "figure/formation.h"
#include "game/game_config.h"
#include "game/simulation_time.h"
#include "graphics/view/view.h"
#include "scenario/scenario.h"
#include "sound/sound.h"
#include "widget/city/clouds.h"
#include "widget/debug_console.h"

#if !defined(GAME_PLATFORM_ANDROID)
#include "imgui.h"
#endif

#include <algorithm>
#include <cstring>
#include <string>
#include <utility>
#include <vector>

using clouds_config = clouds_t::config_t;
using sound_channel = sound_manager_t::channel_t;

MAKE_TYPE_FACTORY(SettingValue, setting_variant);
MAKE_TYPE_FACTORY(GameTime, simulation_time_t);
MAKE_TYPE_FACTORY(CitySentiment, city_sentiment_t);
MAKE_TYPE_FACTORY(CityMigration, city_migration_t);
MAKE_TYPE_FACTORY(CloudsConfig, clouds_config);
MAKE_TYPE_FACTORY(EnemyArmy, enemy_army);
MAKE_TYPE_FACTORY(SoundChannel, sound_channel);
MAKE_TYPE_FACTORY(vec2i, vec2i);
MAKE_TYPE_FACTORY(xstring, xstring);

namespace {

    struct das_imgui_bindings {
#if !defined(GAME_PLATFORM_ANDROID)
        static bool tree_node(const char* id, const char* label) {
            return ImGui::TreeNodeEx(text(id), ImGuiTreeNodeFlags_None, "%s", text(label));
        }
        static bool tree_node_named(const char* name) { return tree_node(name, name); }
        static void tree_pop() { ImGui::TreePop(); }
        static void begin_table(const char* id) {
            ImGui::BeginTable(text(id), 2, ImGuiTableFlags_BordersOuter | ImGuiTableFlags_Resizable);
        }
        static void end_table() { ImGui::EndTable(); }
        static void tree_row(int32_t id, const char* label, bool opened, const das::TBlock<void>& rows,
          das::Context* ctx, das::LineInfoArg* at) {
            ImGui::PushID(id);
            ImGui::TableNextRow();
            ImGui::TableSetColumnIndex(0);
            ImGui::AlignTextToFramePadding();
            const bool open = ImGui::TreeNodeEx("row",
              opened ? ImGuiTreeNodeFlags_DefaultOpen : ImGuiTreeNodeFlags_None, "%s", text(label));
            ImGui::TableSetColumnIndex(1);
            if (open) {
                das::das_invoke<void>::invoke(ctx, at, rows);
                ImGui::TreePop();
            }
            ImGui::PopID();
        }
        static bool checkbox(const char* label, bool& field) { return ImGui::Checkbox(text(label), &field); }
        static void show_text(const char* value) { ImGui::TextUnformatted(text(value)); }
        static void same_line() { ImGui::SameLine(); }
        static bool button(const char* label) { return ImGui::Button(text(label)); }
        static void next_width(float width) { ImGui::SetNextItemWidth(width); }
        static float free_width() { return ImGui::GetContentRegionAvail().x; }
        static char* input_text(const char* id, const char* value, das::Context* ctx, das::LineInfoArg* at) {
            char buf[256] = "";
            strncpy(buf, text(value), sizeof(buf) - 1);
            ImGui::InputText(text(id), buf, sizeof(buf));
            return ctx->allocateString(buf, (uint32_t)strlen(buf), at);
        }
#else
        static bool tree_node(const char*, const char*) { return false; }
        static bool tree_node_named(const char*) { return false; }
        static void tree_pop() {}
        static void begin_table(const char*) {}
        static void end_table() {}
        static void tree_row(int32_t, const char*, bool, const das::TBlock<void>&, das::Context*, das::LineInfoArg*) {}
        static bool checkbox(const char*, bool&) { return false; }
        static void show_text(const char*) {}
        static void same_line() {}
        static bool button(const char*) { return false; }
        static void next_width(float) {}
        static float free_width() { return 0.f; }
        static char* input_text(const char*, const char* value, das::Context*, das::LineInfoArg*) {
            return (char*)value;
        }
#endif

        static const char* text(const char* value) { return value ? value : ""; }

        template <typename T>
        static void edit_row(const char* label, T& field) {
            game_debug_show_property(text(label), field);
        }
        static void edit_type_row(const char* label, e_building_type& field) {
            game_debug_show_property(text(label), (uint16_t&)field);
        }

        static void int_row(const char* label, int32_t value) { game_debug_show_property(text(label), value, true); }
        template <typename T>
        static void number_row(const char* label, T value) {
            game_debug_show_property(text(label), value, true);
        }
        static void float_row(const char* label, float value) {
            const int32_t whole = (int32_t)value;
            if ((float)whole == value) {
                int_row(label, whole);
            } else {
                game_debug_show_property(text(label), value, true);
            }
        }
        static void double_row(const char* label, double value) { game_debug_show_property(text(label), value, true); }
        static void point_row(const char* label, das::int2 value) {
            game_debug_show_property(text(label), vec2i(value.x, value.y), true);
        }
        static void text_row(const char* label, const char* value) {
            game_debug_show_property(text(label), text(value));
        }
        static void name_row(const char* label, const xstring& value) {
            game_debug_show_property(text(label), value, true);
        }
        static bool button_row(const char* label) {
            bool pressed = false;
            game_debug_show_property(text(label), [&pressed] { pressed = true; });
            return pressed;
        }
        static bool bool_row(const char* label, bool value) {
            game_debug_show_property(text(label), value);
            return value;
        }
        static void setting_row(const char* label, const setting_variant& value) {
            switch (value.index()) {
            case setting_bool:
                bool_row(label, std::get<bool>(value));
                break;
            case setting_float:
                float_row(label, std::get<float>(value));
                break;
            case setting_vec2i:
                game_debug_show_property(text(label), std::get<vec2i>(value), true);
                break;
            case setting_string:
                text_row(label, std::get<xstring>(value).c_str());
                break;
            default:
                break;
            }
        }

        static char* kept_text(const char* id, das::Context* ctx, das::LineInfoArg* at) {
            const xstring& value = debug_windows().texts[text(id)];
            return value.empty() ? nullptr : ctx->allocateString(value.c_str(), (uint32_t)strlen(value.c_str()), at);
        }
        static void keep_text(const char* id, const char* value) { debug_windows().texts[text(id)] = text(value); }
    };

    struct das_debug_bindings {
        static simulation_time_t& game_time() { return simtime(); }
        static city_sentiment_t& sentiment() { return city_sentiment(); }
        static city_migration_t& migration() { return city_migration(); }

        static int32_t& mouse_grid_offset() { return camera().mouse_grid_offset; }
        static char* mouse_terrain(das::Context* ctx, das::LineInfoArg* at) {
            const xstring& name = camera().mouse_terrain_type;
            return name.empty() ? nullptr : ctx->allocateString(name.c_str(), (uint32_t)strlen(name.c_str()), at);
        }

        static clouds_config& cloud_settings() { return clouds().config; }

        static int32_t armies_max() { return enemy_armies_t::MAX_ENEMY_ARMIES; }
        static enemy_army& army_at(int32_t index) { return *enemy_armies().get_editable((uint8_t)index); }
        static void each_battalion(const enemy_army& army, const das::TBlock<void, int32_t>& block, das::Context* ctx,
          das::LineInfoArg* at) {
            for (int i = 1; i < MAX_FORMATIONS; i++) {
                const formation* m = formations().get(i);
                if (m->in_use && !m->is_herd && !m->own_batalion && m->invasion_id == army.army_id) {
                    das::das_invoke<void>::invoke<int32_t>(ctx, at, block, m->id);
                }
            }
        }

        static sound_channel& channel_at(int32_t index) { return sound_manager().channels()[index]; }
        static char* channel_file(const sound_channel& channel, das::Context* ctx, das::LineInfoArg* at) {
            const char* name = channel.filename.c_str();
            return ctx->allocateString(name, (uint32_t)strlen(name), at);
        }

        static const setting_variant& feature_default(const char* name) {
            static const setting_variant none;
            const auto* feature = game_features::find(xstring(name ? name : ""));
            return feature ? feature->defaultv : none;
        }

        static std::vector<std::pair<xstring, setting_variant>> mission_vars() {
            std::vector<std::pair<xstring, setting_variant>> vars;
            scenario().vars.foreach_vars(
              [&](xstring name, const setting_variant& value) { vars.push_back({name, value}); });
            return vars;
        }
        static int32_t mission_vars_count() { return (int32_t)mission_vars().size(); }
        static void each_mission_var(const das::TBlock<void, const char*, const setting_variant>& block,
          das::Context* ctx, das::LineInfoArg* at) {
            auto vars = mission_vars();
            std::sort(vars.begin(), vars.end(),
              [](const auto& a, const auto& b) { return strcmp(a.first.c_str(), b.first.c_str()) < 0; });
            for (const auto& [name, value] : vars) {
                das::das_invoke<void>::invoke<const char*, const setting_variant&>(ctx, at, block, name.c_str(), value);
            }
        }

        static int32_t migration_caps_count() { return (int32_t)city_migration().get_migration_caps().size(); }
        static void each_migration_cap(const das::TBlock<void, const char*, int32_t>& block, das::Context* ctx,
          das::LineInfoArg* at) {
            for (const auto& [reason, cap] : city_migration().get_migration_caps()) {
                das::das_invoke<void>::invoke<const char*, int32_t>(ctx, at, block, reason.c_str(), cap);
            }
        }
    };

} // namespace

namespace das {

#define DAS_DEBUG_FIELD(name) addField<DAS_BIND_MANAGED_FIELD(name)>(#name, #name)

    struct SettingValueAnnotation : ManagedStructureAnnotation<setting_variant, false, false> {
        SettingValueAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("SettingValue", ml) {}
    };

    struct GameTimeAnnotation : ManagedStructureAnnotation<simulation_time_t, false, false> {
        GameTimeAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("GameTime", ml) {
            DAS_DEBUG_FIELD(day);
            DAS_DEBUG_FIELD(month);
            DAS_DEBUG_FIELD(year);
        }
    };

    struct CitySentimentAnnotation : ManagedStructureAnnotation<city_sentiment_t, false, false> {
        CitySentimentAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("CitySentiment", ml) {
            DAS_DEBUG_FIELD(value);
            DAS_DEBUG_FIELD(previous_value);
            DAS_DEBUG_FIELD(message_delay);
            DAS_DEBUG_FIELD(include_huts);
            DAS_DEBUG_FIELD(unemployment_pct);
            DAS_DEBUG_FIELD(wages);
            DAS_DEBUG_FIELD(low_mood_cause);
            DAS_DEBUG_FIELD(protesters);
            DAS_DEBUG_FIELD(criminals);
            DAS_DEBUG_FIELD(last_mugger_message);
            DAS_DEBUG_FIELD(contribution_taxes);
            DAS_DEBUG_FIELD(contribution_wages);
            DAS_DEBUG_FIELD(contribution_employment);
            DAS_DEBUG_FIELD(contribution_penalty_huts);
            DAS_DEBUG_FIELD(contribution_monuments);
            DAS_DEBUG_FIELD(contribution_religion_coverage);
        }
    };

    struct CityMigrationAnnotation : ManagedStructureAnnotation<city_migration_t, false, false> {
        CityMigrationAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("CityMigration", ml) {
            DAS_DEBUG_FIELD(invading_cap);
            DAS_DEBUG_FIELD(migration_cap);
            DAS_DEBUG_FIELD(percentage_by_sentiment);
            DAS_DEBUG_FIELD(percentage_by_unemployments);
            DAS_DEBUG_FIELD(emigration_message_shown);
            DAS_DEBUG_FIELD(newcomers);
            DAS_DEBUG_FIELD(percentage);
            DAS_DEBUG_FIELD(refused_immigrants_today);
            DAS_DEBUG_FIELD(emigrated_today);
            DAS_DEBUG_FIELD(immigrated_today);
            DAS_DEBUG_FIELD(emigration_queue_size);
            DAS_DEBUG_FIELD(immigration_queue_size);
            DAS_DEBUG_FIELD(immigration_duration);
            DAS_DEBUG_FIELD(emigration_amount_per_batch);
            DAS_DEBUG_FIELD(emigration_duration);
            DAS_DEBUG_FIELD(immigration_amount_per_batch);
            DAS_DEBUG_FIELD(nobles_leave_city_this_year);
        }
    };

    struct CloudsConfigAnnotation : ManagedStructureAnnotation<clouds_config, false, false> {
        CloudsConfigAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("CloudsConfig", ml) {
            DAS_DEBUG_FIELD(num_cloud_ellipses);
            DAS_DEBUG_FIELD(cloud_alpha_increase);
            DAS_DEBUG_FIELD(cloud_columns);
            DAS_DEBUG_FIELD(cloud_rows);
            DAS_DEBUG_FIELD(cloud_width);
            DAS_DEBUG_FIELD(cloud_height);
            DAS_DEBUG_FIELD(cloud_size_ratio);
            DAS_DEBUG_FIELD(cloud_scale);
            DAS_DEBUG_FIELD(cloud_min_creation_timeout);
            DAS_DEBUG_FIELD(cloud_max_creation_timeout);
            DAS_DEBUG_FIELD(pause_min_frames);
        }
    };

    struct EnemyArmyAnnotation : ManagedStructureAnnotation<enemy_army, false, false> {
        EnemyArmyAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EnemyArmy", ml) {
            DAS_DEBUG_FIELD(army_id);
            DAS_DEBUG_FIELD(formation_id);
            DAS_DEBUG_FIELD(layout);
            DAS_DEBUG_FIELD(home);
            DAS_DEBUG_FIELD(destination);
            DAS_DEBUG_FIELD(destination_building_id);
            DAS_DEBUG_FIELD(num_batalions);
            DAS_DEBUG_FIELD(ignore_pharaoh_soldiers);
            DAS_DEBUG_FIELD(buildings_to_destroy);
            DAS_DEBUG_FIELD(buildings_destroyed);
        }
    };

    struct SoundChannelAnnotation : ManagedStructureAnnotation<sound_channel, false, false> {
        SoundChannelAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("SoundChannel", ml) {
            DAS_DEBUG_FIELD(left_pan);
            DAS_DEBUG_FIELD(right_pan);
            DAS_DEBUG_FIELD(playing);
        }
    };

#undef DAS_DEBUG_FIELD

    template <typename FuncT, FuncT fn>
    static void add_debug_call(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args, SideEffects effects = SideEffects::accessExternal) {
        addExtern<FuncT, fn>(module, lib, name, effects, name)->args(args);
    }

    template <typename FuncT, FuncT fn>
    static void add_debug_state(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

} // namespace das

static void das_bind_imgui(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using G = das_imgui_bindings;
    const auto draw = SideEffects::modifyExternal;
    const auto edit = SideEffects::modifyArgumentAndExternal;

    add_debug_call<DAS_BIND_FUN(G::tree_node)>(module, lib, "imgui_tree_node", {"id", "label"}, draw);
    add_debug_call<DAS_BIND_FUN(G::tree_node_named)>(module, lib, "imgui_tree_node", {"name"}, draw);
    add_debug_call<DAS_BIND_FUN(G::tree_pop)>(module, lib, "imgui_tree_pop", {}, draw);
    add_debug_call<DAS_BIND_FUN(G::begin_table)>(module, lib, "imgui_begin_table", {"id"}, draw);
    add_debug_call<DAS_BIND_FUN(G::end_table)>(module, lib, "imgui_end_table", {}, draw);
    add_debug_call<DAS_BIND_FUN(G::tree_row)>(module, lib, "imgui_tree_row",
      {"id", "label", "opened", "rows", "context", "at"}, draw);
    add_debug_call<DAS_BIND_FUN(G::checkbox)>(module, lib, "imgui_checkbox", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::show_text)>(module, lib, "imgui_text", {"text"}, draw);
    add_debug_call<DAS_BIND_FUN(G::same_line)>(module, lib, "imgui_same_line", {}, draw);
    add_debug_call<DAS_BIND_FUN(G::button)>(module, lib, "imgui_button", {"label"}, draw);
    add_debug_call<DAS_BIND_FUN(G::next_width)>(module, lib, "imgui_next_width", {"width"}, draw);
    add_debug_call<DAS_BIND_FUN(G::free_width)>(module, lib, "imgui_free_width", {});
    add_debug_call<DAS_BIND_FUN(G::input_text)>(module, lib, "imgui_input_text", {"id", "text", "context", "at"}, draw);
    add_debug_call<DAS_BIND_FUN(G::kept_text)>(module, lib, "imgui_kept_text", {"id", "context", "at"});
    add_debug_call<DAS_BIND_FUN(G::keep_text)>(module, lib, "imgui_keep_text", {"id", "text"}, draw);

    add_debug_call<DAS_BIND_FUN(G::edit_row<int32_t>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<int8_t>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<uint8_t>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<int16_t>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<uint16_t>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<float>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<bool>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_type_row)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<vec2i>)>(module, lib, "edit_row", {"label", "field"}, edit);
    add_debug_call<DAS_BIND_FUN(G::edit_row<tile2i>)>(module, lib, "edit_row", {"label", "field"}, edit);

    add_debug_call<DAS_BIND_FUN(G::int_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::number_row<int8_t>)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::number_row<uint8_t>)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::number_row<int16_t>)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::number_row<uint16_t>)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::float_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::double_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::point_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::text_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::name_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::setting_row)>(module, lib, "show_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::bool_row)>(module, lib, "check_row", {"label", "value"}, draw);
    add_debug_call<DAS_BIND_FUN(G::button_row)>(module, lib, "button_row", {"label"}, draw);
}

void das_bind_debug(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_debug_bindings;

    module.addAnnotation(new SettingValueAnnotation(lib));
    module.addAnnotation(new GameTimeAnnotation(lib));
    module.addAnnotation(new CitySentimentAnnotation(lib));
    module.addAnnotation(new CityMigrationAnnotation(lib));
    module.addAnnotation(new CloudsConfigAnnotation(lib));
    module.addAnnotation(new EnemyArmyAnnotation(lib));
    module.addAnnotation(new SoundChannelAnnotation(lib));
    das_bind_imgui(module, lib);

    add_debug_state<DAS_BIND_FUN(B::game_time)>(module, lib, "game_time");
    add_debug_state<DAS_BIND_FUN(B::sentiment)>(module, lib, "city_sentiment");
    add_debug_state<DAS_BIND_FUN(B::migration)>(module, lib, "city_migration");
    add_debug_state<DAS_BIND_FUN(B::cloud_settings)>(module, lib, "clouds_config");
    add_debug_state<DAS_BIND_FUN(B::army_at)>(module, lib, "enemy_army_at", {"index"});
    add_debug_state<DAS_BIND_FUN(B::channel_at)>(module, lib, "sound_channel_at", {"index"});
    add_debug_state<DAS_BIND_FUN(B::mouse_grid_offset)>(module, lib, "camera_mouse_grid_offset");

    add_debug_call<DAS_BIND_FUN(B::mouse_terrain)>(module, lib, "camera_mouse_terrain", {"context", "at"});
    add_debug_call<DAS_BIND_FUN(B::armies_max)>(module, lib, "enemy_armies_max", {});
    add_debug_call<DAS_BIND_FUN(B::each_battalion)>(module, lib, "each_battalion", {"army", "block", "context", "at"},
      SideEffects::modifyExternal);
    add_debug_call<DAS_BIND_FUN(B::channel_file)>(module, lib, ".`file", {"channel", "context", "at"});

    add_debug_state<DAS_BIND_FUN(B::feature_default)>(module, lib, "game_feature_default", {"name"});
    add_debug_call<DAS_BIND_FUN(B::mission_vars_count)>(module, lib, "mission_vars_count", {});
    add_debug_call<DAS_BIND_FUN(B::each_mission_var)>(module, lib, "each_mission_var", {"block", "context", "at"},
      SideEffects::modifyExternal);
    add_debug_call<DAS_BIND_FUN(B::migration_caps_count)>(module, lib, "migration_caps_count", {});
    add_debug_call<DAS_BIND_FUN(B::each_migration_cap)>(module, lib, "each_migration_cap", {"block", "context", "at"},
      SideEffects::modifyExternal);
}
