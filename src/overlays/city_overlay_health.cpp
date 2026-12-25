#include "city_overlay_health.h"

#include "building/building_house.h"
#include "game/game_config.h"
#include "graphics/elements/ui.h"
#include "game/localization.h"

enum e_disease_tooltip {
    disease_tooltip_none = 127,
    disease_tooltip_low = 128,
    disease_tooltip_medium = 129,
    disease_tooltip_high = 130,
    disease_tooltip_very_high = 131,
};

enum e_malaria_tooltip {
    malaria_tooltip_none = 136,
    malaria_tooltip_low = 137,
    malaria_tooltip_medium = 138,
    malaria_tooltip_high = 139,
    malaria_tooltip_very_high = 140,
};

building_house* overlay_disease_risk::house(const building* b) {
    return b ? const_cast<building*>(b)->dcast_house() : nullptr;
}

bool overlay_disease_risk::remake() {
    return !!game_features::gameplay_change_remake_disease;
}

int overlay_disease_risk::og_height(const building_house& house) {
    constexpr int risk_per_segment = 100;
    return house.runtime_data().disease_risk / risk_per_segment;
}

xstring overlay_disease_risk::og_tooltip(const building_house& house) {
    constexpr int very_high_above = 849;
    constexpr int high_above = 599;
    constexpr int medium_above = 449;
    constexpr int low_above = 9;

    const int risk = house.runtime_data().disease_risk;
    if (risk > very_high_above) {
        return ui::str(66, disease_tooltip_very_high);
    }
    if (risk > high_above) {
        return ui::str(66, disease_tooltip_high);
    }
    if (risk > medium_above) {
        return ui::str(66, disease_tooltip_medium);
    }
    if (risk > low_above) {
        return ui::str(66, disease_tooltip_low);
    }
    return ui::str(66, disease_tooltip_none);
}

int overlay_disease_risk::og_malaria_height(const building* b) {
    constexpr int risk_per_segment = 100;
    building_house* home = house(b);
    return home ? home->runtime_data().malaria_risk / risk_per_segment : COLUMN_TYPE_NONE;
}

xstring overlay_disease_risk::og_malaria_tooltip(const building* b) {
    constexpr int risk_per_tenth = 10;
    constexpr int very_high_above = 84;
    constexpr int high_above = 59;
    constexpr int medium_above = 44;
    constexpr int low_above = 0;

    building_house* home = house(b);
    const int risk = home ? home->runtime_data().malaria_risk / risk_per_tenth : 0;
    if (risk > very_high_above) {
        return ui::str(66, malaria_tooltip_very_high);
    }
    if (risk > high_above) {
        return ui::str(66, malaria_tooltip_high);
    }
    if (risk > medium_above) {
        return ui::str(66, malaria_tooltip_medium);
    }
    if (risk > low_above) {
        return ui::str(66, malaria_tooltip_low);
    }
    return ui::str(66, malaria_tooltip_none);
}

int city_overlay_health::get_column_height(const building* b) const {
    constexpr int sick_height = 10;
    constexpr int health_per_segment = 10;

    building_house* house = overlay_disease_risk::house(b);
    if (overlay_disease_risk::remake()) {
        if (b && b->disease_days > 0) {
            return sick_height;
        }
        if (!house || house->house_population() <= 0) {
            return COLUMN_TYPE_NONE;
        }
        return b->common_health / health_per_segment;
    }

    if (!house) {
        return COLUMN_TYPE_NONE;
    }
    if (b->has_plague) {
        return sick_height;
    }
    return overlay_disease_risk::og_height(*house);
}

e_column_color city_overlay_health::get_column_color(const building* b) const {
    if (!b) {
        return COLUMN_COLOR_NONE;
    }

    const bool sick
      = overlay_disease_risk::remake() ? (b->disease_days > 0) : (overlay_disease_risk::house(b) && b->has_plague);
    return sick ? COLUMN_COLOR_RED : COLUMN_COLOR_NONE;
}

