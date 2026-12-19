#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "building/building_storage.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "grid/building.h"

#include <algorithm>

bool reference_governor_t::repairs(building& b) const {
    return b.is_main() && b.is_valid() && !b.dcast_house() && b.type != BUILDING_FERRY
           && b.type != BUILDING_BURNING_RUIN && b.type != BUILDING_ROADBLOCK && b.type != BUILDING_FESTIVAL_SQUARE
           && !_districts.service(b.tile);
}

e_resource reference_governor_t::only_good(building& b) {
    building_storage* storage = b.type == BUILDING_STORAGE_YARD ? b.dcast_storage() : nullptr;
    e_resource good = RESOURCE_NONE;
    for (e_resource r = RESOURCES_MIN; storage && r < RESOURCES_MAX; ++r) {
        if (building_storage_get(storage->storage_id())->resource_state[r] == STORAGE_STATE_ACCEPT) {
            if (good != RESOURCE_NONE) {
                return RESOURCE_NONE;
            }
            good = r;
        }
    }
    return good;
}

bool reference_governor_t::stands(const governor_asset_t& asset) {
    const building* b = building_get(map_building_at(asset.tile));
    return b && b->is_valid() && b->type == asset.type;
}

bool reference_governor_t::lost_site(tile2i tile) const {
    return std::any_of(_assets.begin(), _assets.end(), [&](const governor_asset_t& asset) {
        const int size = building_static_params::get(asset.type).building_size;
        return tile.x() >= asset.tile.x() && tile.y() >= asset.tile.y() && tile.x() < asset.tile.x() + size
               && tile.y() < asset.tile.y() + size && !stands(asset);
    });
}

void reference_governor_t::check_losses(reference_playthrough_t& ref) {
    if (!_rules.repair.days || _day < _next_repair_day) {
        return;
    }
    _next_repair_day = _day + _rules.repair.days;
    for (governor_asset_t& asset : _assets) {
        const auto& params = building_static_params::get(asset.type);
        if (stands(asset)) {
            asset.tries = 0;
            continue;
        }
        if (ref.built_today() || asset.tries >= _rules.repair.tries
            || city_finance().treasury() + _rules.repair.credit < params.get_cost()) {
            continue;
        }
        ++asset.tries;
        governor_journal_t::scope_t scope(e_journal_rule_repair, asset.type,
          {{"try", asset.tries}, {"funds", city_finance().treasury()}});
        clear_ruin(ref, asset.tile, params.building_size);
        const int bid = ref.place_building_at(asset.type, asset.tile);
        const bool placed = bid > 0;
        if (placed && asset.good != RESOURCE_NONE) {
            ref.accept_only(bid, asset.good);
        }
        report(ref, "repair", "%s %s at %d,%d funds=%d", placed ? "rebuilt" : "refused",
          e_building_type_tokens.name(asset.type), asset.tile.x(), asset.tile.y(), city_finance().treasury());
    }
    buildings_valid_do([&](building& b) {
        const bool known = std::any_of(_assets.begin(), _assets.end(),
          [&](const governor_asset_t& asset) { return asset.tile == b.tile && asset.type == b.type; });
        if (!known && repairs(b)) {
            _assets.push_back({b.tile, b.type, 0, only_good(b)});
        }
    });
    _assets.erase(
      std::remove_if(_assets.begin(), _assets.end(),
        [&](const governor_asset_t& asset) { return asset.tries >= _rules.repair.tries && !stands(asset); }),
      _assets.end());
}
