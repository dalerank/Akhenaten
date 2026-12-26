#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "building/building.h"
#include "city/city_figures.h"
#include "core/object_property.h"
#include "das/das_types.h"
#include "empire/empire.h"
#include "empire/empire_city.h"
#include "empire/trader_handler.h"
#include "figure/figure.h"
#include "figuretype/figure_caravan_donkey.h"
#include "figuretype/figure_kingdome_trader.h"
#include "figuretype/figure_trader_ship.h"
#include "figuretype/figure_transport_ship.h"
#include "figuretype/figure_war_ship.h"
#include "graphics/image.h"
#include "sound/sound_speech.h"

using warship_data = figure_warship::runtime_data_t;

MAKE_TYPE_FACTORY(WarshipData, warship_data);

DAS_BASE_BIND_ENUM_FACTORY(e_overlay, "Overlay")
DAS_BASE_BIND_ENUM_CAST(e_overlay, "Overlay")

namespace {

    struct das_figure_info_bindings {
        struct trade_session {
            empire_trader_handle trader;
            empire_city_handle city;
            int capacity = 0;
        };

        static figure& record(const figure& f) { return const_cast<figure&>(f); }

        static char* property_text(const bvariant& value, das::Context* ctx, das::LineInfoArg* at) {
            const xstring text = value.str_or_def("");
            return text.empty() ? nullptr : ctx->allocateString(text.c_str(), (uint32_t)strlen(text.c_str()), at);
        }
        static char* figure_text(const figure& f, const xstring& name, das::Context* ctx, das::LineInfoArg* at) {
            return f.is_valid() ? property_text(record(f).dcast()->get_property(tags().figure, name), ctx, at)
                                : nullptr;
        }
        static char* figure_name(const figure& f, das::Context* ctx, das::LineInfoArg* at) {
            return figure_text(f, tags().name, ctx, at);
        }
        static char* class_name(const figure& f, das::Context* ctx, das::LineInfoArg* at) {
            return figure_text(f, tags().class_name, ctx, at);
        }
        static char* city_name(const figure& f, das::Context* ctx, das::LineInfoArg* at) {
            return figure_text(f, tags().city_name, ctx, at);
        }
        static char* action_tip(const figure& f, das::Context* ctx, das::LineInfoArg* at) {
            return figure_text(f, tags().action_tip, ctx, at);
        }
        static char* building_name(const building& b, das::Context* ctx, das::LineInfoArg* at) {
            return property_text(const_cast<building&>(b).dcast()->get_property(tags().building, tags().name), ctx, at);
        }

        static figure& get_figure(int32_t id) { return *figure_get(id); }
        static bool is_alive(const figure& f) { return f.is_alive(); }
        static bool is_animal(const figure& f) { return f.category() == figure_category_animal; }
        static e_overlay overlay(const figure& f) { return record(f).dcast()->get_overlay(); }
        static int32_t resource_amount(const figure& f) { return f.resource_amount_full; }
        static bool route_shown(const figure& f) { return f.draw_mode & e_figure_draw_routing; }
        static void toggle_route(figure& f) { f.draw_mode ^= e_figure_draw_routing; }

        static bool has_portrait(const figure& f) { return !f.params().no_portrait; }
        static int32_t portrait(const figure& f) { return f.params().first_img("big_image"); }

        static void setup_phrase(figure& f) { f.dcast()->setup_phrase(); }
        static bool phrase_ready(const figure& f) {
            return !f.phrase_key.empty() && f.phrase_key != "waiting_for_phrase" && !f.phrase_sound.empty();
        }
        static char* phrase_sound(const figure& f, das::Context* ctx, das::LineInfoArg* at) {
            return property_text(bvariant(f.phrase_sound), ctx, at);
        }
        static bool play_speech(const char* path) { return sound_speech().play_file(path ? path : ""); }


