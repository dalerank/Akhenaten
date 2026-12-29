#include "daScript/daScript.h"

#include "das/das_config_calls.h"
#include "das/das_types.h"
#include "scenario/mission_timeline.h"

#include <algorithm>
#include <cstddef>
#include <cstdlib>
#include <cstring>
#include <initializer_list>
#include <vector>

namespace {

    struct das_mission_event_rows {
        using fields = std::vector<pcstr>;

        struct kind_t {
            pcstr name;
            e_event_type event;
            e_event_type opposite;
            fields required;
            fields optional;
        };

        struct rows_t {
            das_row_list list;
            fields when;
            fields after;
        };

        static fields join(std::initializer_list<fields> parts) {
            fields all;
            for (const fields& part : parts) {
                all.insert(all.end(), part.begin(), part.end());
            }
            return all;
        }

        static const std::vector<kind_t>& kinds() {
            static const fields city = {"city", "cities"};
            static const fields sender = {"sender"};
            static const fields ok = {"ok", "ok_reason"};
            static const fields refused = {"refused", "refused_reason"};
            static const fields late = {"late", "late_reason"};
            static const fields defeat = {"defeat", "defeat_reason"};
            static const std::vector<kind_t> all = {
              {"request", EVENT_TYPE_REQUEST, EVENT_TYPE_NONE, {"resource", "amount"},
                join({{"months", "subtype"}, city, sender, ok, refused, late, defeat})},
              {"gift", EVENT_TYPE_GIFT_FROM_PHARAOH, EVENT_TYPE_NONE, {"resource", "amount"},
                join({{"spent"}, city, sender, ok, refused, late})},
              {"invasion", EVENT_TYPE_INVASION, EVENT_TYPE_NONE, {"invader", "amount"},
                join({{"by_favour", "months", "point", "point_range", "target", "warships"}, ok})},
              {"reputation", EVENT_TYPE_REPUTATION_INCREASE, EVENT_TYPE_REPUTATION_DECREASE, {"amount"},
                join({city, ok})},
              {"price", EVENT_TYPE_PRICE_INCREASE, EVENT_TYPE_PRICE_DECREASE, {"resource", "amount"}, ok},
              {"wages", EVENT_TYPE_WAGE_INCREASE, EVENT_TYPE_WAGE_DECREASE, {"amount"}, ok},
              {"demand_rises", EVENT_TYPE_DEMAND_INCREASE, EVENT_TYPE_NONE, {"resource"}, join({city, ok})},
              {"demand_falls", EVENT_TYPE_DEMAND_DECREASE, EVENT_TYPE_NONE, {"resource"}, join({city, ok})},
              {"city_status", EVENT_TYPE_CITY_STATUS_CHANGE, EVENT_TYPE_NONE, {"subtype"},
                join({{"months"}, city, ok})},
              {"message", EVENT_TYPE_MESSAGE, EVENT_TYPE_NONE, {"subtype"}, join({city, ok})},
              {"event", EVENT_TYPE_NONE, EVENT_TYPE_NONE, {"event"}, join({{"amount", "amount_range"}, ok})},
            };
            return all;
        }

        template <typename T>
        static void finish(const das_row_function& function, void* row) {
            T& event = *(T*)row;
            if (function.opposite && event.falls()) {
                event.event = (e_event_type)function.opposite;
                event.negate();
            } else if (function.event) {
                event.event = (e_event_type)function.event;
            }
        }

        static void name_raid(const das_row_function&, void* row) {
            mission_raid_t& raid = *(mission_raid_t*)row;
            if (raid.key.empty()) {
                raid.key = bstring32("i", raid.id).c_str();
            }
        }

        static void* event_row(void* owner, int index) { return ((mission_timeline_t*)owner)->event_row(index); }

        static das::TypeAnnotation* annotation(das::Module& module, pcstr name) {
            return (das::TypeAnnotation*)module.findAnnotation(name);
        }

        static bool needs(const kind_t& kind, pcstr field) {
            return std::any_of(kind.required.begin(), kind.required.end(),
              [&](pcstr required) { return !strcmp(required, field); });
        }

        static fields rolled(const kind_t& kind) {
            const bool amount = needs(kind, "amount");
            const auto given = [](bool takes, pcstr field) { return takes ? fields{field} : fields{}; };
            return join(
              {given(amount, "amount"), given(needs(kind, "resource"), "or_resources"), given(amount, "amount_range")});
        }

        template <typename T>
        static void bind_kinds(das::Module& module, const rows_t& rows) {
            const bool numbered = rows.list.place != nullptr;
            for (const kind_t& kind : kinds()) {
                fields required = numbered ? kind.required : join({{"tag"}, kind.required});
                if (numbered && needs(kind, "amount")) {
                    required.pop_back();
                }
                das_config_call::bind_row_function(module, rows.list,
                  {kind.name, required,
                    join({numbered ? rolled(kind) : fields{}, rows.when, kind.optional, rows.after}), &finish<T>,
                    kind.event, kind.opposite});
            }
        }

        static void bind(das::Module& module) {
            das::TypeAnnotation* timeline = annotation(module, "mission_timeline_t");
            das::TypeAnnotation* events = annotation(module, "mission_events");
            const fields when = {"year", "month", "every_year", "or_later", "recurring"};
            const das_row_list event_list{events, config_reflect::container_of<mission_timeline_t::event_rows>()};
            bind_kinds<mission_event_t>(module, {event_list, when, {"queued", "gate", "done"}});
            das_config_call::bind_row_function(module, event_list,
              {"due", {"tag"}, join({when, {"resource", "gate", "done"}})});
            das_config_call::bind_row_function(module, event_list, {"fire", {"fires"}, join({when, {"done"}})});
            das_config_call::bind_row_function(module, event_list, {"flag", {"done"}, when});

            bind_kinds<mission_scenario_event_t>(module,
              {{timeline, config_reflect::container_of<mission_timeline_t::scenario_rows>(), 0, &event_row},
                {"tag", "year", "year_range", "month", "recurring", "delay", "delay_range"}, {}});

            const das_row_list raids{timeline, config_reflect::container_of<mission_timeline_t::raid_rows>(),
              offsetof(mission_timeline_t, raids)};
            das_config_call::bind_row_function(module, raids,
              {"raid", {"id", "invader", "size"},
                {"key", "year", "month", "recurring", "enemy", "months", "point", "point_range", "target", "warships",
                  "fires", "next", "next_delay", "ok_reason"},
                &name_raid});

            const das_row_list gates{timeline, config_reflect::container_of<mission_timeline_t::gate_rows>(),
              offsetof(mission_timeline_t, gates)};
            das_config_call::bind_row_function(module, gates, {"gate", {"name", "resource"}, {"subtype"}});
        }
    };

} // namespace

void das_bind_mission_events(das::Module& module) {
    das_mission_event_rows::bind(module);
}
