module forts

require building_base
require building_config
require building_data
require ghost_tiles
require ../figures/batalions.das
require ../figures/standard_bearer.das
require ../figures/walker_actions.das

struct FortData {
    soldier : uint16
}

struct Garrison {
    fort : BuildingType
    soldier : FigureType
    recruits : Recruits
}

struct Config {
    player_faction : int = 1
    soldiers : int = 16
    morale : int = 50
    most_batalions : int = 9
    fort_view_offset : int2[4] = fixed_array(int2(-55, 20), int2(-55, -35), int2(-55, -35), int2(-60, -40))
    ground_view_offset : int2[4] = fixed_array(int2(35, 65), int2(5, -70), int2(-200, -55), int2(-180, 46))
    ground_tile_offset : int2[16] = fixed_array(
        int2(3, -1), int2(4, -1), int2(4, 0), int2(3, 0),
        int2(-1, -4), int2(0, -4), int2(0, -3), int2(-1, -3),
        int2(-4, 0), int2(-3, 0), int2(-3, 1), int2(-4, 1),
        int2(0, 3), int2(1, 3), int2(1, 4), int2(0, 4)
    )
}

let settings = Config()
let garrisons = fixed_array(
    Garrison(fort = BuildingType.fort_archers, soldier = FigureType.archer, recruits = Recruits.archers),
    Garrison(fort = BuildingType.fort_infantry, soldier = FigureType.infantry, recruits = Recruits.infantry),
    Garrison(fort = BuildingType.fort_charioteers, soldier = FigureType.fcharioteer, recruits = Recruits.charioteers)
)

function fort_rotation() : int {
    return game_feature.gameplay_change_fort_rotation ? city_planner().global_rotation : 0
}

[script_call]
function fort_ground_offset() : int2 {
    return settings.ground_tile_offset[fort_rotation() * 4]
}

function garrison_of(fort : BuildingType) : FigureType {
    for (garrison in garrisons) {
        if (garrison.fort == fort) {
            return garrison.soldier
        }
    }
    return FigureType.none
}

function recruits_of(soldier : int) : Recruits {
    for (garrison in garrisons) {
        if (int(garrison.soldier) == soldier) {
            return garrison.recruits
        }
    }
    return Recruits.none
}

function is_batalion_number_taken(number : int) : bool {
    var taken = false
    each_batalion($(m : Formation) {
        taken ||= int(m.batalion_id) == number
    })
    return taken
}

function free_batalion_number() : int {
    for (number in range(1, min(city().max_forts, settings.most_batalions) + 1)) {
        if (!is_batalion_number_taken(number)) {
            return number
        }
    }
    return 1
}

function raise_batalion(var fort : Building; yard : Building; soldier : FigureType) : int {
    count_batalions()
    let id = free_formation()
    if (id == 0) {
        return 0
    }
    clear_formation(id)
    var m & = unsafe(get_formation(id))
    m.faction_id = uint8(settings.player_faction)
    m.in_use = true
    m.own_batalion = true
    m.figure_type = soldier
    m.building_id = fort.id
    m.layout = FORMATION_DOUBLE_LINE_1
    m.morale = int16(settings.morale)
    m.is_at_fort = true
    m.batalion_id = uint8(free_batalion_number())
    m.max_figures = uint8(settings.soldiers)
    m.settle(yard.tile)

    var bearer = figure_create(FigureType.standard_bearer, Tile(0, 0), DIR_TOP_RIGHT)
    m.standard_figure_id = bearer.id
    bearer.formation_id = int16(id)
    bearer.set_home(fort)
    wave_flag(*bearer)
    return id
}

function disband_batalion(id : int) {
    if (id <= 0) {
        return
    }
    let m & = unsafe(get_formation(id))
    if (!m.in_use) {
        return
    }
    if (int(m.standard_figure_id) != 0) {
        get_figure(int(m.standard_figure_id)).poof()
    }
    clear_formation(id)
    count_batalions()
}

