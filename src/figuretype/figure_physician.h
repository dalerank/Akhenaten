#pragma once

#include "figure/figure.h"

enum e_physician_action {
    ACTION_10_PHYSICIAN_GOING = 10,
    ACTION_60_PHYSICIAN_CREATED = 60,
    ACTION_61_PHYSICIAN_ENTERING_EXITING = 61,
    ACTION_62_PHYSICIAN_ROAMING = 62,
    ACTION_63_PHYSICIAN_RETURNING = 63,

    ACTION_64_PHYSICIAN_MAX
};
using e_physician_action_tokens_t
  = token_holder<e_physician_action, ACTION_10_PHYSICIAN_GOING, ACTION_64_PHYSICIAN_MAX>;

class figure_physician : public figure_impl {
public:
    FIGURE_METAINFO(FIGURE_PHYSICIAN, figure_physician)
    figure_physician(figure *f) : figure_impl(f) {}

    struct static_params : public figure_static_params {
        int health_heal_amount;
        int malaria_risk_reduction;
        int disease_risk_reduction;
    } FIGURE_STATIC_DATA_T;

    virtual void on_create() override {}
    virtual void figure_action() override;
    virtual void figure_before_action() override;
    virtual int provide_service() override;
};
ANK_CONFIG_STRUCT(figure_physician::static_params, health_heal_amount, malaria_risk_reduction, disease_risk_reduction)