void city_overlay_health::get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) {
    if (!b || !b->is_valid()) {
        return;
    }

    if (overlay_disease_risk::remake()) {
        if (b->disease_days > 0) {
            tooltip = localization().xtext_from_key("#health_diseased");
            return;
        }

        const int health = b->common_health;
        if (health < 25) {
            tooltip = localization().xtext_from_key("#health_risk_high");
        } else if (health < 50) {
            tooltip = localization().xtext_from_key("#health_risk_some");
        } else if (health < 75) {
            tooltip = localization().xtext_from_key("#health_risk_negligible");
        } else {
            tooltip = localization().xtext_from_key("#health_risk_none");
        }
        return;
    }

    building_house* house = overlay_disease_risk::house(b);
    if (!house) {
        tooltip = ui::str(66, disease_tooltip_none);
        return;
    }
    if (b->has_plague) {
        tooltip = ui::str(66, disease_tooltip_very_high);
        return;
    }
    tooltip = overlay_disease_risk::og_tooltip(*house);
}

int city_overlay_disease::get_column_height(const building* b) const {
    if (!b || !b->is_valid()) {
        return COLUMN_TYPE_NONE;
    }

    building_house* house = overlay_disease_risk::house(b);
    if (overlay_disease_risk::remake()) {
        constexpr int sick_height = 10;
        constexpr int risk_per_segment = 10;
        if (b->prev_part_building_id) {
            return COLUMN_TYPE_NONE;
        }
        if (b->has_plague || b->disease_days > 0) {
            return sick_height;
        }
        if (!house || house->house_population() <= 0) {
            return COLUMN_TYPE_NONE;
        }
        const int height = (100 - b->common_health) / risk_per_segment;
        return height > 0 ? height : COLUMN_TYPE_NONE;
    }

    return house ? overlay_disease_risk::og_height(*house) : COLUMN_TYPE_NONE;
}

void city_overlay_disease::get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) {
    if (!b || !b->is_valid()) {
        return;
    }

    building_house* house = overlay_disease_risk::house(b);
    if (overlay_disease_risk::remake()) {
        if (b->has_plague || b->disease_days > 0) {
            tooltip = localization().xtext_from_key("#health_diseased");
            return;
        }
        if (!house || house->house_population() <= 0) {
            return;
        }

        const int risk = 100 - b->common_health;
        if (risk <= 0) {
            tooltip = localization().xtext_from_key("#health_risk_none");
        } else if (risk <= 25) {
            tooltip = localization().xtext_from_key("#health_risk_negligible");
        } else if (risk <= 50) {
            tooltip = localization().xtext_from_key("#health_risk_some");
        } else {
            tooltip = localization().xtext_from_key("#health_risk_high");
        }
        return;
    }

    tooltip = house ? overlay_disease_risk::og_tooltip(*house) : xstring(ui::str(66, disease_tooltip_none));
}

bool city_overlay_malaria::remake_active_case(const building* b) {
    return (b->has_plague || b->disease_days > 0) && b->malaria_risk > 0;
}

int city_overlay_malaria::get_column_height(const building* b) const {
    if (!b || !b->is_valid()) {
        return COLUMN_TYPE_NONE;
    }

    if (overlay_disease_risk::remake()) {
        constexpr int sick_height = 10;
        if (b->prev_part_building_id || !remake_active_case(b)) {
            return COLUMN_TYPE_NONE;
        }
        return sick_height;
    }

    return overlay_disease_risk::og_malaria_height(b);
}

void city_overlay_malaria::get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) {
    if (!b || !b->is_valid()) {
        return;
    }

    if (overlay_disease_risk::remake()) {
        if (remake_active_case(b)) {
            tooltip = localization().xtext_from_key("#health_diseased");
        }
        return;
    }

    tooltip = overlay_disease_risk::og_malaria_tooltip(b);
}

bool city_overlay_malaria::show_building(const building* b) const {
    const bool all_shown = !!game_features::gameui_overlay_show_gray_buildings;
    if (!all_shown && !overlay_disease_risk::remake() && overlay_disease_risk::house(b)) {
        return false;
    }
    return city_overlay::show_building(b);
}

int city_overlay_malaria_risk::get_column_height(const building* b) const {
    return overlay_disease_risk::remake() ? city_overlay::get_column_height(b)
                                          : overlay_disease_risk::og_malaria_height(b);
}

void city_overlay_malaria_risk::get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) {
    if (overlay_disease_risk::remake()) {
        city_overlay::get_tooltip_for_building(c, b, tooltip);
        return;
    }
    if (b && b->is_valid()) {
        tooltip = overlay_disease_risk::og_malaria_tooltip(b);
    }
}
