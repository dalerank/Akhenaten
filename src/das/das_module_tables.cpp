#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_floods.h"
#include "city/city_message.h"
#include "city/city_migration.h"
#include "city/city_religion.h"
#include "core/color.h"
#include "core/image_groups.h"
#include "das/das_types.h"
#include "empire/empire_city.h"
#include "game/localization.h"
#include "graphics/font.h"
#include "graphics/imagepak_holder.h"
#include "grid/image_context.h"
#include "input/cursor_look.h"
#include "scenario/scenario_event_manager.h"
#include "sound/sound.h"
#include "sound/sound_city.h"

DAS_BASE_BIND_ENUM_FACTORY(e_cursor_look, "CursorLook")
DAS_BASE_BIND_ENUM_CAST(e_cursor_look, "CursorLook")
DAS_BASE_BIND_ENUM_FACTORY(e_empire_city, "EmpireCity")
DAS_BASE_BIND_ENUM_CAST(e_empire_city, "EmpireCity")
DAS_BASE_BIND_ENUM_FACTORY(e_event_subtype, "EventSubtype")
DAS_BASE_BIND_ENUM_CAST(e_event_subtype, "EventSubtype")
DAS_BASE_BIND_ENUM_FACTORY(e_font, "Font")
DAS_BASE_BIND_ENUM_CAST(e_font, "Font")
DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")
DAS_BASE_BIND_ENUM_FACTORY(e_popup_message_category, "PopupMessageCategory")
DAS_BASE_BIND_ENUM_CAST(e_popup_message_category, "PopupMessageCategory")
DAS_BASE_BIND_ENUM_FACTORY(e_sound_effect, "SoundEffect")
DAS_BASE_BIND_ENUM_CAST(e_sound_effect, "SoundEffect")
DAS_BASE_BIND_ENUM_FACTORY(e_terrain_image_context, "TerrainImageContext")
DAS_BASE_BIND_ENUM_CAST(e_terrain_image_context, "TerrainImageContext")

MAKE_TYPE_FACTORY(font_config_table, font_configs_t);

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

        static font_configs_t& add_language(const char* lang, const char* caption, const char* key, const char* symbols,
          bool bitmap, const char* font) {
            game_language& language = localization().add_language(text(lang));
            language.caption = text(caption);
            language.key = text(key);
            language.symbols = text(symbols);
            language.is_bitmap_font = bitmap;
            language.font = text(font);
            return language.font_configs;
        }
        static void add_font(e_font font, const char* hint, int32_t image_offset, int32_t space_width,
          int32_t line_height, int32_t letter_spacing, uint32_t tint) {
            font_definition definition{font, image_offset, 0, space_width, letter_spacing, line_height};
            definition.tint = tint;
            fonts().add_font(definition, text(hint));
        }
        static void add_font_shadow(e_font font, uint32_t color, das::int2 offset, int32_t bitmap_passes,
          int32_t ttf_passes) {
            fonts().add_font_shadow(font, color, {offset.x, offset.y}, bitmap_passes, ttf_passes);
        }
        static void add_glyph(uint32_t code, int32_t glyph, const char* hint) {
            fonts().add_glyph(code, glyph, text(hint));
        }

        static void add_image_pack(e_pack pack, const char* name, int32_t index, bool system, bool custom, bool delayed,
          bool compact) {
            images().add_pack({text(name), (int16_t)pack, index, system, custom, delayed, compact});
        }
        static void add_image_context(e_terrain_image_context context, const das::TArray<int32_t>& tiles,
          const das::TArray<int32_t>& offsets, int32_t variants, int32_t canal) {
            map_image_context_add(context, das_numbers(tiles), das_numbers(offsets), variants, canal);
        }

        static void add_cursor(e_cursor_look look, const char* hint, int32_t row, das::int2 hotspot, int32_t frames,
          int32_t frame_ms, int32_t rest_ms) {
            cursor_looks().add(look, text(hint), {row, {hotspot.x, hotspot.y}, frames, frame_ms, rest_ms});
        }

        static void add_cursor_tools(e_cursor_look look, const das::TArray<e_building_type>& buildings) {
            for (uint32_t i = 0; i < buildings.size; i++) {
                cursor_looks().add_tool(look, ((const e_building_type*)buildings.data)[i]);
            }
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

    addExtern<DAS_BIND_FUN(B::add_language), SimNode_ExtFuncCallRef>(module, lib, "add_language", action,
      "B::add_language")
      ->args({"lang", "caption", "key", "symbols", "bitmap", "font"});
    addExtern<DAS_BIND_FUN(B::add_font)>(module, lib, "add_font", action, "B::add_font")
      ->args({"font", "hint", "image_offset", "space_width", "line_height", "letter_spacing", "tint"})
      ->arg_init(5, new ExprConstInt(0))
      ->arg_init(6, new ExprConstUInt(COLOR_MASK_NONE));
    addExtern<DAS_BIND_FUN(B::add_font_shadow)>(module, lib, "add_font_shadow", action, "B::add_font_shadow")
      ->args({"font", "color", "offset", "bitmap_passes", "ttf_passes"});
    addExtern<DAS_BIND_FUN(B::add_glyph)>(module, lib, "add_glyph", action, "B::add_glyph")
      ->args({"code", "glyph", "hint"});
    addExtern<DAS_BIND_FUN(B::add_image_pack)>(module, lib, "add_image_pack", action, "B::add_image_pack")
      ->args({"pack", "name", "index", "system", "custom", "delayed", "compact"})
      ->arg_init(3, new ExprConstBool(false))
      ->arg_init(4, new ExprConstBool(false))
      ->arg_init(5, new ExprConstBool(false))
      ->arg_init(6, new ExprConstBool(false));
    addExtern<DAS_BIND_FUN(B::add_image_context)>(module, lib, "add_image_context", action, "B::add_image_context")
      ->args({"context", "tiles", "offsets", "variants", "canal"});
    addExtern<DAS_BIND_FUN(B::add_cursor)>(module, lib, "add_cursor", action, "B::add_cursor")
      ->args({"look", "hint", "row", "hotspot", "frames", "frame_ms", "rest_ms"})
      ->arg_init(6, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::add_cursor_tools)>(module, lib, "add_cursor_tools", action, "B::add_cursor_tools")
      ->args({"look", "buildings"});
}
