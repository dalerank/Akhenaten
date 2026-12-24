#include "city_overlay.h"
#include "city_overlay_health.h"

#include "core/log.h"
#include "js/js_game.h"
#include "js/js_register.h"
#include "js/js_struct.h"

#include <memory>

hvector<std::unique_ptr<city_overlay>, 16> js_city_overlays;

void clear_es_city_overlay() {
    logs::info("JS City Overlay Registry: Clearing %d registered overlays", (int)js_city_overlays.size());
    for (auto &o : js_city_overlays) {
        if (o && o->id > OVERLAY_NONE && o->id < OVERLAY_SIZE) {
            city_overlay::overlays()[o->id] = nullptr;
        }
    }
    js_city_overlays.clear();
}

std::unique_ptr<city_overlay> city_overlay::create(e_overlay e) {
    switch (e) {
    case OVERLAY_HEALTH:
        return std::make_unique<city_overlay_health>();
    case OVERLAY_DISEASE:
        return std::make_unique<city_overlay_disease>();
    case OVERLAY_MALARIA:
        return std::make_unique<city_overlay_malaria>();
    case OVERLAY_MALARIA_RISK:
        return std::make_unique<city_overlay_malaria_risk>();
    default:
        return std::make_unique<city_overlay>(e);
    }
}

void register_es_city_overlay(pcstr name) {
    e_overlay id = OVERLAY_NONE;
    g_config_arch.r_section(name, [&] (archive arch) {
        id = arch.r_type<e_overlay>("id");
    });

    if (id <= OVERLAY_NONE || id >= OVERLAY_SIZE) {
        logs::info("JS City Overlay Registry: Unknown overlay id in '%s', skipping", name);
        return;
    }

    if (city_overlay::get(id)) {
        logs::info("JS City Overlay Registry: Overlay slot %d already registered, skipping '%s'", (int)id, name);
        return;
    }

    logs::info("JS City Overlay Registry: Registering overlay '%s' (id=%d)", name, (int)id);

    auto overlay = city_overlay::create(id);

    g_config_arch.r_section(name, [&] (archive arch) {
        arch.r(*overlay);
        const xstring title_cfg = arch.r_string("title");
        if (!title_cfg.empty()) {
            overlay->title_text = title_cfg;
        }
    });

    overlay->es_name = name;
    js_city_overlays.push_back(std::move(overlay));
}

ANK_REGISTER_ES_ITERATOR(city_overlay, register_es_city_overlay, clear_es_city_overlay);

pcstr __city_get_overlay_title(int overlay) {
    static xstring storage;
    const city_overlay* o = city_overlay::get((e_overlay)overlay);
    storage = o ? o->title() : xstring("unknown");
    return storage.c_str();
}
ANK_FUNCTION_1(__city_get_overlay_title)
