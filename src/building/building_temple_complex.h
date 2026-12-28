#pragma once

#include "building/building.h"
#include "core/svector.h"
#include "core/point.h"
#include "game/gods.h"

enum e_temple_compex_upgrade : uint8_t {
    etc_upgrade_altar = 1 << 0,
    etc_upgrade_oracle = 1 << 1,
};

class building_temple_complex : public building_impl {
public:
    using inherited = building_impl;

    building_temple_complex(building &b) : building_impl(b) {}

    virtual building_temple_complex *dcast_temple_complex() override { return this; }

    // Static configuration that is populated from configs for each specific complex
    struct base_params_t {
        svector<e_building_type, 4> allowed_altar;
        svector<e_building_type, 4> allowed_oracle;
    };

    struct runtime_data_t {
        uint8_t variant;
        uint8_t temple_complex_upgrades;
    } BUILDING_RUNTIME_DATA_T;

    virtual void bind_dynamic(io_buffer* iob) override;

    bool has_upgrade(e_temple_compex_upgrade a) const { return !!(runtime_data().temple_complex_upgrades & a); }

    struct area_t {
        tile2i origin;
        vec2i size;
    };
    static vec2i site_offset(int orientation);
    static area_t decor_area(tile2i main_tile, int orientation);

    virtual const base_params_t &base_params() const = 0;
};
ANK_CONFIG_PROPERTY(building_temple_complex::runtime_data_t, variant, temple_complex_upgrades)

class building_temple_complex_osiris : public building_temple_complex {
public:
    BUILDING_METAINFO(BUILDING_TEMPLE_COMPLEX_OSIRIS, building_temple_complex_osiris, building_temple_complex)

    struct static_params : public base_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;

    virtual const base_params_t &base_params() const override { return static_cast<const base_params_t &>(current_params()); }
};
ANK_CONFIG_STRUCT(building_temple_complex_osiris::static_params, allowed_altar, allowed_oracle)

class building_temple_complex_ra : public building_temple_complex {
public:
    BUILDING_METAINFO(BUILDING_TEMPLE_COMPLEX_RA, building_temple_complex_ra, building_temple_complex)

    struct static_params : public base_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;

    virtual const base_params_t &base_params() const override { return static_cast<const base_params_t &>(current_params()); }
};
ANK_CONFIG_STRUCT(building_temple_complex_ra::static_params, allowed_altar, allowed_oracle)

class building_temple_complex_ptah : public building_temple_complex {
public:
    BUILDING_METAINFO(BUILDING_TEMPLE_COMPLEX_PTAH, building_temple_complex_ptah, building_temple_complex)

    struct static_params : public base_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;

    virtual const base_params_t &base_params() const override { return static_cast<const base_params_t &>(current_params()); }
};
ANK_CONFIG_STRUCT(building_temple_complex_ptah::static_params, allowed_altar, allowed_oracle)

class building_temple_complex_seth : public building_temple_complex {
public:
    BUILDING_METAINFO(BUILDING_TEMPLE_COMPLEX_SETH, building_temple_complex_seth, building_temple_complex)

    struct static_params : public base_params_t, public building_static_params {
    } BUILDING_STATIC_DATA_T;

    virtual const base_params_t &base_params() const override { return static_cast<const base_params_t &>(current_params()); }
};
ANK_CONFIG_STRUCT(building_temple_complex_seth::static_params, allowed_altar, allowed_oracle)

class building_temple_complex_bast : public building_temple_complex {
public:
    BUILDING_METAINFO(BUILDING_TEMPLE_COMPLEX_BAST, building_temple_complex_bast, building_temple_complex)

    struct static_params : public base_params_t, public building_static_params {
        // Remake food model only (OG eats 20% instead of 25% with a Bast complex, see
        // city_food_consumption_percentage).
        int food_consumption_pct = 100;
        // OG: entertainers / educators / health last longer — skip those decays every other month.
        int service_decay_skip_odd_months = 0;
        // OG Hathor oracle: better city sentiment.
        int hathor_sentiment_bonus = 0;
        // OG Isis altar: improve overall city health.
        int isis_health_bonus = 0;
    } BUILDING_STATIC_DATA_T;

    virtual const base_params_t &base_params() const override { return static_cast<const base_params_t &>(current_params()); }
};
ANK_CONFIG_STRUCT(building_temple_complex_bast::static_params, allowed_altar, allowed_oracle, food_consumption_pct,
  service_decay_skip_odd_months, hathor_sentiment_bonus, isis_health_bonus)