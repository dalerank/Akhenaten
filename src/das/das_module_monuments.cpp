#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/monument_mastaba.h"
#include "building/monuments.h"
#include "city/city_buildings.h"
#include "city/city_message.h"
#include "city/city_resource.h"
#include "core/image_groups.h"
#include "das/das_types.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "game/resource.h"
#include "widget/city/ornaments.h"

using monument_data = building_monument::runtime_data_t;

DAS_BASE_BIND_ENUM_FACTORY(e_mesage_category, "MesageCategory")
DAS_BASE_BIND_ENUM_CAST(e_mesage_category, "MesageCategory")
DAS_BASE_BIND_ENUM_FACTORY(e_pack, "Pack")
DAS_BASE_BIND_ENUM_CAST(e_pack, "Pack")

MAKE_TYPE_FACTORY(monument, monument);
MAKE_TYPE_FACTORY(mastaba_parts, mastaba_parts_t);
MAKE_TYPE_FACTORY(MonumentData, monument_data);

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

        static void add_monument_phase(e_building_type type, int32_t architects, int32_t blocks, int32_t bricks,
          int32_t clay, int32_t timber) {
            monument& construction = monument::of_das_type(type);
            construction.add_phase((int)construction.phases.size(), architects, blocks, bricks, clay, timber);
        }

        static building_monument* monument_of(const building& b) { return const_cast<building&>(b).dcast_monument(); }

        static monument_data* data_of(const building& b) {
            building_monument* monument = monument_of(b);
            return monument ? &monument->runtime_data() : nullptr;
        }

        static void drop_dead_workers(building& b) {
            if (building_monument* monument = monument_of(b)) {
                monument->drop_dead_workers();
            }
        }

        static bool has_live_worker(const building& b, e_figure_type type) {
            const building_monument* monument = monument_of(b);
            return monument && monument->has_live_worker(type);
        }

        static bool has_free_worker_slot(const building& b) {
            const building_monument* monument = monument_of(b);
            return monument && monument->has_free_worker_slot();
        }

        static bool deliver_resource(building& b, e_resource resource, int32_t amount) {
            building_monument* monument = monument_of(b);
            return monument && monument->deliver_resource(resource, amount);
        }

        static bool advance_phase(building& b) {
            building_monument* monument = monument_of(b);
            return monument && monument->progress();
        }

        static void draw_ornament_tile(const building&, int32_t image, das::int2 offset) {
            das_ornaments().add_tile(image, {offset.x, offset.y});
        }

        static void draw_ornament_sprite(const building&, int32_t image, das::int2 offset) {
            das_ornaments().add_sprite(image, {offset.x, offset.y});
        }
    };

} // namespace

namespace das {

    struct MonumentDataAnnotation : ManagedStructureAnnotation<monument_data, false, false> {
        MonumentDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("MonumentData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(phase)>("phase", "phase");
            addField<DAS_BIND_MANAGED_FIELD(variant)>("current_variant", "variant");
            addField<DAS_BIND_MANAGED_FIELD(resources_pct)>("resources_pct", "resources_pct");
            addField<DAS_BIND_MANAGED_FIELD(carpenter_works)>("carpenter_works", "carpenter_works");
            addField<DAS_BIND_MANAGED_FIELD(stonemason_works)>("stonemason_works", "stonemason_works");
        }
    };

} // namespace das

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
    addExtern<DAS_BIND_FUN(B::add_monument_phase)>(module, lib, "add_monument_phase", write, "B::add_monument_phase")
      ->args({"type", "architects", "blocks", "bricks", "clay", "timber"})
      ->arg_init(2, new ExprConstInt(0))
      ->arg_init(3, new ExprConstInt(0))
      ->arg_init(4, new ExprConstInt(0))
      ->arg_init(5, new ExprConstInt(0));

    addConstant(module, "MONUMENT_FINISHED", (int32_t)MONUMENT_FINISHED);
    module.addAnnotation(new MonumentDataAnnotation(lib));
    addExtern<DAS_BIND_FUN(B::data_of)>(module, lib, "monument_data", read, "B::data_of")->args({"b"});
    addExtern<DAS_BIND_FUN(B::drop_dead_workers)>(module, lib, "drop_dead_workers", params, "B::drop_dead_workers")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::has_live_worker)>(module, lib, "has_live_worker", read, "B::has_live_worker")
      ->args({"b", "type"});
    addExtern<DAS_BIND_FUN(B::has_free_worker_slot)>(module, lib, "has_free_worker_slot", read,
      "B::has_free_worker_slot")
      ->args({"b"});
    addExtern<DAS_BIND_FUN(B::deliver_resource)>(module, lib, "deliver_resource", params, "B::deliver_resource")
      ->args({"b", "resource", "amount"});
    addExtern<DAS_BIND_FUN(B::advance_phase)>(module, lib, "advance_phase", params, "B::advance_phase")->args({"b"});
    addExtern<DAS_BIND_FUN(B::draw_ornament_tile)>(module, lib, "draw_ornament_tile", write, "B::draw_ornament_tile")
      ->args({"b", "image", "offset"});
    addExtern<DAS_BIND_FUN(B::draw_ornament_sprite)>(module, lib, "draw_ornament_sprite", write,
      "B::draw_ornament_sprite")
      ->args({"b", "image", "offset"});
}
