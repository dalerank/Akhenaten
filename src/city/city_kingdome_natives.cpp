#include "city/city_kingdome_relations.h"

#include "city/city.h"
#include "core/profiler.h"
#include "core/script_native.h"

ANK_GLOBAL_OBJECT(city_kingdome(), __city_kingdome, salary_rank, salary_amount, player_rank, player_name,
  campaign_player_name, kingdom_change, kingdom_salary_penalty, kingdom_milestone_penalty,
  kingdom_ignored_request_penalty, personal_savings, campaign_carry_personal_savings, donate_amount, months_since_gift,
  gift_overdose_penalty, rating, rating_cap);
