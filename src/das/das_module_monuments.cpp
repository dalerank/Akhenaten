#include "daScript/daScript.h"

#include "building/monuments.h"
#include "city/city_buildings.h"
#include "city/city_message.h"
#include "city/city_resource.h"
#include "das/das_types.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "game/resource.h"

DAS_BASE_BIND_ENUM_FACTORY(e_mesage_category, "MesageCategory")
DAS_BASE_BIND_ENUM_CAST(e_mesage_category, "MesageCategory")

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
}
