#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "building/monuments.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "city/city_finance.h"
#include "city/city_houses.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_local_cults.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/city_resource.h"
#include "city/coverage.h"
#include "city/entertainment.h"
#include "city/military.h"
#include "city/ratings.h"
#include "das/das_types.h"
#include "das/das_windows.h"
#include "game/game_events.h"
#include "figure/formation.h"
#include "game/game_config.h"
#include "graphics/elements/ui.h"
#include "scenario/distant_battle.h"
#include "scenario/request.h"
#include "scenario/scenario.h"
#include "window/advisor/advisor_comments.h"
#include "window/autoconfig_window.h"
#include "window/popup_dialog.h"

#define DAS_VIEW_PROP(name)  addProperty<DAS_BIND_MANAGED_PROP(name)>(#name, #name)
#define DAS_VIEW_FIELD(name) addField<DAS_BIND_MANAGED_FIELD(name)>(#name, #name)

using year_income = finance_overview::income_t;
using year_expenses = finance_overview::expenses_t;

struct das_finance_view {
    int32_t wages() const { return city_finance().wages; }
    int32_t wages_kingdom() const { return city_finance().wages_kingdome; }
    int32_t grain_wages() const { return city_finance().wages_grain_deben_so_far; }
    int32_t grain_wages_last_year() const { return city_finance().wages_grain_deben_last_year; }
    int32_t tribute_unpaid_years() const { return city_finance().tribute_not_paid_total_years; }
    bool tribute_unpaid_last_year() const { return city_finance().tribute_not_paid_last_year; }
    int32_t cheated_money() const { return city_finance().cheated_money; }
};

struct das_labor_view {
    int32_t available() const { return city_labor().workers_available; }
    int32_t needed() const { return city_labor().workers_needed; }
    int32_t employed() const { return city_labor().workers_employed; }
    int32_t unemployed() const { return city_labor().workers_unemployed; }
    int32_t unemployment_percentage() const { return city_labor().unemployment_percentage; }
};

struct das_population_view {
    int32_t current() const { return city_population().current; }
    int32_t highest_ever() const { return city_population().highest_ever; }
    int32_t in_manors() const { return city_population().people_in_manors; }
    int32_t in_shanties() const { return city_population().people_in_shanties; }
    int32_t yearly_births() const { return city_population().yearly_births; }
    int32_t yearly_deaths() const { return city_population().yearly_deaths; }
    int32_t room_in_houses() const { return city_population().room_in_houses; }
    int32_t total_capacity() const { return city_population().total_capacity; }
    int32_t school_age() const { return city_population().school_age; }
    int32_t academy_age() const { return city_population().academy_age; }
};

struct das_ratings_view {
    int32_t prosperity() const { return city_ratings().prosperity; }
    int32_t prosperity_max() const { return city_ratings().prosperity_max; }
    int32_t prosperity_trend() const { return city_ratings().prosperity_explanation_now().trend; }
    int32_t prosperity_reason() const { return city_ratings().prosperity_explanation_now().reason; }
    int32_t monument() const { return city_ratings().monument; }
    int32_t kingdom_change() const { return city_kingdome().kingdom_change; }
    int32_t milestone_penalty() const { return city_kingdome().kingdom_milestone_penalty; }
    int32_t ignored_request_penalty() const { return city_kingdome().kingdom_ignored_request_penalty; }
    int32_t personal_savings() const { return city_kingdome().personal_savings; }
};

struct das_houses_view {
    int32_t health() const { return city_houses().culture_demands().health; }
    int32_t religion() const { return city_houses().culture_demands().religion; }
    int32_t education() const { return city_houses().culture_demands().education; }
    int32_t missing_entertainment() const { return city_houses().missing.entertainment; }
    int32_t missing_more_entertainment() const { return city_houses().missing.more_entertainment; }
};

