#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_floods.h"
#include "city/city_message.h"
#include "city/city_migration.h"
#include "city/city_religion.h"
#include "das/das_types.h"
#include "empire/empire_city.h"
#include "scenario/scenario_event_manager.h"
#include "sound/sound.h"
#include "sound/sound_city.h"

DAS_BASE_BIND_ENUM_FACTORY(e_empire_city, "EmpireCity")
DAS_BASE_BIND_ENUM_CAST(e_empire_city, "EmpireCity")
DAS_BASE_BIND_ENUM_FACTORY(e_event_subtype, "EventSubtype")
DAS_BASE_BIND_ENUM_CAST(e_event_subtype, "EventSubtype")
DAS_BASE_BIND_ENUM_FACTORY(e_popup_message_category, "PopupMessageCategory")
DAS_BASE_BIND_ENUM_CAST(e_popup_message_category, "PopupMessageCategory")
DAS_BASE_BIND_ENUM_FACTORY(e_sound_effect, "SoundEffect")
DAS_BASE_BIND_ENUM_CAST(e_sound_effect, "SoundEffect")

namespace {

    struct das_table_bindings {
        static const char* text(const char* value) { return value ? value : ""; }

        static void add_city_sound(const char* id, const char* file, bool stream) {
            sound_city().add_sound(text(id), text(file), stream);
        }
        static void add_terrain_sound(int32_t terrain, const char* sound) {
            sound_city_t::add_terrain_sound(terrain, text(sound));
        }
        static void add_zoo_ambient(int32_t min_population, const char* sound) {
            sound_city_t::add_zoo_ambient(min_population, text(sound));
        }
        static void add_sound_effect(e_sound_effect effect, const char* file) {
            sound_manager().set_effect_file(effect, text(file));
        }

        static void add_god_mood_bolts(int32_t min_mood, const das::TArray<int32_t>& happy_ankhs,
          const das::TArray<int32_t>& wrath_bolts) {
            city_gods_t::add_mood_bolts(min_mood, das_numbers(happy_ankhs), das_numbers(wrath_bolts));
        }
        static void add_popup_category(e_popup_message_category category, const char* hint,
          const das::TArray<char*>& messages) {
            popup_messages_add_category(category, text(hint), das_strings<xstring>(messages));
        }
    };

} // namespace

void das_bind_tables(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_table_bindings;
    const auto action = SideEffects::modifyExternal;

    addExtern<DAS_BIND_FUN(B::add_city_sound)>(module, lib, "add_city_sound", action, "B::add_city_sound")
      ->args({"id", "file", "stream"})
      ->arg_init(1, new ExprConstString(""))
      ->arg_init(2, new ExprConstBool(false));
    addExtern<DAS_BIND_FUN(B::add_terrain_sound)>(module, lib, "add_terrain_sound", action, "B::add_terrain_sound")
      ->args({"terrain", "sound"});
    addExtern<DAS_BIND_FUN(B::add_zoo_ambient)>(module, lib, "add_zoo_ambient", action, "B::add_zoo_ambient")
      ->args({"min_population", "sound"});
    addExtern<DAS_BIND_FUN(B::add_sound_effect)>(module, lib, "add_sound_effect", action, "B::add_sound_effect")
      ->args({"effect", "file"});

    addExtern<DAS_BIND_FUN(floods_t::add_quality_step)>(module, lib, "add_flood_quality_step", action,
      "floods_t::add_quality_step")
      ->args({"weight", "delta"});
    addExtern<DAS_BIND_FUN(B::add_god_mood_bolts)>(module, lib, "add_god_mood_bolts", action, "B::add_god_mood_bolts")
      ->args({"min_mood", "happy_ankhs", "wrath_bolts"});
    addExtern<DAS_BIND_FUN(city_migration_t::add_sentiment_step)>(module, lib, "add_migration_by_sentiment", action,
      "city_migration_t::add_sentiment_step")
      ->args({"sentiment", "percentage"});
    addExtern<DAS_BIND_FUN(city_migration_t::add_unemployment_step)>(module, lib, "add_migration_by_unemployment",
      action, "city_migration_t::add_unemployment_step")
      ->args({"unemployment", "percentage"});
    addExtern<DAS_BIND_FUN(B::add_popup_category)>(module, lib, "add_popup_category", action, "B::add_popup_category")
      ->args({"category", "hint", "messages"});
    addExtern<DAS_BIND_FUN(empire_city::add_type_change)>(module, lib, "add_city_type_change", action,
      "empire_city::add_type_change")
      ->args({"event", "from", "to"});
}
