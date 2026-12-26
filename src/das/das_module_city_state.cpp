#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "city/buildings.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "city/city_festival.h"
#include "city/city_floods.h"
#include "city/city_health.h"
#include "city/city_houses.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_migration.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "city/ratings.h"
#include "das/das_types.h"
#include "figure/formation.h"
#include "game/simulation_time.h"
#include "scenario/scenario.h"

#include <cmath>
#include <cstdlib>

struct das_city_view {
    int32_t health() const { return city_health().value; }
    int32_t sentiment() const { return city_sentiment().value; }
    int32_t low_mood_cause() const { return city_sentiment().low_mood_cause; }
    int32_t criminals() const { return city_sentiment().criminals; }
    int32_t num_forts() const { return formations().num_forts(); }
    int32_t max_forts() const { return formations().max_forts(); }
    int32_t workers_needed() const { return city_labor().workers_needed; }
    int32_t unemployment_percentage() const { return city_labor().unemployment_percentage; }
    int32_t kingdom_rating() const { return city_kingdome().rating; }
    int32_t culture_rating() const { return city_ratings().culture; }
    int32_t prosperity_rating() const { return city_ratings().prosperity; }
    int32_t monument_rating() const { return city_ratings().monument; }
    int32_t donate_amount() const { return city_kingdome().donate_amount; }
    int32_t months_since_festival() const { return city_festival().months_since_festival; }
    int32_t percentage_taxed_people() const { return city_taxes().percentage_taxed_people; }
    int32_t houses_missing_more_entertainment() const { return city_houses().missing.more_entertainment; }
    int32_t people_in_manors() const { return city_population().people_in_manors; }
    int32_t nobles_left_this_year() const { return city_migration().nobles_leave_city_this_year; }
    int32_t invading_enemies() const { return city_figures().total_invading_enemies(); }
    int32_t tax_percentage() const { return city_taxes().tax_percentage; }
    int32_t festival_size() const { return city_festival().planned_size; }
    int32_t festival_months_left() const { return city_festival().months_till_next; }
    bool mission_won() const { return scenario().has_won != 0; }
    int32_t month() const { return simtime().month; }
    int32_t year() const { return simtime().year; }
    int32_t start_year() const { return scenario().start_year; }
    bool open_play() const { return scenario().is_open_play; }
    int32_t floods_state() const { return floods().state; }
    bool floods_rising() const {
        return floods().state >= FLOOD_STATE_IMMINENT && floods().state <= FLOOD_STATE_INUNDATED;
    }
    int32_t floods_last_quality() const { return floods().quality_last; }
    bool nilometer_hidden() const { return scenario().env.hide_nilometer; }
    bool nilometer_shown() const { return !scenario().env.hide_nilometer && floods().has_floodplains; }
    bool floods_water_high() const {
        return floods().state_is(FLOOD_STATE_FLOODING) || floods().state_is(FLOOD_STATE_INUNDATED)
               || floods().state_is(FLOOD_STATE_CONTRACTING);
    }
    bool floods_farmable() const { return floods().state_is(FLOOD_STATE_FARMABLE); }
    bool high_fire_risk() const { return city_building_stats().has_high_fire_risk; }
};

MAKE_TYPE_FACTORY(City, das_city_view);

namespace {

    struct das_city_state_bindings {
        static const das_city_view& city() {
            static const das_city_view view;
            return view;
        }

        static bool is_god(int32_t god) { return god >= 0 && god < MAX_GODS; }

        static bool god_known(int32_t god) {
            return is_god(god) && city_gods().is_god_known((e_god)god) != GOD_STATUS_UNKNOWN;
        }

        static int32_t god_mood(int32_t god) { return is_god(god) ? city_gods().gods[god].mood : 0; }

        static int32_t god_months_since_festival(int32_t god) {
            return is_god(god) ? city_gods().gods[god].months_since_festival : 0;
        }

        static int32_t crt_random(int32_t count) { return (int32_t)std::floor(rand() / (RAND_MAX + 1.0) * count); }

        static void figure_say(figure& f, const char* key) {
            f.phrase_key = key ? key : "";
            f.phrase_sound = f.dcast()->get_sound_reaction(f.phrase_key).sound;
        }
    };

} // namespace

namespace das {