function dismiss_soldiers(m : Formation; count : int) {
    var left = count
    for (place in 0..FORMATION_FIGURES) {
        let id = m.figure_at_place(FORMATION_FIGURES - 1 - place)
        if (left > 0 && id != 0) {
            get_figure(id).action_state = int16(int(SoldierAction.returning_to_barracks))
            left--
        }
    }
    count_formation_figures()
}

function muster(m : Formation; tile : Tile; soldiers : int) {
    for (_ in range(soldiers)) {
        var f = figure_create(m.figure_type, tile, DIR_TOP_RIGHT)
        f.formation_id = int16(int(m.id))
        f.formation_at_rest = uint8(1)
        f.advance_action(int(SoldierAction.going_to_fort))
    }
    count_formation_figures()
}

function call_recruits(var m : Formation; wanted : Recruits) {
    m.recruit_type = uint8(int(Recruits.none))
    let missing = int(m.max_figures) - int(m.num_figures)
    if (!m.is_at_fort || int(m.cursed_by_seth) != 0 || missing == 0) {
        return
    }
    if (missing > 0) {
        m.recruit_type = uint8(int(wanted))
    } else {
        m.dismiss_soldiers(-missing)
    }
}

struct MilitarySite : BuildingBase {
    function military_config(var p : building_static_params) {
        p {
            labor_category = LaborCategory.military
            fire_proof = true
            damage_proof = true

            flags { is_fort = true; is_military = true }
            desirability { value = -20; step = 2; step_size = 2; radius = 6 }
        }
    }
}

struct Fort : MilitarySite {
    d : FortData?

    function saved_bytes() : int {
        return typeinfo sizeof(type<FortData>)
    }

    function fort_config(var p : building_static_params; picture : int) {
        self.military_config(p)
        p {
            building_size = 3

            meta { text_id = 89; help_link = "message_fort_and_company" }

            animations {
                Anim base { pack = Pack.general; id = 66 }
                Anim ground { pack = Pack.general; id = 66; offset = 1 }
                Anim picture { pos = (93, -21); pack = Pack.general; id = 66; offset = picture }
            }
        }
    }

    function ground_tile(p : PlannerPreview) : Tile {
        let offset = settings.ground_tile_offset[fort_rotation() * 4 + camera_orientation() / 2]
        return Tile(p.tile.x + offset.x, p.tile.y + offset.y)
    }

    function ground_size() : int {
        return building_params(BuildingType.fort_ground).building_size
    }

    function no_more_forts() : bool {
        return city().num_forts >= city().max_forts
    }

    function check_site(var p : PlannerPreview) {
        if (p.state != CAN_PLACE) {
            return
        }
        if (self.ground_tile(p).is_footprint_blocked(self.ground_size(), TERRAIN_ALL)) {
            p.set_warning("#must_build_on_cleared_land")
            p.state = CAN_NOT_PLACE
        } elif (self.no_more_forts()) {
            p.set_warning("#army_has_full_complement_of_forts")
            p.state = CAN_NOT_PLACE
        }
    }

    function can_place(var p : PlannerPreview) {
        self.check_site(p)
    }

    function finalize_check(var p : PlannerPreview) {
        self.check_site(p)
    }

