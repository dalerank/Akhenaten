#pragma once

#include "overlays/city_overlay.h"

class building_house;

struct overlay_disease_risk {
    static building_house* house(const building* b);
    static bool remake();
    static int og_height(const building_house& house);
    static xstring og_tooltip(const building_house& house);
    static int og_malaria_height(const building* b);
    static xstring og_malaria_tooltip(const building* b);
};

struct city_overlay_health : public city_overlay_t<OVERLAY_HEALTH> {
    virtual int get_column_height(const building* b) const override;
    virtual e_column_color get_column_color(const building* b) const override;
    virtual void get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) override;
};

struct city_overlay_disease : public city_overlay_t<OVERLAY_DISEASE> {
    virtual int get_column_height(const building* b) const override;
    virtual void get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) override;
};

struct city_overlay_malaria : public city_overlay_t<OVERLAY_MALARIA> {
    virtual int get_column_height(const building* b) const override;
    virtual void get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) override;
    virtual bool show_building(const building* b) const override;

    static bool remake_active_case(const building* b);
};

struct city_overlay_malaria_risk : public city_overlay_t<OVERLAY_MALARIA_RISK> {
    virtual int get_column_height(const building* b) const override;
    virtual void get_tooltip_for_building(tooltip_context* c, const building* b, xstring& tooltip) override;
};