struct das_army_view {
    int32_t enemies() const { return city_figures().enemies; }
    int32_t kingdom_soldiers() const { return city_figures().kingdome_soldiers; }
    int32_t rioters() const { return city_figures().rioters; }
    int32_t battalions() const { return city_military().total_batalions; }
    int32_t soldiers() const { return city_military().total_soldiers; }
    int32_t soldier_figures() const { return city_figures().soldiers; }
    int32_t battalions_in_service() const { return city_military().kingdome_service_batalions; }
    int32_t months_until_battle() const { return distant_battles().battle.months_until_battle; }
    int32_t months_to_travel_forth() const { return distant_battles().battle.egyptian_months_to_travel_forth; }
    int32_t months_to_travel_back() const { return distant_battles().battle.egyptian_months_to_travel_back; }
    bool dispatched() const { return distant_battles().dispatched_army.state != dispatched_army_t::state_inactive; }
};

MAKE_TYPE_FACTORY(YearIncome, year_income);
MAKE_TYPE_FACTORY(YearExpenses, year_expenses);
MAKE_TYPE_FACTORY(YearFinance, finance_overview);
MAKE_TYPE_FACTORY(Finance, das_finance_view);
MAKE_TYPE_FACTORY(Labor, das_labor_view);
MAKE_TYPE_FACTORY(LaborPool, labor_category);
MAKE_TYPE_FACTORY(Population, das_population_view);
MAKE_TYPE_FACTORY(Ratings, das_ratings_view);
MAKE_TYPE_FACTORY(HouseDemands, das_houses_view);
MAKE_TYPE_FACTORY(HouseRequirements, house_demands_requiring);
MAKE_TYPE_FACTORY(EntertainmentShows, city_entertainment_t);
MAKE_TYPE_FACTORY(Army, das_army_view);
MAKE_TYPE_FACTORY(ScenarioRequest, scenario_request);
MAKE_TYPE_FACTORY(ChiefRow, chief_advisor_row);
MAKE_TYPE_FACTORY(AdvisorComment, advisor_comment);
MAKE_TYPE_FACTORY(Window, ui::widget);

DAS_BASE_BIND_ENUM_FACTORY(e_advisor, "Advisor")
DAS_BASE_BIND_ENUM_CAST(e_advisor, "Advisor")
DAS_BASE_BIND_ENUM_FACTORY(e_labor_category, "LaborCategory")
DAS_BASE_BIND_ENUM_CAST(e_labor_category, "LaborCategory")
DAS_BASE_BIND_ENUM_FACTORY(e_advisor_comment_topic, "AdvisorCommentTopic")
DAS_BASE_BIND_ENUM_CAST(e_advisor_comment_topic, "AdvisorCommentTopic")

namespace {

    struct das_advisor_bindings {
        template <typename View>
        static const View& view() {
            static const View v;
            return v;
        }

        static const finance_overview& finance_last_year() {
            static finance_overview year;
            year = city_finance().last_year_view();
            return year;
        }
        static const finance_overview& finance_this_year() {
            static finance_overview year;
            year = city_finance().this_year_view();
            return year;
        }

        static const labor_category& labor_pool(e_labor_category category) {
            static const labor_category none{};
            const labor_category* pool = city_labor().category(category);
            return pool ? *pool : none;
        }

        static const house_demands_requiring& houses_requiring() { return city_houses().requiring; }
        static const city_entertainment_t& entertainment_shows() { return city_entertainment(); }

        static int32_t service_coverage(e_building_type type) {
            const city_coverage_t& c = city_coverage();
            switch (type) {
            case BUILDING_BOOTH:
                return c.booth;
            case BUILDING_BANDSTAND:
                return c.bandstand;
            case BUILDING_PAVILLION:
                return c.pavilion;
            case BUILDING_SENET_HOUSE:
                return c.senet_house;
            case BUILDING_ZOO:
                return c.zoo;
            case BUILDING_PHYSICIAN:
                return c.physician;
            case BUILDING_DENTIST:
                return c.dentist;
            case BUILDING_APOTHECARY:
                return c.apothecary;
            case BUILDING_MORTUARY:
                return c.mortuary;
            case BUILDING_SCRIBAL_SCHOOL:
                return c.school;
            case BUILDING_ACADEMY:
                return c.academy;
            case BUILDING_LIBRARY:
                return c.library;
            default:
                return 0;
            }
        }
        static int32_t average_entertainment() { return city_avg_coverage().average_entertainment; }

