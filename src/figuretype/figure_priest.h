#pragma once

#include "figure/figure.h"
#include "game/gods.h"

class figure_priest : public figure_impl {
public:
    FIGURE_METAINFO(FIGURE_PRIEST,figure_priest)
    figure_priest(figure *f) : figure_impl(f) {}

    struct god_params : figure_impl::static_params {
        xstring config;
        e_god god;
        svector<e_building_type, 2> temples;
        bool altar_cures_plague;
    };

    struct static_params : figure_impl::static_params {
        svector<xstring, MAX_GODS> god_configs;
        svector<god_params, MAX_GODS> gods;

        void archive_load(archive arch);
        void archive_init();
        god_params& add_god(const xstring& config);
    } FIGURE_STATIC_DATA_T;

    virtual figure_priest* dcast_priest() override { return this; }
    virtual void figure_before_action() override;
    virtual int provide_service() override;
    virtual const figure_impl::static_params& params() const override;
    virtual pcstr info_type_name() const override { return current_params().name; }

    static const god_params* god_of(const building* temple);
    const god_params* god() const;
};
ANK_CONFIG_STRUCT(figure_priest::god_params, god, temples, altar_cures_plague, overlay, animations, sounds)
ANK_CONFIG_STRUCT(figure_priest::static_params, god_configs)
