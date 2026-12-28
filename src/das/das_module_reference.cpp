#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "game/reference_playthrough.h"

MAKE_TYPE_FACTORY(reference_rows, reference_rows_t);

namespace {

    struct das_reference_bindings {
        static const char* text(const char* value) { return value ? value : ""; }

        static void add_reference_plan(int32_t mission, const char* file) {
            reference_playthrough_t::add_plan(mission, text(file));
        }

        static reference_row_t row(const char* action, int32_t month, const char* name) {
            reference_row_t row{};
            row.action = action;
            row.month = month;
            row.name = text(name);
            return row;
        }
        static reference_row_t row_at(const char* action, int32_t month, const char* name, das::int2 at) {
            reference_row_t row = das_reference_bindings::row(action, month, name);
            row.x = at.x;
            row.y = at.y;
            return row;
        }
        static reference_row_t row_at(const char* action, int32_t month, const char* name, das::int2 at,
          das::int2 size) {
            reference_row_t row = row_at(action, month, name, at);
            row.w = size.x;
            row.h = size.y;
            return row;
        }
        static void plan_road(reference_rows_t& plan, int32_t month, const char* name, das::int2 from, das::int2 to,
          int32_t min_funds) {
            reference_row_t row = row_at("road", month, name, from);
            row.x2 = to.x;
            row.y2 = to.y;
            row.min_funds = min_funds;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_lots(reference_rows_t& plan, int32_t month, const char* name, das::int2 at, das::int2 size,
          int32_t min_funds, const char* reserve) {
            reference_row_t row = row_at("lots", month, name, at, size);
            row.building = BUILDING_HOUSE_CRUDE_HUT;
            row.min_funds = min_funds;
            row.reserve = text(reserve);
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_build(reference_rows_t& plan, int32_t month, const char* name, e_building_type building,
          das::int2 at, int32_t min_funds, int32_t pop, const char* reserve) {
            reference_row_t row = row_at("build", month, name, at);
            row.building = building;
            row.min_funds = min_funds;
            row.pop = pop;
            row.reserve = text(reserve);
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_clear(reference_rows_t& plan, int32_t month, const char* name, das::int2 at, das::int2 size,
          int32_t pop) {
            reference_row_t row = row_at("clear", month, name, at, size);
            row.pop = pop;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_yard_only(reference_rows_t& plan, int32_t month, const char* name, const char* yard,
          e_resource resource, int32_t pop) {
            reference_row_t row = das_reference_bindings::row("yard_only", month, name);
            row.yard = text(yard);
            row.resource = resource;
            row.pop = pop;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_storage_get(reference_rows_t& plan, int32_t month, const char* name, const char* yard,
          e_resource resource) {
            reference_row_t row = das_reference_bindings::row("storage_get", month, name);
            row.yard = text(yard);
            row.resource = resource;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_open_trade(reference_rows_t& plan, int32_t month, const char* name, int32_t city,
          int32_t min_funds, int32_t pop) {
            reference_row_t row = das_reference_bindings::row("open_trade", month, name);
            row.city = city;
            row.min_funds = min_funds;
            row.pop = pop;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_import(reference_rows_t& plan, int32_t month, const char* name, e_resource resource,
          int32_t amount, int32_t min_funds, int32_t pop) {
            reference_row_t row = das_reference_bindings::row("import", month, name);
            row.resource = resource;
            row.amount = amount;
            row.min_funds = min_funds;
            row.pop = pop;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_export(reference_rows_t& plan, int32_t month, const char* name, e_resource resource,
          int32_t amount, int32_t pop) {
            reference_row_t row = das_reference_bindings::row("export", month, name);
            row.resource = resource;
            row.amount = amount;
            row.pop = pop;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_set_tax(reference_rows_t& plan, int32_t month, const char* name, int32_t value) {
            reference_row_t row = das_reference_bindings::row("set_tax", month, name);
            row.value = value;
            reference_playthrough_t::add_row(plan, row);
        }
        static void plan_set_salary(reference_rows_t& plan, int32_t month, const char* name, int32_t value) {
            reference_row_t row = das_reference_bindings::row("set_salary", month, name);
            row.value = value;
            reference_playthrough_t::add_row(plan, row);
        }
    };

} // namespace

void das_bind_reference(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_reference_bindings;
    const auto plan = SideEffects::modifyArgumentAndExternal;

    addExtern<DAS_BIND_FUN(B::add_reference_plan)>(module, lib, "add_reference_plan", SideEffects::modifyExternal,
      "B::add_reference_plan")
      ->args({"mission", "file"});
    addExtern<DAS_BIND_FUN(B::plan_road)>(module, lib, "road", plan, "B::plan_road")
      ->args({"plan", "month", "name", "from", "to", "min_funds"})
      ->arg_init(5, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::plan_lots)>(module, lib, "lots", plan, "B::plan_lots")
      ->args({"plan", "month", "name", "at", "size", "min_funds", "reserve"})
      ->arg_init(5, new ExprConstInt(0))
      ->arg_init(6, new ExprConstString(""));
    addExtern<DAS_BIND_FUN(B::plan_build)>(module, lib, "build", plan, "B::plan_build")
      ->args({"plan", "month", "name", "building", "at", "min_funds", "pop", "reserve"})
      ->arg_init(5, new ExprConstInt(0))
      ->arg_init(6, new ExprConstInt(0))
      ->arg_init(7, new ExprConstString(""));
    addExtern<DAS_BIND_FUN(B::plan_clear)>(module, lib, "clear", plan, "B::plan_clear")
      ->args({"plan", "month", "name", "at", "size", "pop"})
      ->arg_init(5, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::plan_yard_only)>(module, lib, "yard_only", plan, "B::plan_yard_only")
      ->args({"plan", "month", "name", "yard", "resource", "pop"})
      ->arg_init(5, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::plan_storage_get)>(module, lib, "storage_get", plan, "B::plan_storage_get")
      ->args({"plan", "month", "name", "yard", "resource"});
    addExtern<DAS_BIND_FUN(B::plan_open_trade)>(module, lib, "open_trade", plan, "B::plan_open_trade")
      ->args({"plan", "month", "name", "city", "min_funds", "pop"})
      ->arg_init(4, new ExprConstInt(0))
      ->arg_init(5, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::plan_import)>(module, lib, "import", plan, "B::plan_import")
      ->args({"plan", "month", "name", "resource", "amount", "min_funds", "pop"})
      ->arg_init(5, new ExprConstInt(0))
      ->arg_init(6, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::plan_export)>(module, lib, "export", plan, "B::plan_export")
      ->args({"plan", "month", "name", "resource", "amount", "pop"})
      ->arg_init(5, new ExprConstInt(0));
    addExtern<DAS_BIND_FUN(B::plan_set_tax)>(module, lib, "set_tax", plan, "B::plan_set_tax")
      ->args({"plan", "month", "name", "value"});
    addExtern<DAS_BIND_FUN(B::plan_set_salary)>(module, lib, "set_salary", plan, "B::plan_set_salary")
      ->args({"plan", "month", "name", "value"});
}
