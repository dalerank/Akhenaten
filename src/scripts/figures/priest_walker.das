module priest_walker

require service_walker
require plague_cure
require figure_config

struct Line {
    key : string
    file : string
}

let priest_lines = fixed_array(
    Line(key = "god_love_festival", file = "e01"), Line(key = "city_low_mood", file = "e02"),
    Line(key = "low_entertainment", file = "g08"), Line(key = "city_low_health", file = "g01"),
    Line(key = "disease_in_city", file = "g01"), Line(key = "no_food_in_city", file = "g02"),
    Line(key = "city_not_safety", file = "g03"), Line(key = "need_workers", file = "g04"),
    Line(key = "gods_are_angry", file = "g05"), Line(key = "low_sentiment", file = "g06"),
    Line(key = "much_unemployments", file = "g07"), Line(key = "need_entertainment", file = "g08"),
    Line(key = "city_is_good", file = "g09"), Line(key = "city_is_amazing", file = "g10")
)

struct Cult {
    name : string
    god : God
    temple : BuildingType
    temple_complex : BuildingType
    coverage : HouseCoverage
    overlay : Overlay
    walk_id : int
    cures_plague : bool
}

let crime_reduction = 50

let cults = fixed_array(
    Cult(name = "osiris", god = God.god_osiris, temple = BuildingType.temple_osiris,
        temple_complex = BuildingType.temple_complex_osiris, coverage = HouseCoverage.temple_osiris,
        overlay = Overlay.religion_osiris, walk_id = 197),
    Cult(name = "ra", god = God.god_ra, temple = BuildingType.temple_ra,
        temple_complex = BuildingType.temple_complex_ra, coverage = HouseCoverage.temple_ra,
        overlay = Overlay.religion_ra, walk_id = 210),
    Cult(name = "ptah", god = God.god_ptah, temple = BuildingType.temple_ptah,
        temple_complex = BuildingType.temple_complex_ptah, coverage = HouseCoverage.temple_ptah,
        overlay = Overlay.religion_ptah, walk_id = 187),
    Cult(name = "seth", god = God.god_seth, temple = BuildingType.temple_seth,
        temple_complex = BuildingType.temple_complex_seth, coverage = HouseCoverage.temple_seth,
        overlay = Overlay.religion_seth, walk_id = 193),
    Cult(name = "bast", god = God.god_bast, temple = BuildingType.temple_bast,
        temple_complex = BuildingType.temple_complex_bast, coverage = HouseCoverage.temple_bast,
        overlay = Overlay.religion_bast, walk_id = 208, cures_plague = true)
)

function line_file(cult : Cult; line : Line) : string {
    if (cult.god == God.god_ptah && line.key == "city_is_good") {
        return "09"
    } elif (cult.god == God.god_bast && line.key == "need_entertainment") {
        return "e03"
    } elif (cult.god == God.god_bast && line.key == "disease_in_city") {
        return "e04"
    }
    return line.file
}

function line_text(cult : Cult; line : Line) : string {
    if (cult.god != God.god_bast && line.key == "disease_in_city") {
        return "city_low_health"
    } elif (cult.god != God.god_bast && line.key == "need_entertainment") {
        return "low_entertainment"
    }
    return line.key
}

function add_line(var sounds : figure_sounds_t; name, key, file, text : string) {
    fill(sounds.add(key), Sound(file = "priest_{name}_{file}.wav", text = "#{name}_{text}"))
}

function add_cult(var p : figure_priest_static_params; cult : Cult) {
    var priest & = unsafe(p.add_god("figure_priest_{cult.name}"))
    priest {
        god = cult.god
        temples = [cult.temple, cult.temple_complex]
        overlay = cult.overlay

        animations {
            Anim walk { pack = Pack.spr_main; id = cult.walk_id; max_frames = 12 }
            Anim death { pack = Pack.spr_main; id = cult.walk_id + 1; loop = false }
        }

        for (line in priest_lines) {
            priest.sounds.add_line(cult.name, line.key, line_file(cult, line), line_text(cult, line))
        }
    }
}

[figure(type=priest)]
struct PriestWalker : HomeWalker {
    function config(var p : figure_priest_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.priest
            record_path = true

            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.priest) }
            }
        }
        for (cult in cults) {
            p.add_cult(cult)
        }
    }

    function keeps_order(god : God) : bool {
        return (god == God.god_ra && temple_complex_has_altar(BuildingType.temple_complex_ra)
            || god == God.god_seth && temple_complex_has_oracle(BuildingType.temple_complex_seth))
    }

    function serve(cult : Cult) : int {
        let cures_plague = cult.cures_plague && f.home.main.temple_upgrade_built(false)
        let houses = f.each_building_near($(var b : Building) {
            if (!b.is_house) {
                return
            }
            if (b.house_population > 0) {
                b.set_house_coverage(cult.coverage, FULL_COVERAGE)
            }
            if (cures_plague) {
                b.main.cure_plague()
            }
        })
        if (cures_plague) {
            f.cure_plagued_nearby(1)
        }
        if (self.keeps_order(cult.god)) {
            f.min_max_seen = uint8(f.reduce_crime(crime_reduction))
        }
        return houses
    }

    function provide_service() : int {
        let god = f.home_god
        for (cult in cults) {
            if (int(cult.god) == god) {
                return self.serve(cult)
            }
        }
        return 0
    }

    function setup_phrase() {
        let god = f.home_god
        if (god >= 0) {
            f.say(self.god_phrase(god))
        }
    }

    function god_phrase(god : int) : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(no_army(), "city_not_safety")
        keys.add_if(god_months_since_festival(god) < phrase_limits.months_after_festival, "god_love_festival")
        keys.add_if(need_workers(), "need_workers")
        keys.add_if(sentiment < 30, "city_low_mood")
        keys.push(city().houses_missing_more_entertainment > 1 ? "low_entertainment" : "need_entertainment")
        keys.add_if(city().health < 40, "disease_in_city")
        keys.add_if(city().health < 30, "city_low_health")
        keys.add_if(mood_is(LowMoodReason.no_food), "no_food_in_city")
        keys.add_if(gods_are_angry(), "gods_are_angry")
        keys.add_if(low_reputation(), "low_sentiment")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "much_unemployments")
        if (sentiment > 90) {
            keys.push("city_is_amazing")
        } elif (sentiment > 40) {
            keys.push("city_is_good")
        }
        return keys.pick("")
    }
}
