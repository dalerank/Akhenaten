#pragma once

#include "building/building_type.h"
#include "core/tokenum.h"
#include "game/governor_trade.h"
#include "game/resource.h"

#include <array>
#include <vector>

enum e_export_narrow {
    e_export_narrow_route,
    e_export_narrow_sales,
    e_export_narrow_staff,
    e_export_narrow_raw,
    e_export_narrow_makers,
    e_export_narrow_count
};
using e_export_narrow_tokens_t = token_holder<e_export_narrow, e_export_narrow_route, e_export_narrow_count>;
extern const e_export_narrow_tokens_t e_export_narrow_tokens;

struct governor_export_t {
    e_resource good = RESOURCE_NONE;
    e_export_narrow narrow = e_export_narrow_makers;
    governor_chain_t link;
    int city = 0;
    int quota = 0;
    int sold = 0;
    int stock = 0;
    int forecast = 0;
    int income = 0;
    int investment = 0;
};

class governor_exports_t {
public:
    void reset();
    void note_day();
    void note_month();
    void widened(e_resource good, int settle_months) { _months[good] = -settle_months; }
    std::vector<governor_export_t> plans(const governor_export_rules_t& rules, const governor_trade_t& trade) const;

private:
    struct crew_t {
        int count = 0;
        int workers = 0;
        int jobs = 0;
    };

    static crew_t crew(e_resource product);
    static int wage_bill(int workers);
    int yearly_made(e_resource resource, int months) const;
    bool judge(governor_export_t& plan, const governor_export_rules_t& rules, const governor_trade_t& trade) const;

    static constexpr int MONTHS = 12;

    std::array<std::array<int, MONTHS>, RESOURCES_MAX> _made = {};
    std::array<int, RESOURCES_MAX> _months = {};
    std::array<int, RESOURCES_MAX> _waiting = {};
    int _month = 0;
};