        static int32_t win_goal(const char* name) {
            const auto& criteria = scenario().win_criteria;
            const xstring goal(name ? name : "");
            return goal == "culture"      ? criteria.culture.goal
                   : goal == "prosperity" ? criteria.prosperity.goal
                   : goal == "monuments"  ? criteria.monuments.goal
                   : goal == "kingdom"    ? criteria.kingdom.goal
                   : goal == "population" ? criteria.population.target()
                                          : 0;
        }

        static bool is_god(int32_t god) { return god >= 0 && god < MAX_GODS; }
        static int32_t god_status(int32_t god) { return is_god(god) ? city_gods().gods[god].is_known : 0; }
        static int32_t god_wrath_bolts(int32_t god) { return is_god(god) ? city_gods().gods[god].wrath_bolts : 0; }
        static int32_t god_happy_ankhs(int32_t god) { return is_god(god) ? city_gods().gods[god].happy_ankhs : 0; }
        static e_building_type god_shrine(int32_t god) {
            return is_god(god) ? city_gods().gods[god].static_params().shrine_type : BUILDING_NONE;
        }
        static e_building_type god_temple(int32_t god) {
            return is_god(god) ? city_gods().gods[god].static_params().temple_type : BUILDING_NONE;
        }
        static e_building_type god_complex(int32_t god) {
            return is_god(god) ? city_gods().gods[god].static_params().complex_type : BUILDING_NONE;
        }
        static bool rite_celebrated(int32_t month) {
            return city_local_cults().last_rite_year == simtime().year && city_local_cults().last_rite_month == month;
        }

        static formation* battalion(int32_t index) {
            return formations().get(formations().get_battalion_id_from_index(index + 1));
        }
        static bool formation_at_fort(const formation& f) { return f.is_at_fort; }
        static bool formation_in_service(const formation& f) { return f.empire_service; }

        static const scenario_request& kingdom_request(int32_t index) {
            static scenario_request request;
            const auto requests = scenario_requests().visible();
            request = index >= 0 && index < (int32_t)requests.size() ? requests[index] : scenario_request{};
            return request;
        }
        static int32_t request_goods(const scenario_request& r) { return r.resource_amount(); }

        static const chief_advisor_row& chief_row(e_advisor_comment_topic topic) {
            static chief_advisor_row row;
            row = chief_advisor_row_for(topic, advisor_city_state_current(), chief_advisor_rules);
            return row;
        }
        static const advisor_comment& comment(e_advisor_comment_topic topic) {
            static advisor_comment result;
            result = advisor_comment_for(topic, advisor_city_state_current(), advisor_comment_rules);
            return result;
        }
        static int32_t food_supply_percentage() { return advisor_city_state_current().food_supply_percentage; }
        static int32_t food_supply_text() {
            return population_advisor_food_text(advisor_city_state_current(), chief_advisor_rules);
        }

        static building_monument* monument(const building& b) { return const_cast<building&>(b).dcast_monument(); }
        static int32_t monument_phases(const building& b) {
            building_monument* m = monument(b);
            return m ? m->phases() : 0;
        }
        static int32_t monument_materials(const building& b) {
            building_monument* m = monument(b);
            return m ? m->material_pct_min() : 100;
        }

        static const char* dynasty_name(das::Context* context, das::LineInfoArg* at) {
            const xstring name = game_features::gameopt_player_name.to_string();
            return context->allocateString(name.c_str(), (uint32_t)strlen(name.c_str()), at);
        }

        static void open_window(const char* section, int32_t argument) {
            const xstring id(section ? section : "");
            das_windows().set_argument(id, argument);
            events::emit(event_show_window{id});
        }
        static int32_t window_argument(const ui::widget& w) { return w.script ? das_windows().argument(*w.script) : 0; }

        static void ask_yesno(ui::widget& w, const char* text, const char* answer) {
            const xstring on_yes(answer ? answer : "");
            popup_dialog::show_yesno(text ? text : "", [&w, on_yes](bool accepted) {
                if (accepted && w.script) {
                    das_windows().event(*w.script, w, on_yes, {});
                }
            });
        }
    };

} // namespace

namespace das {

    struct YearIncomeAnnotation : ManagedStructureAnnotation<year_income, false, false> {
        YearIncomeAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("YearIncome", ml) {
            DAS_VIEW_FIELD(taxes);
            DAS_VIEW_FIELD(exports);
            DAS_VIEW_FIELD(gold_delivered);
            DAS_VIEW_FIELD(donated);
            DAS_VIEW_FIELD(total);
        }
    };

