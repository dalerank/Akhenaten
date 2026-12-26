module city_sounds

[config_table]
function city_sounds(var sounds : city_sound_file_t_list_96) {
    sounds.add(id = "house_slum", file = "Ambient/HOUSING1.MP3", stream = true)
    sounds.add(id = "house_poor", file = "Ambient/HOUSING2.MP3", stream = true)
    sounds.add(id = "house_medium", file = "Ambient/HOUSING3.MP3", stream = true)
    sounds.add(id = "house_good", file = "Ambient/HOUSING4.MP3", stream = true)
    sounds.add(id = "house_posh", file = "Ambient/HOUSING5.MP3", stream = true)
    sounds.add(id = "booth", file = "Wavs/JUGGLER.WAV")
    sounds.add(id = "bandstand", file = "Wavs/DANCE.WAV")
    sounds.add(id = "pavilion")
    sounds.add(id = "senet_house")
    sounds.add(id = "juggler_school", file = "Wavs/juggler_school.wav")
    sounds.add(id = "dance_school", file = "Wavs/dance_school.wav")
    sounds.add(id = "conservatory", file = "Wavs/MUSIC.WAV")
    sounds.add(id = "garden")
    sounds.add(id = "apothecary", file = "Wavs/DOCTOR.WAV")
    sounds.add(id = "physician", file = "Wavs/DOCTOR.WAV")
    sounds.add(id = "mortuary", file = "Wavs/EMBALM.WAV")
    sounds.add(id = "dentist", file = "Wavs/DOCTOR.WAV")
    sounds.add(id = "fireman")
    sounds.add(id = "tower")
    sounds.add(id = "temple_osiris", file = "Wavs/tem_osiris_l.wav")
    sounds.add(id = "temple_ra", file = "Wavs/TEM_RA_L.WAV")
    sounds.add(id = "temple_ptah", file = "Wavs/tem_ptah_l.wav")
    sounds.add(id = "temple_seth", file = "Wavs/tem_seth_l.wav")
    sounds.add(id = "temple_bast", file = "Wavs/tem_bast_l.wav")
    sounds.add(id = "shrine_osiris", file = "Wavs/shr_osiris.wav")
    sounds.add(id = "shrine_ra", file = "Wavs/SHR_RA.WAV")
    sounds.add(id = "shrine_ptah", file = "Wavs/SHR_PTAH.WAV")
    sounds.add(id = "shrine_seth", file = "Wavs/SHR_SETH.WAV")
    sounds.add(id = "shrine_bast", file = "Wavs/SHR_BAST.WAV")
    sounds.add(id = "market", file = "Wavs/MARKET.WAV")
    sounds.add(id = "granary", file = "Wavs/GRANARY1.WAV")
    sounds.add(id = "storage_yard", file = "Wavs/warehouse1.wav")
    sounds.add(id = "shipyard", file = "Wavs/SHIPYRD.WAV")
    sounds.add(id = "dock", file = "Wavs/DOCK1.WAV")
    sounds.add(id = "wharf")
    sounds.add(id = "palace", file = "Wavs/palace.wav")
    sounds.add(id = "engineers_post", file = "Wavs/ENG.WAV")
    sounds.add(id = "forum")
    sounds.add(id = "water_supply")
    sounds.add(id = "well", file = "Wavs/WELL.WAV")
    sounds.add(id = "burning_ruin", file = "Wavs/FIRE.WAV")
    sounds.add(id = "grain_farm", file = "Wavs/wheatfarm.wav")
    sounds.add(id = "fig_farm", file = "Wavs/FIGFARM.WAV")
    sounds.add(id = "quarry")
    sounds.add(id = "gold_mine", file = "Wavs/GOLD.WAV")
    sounds.add(id = "timber_yard")
    sounds.add(id = "clay_pit", file = "Wavs/CLAY.WAV")
    sounds.add(id = "weapons_workshop", file = "Wavs/weapon.wav")
    sounds.add(id = "pottery_workshop", file = "Wavs/POTTERY.WAV")
    sounds.add(id = "brewery_workshop", file = "Wavs/brewery.wav")
    sounds.add(id = "empty_land")
    sounds.add(id = "river")
    sounds.add(id = "hunter_lodge", file = "Wavs/LO_HUNT.WAV")
    sounds.add(id = "police", file = "Wavs/POLICE.WAV")
    sounds.add(id = "rock", file = "Ambient/ROCK.MP3", stream = true)
    sounds.add(id = "statue", file = "Wavs/STATUE1.WAV")
    sounds.add(id = "tax_collector", file = "Wavs/TAXFARM.WAV")
    sounds.add(id = "mansion")
    sounds.add(id = "tree")
    sounds.add(id = "water", file = "Wavs/WATER1.WAV")
    sounds.add(id = "shrub")
    sounds.add(id = "canal", file = "Wavs/WATER1.WAV")
    sounds.add(id = "meadow", file = "Ambient/MEADOW.MP3", stream = true)
    sounds.add(id = "floodplain", file = "Ambient/floodplain.mp3", stream = true)
    sounds.add(id = "marshland", file = "Ambient/vegetation.mp3", stream = true)
    sounds.add(id = "chickfarm", file = "Wavs/chickfarm.wav")
    sounds.add(id = "cowfarm", file = "Wavs/cowfarm_r.wav")
    sounds.add(id = "lettuce_farm", file = "Wavs/lettucefarm.wav")
    sounds.add(id = "weaver_workshop", file = "Wavs/weaver.wav")
    sounds.add(id = "jewels_workshop", file = "Wavs/jewelry.wav")
    sounds.add(id = "chariots_workshop", file = "Wavs/chariot.wav")
    sounds.add(id = "zoo", file = "Wavs/zoo_r.wav")
    sounds.add(id = "lamp_workshop", file = "Wavs/lampmaker_r.wav")
    sounds.add(id = "paint_workshop", file = "Wavs/paintmaker_r.wav")
    sounds.add(id = "artisans_guild", file = "Wavs/artisans_r.wav")
    sounds.add(id = "water_lift", file = "Wavs/waterwheel.wav")
    sounds.add(id = "reed_gatherer", file = "Wavs/reedfarm.wav")
}

