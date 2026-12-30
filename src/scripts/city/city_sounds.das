module city_sounds

[on_load]
function load_city_sounds() {
    add_city_sound("house_slum", "Ambient/HOUSING1.MP3", stream = true)
    add_city_sound("house_poor", "Ambient/HOUSING2.MP3", stream = true)
    add_city_sound("house_medium", "Ambient/HOUSING3.MP3", stream = true)
    add_city_sound("house_good", "Ambient/HOUSING4.MP3", stream = true)
    add_city_sound("house_posh", "Ambient/HOUSING5.MP3", stream = true)
    add_city_sound("booth", "Wavs/JUGGLER.WAV")
    add_city_sound("bandstand", "Wavs/DANCE.WAV")
    add_city_sound("pavilion")
    add_city_sound("senet_house")
    add_city_sound("juggler_school", "Wavs/juggler_school.wav")
    add_city_sound("dance_school", "Wavs/dance_school.wav")
    add_city_sound("conservatory", "Wavs/MUSIC.WAV")
    add_city_sound("garden")
    add_city_sound("apothecary", "Wavs/DOCTOR.WAV")
    add_city_sound("physician", "Wavs/DOCTOR.WAV")
    add_city_sound("mortuary", "Wavs/EMBALM.WAV")
    add_city_sound("dentist", "Wavs/DOCTOR.WAV")
    add_city_sound("fireman")
    add_city_sound("tower")
    add_city_sound("temple_osiris", "Wavs/tem_osiris_l.wav")
    add_city_sound("temple_ra", "Wavs/TEM_RA_L.WAV")
    add_city_sound("temple_ptah", "Wavs/tem_ptah_l.wav")
    add_city_sound("temple_seth", "Wavs/tem_seth_l.wav")
    add_city_sound("temple_bast", "Wavs/tem_bast_l.wav")
    add_city_sound("shrine_osiris", "Wavs/shr_osiris.wav")
    add_city_sound("shrine_ra", "Wavs/SHR_RA.WAV")
    add_city_sound("shrine_ptah", "Wavs/SHR_PTAH.WAV")
    add_city_sound("shrine_seth", "Wavs/SHR_SETH.WAV")
    add_city_sound("shrine_bast", "Wavs/SHR_BAST.WAV")
    add_city_sound("market", "Wavs/MARKET.WAV")
    add_city_sound("granary", "Wavs/GRANARY1.WAV")
    add_city_sound("storage_yard", "Wavs/warehouse1.wav")
    add_city_sound("shipyard", "Wavs/SHIPYRD.WAV")
    add_city_sound("dock", "Wavs/DOCK1.WAV")
    add_city_sound("wharf")
    add_city_sound("palace", "Wavs/palace.wav")
    add_city_sound("engineers_post", "Wavs/ENG.WAV")
    add_city_sound("forum")
    add_city_sound("water_supply")
    add_city_sound("well", "Wavs/WELL.WAV")
    add_city_sound("burning_ruin", "Wavs/FIRE.WAV")
    add_city_sound("grain_farm", "Wavs/wheatfarm.wav")
    add_city_sound("fig_farm", "Wavs/FIGFARM.WAV")
    add_city_sound("quarry")
    add_city_sound("gold_mine", "Wavs/GOLD.WAV")
    add_city_sound("timber_yard")
    add_city_sound("clay_pit", "Wavs/CLAY.WAV")
    add_city_sound("weapons_workshop", "Wavs/weapon.wav")
    add_city_sound("pottery_workshop", "Wavs/POTTERY.WAV")
    add_city_sound("brewery_workshop", "Wavs/brewery.wav")
    add_city_sound("empty_land")
    add_city_sound("river")
    add_city_sound("hunter_lodge", "Wavs/LO_HUNT.WAV")
    add_city_sound("police", "Wavs/POLICE.WAV")
    add_city_sound("rock", "Ambient/ROCK.MP3", stream = true)
    add_city_sound("statue", "Wavs/STATUE1.WAV")
    add_city_sound("tax_collector", "Wavs/TAXFARM.WAV")
    add_city_sound("mansion")
    add_city_sound("tree")
    add_city_sound("water", "Wavs/WATER1.WAV")
    add_city_sound("shrub")
    add_city_sound("canal", "Wavs/WATER1.WAV")
    add_city_sound("meadow", "Ambient/MEADOW.MP3", stream = true)
    add_city_sound("floodplain", "Ambient/floodplain.mp3", stream = true)
    add_city_sound("marshland", "Ambient/vegetation.mp3", stream = true)
    add_city_sound("chickfarm", "Wavs/chickfarm.wav")
    add_city_sound("cowfarm", "Wavs/cowfarm_r.wav")
    add_city_sound("lettuce_farm", "Wavs/lettucefarm.wav")
    add_city_sound("weaver_workshop", "Wavs/weaver.wav")
    add_city_sound("jewels_workshop", "Wavs/jewelry.wav")
    add_city_sound("chariots_workshop", "Wavs/chariot.wav")
    add_city_sound("zoo", "Wavs/zoo_r.wav")
    add_city_sound("lamp_workshop", "Wavs/lampmaker_r.wav")
    add_city_sound("paint_workshop", "Wavs/paintmaker_r.wav")
    add_city_sound("artisans_guild", "Wavs/artisans_r.wav")
    add_city_sound("water_lift", "Wavs/waterwheel.wav")
    add_city_sound("reed_gatherer", "Wavs/reedfarm.wav")
}

