#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "das/das_types.h"
#include "graphics/render_stats.h"

#include <cstring>

struct kingdom_fields : city_kingdome_t {};
struct religion_fields : city_gods_t {};
using kingdom_invasion = decltype(city_kingdome_t::invasion);

MAKE_TYPE_FACTORY(KingdomFields, kingdom_fields);
MAKE_TYPE_FACTORY(KingdomInvasion, kingdom_invasion);
MAKE_TYPE_FACTORY(ReligionFields, religion_fields);

namespace {

    struct das_debug_window_bindings {
        static kingdom_fields& kingdom() { return static_cast<kingdom_fields&>(city_kingdome()); }
        static religion_fields& religion() { return static_cast<religion_fields&>(city_gods()); }

        static double frame_ms() { return render_stats::last_frame().frame_ms; }
        static double phase_ms(const char* name) {
            for (int phase = 0; phase < render_stats::phase_count; phase++) {
                if (!strcmp(render_stats::phase_name((render_stats::e_phase)phase), name ? name : "")) {
                    return render_stats::last_frame().phase_ms[phase];
                }
            }
            return 0.0;
        }
    };

} // namespace

namespace das {

#define DAS_WINDOW_FIELD(name)        addField<DAS_BIND_MANAGED_FIELD(name)>(#name, #name)
#define DAS_WINDOW_NUMBER(name, type) addField<type, offsetof(ManagedType, name)>(#name, #name)

    struct KingdomInvasionAnnotation : ManagedStructureAnnotation<kingdom_invasion, false, false> {
        KingdomInvasionAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("KingdomInvasion", ml) {
            DAS_WINDOW_FIELD(count);
            DAS_WINDOW_FIELD(size);
            DAS_WINDOW_FIELD(soldiers_killed);
            DAS_WINDOW_FIELD(warnings_given);
            DAS_WINDOW_FIELD(days_until_invasion);
            DAS_WINDOW_FIELD(duration_day_countdown);
            DAS_WINDOW_FIELD(retreat_message_shown);
            DAS_WINDOW_FIELD(favour_only);
            DAS_WINDOW_FIELD(cheated);
        }
    };

    struct KingdomFieldsAnnotation : ManagedStructureAnnotation<kingdom_fields, false, false> {
        KingdomFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("KingdomFields", ml) {
            DAS_WINDOW_FIELD(rating);
            DAS_WINDOW_FIELD(rating_last_year);
            DAS_WINDOW_FIELD(rating_cap);
            DAS_WINDOW_FIELD(months_since_gift);
            DAS_WINDOW_FIELD(gift_overdose_penalty);
            DAS_WINDOW_FIELD(donate_amount);
            DAS_WINDOW_FIELD(personal_savings);
            DAS_WINDOW_FIELD(player_rank);
            DAS_WINDOW_FIELD(salary_rank);
            DAS_WINDOW_FIELD(salary_amount);
            DAS_WINDOW_FIELD(months_in_debt);
            DAS_WINDOW_FIELD(years_in_debt);
            DAS_WINDOW_FIELD(bailout_taken);
            DAS_WINDOW_FIELD(bailout_refused_message_shown);
            DAS_WINDOW_FIELD(kingdom_salary_penalty);
            DAS_WINDOW_FIELD(kingdom_milestone_penalty);
            DAS_WINDOW_FIELD(kingdom_ignored_request_penalty);
            DAS_WINDOW_FIELD(invasion);
        }
    };

    struct ReligionFieldsAnnotation : ManagedStructureAnnotation<religion_fields, false, false> {
        ReligionFieldsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ReligionFields", ml) {
            DAS_WINDOW_NUMBER(least_happy_god, int32_t);
            DAS_WINDOW_FIELD(angry_message_delay);
            DAS_WINDOW_FIELD(bast_curse_active);
            DAS_WINDOW_FIELD(ra_150_export_profits_months_left);
            DAS_WINDOW_FIELD(ra_harshly_reduced_trading_months_left);
            DAS_WINDOW_FIELD(ra_no_traders_months_left);
            DAS_WINDOW_FIELD(ra_slightly_reduced_trading_months_left);
            DAS_WINDOW_FIELD(ra_slightly_increased_trading_months_left);
            DAS_WINDOW_FIELD(seth_crush_enemy_troops);
            DAS_WINDOW_FIELD(seth_protect_player_troops_months);
            DAS_WINDOW_FIELD(osiris_double_farm_yield_days);
            DAS_WINDOW_FIELD(osiris_double_farm_yield_used);
            DAS_WINDOW_FIELD(osiris_flood_will_destroy_active);
            DAS_WINDOW_FIELD(coverage);
            DAS_WINDOW_FIELD(coverage_common);
        }
    };

#undef DAS_WINDOW_NUMBER
#undef DAS_WINDOW_FIELD

    template <typename FuncT, FuncT fn>
    static void add_window_state(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

} // namespace das

void das_bind_debug_windows(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_debug_window_bindings;
    const auto read = SideEffects::accessExternal;

    module.addAnnotation(new KingdomInvasionAnnotation(lib));
    module.addAnnotation(new KingdomFieldsAnnotation(lib));
    module.addAnnotation(new ReligionFieldsAnnotation(lib));

    add_window_state<DAS_BIND_FUN(B::kingdom)>(module, lib, "kingdom_fields");
    add_window_state<DAS_BIND_FUN(B::religion)>(module, lib, "religion_fields");
    addExtern<DAS_BIND_FUN(B::frame_ms)>(module, lib, "frame_ms", read, "B::frame_ms");
    addExtern<DAS_BIND_FUN(B::phase_ms)>(module, lib, "frame_phase_ms", read, "B::phase_ms")->args({"phase"});
}
