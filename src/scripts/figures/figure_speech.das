module figure_speech

let speech_by_temple_god = -3
let speech_by_festival_walker = -4

function add_speaker(var speech : figure_speech_t; who : FigureType; speech_id : int) {
    var row & = unsafe(speech.sounds.add())
    row.speaker = who
    row.speech = speech_id
}

function add_files(var speech : figure_speech_t; speech_id : int; files : array<string>) {
    var row & = unsafe(speech.phrases.add())
    row.speech = speech_id
    for (file in files) {
        row.files.push(file)
    }
}

function voice_file(prefix, kind : string; number : int) : string {
    return number < 10 ? "{prefix}_{kind}0{number}.wav" : "{prefix}_{kind}{number}.wav"
}

function add_voices(var speech : figure_speech_t; speech_id : int; prefix : string; general, event : int) {
    var files : array<string>
    for (i in range(general)) {
        files.push(voice_file(prefix, "g", i + 1))
    }
    for (i in range(event)) {
        files.push(voice_file(prefix, "e", i + 1))
    }
    speech.add_files(speech_id, files)
}

[config_table]
function figure_speech(var speech : figure_speech_t) {
    speech.add_speaker(FigureType.immigrant, 202)
    speech.add_speaker(FigureType.emigrant, 203)
    speech.add_speaker(FigureType.homeless, 204)
    speech.add_speaker(FigureType.cart_pusher, 222)
    speech.add_speaker(FigureType.labor_seeker, 213)
    speech.add_speaker(FigureType.tax_collector, 245)
    speech.add_speaker(FigureType.architect, 243)
    speech.add_speaker(FigureType.storageyard_cart, 222)
    speech.add_speaker(FigureType.fireman, 242)
    speech.add_speaker(FigureType.juggler, 226)
    speech.add_speaker(FigureType.musician, 227)
    speech.add_speaker(FigureType.dancer, 228)
    speech.add_speaker(FigureType.senet_player, 229)
    speech.add_speaker(FigureType.trade_caravan, 225)
    speech.add_speaker(FigureType.trade_ship, 224)
    speech.add_speaker(FigureType.trade_caravan_donkey, 225)
    speech.add_speaker(FigureType.robber, 205)
    speech.add_speaker(FigureType.tomb_rober, 248)
    speech.add_speaker(FigureType.fishing_boat, 211)
    speech.add_speaker(FigureType.market_trader, 220)
    speech.add_speaker(FigureType.priest, speech_by_temple_god)
    speech.add_speaker(FigureType.teacher, 235)
    speech.add_speaker(FigureType.librarian, 236)
    speech.add_speaker(FigureType.dentist, 238)
    speech.add_speaker(FigureType.physician, 239)
    speech.add_speaker(FigureType.herbalist, 241)
    speech.add_speaker(FigureType.embalmer, 240)
    speech.add_speaker(FigureType.worker, 212)
    speech.add_speaker(FigureType.docker, 222)
    speech.add_speaker(FigureType.market_buyer, 219)
    speech.add_speaker(FigureType.nobles, 207)
    speech.add_speaker(FigureType.tower_sentry, 252)
    speech.add_speaker(FigureType.delivery_boy, 221)
    speech.add_speaker(FigureType.ostrich_hunter, 209)
    speech.add_speaker(FigureType.antelope_hunter, 208)
    speech.add_speaker(FigureType.birds_hunter, 210)
    speech.add_speaker(FigureType.lumberjack, 214)
    speech.add_speaker(FigureType.transport_ship, 250)
    speech.add_speaker(FigureType.warship, 249)
    speech.add_speaker(FigureType.carpenter, 216)
    speech.add_speaker(FigureType.bricklayer, 217)
    speech.add_speaker(FigureType.stonemason, 218)
    speech.add_speaker(FigureType.laborer, 212)
    speech.add_speaker(FigureType.water_carrier, 237)
    speech.add_speaker(FigureType.constable, 244)
    speech.add_speaker(FigureType.magistrate, 246)
    speech.add_speaker(FigureType.reed_gatherer, 215)
    speech.add_speaker(FigureType.festival_priest, speech_by_festival_walker)
    speech.add_speaker(FigureType.sled_puller, 212)
    speech.add_speaker(FigureType.plagued_citizen, 206)
    speech.add_speaker(FigureType.zookeeper, 309)
    speech.add_speaker(FigureType.tomb_artisan, 247)

    speech.add_voices(202, "Immigrant", 0, 3)
    speech.add_voices(203, "Emigrant", 0, 5)
    speech.add_voices(204, "vagrant", 0, 2)
    speech.add_voices(205, "thief", 0, 4)
    speech.add_voices(206, "disease", 0, 1)
    speech.add_voices(207, "scribe", 10, 1)
    speech.add_voices(208, "hunt_ant", 0, 2)
    speech.add_voices(209, "hunt_ostrich", 0, 2)
    speech.add_voices(210, "hunt_bird", 0, 2)
    speech.add_voices(211, "fishing", 0, 3)
    speech.add_voices(212, "worker", 10, 3)
    speech.add_voices(213, "labor", 10, 2)
    speech.add_voices(214, "woodcutter", 0, 2)
    speech.add_voices(215, "reed", 0, 2)
    speech.add_voices(216, "carpenter", 0, 2)
    speech.add_voices(217, "brick", 0, 2)
    speech.add_voices(218, "stone", 0, 2)
    speech.add_voices(219, "mkt_buyer", 10, 2)
    speech.add_voices(220, "mkt_seller", 0, 2)
    speech.add_voices(221, "marketboy", 0, 3)
    speech.add_voices(222, "cartpusher", 0, 3)
    speech.add_voices(223, "dockpusher", 0, 3)
    speech.add_voices(224, "barge", 0, 5)
    speech.add_voices(225, "caravan", 0, 5)
    speech.add_voices(226, "juggler", 10, 1)
    speech.add_voices(227, "musician", 10, 1)
    speech.add_voices(228, "dancer", 10, 1)
    speech.add_voices(229, "senet", 10, 1)
    speech.add_voices(230, "priest_osiris", 10, 2)
    speech.add_voices(231, "priest_ra", 10, 2)
    speech.add_files(232, ["priest_ptah_g01.wav", "priest_ptah_g02.wav", "priest_ptah_g03.wav", "priest_ptah_g04.wav",
        "priest_ptah_g05.wav", "priest_ptah_g06.wav", "priest_ptah_g07.wav", "priest_ptah_g08.wav", "priest_ptah_09.wav",
        "priest_ptah_g10.wav", "priest_ptah_e01.wav", "priest_ptah_e02.wav"])
    speech.add_voices(233, "priest_seth", 10, 2)
    speech.add_voices(234, "priest_bast", 10, 4)
    speech.add_voices(235, "teacher", 10, 1)
    speech.add_voices(236, "library", 10, 1)
    speech.add_voices(237, "water", 10, 0)
    speech.add_voices(238, "dentist", 10, 0)
    speech.add_voices(239, "doctor", 10, 1)
    speech.add_voices(240, "embalmer", 10, 1)
    speech.add_files(241, ["nothing.wav", "apothecary_e02.wav", "apothecary_e03.wav"])
    speech.add_voices(242, "fireman", 10, 3)
    speech.add_voices(243, "engineer", 10, 2)
    speech.add_voices(244, "police", 10, 8)
    speech.add_voices(245, "taxman", 10, 3)
    speech.add_voices(246, "magistrate", 10, 5)
    speech.add_voices(247, "artisan", 0, 2)
    speech.add_voices(248, "robber", 0, 2)
    speech.add_voices(249, "warship", 0, 5)
    speech.add_voices(250, "transport", 0, 4)
    speech.add_files(251, ["CHARIOT.wav"])
    speech.add_voices(252, "guard", 0, 4)
    speech.add_voices(309, "zookeeper", 0, 10)
}
