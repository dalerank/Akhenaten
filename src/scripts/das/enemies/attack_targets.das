module attack_targets

[config_table]
function enemy_attack_rules(var rules : enemy_attack_rules_t) {
    rules {
        priority {
            food_chain = [
                BuildingType.granary, BuildingType.storage_yard, BuildingType.bazaar, BuildingType.granary_up,
                BuildingType.storage_yard_up, BuildingType.bazaar_up, BuildingType.grain_farm,
                BuildingType.lettuce_farm, BuildingType.barley_farm, BuildingType.flax_farm,
                BuildingType.chickpeas_farm, BuildingType.cattle_ranch, BuildingType.henna_farm,
                BuildingType.pomegranates_farm, BuildingType.figs_farm
            ]
            gold_stores = [
                BuildingType.town_palace, BuildingType.village_palace, BuildingType.tax_collector_upgraded,
                BuildingType.tax_collector, BuildingType.courthouse, BuildingType.village_palace_up,
                BuildingType.town_palace_up, BuildingType.city_palace
            ]
            best_buildings = [
                BuildingType.village_palace_up, BuildingType.town_palace_up, BuildingType.city_palace,
                BuildingType.dynasty_mansion, BuildingType.family_mansion, BuildingType.personal_mansion,
                BuildingType.house_palatial_estate, BuildingType.house_modest_estate, BuildingType.house_stately_manor,
                BuildingType.house_elegant_manor, BuildingType.house_spacious_manor, BuildingType.house_common_manor,
                BuildingType.house_fancy_residence, BuildingType.house_elegant_residence,
                BuildingType.house_spacious_residence, BuildingType.house_common_residence,
                BuildingType.house_spacious_apartment, BuildingType.house_modest_apartment,
                BuildingType.house_spacious_homestead, BuildingType.house_modest_homestead,
                BuildingType.house_ordinary_cottage, BuildingType.house_rough_cottage, BuildingType.house_common_shanty,
                BuildingType.house_meager_shanty, BuildingType.house_sturdy_hut, BuildingType.house_crude_hut
            ]
            troops = [
                BuildingType.military_academy, BuildingType.military_academy_2, BuildingType.military_academy_3,
                BuildingType.police_station
            ]
            fallback = [
                BuildingType.village_palace_up, BuildingType.town_palace_up, BuildingType.city_palace,
                BuildingType.dynasty_mansion, BuildingType.family_mansion, BuildingType.personal_mansion,
                BuildingType.house_palatial_estate, BuildingType.house_modest_estate, BuildingType.house_stately_manor,
                BuildingType.house_elegant_manor, BuildingType.house_spacious_manor, BuildingType.town_palace,
                BuildingType.village_palace, BuildingType.senet_house, BuildingType.pavillion, BuildingType.oracle,
                BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
                BuildingType.temple_complex_seth, BuildingType.temple_complex_bast, BuildingType.tax_collector_upgraded,
                BuildingType.tax_collector, BuildingType.courthouse, BuildingType.bandstand, BuildingType.booth,
                BuildingType.mortuary, BuildingType.apothecary, BuildingType.library, BuildingType.scribal_school,
                BuildingType.house_common_manor, BuildingType.house_fancy_residence,
                BuildingType.house_elegant_residence, BuildingType.house_spacious_residence,
                BuildingType.house_common_residence, BuildingType.physician, BuildingType.pottery_workshop,
                BuildingType.carpenters_guild, BuildingType.bricklayers_guild, BuildingType.stonemasons_guild,
                BuildingType.artisans_guild, BuildingType.jewels_workshop, BuildingType.weaponsmith,
                BuildingType.weaver_workshop, BuildingType.brewery_workshop, BuildingType.granary,
                BuildingType.storage_yard, BuildingType.bazaar, BuildingType.shipwright, BuildingType.dock,
                BuildingType.fishing_wharf, BuildingType.temple_osiris, BuildingType.temple_ra,
                BuildingType.temple_ptah, BuildingType.temple_seth, BuildingType.temple_bast, BuildingType.conservatory,
                BuildingType.juggler_school, BuildingType.bullfight_school, BuildingType.dance_school,
                BuildingType.military_academy, BuildingType.military_academy_2, BuildingType.military_academy_3,
                BuildingType.house_spacious_apartment, BuildingType.house_modest_apartment,
                BuildingType.house_spacious_homestead, BuildingType.house_modest_homestead,
                BuildingType.house_ordinary_cottage, BuildingType.dentist, BuildingType.stone_quarry,
                BuildingType.limestone_quarry, BuildingType.granite_quarry, BuildingType.gold_mine,
                BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.clay_pit, BuildingType.wood_cutters,
                BuildingType.reserved_90, BuildingType.grain_farm, BuildingType.lettuce_farm,
                BuildingType.pomegranates_farm, BuildingType.flax_farm, BuildingType.barley_farm,
                BuildingType.cattle_ranch, BuildingType.chickpeas_farm, BuildingType.henna_farm,
                BuildingType.police_station, BuildingType.architect_post, BuildingType.water_supply, BuildingType.well,
                BuildingType.house_rough_cottage, BuildingType.house_common_shanty, BuildingType.house_meager_shanty,
                BuildingType.house_sturdy_hut, BuildingType.house_crude_hut
            ]
        }
    }
}
