module mods_catalog

function release(var catalog : mods_catalog_t; name, desc : string; version : string = "1.0.0") {
    catalog.mods.add(name = name, desc = desc, version = version, author = "dalerank",
        url = "https://github.com/dalerank/Akhenaten/releases/download/mods/{name}.sgx", email = "dalerankn8@gmail.com")
}

[config_table]
function mods_catalog(var catalog : mods_catalog_t) {
    catalog.release("pharaoh_german_voices", "German voices for the game")
    catalog.release("pharaoh_french_voices", "French voices for the game")
    catalog.release("pharaoh_spanish_voices", "Spanish voices for the game")
    catalog.release("pharaoh_polish_voices", "Polish voices for the game")
    catalog.release("pharaoh_italian_voices", "Italian voices for the game")
    catalog.release("pharaoh_russian_voices", "Russian voices for the game")
    catalog.release("pharaoh_sounds_pack", "Custom walker speech (Voice/Walker); required for figure phrase audio", version = "1.31.0")
    catalog.release("pharaoh_custom_mainmenu", "Custom main menu graphics")
    catalog.release("pharaoh_well_info_trainer", "Well info trainer")
}