        template <typename Trader>
        static trade_session session_of(Trader* trader) {
            return trader ? trade_session{trader->empire_trader(), trader->empire_city(), trader->max_capacity()}
                          : trade_session{};
        }
        static trade_session trade_of(const figure& f) {
            figure& r = record(f);
            if (!r.is_valid()) {
                return {};
            }
            if (figure_caravan_donkey* donkey = r.dcast<figure_caravan_donkey>()) {
                figure* head = donkey->head_of_caravan();
                return session_of(head ? head->dcast<figure_trade_caravan>() : nullptr);
            }
            if (figure_trade_caravan* caravan = r.dcast<figure_trade_caravan>()) {
                return session_of(caravan);
            }
            return session_of(r.dcast<figure_trade_ship>());
        }
        static bool is_trader(const figure& f) { return trade_of(f).trader.valid(); }
        static bool trade_limit_per_good() { return empire_trader_ignore_total_bag(); }
        static int32_t trade_capacity(const figure& f) {
            return trade_limit_per_good() ? empire_trader_per_good_cap() : trade_of(f).capacity;
        }
        static bool has_traded(const figure& f) {
            empire_trader_handle trader = trade_of(f).trader;
            return trader.valid() && trader.has_traded();
        }
        static int32_t trade_bought(const figure& f, int32_t resource) {
            empire_trader_handle trader = trade_of(f).trader;
            return trader.valid() ? trader.bought_resources((e_resource)resource) : 0;
        }
        static int32_t trade_sold(const figure& f, int32_t resource) {
            empire_trader_handle trader = trade_of(f).trader;
            return trader.valid() ? trader.sold_resources((e_resource)resource) : 0;
        }
        static const empire_city* trade_city(const figure& f) {
            const empire_city* city = empire().city(trade_of(f).city.handle);
            return city && city->in_use ? city : nullptr;
        }
        static bool trade_city_buys(const figure& f, int32_t resource) {
            const empire_city* city = trade_city(f);
            return city && city->buys_resource[(e_resource)resource];
        }
        static bool trade_city_sells(const figure& f, int32_t resource) {
            const empire_city* city = trade_city(f);
            return city && city->sells_resource[(e_resource)resource];
        }

        static warship_data* warship(const figure& f) {
            figure_warship* ship = smart_cast<figure_warship>(&record(f));
            return ship ? &ship->runtime_data() : nullptr;
        }
        static int32_t damage(const figure& f) { return f.damage; }
        static int32_t max_damage(const figure& f) { return f.max_damage(); }

        static figure_transport_ship* transport_ship(const figure& f) {
            return smart_cast<figure_transport_ship>(&record(f));
        }
        static bool transport_has_troops(const figure& f) {
            const figure_transport_ship* ship = transport_ship(f);
            return ship && ship->has_troops();
        }
        static bool transport_can_embark(const figure& f) {
            const figure_transport_ship* ship = transport_ship(f);
            return ship && ship->can_embark();
        }
        static bool transport_is_boarding(const figure& f) {
            const figure_transport_ship* ship = transport_ship(f);
            return ship && ship->runtime_data().phase == 1;
        }
        static formation* transported_formation(const figure& f) {
            const figure_transport_ship* ship = transport_ship(f);
            formation* company = ship ? formations().get(ship->transported_formation()) : nullptr;
            return company && company->in_use ? company : nullptr;
        }
    };

} // namespace

namespace das {

    struct WarshipDataAnnotation : ManagedStructureAnnotation<warship_data, false, false> {
        WarshipDataAnnotation(ModuleLibrary& ml) : ManagedStructureAnnotation("WarshipData", ml) {
            addField<DAS_BIND_MANAGED_FIELD(active_order)>("active_order", "active_order");
            addField<DAS_BIND_MANAGED_FIELD(crew_fatigue)>("crew_fatigue", "crew_fatigue");
        }
    };

    template <typename FuncT, FuncT fn>
    static void add_figure_info(Module& module, ModuleLibrary& lib, const char* name,
      std::initializer_list<const char*> args, SideEffects effects = SideEffects::accessExternal) {
        addExtern<FuncT, fn>(module, lib, name, effects, name)->args(args);
    }

} // namespace das