    struct YearExpensesAnnotation : ManagedStructureAnnotation<year_expenses, false, false> {
        YearExpensesAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("YearExpenses", ml) {
            DAS_VIEW_FIELD(imports);
            DAS_VIEW_FIELD(wages);
            DAS_VIEW_FIELD(construction);
            DAS_VIEW_FIELD(interest);
            DAS_VIEW_FIELD(salary);
            DAS_VIEW_FIELD(stolen);
            DAS_VIEW_FIELD(tribute);
            DAS_VIEW_FIELD(requests_and_festivals);
            DAS_VIEW_FIELD(total);
        }
    };

    struct YearFinanceAnnotation : ManagedStructureAnnotation<finance_overview, false, false> {
        YearFinanceAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("YearFinance", ml) {
            DAS_VIEW_FIELD(income);
            DAS_VIEW_FIELD(expenses);
            DAS_VIEW_FIELD(net_in_out);
            DAS_VIEW_FIELD(balance);
        }
    };

    struct FinanceAnnotation : ManagedStructureAnnotation<das_finance_view, false, false> {
        FinanceAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Finance", ml) {
            DAS_VIEW_PROP(wages);
            DAS_VIEW_PROP(wages_kingdom);
            DAS_VIEW_PROP(grain_wages);
            DAS_VIEW_PROP(grain_wages_last_year);
            DAS_VIEW_PROP(tribute_unpaid_years);
            DAS_VIEW_PROP(tribute_unpaid_last_year);
            DAS_VIEW_PROP(cheated_money);
        }
    };

    struct LaborAnnotation : ManagedStructureAnnotation<das_labor_view, false, false> {
        LaborAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Labor", ml) {
            DAS_VIEW_PROP(available);
            DAS_VIEW_PROP(needed);
            DAS_VIEW_PROP(employed);
            DAS_VIEW_PROP(unemployed);
            DAS_VIEW_PROP(unemployment_percentage);
        }
    };

    struct LaborPoolAnnotation : ManagedStructureAnnotation<labor_category, false, false> {
        LaborPoolAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("LaborPool", ml) {
            DAS_VIEW_FIELD(workers_needed);
            DAS_VIEW_FIELD(workers_allocated);
            DAS_VIEW_FIELD(priority);
        }
    };

    struct PopulationAnnotation : ManagedStructureAnnotation<das_population_view, false, false> {
        PopulationAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Population", ml) {
            DAS_VIEW_PROP(current);
            DAS_VIEW_PROP(highest_ever);
            DAS_VIEW_PROP(in_manors);
            DAS_VIEW_PROP(in_shanties);
            DAS_VIEW_PROP(yearly_births);
            DAS_VIEW_PROP(yearly_deaths);
            DAS_VIEW_PROP(room_in_houses);
            DAS_VIEW_PROP(total_capacity);
            DAS_VIEW_PROP(school_age);
            DAS_VIEW_PROP(academy_age);
        }
    };

    struct RatingsAnnotation : ManagedStructureAnnotation<das_ratings_view, false, false> {
        RatingsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Ratings", ml) {
            DAS_VIEW_PROP(prosperity);
            DAS_VIEW_PROP(prosperity_max);
            DAS_VIEW_PROP(prosperity_trend);
            DAS_VIEW_PROP(prosperity_reason);
            DAS_VIEW_PROP(monument);
            DAS_VIEW_PROP(kingdom_change);
            DAS_VIEW_PROP(milestone_penalty);
            DAS_VIEW_PROP(ignored_request_penalty);
            DAS_VIEW_PROP(personal_savings);
        }
    };

    struct HouseDemandsAnnotation : ManagedStructureAnnotation<das_houses_view, false, false> {
        HouseDemandsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("HouseDemands", ml) {
            DAS_VIEW_PROP(health);
            DAS_VIEW_PROP(religion);
            DAS_VIEW_PROP(education);
            DAS_VIEW_PROP(missing_entertainment);
            DAS_VIEW_PROP(missing_more_entertainment);
        }
    };

    struct HouseRequirementsAnnotation : ManagedStructureAnnotation<house_demands_requiring, false, false> {
        HouseRequirementsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("HouseRequirements", ml) {
            DAS_VIEW_FIELD(school);
            DAS_VIEW_FIELD(library);
            DAS_VIEW_FIELD(dentist);
            DAS_VIEW_FIELD(courthouse);
            DAS_VIEW_FIELD(more_courthouse);
            DAS_VIEW_FIELD(health);
            DAS_VIEW_FIELD(religion);
        }
    };

    struct EntertainmentShowsAnnotation : ManagedStructureAnnotation<city_entertainment_t, false, false> {
        EntertainmentShowsAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("EntertainmentShows", ml) {
            DAS_VIEW_FIELD(booth_shows);
            DAS_VIEW_FIELD(bandstand_shows);
            DAS_VIEW_FIELD(pavilion_shows);
            DAS_VIEW_FIELD(senet_house_plays);
            DAS_VIEW_FIELD(zoo_shows);
            DAS_VIEW_FIELD(venue_needing_shows);
        }
    };

    struct ArmyAnnotation : ManagedStructureAnnotation<das_army_view, false, false> {
        ArmyAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("Army", ml) {
            DAS_VIEW_PROP(enemies);
            DAS_VIEW_PROP(kingdom_soldiers);
            DAS_VIEW_PROP(rioters);
            DAS_VIEW_PROP(battalions);
            DAS_VIEW_PROP(soldiers);
            DAS_VIEW_PROP(soldier_figures);
            DAS_VIEW_PROP(battalions_in_service);
            DAS_VIEW_PROP(months_until_battle);
            DAS_VIEW_PROP(months_to_travel_forth);
            DAS_VIEW_PROP(months_to_travel_back);
            DAS_VIEW_PROP(dispatched);
        }
    };

    struct ScenarioRequestAnnotation : ManagedStructureAnnotation<scenario_request, false, false> {
        ScenarioRequestAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ScenarioRequest", ml) {
            DAS_VIEW_FIELD(event_id);
            DAS_VIEW_FIELD(resource);
            DAS_VIEW_FIELD(amount);
            DAS_VIEW_FIELD(months_to_comply);
        }
    };

    struct ChiefRowAnnotation : ManagedStructureAnnotation<chief_advisor_row, false, false> {
        ChiefRowAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("ChiefRow", ml) {
            DAS_VIEW_FIELD(text);
            DAS_VIEW_FIELD(tone);
            DAS_VIEW_FIELD(cause_text);
            DAS_VIEW_FIELD(number);
            DAS_VIEW_FIELD(number_kind);
            DAS_VIEW_FIELD(suffix_group);
            DAS_VIEW_FIELD(suffix_text);
            DAS_VIEW_FIELD(second_text);
        }
    };

    struct AdvisorCommentAnnotation : ManagedStructureAnnotation<advisor_comment, false, false> {
        AdvisorCommentAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("AdvisorComment", ml) {
            DAS_VIEW_FIELD(text);
            DAS_VIEW_FIELD(advisor);
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_state(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn, SimNode_ExtFuncCallRef>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

    template <typename FuncT, FuncT fn>
    static void add_value(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args = {}) {
        addExtern<FuncT, fn>(module, lib, name, SideEffects::accessExternal, name)->args(args);
    }

} // namespace das

void das_bind_advisors(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_advisor_bindings;

    module.addAnnotation(new YearIncomeAnnotation(lib));
    module.addAnnotation(new YearExpensesAnnotation(lib));
    module.addAnnotation(new YearFinanceAnnotation(lib));
    module.addAnnotation(new FinanceAnnotation(lib));
    module.addAnnotation(new LaborAnnotation(lib));
    module.addAnnotation(new LaborPoolAnnotation(lib));
    module.addAnnotation(new PopulationAnnotation(lib));
    module.addAnnotation(new RatingsAnnotation(lib));
    module.addAnnotation(new HouseDemandsAnnotation(lib));
    module.addAnnotation(new HouseRequirementsAnnotation(lib));
    module.addAnnotation(new EntertainmentShowsAnnotation(lib));
    module.addAnnotation(new ArmyAnnotation(lib));
    module.addAnnotation(new ScenarioRequestAnnotation(lib));
    module.addAnnotation(new ChiefRowAnnotation(lib));
    module.addAnnotation(new AdvisorCommentAnnotation(lib));

    add_state<DAS_BIND_FUN(B::view<das_finance_view>)>(module, lib, "finance");
    add_state<DAS_BIND_FUN(B::finance_last_year)>(module, lib, "finance_last_year");
    add_state<DAS_BIND_FUN(B::finance_this_year)>(module, lib, "finance_this_year");
    add_state<DAS_BIND_FUN(B::view<das_labor_view>)>(module, lib, "labor");
    add_state<DAS_BIND_FUN(B::labor_pool)>(module, lib, "labor_pool", {"category"});
    add_state<DAS_BIND_FUN(B::view<das_population_view>)>(module, lib, "population");
    add_state<DAS_BIND_FUN(B::view<das_ratings_view>)>(module, lib, "ratings");
    add_state<DAS_BIND_FUN(B::view<das_houses_view>)>(module, lib, "house_demands");
    add_state<DAS_BIND_FUN(B::houses_requiring)>(module, lib, "houses_requiring");
    add_state<DAS_BIND_FUN(B::entertainment_shows)>(module, lib, "entertainment_shows");
    add_state<DAS_BIND_FUN(B::view<das_army_view>)>(module, lib, "army");
    add_state<DAS_BIND_FUN(B::kingdom_request)>(module, lib, "kingdom_request", {"index"});
    add_state<DAS_BIND_FUN(B::chief_row)>(module, lib, "chief_row", {"topic"});
    add_state<DAS_BIND_FUN(B::comment)>(module, lib, "chief_comment", {"topic"});

    add_value<DAS_BIND_FUN(B::service_coverage)>(module, lib, "service_coverage", {"building"});
    add_value<DAS_BIND_FUN(B::average_entertainment)>(module, lib, "average_entertainment_coverage");
    add_value<DAS_BIND_FUN(B::win_goal)>(module, lib, "win_goal", {"name"});
    add_value<DAS_BIND_FUN(B::god_status)>(module, lib, "god_status", {"god"});
    add_value<DAS_BIND_FUN(B::god_wrath_bolts)>(module, lib, "god_wrath_bolts", {"god"});
    add_value<DAS_BIND_FUN(B::god_happy_ankhs)>(module, lib, "god_happy_ankhs", {"god"});
    add_value<DAS_BIND_FUN(B::god_shrine)>(module, lib, "god_shrine", {"god"});
    add_value<DAS_BIND_FUN(B::god_temple)>(module, lib, "god_temple", {"god"});
    add_value<DAS_BIND_FUN(B::god_complex)>(module, lib, "god_complex", {"god"});
    add_value<DAS_BIND_FUN(B::rite_celebrated)>(module, lib, "rite_celebrated", {"month"});
    add_value<DAS_BIND_FUN(B::battalion)>(module, lib, "battalion", {"index"});
    add_value<DAS_BIND_FUN(B::formation_at_fort)>(module, lib, ".`is_at_fort", {"f"});
    add_value<DAS_BIND_FUN(B::formation_in_service)>(module, lib, ".`empire_service", {"f"});
    add_value<DAS_BIND_FUN(B::request_goods)>(module, lib, ".`goods", {"r"});
    add_value<DAS_BIND_FUN(B::food_supply_percentage)>(module, lib, "food_supply_percentage");
    add_value<DAS_BIND_FUN(B::food_supply_text)>(module, lib, "food_supply_text");
    add_value<DAS_BIND_FUN(B::monument_phases)>(module, lib, ".`monument_phases", {"b"});
    add_value<DAS_BIND_FUN(B::monument_materials)>(module, lib, ".`monument_materials", {"b"});
    add_value<DAS_BIND_FUN(B::dynasty_name)>(module, lib, "dynasty_name", {"context", "at"});

    add_value<DAS_BIND_FUN(B::window_argument)>(module, lib, ".`argument", {"w"});
    addExtern<DAS_BIND_FUN(B::open_window)>(module, lib, "open_window", SideEffects::worstDefault, "B::open_window")
      ->args({"section", "argument"});
    addExtern<DAS_BIND_FUN(B::ask_yesno)>(module, lib, "ask_yesno", SideEffects::worstDefault, "B::ask_yesno")
      ->args({"w", "text", "answer"});
}