    struct CityAnnotation : ManagedStructureAnnotation<das_city_view, false, false> {
        CityAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("City", ml) {
            addProperty<DAS_BIND_MANAGED_PROP(health)>("health", "health");
            addProperty<DAS_BIND_MANAGED_PROP(sentiment)>("sentiment", "sentiment");
            addProperty<DAS_BIND_MANAGED_PROP(low_mood_cause)>("low_mood_cause", "low_mood_cause");
            addProperty<DAS_BIND_MANAGED_PROP(criminals)>("criminals", "criminals");
            addProperty<DAS_BIND_MANAGED_PROP(num_forts)>("num_forts", "num_forts");
            addProperty<DAS_BIND_MANAGED_PROP(max_forts)>("max_forts", "max_forts");
            addProperty<DAS_BIND_MANAGED_PROP(workers_needed)>("workers_needed", "workers_needed");
            addProperty<DAS_BIND_MANAGED_PROP(unemployment_percentage)>("unemployment_percentage",
              "unemployment_percentage");
            addProperty<DAS_BIND_MANAGED_PROP(kingdom_rating)>("kingdom_rating", "kingdom_rating");
            addProperty<DAS_BIND_MANAGED_PROP(culture_rating)>("culture_rating", "culture_rating");
            addProperty<DAS_BIND_MANAGED_PROP(prosperity_rating)>("prosperity_rating", "prosperity_rating");
            addProperty<DAS_BIND_MANAGED_PROP(monument_rating)>("monument_rating", "monument_rating");
            addProperty<DAS_BIND_MANAGED_PROP(donate_amount)>("donate_amount", "donate_amount");
            addProperty<DAS_BIND_MANAGED_PROP(months_since_festival)>("months_since_festival", "months_since_festival");
            addProperty<DAS_BIND_MANAGED_PROP(percentage_taxed_people)>("percentage_taxed_people",
              "percentage_taxed_people");
            addProperty<DAS_BIND_MANAGED_PROP(houses_missing_more_entertainment)>("houses_missing_more_entertainment",
              "houses_missing_more_entertainment");
            addProperty<DAS_BIND_MANAGED_PROP(people_in_manors)>("people_in_manors", "people_in_manors");
            addProperty<DAS_BIND_MANAGED_PROP(nobles_left_this_year)>("nobles_left_this_year", "nobles_left_this_year");
            addProperty<DAS_BIND_MANAGED_PROP(invading_enemies)>("invading_enemies", "invading_enemies");
            addProperty<DAS_BIND_MANAGED_PROP(tax_percentage)>("tax_percentage", "tax_percentage");
            addProperty<DAS_BIND_MANAGED_PROP(festival_size)>("festival_size", "festival_size");
            addProperty<DAS_BIND_MANAGED_PROP(festival_months_left)>("festival_months_left", "festival_months_left");
            addProperty<DAS_BIND_MANAGED_PROP(mission_won)>("mission_won", "mission_won");
            addProperty<DAS_BIND_MANAGED_PROP(month)>("month", "month");
            addProperty<DAS_BIND_MANAGED_PROP(year)>("year", "year");
            addProperty<DAS_BIND_MANAGED_PROP(start_year)>("start_year", "start_year");
            addProperty<DAS_BIND_MANAGED_PROP(open_play)>("open_play", "open_play");
            addProperty<DAS_BIND_MANAGED_PROP(floods_state)>("floods_state", "floods_state");
            addProperty<DAS_BIND_MANAGED_PROP(floods_rising)>("floods_rising", "floods_rising");
            addProperty<DAS_BIND_MANAGED_PROP(floods_last_quality)>("floods_last_quality", "floods_last_quality");
            addProperty<DAS_BIND_MANAGED_PROP(nilometer_hidden)>("nilometer_hidden", "nilometer_hidden");
            addProperty<DAS_BIND_MANAGED_PROP(nilometer_shown)>("nilometer_shown", "nilometer_shown");
            addProperty<DAS_BIND_MANAGED_PROP(floods_water_high)>("floods_water_high", "floods_water_high");
            addProperty<DAS_BIND_MANAGED_PROP(floods_farmable)>("floods_farmable", "floods_farmable");
            addProperty<DAS_BIND_MANAGED_PROP(high_fire_risk)>("high_fire_risk", "high_fire_risk");
        }
    };

} // namespace das

void das_bind_city_state(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_city_state_bindings;

    module.addAnnotation(new CityAnnotation(lib));
    addConstant(module, "MAX_GODS", (int32_t)MAX_GODS);

    addExtern<DAS_BIND_FUN(B::city), SimNode_ExtFuncCallRef>(module, lib, "city", SideEffects::accessExternal,
      "B::city");
    addExtern<DAS_BIND_FUN(B::god_known)>(module, lib, "god_known", SideEffects::accessExternal, "B::god_known")
      ->args({"god"});
    addExtern<DAS_BIND_FUN(B::god_mood)>(module, lib, "god_mood", SideEffects::accessExternal, "B::god_mood")
      ->args({"god"});
    addExtern<DAS_BIND_FUN(B::god_months_since_festival)>(module, lib, "god_months_since_festival",
      SideEffects::accessExternal, "B::god_months_since_festival")
      ->args({"god"});
    addExtern<DAS_BIND_FUN(B::crt_random)>(module, lib, "crt_random", SideEffects::modifyExternal, "B::crt_random")
      ->args({"count"});
    addExtern<DAS_BIND_FUN(B::figure_say)>(module, lib, "say", SideEffects::modifyArgumentAndExternal, "B::figure_say")
      ->args({"f", "key"});
}