[config_table]
function terrain_sounds(var sounds : terrain_sound_t_list_16) {
    sounds.add(terrain = TERRAIN_TREE, sound = "tree")
    sounds.add(terrain = TERRAIN_ROCK, sound = "rock")
    sounds.add(terrain = TERRAIN_WATER, sound = "water")
    sounds.add(terrain = TERRAIN_SHRUB, sound = "shrub")
    sounds.add(terrain = TERRAIN_GARDEN, sound = "garden")
    sounds.add(terrain = TERRAIN_CANAL, sound = "canal")
    sounds.add(terrain = TERRAIN_MEADOW, sound = "meadow")
    sounds.add(terrain = TERRAIN_FLOODPLAIN, sound = "floodplain")
    sounds.add(terrain = TERRAIN_MARSHLAND, sound = "marshland")
}

[config_table]
function zoo_ambient_bands(var bands : zoo_ambient_band_t_list_8) {
    bands.add(min_population = 0, sound = "house_slum")
    bands.add(min_population = 500, sound = "house_poor")
    bands.add(min_population = 2000, sound = "house_medium")
    bands.add(min_population = 5000, sound = "house_good")
    bands.add(min_population = 8000, sound = "house_posh")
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

[config_table]
function sound_effect_files(var files : sound_effect_file_t_list_32) {
    files.add(effect = SoundEffect.icon, file = "Wavs/button.wav")
    files.add(effect = SoundEffect.sidebar, file = "Wavs/menu.wav")
    files.add(effect = SoundEffect.build, file = "Wavs/build.wav")
    files.add(effect = SoundEffect.explosion, file = "Wavs/crash.wav")
    files.add(effect = SoundEffect.fanfare, file = "Wavs/fanfare1.wav")
    files.add(effect = SoundEffect.fanfare_urgent, file = "Wavs/fanfare1.wav")
    files.add(effect = SoundEffect.fire_splash, file = "Wavs/fire.wav")
    files.add(effect = SoundEffect.ship_collision_beam, file = "Wavs/ship_collision_beam.wav")
    files.add(effect = SoundEffect.ship_collision_fore_quarter, file = "Wavs/ship_collision_fore_quarter.wav")
    files.add(effect = SoundEffect.ship_collision_aft_quarter, file = "Wavs/ship_collision_aft_quarter.wav")
    files.add(effect = SoundEffect.ship_collision_bow, file = "Wavs/ship_collision_bow.wav")
    files.add(effect = SoundEffect.ship_collision_stern, file = "Wavs/ship_collision_stern.wav")
}
