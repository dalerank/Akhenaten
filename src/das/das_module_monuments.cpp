#include "daScript/daScript.h"

#include "building/monument_mastaba.h"
#include "building/monument_obelisk.h"
#include "building/monuments.h"
#include "city/city_buildings.h"
#include "city/city_message.h"
#include "city/city_resource.h"
#include "core/image_groups.h"
#include "das/das_types.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "game/resource.h"

DAS_BASE_BIND_ENUM_FACTORY(e_mesage_category, "MesageCategory")
DAS_BASE_BIND_ENUM_CAST(e_mesage_category, "MesageCategory")
DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")

MAKE_TYPE_FACTORY(monument, monument);
MAKE_TYPE_FACTORY(mastaba_parts, mastaba_parts_t);
MAKE_TYPE_FACTORY(obelisk_stages, obelisk_stages_t);

namespace {

    struct das_monument_bindings {
        static bool has_unfinished_monument(e_building_type type) {
            for (building* b = building_begin(); b != building_end(); ++b) {
                if (b->type != type || !building_monument_is_alive(*b)) {
                    continue;
                }
                const building_monument* monument = b->main()->dcast_monument();
                if (monument && monument->is_unfinished()) {
                    return true;
                }
            }
            return false;
        }

        static int32_t yards_stored_staffed(e_resource resource) {
            return city_resource().yards_stored_staffed(resource);
        }

        static void remove_from_staffed_yards(e_resource resource, int32_t amount) {
            events::emit(event_storageyards_remove_resource{resource, amount, true});
        }

        static void post_city_message(e_mesage_category category, const char* text, int32_t param1, const tile2i& tile,
          bool hide_image, const char* help_link) {
            city_message& message = message_manager().post_with_popup_delay(category, true, xstring(text), param1,
              (short)tile.grid_offset());
            message.hide_img = hide_image;
            if (help_link && *help_link) {
                message.help_text_id = localization().message_uid(xstring(help_link));
            }
        }

        static void post_delayed_message(e_mesage_category category, const char* text, int32_t delay) {
            message_manager().post_with_message_delay(category, 1, xstring(text), delay);
        }

        static void add_phase(monument& construction, int32_t id, int32_t architects, int32_t blocks, int32_t bricks,
          int32_t clay) {
            construction.add_phase(id, architects, blocks, bricks, clay);
        }

        static void add_part_row(mastaba_parts_t& parts, e_building_type type, int32_t y,
          const das::TArray<int32_t>& columns) {
            for (const int x : das_numbers(columns)) {
                parts.push_back({type, tile2i{x, y}, nullptr, false});
            }
        }

        static void add_base_part(mastaba_parts_t& parts, e_building_type type, das::int2 offset) {
            parts.push_back({type, tile2i{offset.x, offset.y}, nullptr, true});
        }

        static obelisk_stage stage(e_pack art, int32_t ticks, const das::TArray<das::int2>& ladders) {
            obelisk_stage stage;
            stage.work_ticks = (uint16_t)ticks;
            stage.obelisk_tx = image_desc{(int16_t)art, 1, 0};
            for (uint32_t i = 0; i < ladders.size && !stage.ladders.full(); i++) {
                const das::int2 at = ((const das::int2*)ladders.data)[i];
                stage.ladders.push_back({at.x, at.y});
            }
            return stage;
        }

        static void add_carpenter_stage(obelisk_stages_t& stages, e_pack art, int32_t ticks,
          const das::TArray<das::int2>& ladders, das::int2 point, int32_t timber) {
            obelisk_stage stage = das_monument_bindings::stage(art, ticks, ladders);
            stage.timber = (uint16_t)timber;
            stage.carpenter_point = {point.x, point.y};
            stage.carpenter_need = true;
            building_obelisk::add_stage(stages, stage);
        }

        static void add_stonemason_stage(obelisk_stages_t& stages, e_pack art, int32_t ticks,
          const das::TArray<das::int2>& ladders, das::int2 point) {
            obelisk_stage stage = das_monument_bindings::stage(art, ticks, ladders);
            stage.stonemasons_point = {point.x, point.y};
            stage.stonemasons_need = true;
            building_obelisk::add_stage(stages, stage);
        }
    };

} // namespace

void das_bind_monuments(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_monument_bindings;
    const auto read = SideEffects::accessExternal;
    const auto write = SideEffects::modifyExternal;

    addExtern<DAS_BIND_FUN(B::has_unfinished_monument)>(module, lib, "has_unfinished_monument", read,
      "B::has_unfinished_monument")
      ->args({"type"});
    addExtern<DAS_BIND_FUN(B::yards_stored_staffed)>(module, lib, "yards_stored_staffed", read,
      "B::yards_stored_staffed")
      ->args({"resource"});
    addExtern<DAS_BIND_FUN(B::remove_from_staffed_yards)>(module, lib, "remove_from_staffed_yards", write,
      "B::remove_from_staffed_yards")
      ->args({"resource", "amount"});
    addExtern<DAS_BIND_FUN(B::post_city_message)>(module, lib, "post_city_message", write, "B::post_city_message")
      ->args({"category", "text", "param1", "tile", "hide_image", "help_link"});
    addExtern<DAS_BIND_FUN(B::post_delayed_message)>(module, lib, "post_delayed_message", write,
      "B::post_delayed_message")
      ->args({"category", "text", "delay"});

    const auto params = SideEffects::modifyArgumentAndExternal;
    addExtern<DAS_BIND_FUN(B::add_phase)>(module, lib, "add_phase", params, "B::add_phase")
      ->args({"construction", "id", "architects", "blocks", "bricks", "clay"})
      ->arg_init(3, new ExprConstInt(0))
      ->arg_init(4, new ExprConstInt(0))
      ->arg_init(5, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::add_part_row)>(module, lib, "add_row", params, "B::add_part_row")
      ->args({"parts", "part_type", "y", "columns"});
    addExtern<DAS_BIND_FUN(B::add_base_part)>(module, lib, "add_base", params, "B::add_base_part")
      ->args({"parts", "part_type", "offset"});
    addExtern<DAS_BIND_FUN(B::add_carpenter_stage)>(module, lib, "add_carpenter_stage", params,
      "B::add_carpenter_stage")
      ->args({"stages", "art", "ticks", "ladders", "point", "timber"});
    addExtern<DAS_BIND_FUN(B::add_stonemason_stage)>(module, lib, "add_stonemason_stage", params,
      "B::add_stonemason_stage")
      ->args({"stages", "art", "ticks", "ladders", "point"});
}