    function draw_ghost(var p : PlannerPreview) {
        let fort_size = building_params(p.building_type).building_size
        let ground = self.ground_tile(p)
        let fully_blocked = self.no_more_forts() || is_out_of_money()
        if (fully_blocked || p.tile.is_footprint_blocked(fort_size, TERRAIN_ALL) || ground.is_footprint_blocked(self.ground_size(), TERRAIN_ALL)) {
            p.draw_footprint(p.tile, fort_size, TERRAIN_ALL, fully_blocked)
            p.draw_footprint(ground, self.ground_size(), TERRAIN_ALL, fully_blocked)
            return
        }

        let view = (2 * fort_rotation() + camera_orientation()) % 8 / 2
        let fort_pixel = p.pixel + settings.fort_view_offset[view]
        let ground_pixel = p.pixel + settings.ground_view_offset[view]
        let fort_image = building_params(p.building_type).first_image("base")
        let ground_image = building_params(p.building_type).first_image("ground")
        if (view == 0 || view == 3) {
            p.draw_ghost(fort_pixel, fort_image)
            p.draw_ghost(ground_pixel, ground_image)
        } else {
            p.draw_ghost(ground_pixel, ground_image)
            p.draw_ghost(fort_pixel, fort_image)
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        self.draw_ghost(p)
    }

    function ghost_blocked(var p : PlannerPreview) {
        self.draw_ghost(p)
    }

    function construction_update(var p : PlannerPreview) {
        let size = int(building_params(p.building_type).building_size)
        p.items = 1
        if (!self.no_more_forts() && p.tile.is_area_clear(size, TERRAIN_ALL)
            && self.ground_tile(p).is_area_clear(self.ground_size(), TERRAIN_ALL)) {
            p.mark_construction(p.tile, size, TERRAIN_ALL)
        }
    }

    function on_place_update_tiles(orientation, style : int) {
        b.prev_part_building_id = uint16(0)
        b.base_on_place_update_tiles(orientation, style)

        let soldier = garrison_of(b.building_type)
        let offset = fort_ground_offset()
        var yard & = unsafe(add_building(BuildingType.fort_ground, Tile(b.tile.x + offset.x, b.tile.y + offset.y)))
        yard.remember_for_undo()
        yard.prev_part_building_id = b.id
        yard.next_part_building_id = uint16(0)
        yard.place_tiles(b.params().first_image("ground"), TERRAIN_BUILDING)
        b.next_part_building_id = yard.id
        d.soldier = uint16(int(soldier))

        let id = raise_batalion(*b, yard, soldier)
        b.formation_id = int16(id)
        yard.formation_id = int16(id)
        unsafe(get_formation(id)).fill_from_campaign(b.building_type)
    }

    function on_map_start(soldiers : int) {
        let m & = unsafe(get_formation(int(b.formation_id)))
        muster(m, get_building(int(b.next_part_building_id)).tile, min(soldiers, int(m.max_figures)))
    }

    function on_destroy() {
        if (game_feature.gameplay_change_fort_refund_carry_troops) {
            refund_campaign_troops(b.building_type)
        }
        disband_batalion(int(b.formation_id))
    }

    function spawn_figure() {
        get_formation(int(b.formation_id)).call_recruits(recruits_of(int(d.soldier)))
    }

    function highlight_waypoints() {
        clear_highlights()
    }
}

[building(type=fort_charioteers)]
struct FortCharioteers : Fort {
    function config(var p : building_static_params) {
        self.fort_config(p, 3)
        p {
            cost = (500, 800, 1000, 1200, 1500)
            info_sound = "Wavs/f_chariot.wav"
        }
    }
}

[building(type=fort_infantry)]
struct FortInfantry : Fort {
    function config(var p : building_static_params) {
        self.fort_config(p, 4)
        p {
            cost = (200, 800, 1000, 1200, 1500)
            info_sound = "Wavs/f_infantry.wav"
        }
    }
}

[building(type=fort_archers)]
struct FortArchers : Fort {
    function config(var p : building_static_params) {
        self.fort_config(p, 2)
        p {
            cost = (200, 800, 1000, 1200, 1500)
            info_sound = "Wavs/F_ARCHER.WAV"
        }
    }
}

[building(type=fort_ground)]
struct FortGround : MilitarySite {
    function config(var p : building_static_params) {
        self.military_config(p)
        p {
            building_size = 4
            fire_risk = 0
            damage_risk = 0

            flags { walk_through = true }
        }
    }
}