[on_load]
function load_terrain_sounds() {
    add_terrain_sound(TERRAIN_TREE, "tree")
    add_terrain_sound(TERRAIN_ROCK, "rock")
    add_terrain_sound(TERRAIN_WATER, "water")
    add_terrain_sound(TERRAIN_SHRUB, "shrub")
    add_terrain_sound(TERRAIN_GARDEN, "garden")
    add_terrain_sound(TERRAIN_CANAL, "canal")
    add_terrain_sound(TERRAIN_MEADOW, "meadow")
    add_terrain_sound(TERRAIN_FLOODPLAIN, "floodplain")
    add_terrain_sound(TERRAIN_MARSHLAND, "marshland")
}

[on_load]
function load_zoo_ambient() {
    add_zoo_ambient(0, "house_slum")
    add_zoo_ambient(500, "house_poor")
    add_zoo_ambient(2000, "house_medium")
    add_zoo_ambient(5000, "house_good")
    add_zoo_ambient(8000, "house_posh")
}

[config_table]
function city_ambient_config(var config : city_ambient_config_t) {
    with (config) {
        max_voices = 4
        min_gain_pct = 5
        crossfade_ms = 600
        duck_pct = 35
        duck_ms = 300
        gap_min_ms = 400
        gap_max_ms = 2500
        full_tiles = 16
    }
}

[config_table]
function city_stream_config(var config : city_stream_config_t) {
    with (config) {
        fade_step_ms = 20
        fade_down_step = 5
        fade_up_step = 5
        floor_volume = 0
        full_volume = 100
    }
}

[on_load]
function load_sound_effects() {
    add_sound_effect(SoundEffect.icon, "Wavs/button.wav")
    add_sound_effect(SoundEffect.sidebar, "Wavs/menu.wav")
    add_sound_effect(SoundEffect.build, "Wavs/build.wav")
    add_sound_effect(SoundEffect.explosion, "Wavs/crash.wav")
    add_sound_effect(SoundEffect.fanfare, "Wavs/fanfare1.wav")
    add_sound_effect(SoundEffect.fanfare_urgent, "Wavs/fanfare1.wav")
    add_sound_effect(SoundEffect.fire_splash, "Wavs/fire.wav")
    add_sound_effect(SoundEffect.ship_collision_beam, "Wavs/ship_collision_beam.wav")
    add_sound_effect(SoundEffect.ship_collision_fore_quarter, "Wavs/ship_collision_fore_quarter.wav")
    add_sound_effect(SoundEffect.ship_collision_aft_quarter, "Wavs/ship_collision_aft_quarter.wav")
    add_sound_effect(SoundEffect.ship_collision_bow, "Wavs/ship_collision_bow.wav")
    add_sound_effect(SoundEffect.ship_collision_stern, "Wavs/ship_collision_stern.wav")
}
