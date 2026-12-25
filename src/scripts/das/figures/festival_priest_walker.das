module festival_priest_walker

require service_walker
require figure_config

function add_celebrants(var p : figure_festival_priest_static_params; rate : int; types : array<BuildingType>) {
    var group & = unsafe(p.celebrant_groups.add())
    group.rate = uint8(rate)
    for (building in types) {
        group.buildings.push(building)
    }
}

function add_active_counts(var p : figure_festival_priest_static_params; building : BuildingType; counts : array<BuildingType>) {
    var row & = unsafe(p.active_counts_as.add())
    row.building = building
    for (counted in counts) {
        row.counts.push(counted)
    }
}

function add_look(var p : figure_festival_priest_static_params; homes : array<BuildingType>; walker : FigureType; anim : string) {
    var look & = unsafe(p.looks.add())
    look.figure = walker
    look.anim = anim
    for (home in homes) {
        look.buildings.push(home)
    }
}

[figure(type=festival_priest)]
struct FestivalPriestWalker : ServiceWalker {
    function config(var p : figure_festival_priest_static_params) {
        with (p) {
            trips = int8(10)
            celebrants_per_size = uint8(10)
            overlay = Overlay.religion
            animations.musician_walk = Anim(pack = Pack.spr_main, id = 191, max_frames = 12)
            animations.juggler_walk = Anim(pack = Pack.spr_main, id = 130, max_frames = 12)
            animations.dancer_walk = Anim(pack = Pack.spr_main, id = 128, max_frames = 12)
            animations.teacher_walk = Anim(pack = Pack.spr_main, id = 57, max_frames = 12)
            animations.zookeeper_walk = Anim(pack = Pack.expansion_spr, id = 20, max_frames = 12)
            animations.priest_osiris_walk = Anim(pack = Pack.spr_main, id = 197, max_frames = 12)
            animations.priest_ra_walk = Anim(pack = Pack.spr_main, id = 210, max_frames = 12)
            animations.priest_ptah_walk = Anim(pack = Pack.spr_main, id = 187, max_frames = 12)
            animations.priest_seth_walk = Anim(pack = Pack.spr_main, id = 193, max_frames = 12)
            animations.priest_bast_walk = Anim(pack = Pack.spr_main, id = 208, max_frames = 12)
            animations.patrician_walk = Anim(pack = Pack.spr_main, id = 199, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.festival_priest))
            sounds.osiris_god_love_festival = Sound(file = "priest_osiris_e01.wav", group = 230)
            sounds.ra_god_love_festival = Sound(file = "priest_ra_e01.wav", group = 231)
            sounds.ptah_god_love_festival = Sound(file = "priest_ptah_e01.wav", group = 232)
            sounds.seth_god_love_festival = Sound(file = "priest_seth_e01.wav", group = 233)
            sounds.bast_god_love_festival = Sound(file = "priest_bast_e01.wav", group = 234)
            sounds.juggler_i_like_festivals = Sound(file = "juggler_e01.wav")
            sounds.musician_i_like_festivals = Sound(file = "musician_e01.wav")
            sounds.dancer_i_like_festivals = Sound(file = "dancer_e01.wav")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            permission = Permission.entertainer
            default_look.figure = FigureType.nobles
            default_look.anim = "patrician_walk"
        }
        p.add_celebrants(15, [BuildingType.scribal_school, BuildingType.library])
        p.add_celebrants(20, [BuildingType.house_common_manor, BuildingType.house_spacious_manor, BuildingType.house_elegant_manor,
            BuildingType.house_stately_manor, BuildingType.house_modest_estate, BuildingType.house_palatial_estate])
        p.add_celebrants(30, [BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_ptah,
            BuildingType.temple_seth, BuildingType.temple_bast, BuildingType.temple_complex_osiris,
            BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah, BuildingType.temple_complex_seth,
            BuildingType.temple_complex_bast])
        p.add_celebrants(35, [BuildingType.booth, BuildingType.bandstand, BuildingType.pavillion,
            BuildingType.senet_house, BuildingType.juggler_school, BuildingType.conservatory,
            BuildingType.pavillion])
        p.add_active_counts(BuildingType.bandstand, [BuildingType.booth, BuildingType.bandstand])
        p.add_active_counts(BuildingType.pavillion, [BuildingType.booth, BuildingType.bandstand, BuildingType.pavillion])
        p.add_look([BuildingType.bandstand, BuildingType.conservatory], FigureType.musician, "musician_walk")
        p.add_look([BuildingType.booth, BuildingType.senet_house, BuildingType.juggler_school], FigureType.juggler, "juggler_walk")
        p.add_look([BuildingType.pavillion, BuildingType.dance_school], FigureType.dancer, "dancer_walk")
        p.add_look([BuildingType.scribal_school, BuildingType.library], FigureType.teacher, "teacher_walk")
        p.add_look([BuildingType.zoo], FigureType.zookeeper, "zookeeper_walk")
        p.add_look([BuildingType.temple_osiris, BuildingType.temple_complex_osiris], FigureType.priest, "priest_osiris_walk")
        p.add_look([BuildingType.temple_ra, BuildingType.temple_complex_ra], FigureType.priest, "priest_ra_walk")
        p.add_look([BuildingType.temple_ptah, BuildingType.temple_complex_ptah], FigureType.priest, "priest_ptah_walk")
        p.add_look([BuildingType.temple_seth, BuildingType.temple_complex_seth], FigureType.priest, "priest_seth_walk")
        p.add_look([BuildingType.temple_bast, BuildingType.temple_complex_bast], FigureType.priest, "priest_bast_walk")
    }

    function phrase_key() : string {
        let home = figure_home_type(int(f.id))
        if (home == BuildingType.temple_osiris || home == BuildingType.temple_complex_osiris) {
            return "osiris_god_love_festival"
        } elif (home == BuildingType.temple_ra || home == BuildingType.temple_complex_ra) {
            return "ra_god_love_festival"
        } elif (home == BuildingType.temple_ptah || home == BuildingType.temple_complex_ptah) {
            return "ptah_god_love_festival"
        } elif (home == BuildingType.temple_seth || home == BuildingType.temple_complex_seth) {
            return "seth_god_love_festival"
        } elif (home == BuildingType.temple_bast || home == BuildingType.temple_complex_bast) {
            return "bast_god_love_festival"
        } elif (home == BuildingType.juggler_school) {
            return "juggler_i_like_festivals"
        } elif (home == BuildingType.conservatory) {
            return "musician_i_like_festivals"
        } elif (home == BuildingType.dance_school) {
            return "dancer_i_like_festivals"
        }
        return "empty"
    }
}