void das_bind_figure_info(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;
    using B = das_figure_info_bindings;

    module.addAnnotation(new WarshipDataAnnotation(lib));

    addExtern<DAS_BIND_FUN(B::get_figure), SimNode_ExtFuncCallRef>(module, lib, "get_figure",
      SideEffects::accessExternal, "B::get_figure")
      ->args({"id"});
    add_figure_info<DAS_BIND_FUN(B::building_name)>(module, lib, ".`name", {"b", "context", "at"});
    add_figure_info<DAS_BIND_FUN(B::figure_name)>(module, lib, ".`name", {"f", "context", "at"});
    add_figure_info<DAS_BIND_FUN(B::class_name)>(module, lib, ".`class_name", {"f", "context", "at"});
    add_figure_info<DAS_BIND_FUN(B::city_name)>(module, lib, ".`city_name", {"f", "context", "at"});
    add_figure_info<DAS_BIND_FUN(B::action_tip)>(module, lib, ".`action_tip", {"f", "context", "at"});
    add_figure_info<DAS_BIND_FUN(B::is_alive)>(module, lib, ".`alive", {"f"});
    add_figure_info<DAS_BIND_FUN(B::is_animal)>(module, lib, ".`is_animal", {"f"});
    add_figure_info<DAS_BIND_FUN(B::overlay)>(module, lib, ".`overlay", {"f"});
    add_figure_info<DAS_BIND_FUN(B::resource_amount)>(module, lib, ".`resource_amount", {"f"});
    add_figure_info<DAS_BIND_FUN(B::route_shown)>(module, lib, ".`route_shown", {"f"});
    add_figure_info<DAS_BIND_FUN(B::toggle_route)>(module, lib, "toggle_route", {"f"}, SideEffects::modifyArgument);
    add_figure_info<DAS_BIND_FUN(B::has_portrait)>(module, lib, ".`has_portrait", {"f"});
    add_figure_info<DAS_BIND_FUN(B::portrait)>(module, lib, ".`portrait", {"f"});
    add_figure_info<DAS_BIND_FUN(B::setup_phrase)>(module, lib, "setup_phrase", {"f"}, SideEffects::worstDefault);
    add_figure_info<DAS_BIND_FUN(B::phrase_ready)>(module, lib, ".`phrase_ready", {"f"});
    add_figure_info<DAS_BIND_FUN(B::phrase_sound)>(module, lib, ".`phrase_sound", {"f", "context", "at"});
    add_figure_info<DAS_BIND_FUN(B::play_speech)>(module, lib, "play_speech", {"path"}, SideEffects::worstDefault);

    add_figure_info<DAS_BIND_FUN(B::is_trader)>(module, lib, ".`is_trader", {"f"});
    add_figure_info<DAS_BIND_FUN(B::trade_limit_per_good)>(module, lib, "trade_limit_per_good", {});
    add_figure_info<DAS_BIND_FUN(B::trade_capacity)>(module, lib, ".`trade_capacity", {"f"});
    add_figure_info<DAS_BIND_FUN(B::has_traded)>(module, lib, ".`has_traded", {"f"});
    add_figure_info<DAS_BIND_FUN(B::trade_bought)>(module, lib, "trade_bought", {"f", "resource"});
    add_figure_info<DAS_BIND_FUN(B::trade_sold)>(module, lib, "trade_sold", {"f", "resource"});
    add_figure_info<DAS_BIND_FUN(B::trade_city_buys)>(module, lib, "trade_city_buys", {"f", "resource"});
    add_figure_info<DAS_BIND_FUN(B::trade_city_sells)>(module, lib, "trade_city_sells", {"f", "resource"});

    add_figure_info<DAS_BIND_FUN(B::warship)>(module, lib, ".`warship", {"f"});
    add_figure_info<DAS_BIND_FUN(B::damage)>(module, lib, ".`damage", {"f"});
    add_figure_info<DAS_BIND_FUN(B::max_damage)>(module, lib, ".`max_damage", {"f"});
    add_figure_info<DAS_BIND_FUN(B::transport_has_troops)>(module, lib, ".`transport_has_troops", {"f"});
    add_figure_info<DAS_BIND_FUN(B::transport_can_embark)>(module, lib, ".`transport_can_embark", {"f"});
    add_figure_info<DAS_BIND_FUN(B::transport_is_boarding)>(module, lib, ".`transport_is_boarding", {"f"});
    add_figure_info<DAS_BIND_FUN(B::transported_formation)>(module, lib, ".`transported_formation", {"f"});
}
