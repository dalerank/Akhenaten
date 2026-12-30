#include "city/city.h"
#include "city/city_figures.h"

#include "figure/figure.h"
#include "figure/figure_static_params.h"
#include "game/resource.h"
#include "core/calc.h"
#include "core/direction.h"
#include "city/city.h"
#include "game/localization.h"

#include "js/js_game.h"
#include "core/bstring.h"
#include "core/log.h"
#include "core/object_property.h"
#include "core/profiler.h"

std::optional<bvariant> __city_get_figures_property(pcstr property) {
    return archive_helper::get(city_figures(), property, true);
}
ANK_FUNCTION_1(__city_get_figures_property)

void __city_remove_figures(int ftype) {
    city_figures().remove_figures((e_figure_type)ftype);
}
ANK_FUNCTION_1(__city_remove_figures)

int __figure_get_type(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? (int)f->type : 0;
}
ANK_FUNCTION_1(__figure_get_type)

bool __figure_is_valid(int fid) {
    if (!fid) {
        return false;
    }
    figure *f = figure_get(fid);
    return f && f->is_valid();
}
ANK_FUNCTION_1(__figure_is_valid)

bool __figure_is_scared(int fid) {
    figure *f = figure_get(fid);
    return f && f->is_valid() && f->is_scared();
}
ANK_FUNCTION_1(__figure_is_scared)

int __figure_get_action_state(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->action_state : 0;
}
ANK_FUNCTION_1(__figure_get_action_state)

int __figure_get_target_figure_id(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->target_figure_id : 0;
}
ANK_FUNCTION_1(__figure_get_target_figure_id)

int __figure_get_destination_building_id(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->destination_building_id : 0;
}
ANK_FUNCTION_1(__figure_get_destination_building_id)

int __figure_get_home_building_id(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->homeID() : 0;
}
ANK_FUNCTION_1(__figure_get_home_building_id)

int __figure_get_state(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? (int)f->state : 0;
}
ANK_FUNCTION_1(__figure_get_state)

int __figure_get_resource(int fid) {
    if (!fid) {
        return (int)RESOURCE_NONE;
    }
    figure *f = figure_get(fid);
    return f ? (int)f->get_resource() : (int)RESOURCE_NONE;
}
ANK_FUNCTION_1(__figure_get_resource)

int __figure_get_resource_amount(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->resource_amount_full : 0;
}
ANK_FUNCTION_1(__figure_get_resource_amount)

int __figure_get_wait_ticks(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->wait_ticks : 0;
}
ANK_FUNCTION_1(__figure_get_wait_ticks)

int __figure_get_movement_watchdog(int fid) {
    if (!fid) {
        return 0;
    }
    figure *f = figure_get(fid);
    return f ? f->movement_ticks_watchdog : 0;
}
ANK_FUNCTION_1(__figure_get_movement_watchdog)

bool __figure_is_on_previous_tile(int fid) {
    if (!fid) {
        return false;
    }
    figure *f = figure_get(fid);
    return f && f->tile == f->previous_tile;
}
ANK_FUNCTION_1(__figure_is_on_previous_tile)

tile2i __figure_get_tile(int fid) {
    if (!fid) {
        return tile2i::invalid;
    }
    figure *f = figure_get(fid);
    return (f && f->is_valid()) ? f->tile : tile2i::invalid;
}
ANK_FUNCTION_1(__figure_get_tile)

xstring __figure_get_anim_key(int fid) {
    if (!fid) {
        return {};
    }
    figure *f = figure_get(fid);
    return (f && f->is_valid()) ? f->animctx.key : xstring{};
}
ANK_FUNCTION_1(__figure_get_anim_key)

xstring __figure_phrase_text(int fid) {
    figure *f = figure_get(fid);
    if (!f || !f->is_valid()) {
        return {};
    }

    if (figure_phrase_is_og(f->type)) {
        return figure_phrase_text(*f);
    }

    const auto sound_reaction = f->dcast()->get_sound_reaction(f->phrase_key);
    if (!sound_reaction.text.empty()) {
        return sound_reaction.text;
    }
    pcstr localized = localization().get_string(sound_reaction.group, sound_reaction.id);
    if (localized && *localized) {
        return xstring(localized);
    }
    bstring64 fallback;
    fallback.printf("#%s", sound_reaction.key.c_str());
    return xstring(fallback.c_str());
}
ANK_FUNCTION_1(__figure_phrase_text)

bool __figure_phrase_has_other_problem(int fid) {
    figure* f = figure_get(fid);
    return f && f->is_valid() && figure_phrase_is_og(f->type) && figure_phrase_has_other_problem(*f);
}
ANK_FUNCTION_1(__figure_phrase_has_other_problem)

void __figure_phrase_next_problem(int fid) {
    figure* f = figure_get(fid);
    if (f && f->is_valid() && figure_phrase_is_og(f->type)) {
        figure_phrase_next_problem(*f);
    }
}
ANK_FUNCTION_1(__figure_phrase_next_problem)

e_advisor __figure_phrase_advisor(int fid) {
    figure* f = figure_get(fid);
    return (f && f->is_valid() && figure_phrase_is_og(f->type)) ? (e_advisor)figure_phrase_advisor(*f) : ADVISOR_NONE;
}
ANK_FUNCTION_1(__figure_phrase_advisor)
