#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "sound/sound.h"
#include "sound/sound_city.h"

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
}
