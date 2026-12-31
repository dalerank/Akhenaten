module statue

require building_base public
require building_config public
require building_data public

struct StatueData {
    spare : uint8[49]
    service : uint8
    statue_offset : uint8
    spare_2 : uint8
    style : uint8
    resources_pct : uint8[RESOURCES_MAX]
}

struct StatueLook {
    pack : Pack
    id : int
    offset : int
}

struct Config {
    edge_margin : int = 3
    og_looks : int = 4
    orientations : int = 4
    full_service : int = 100
}

let settings = Config()

function wrapped(value, count : int) : int {
    return (value % count + count) % count
}

function is_statue(b : Building) : bool {
    return building_params(b.building_type).flags.is_statue
}

[script_call]
function statue_to_serve() : int {
    if (!game_feature.gameplay_change_guild_statue_service) {
        return 0
    }
    var found = 0
    var least = INT_MAX
    each_building($(var b : Building) {
        if (!is_statue(b) || b.has_figure(BuildingSlot.service)) {
            return
        }
        let service = int(b.data(type<StatueData>).service)
        if (service < least) {
            least = service
            found = int(b.id)
        }
    })
    return found
}

[script_call]
function serve_statue(id : int) {
    var b & = unsafe(get_building(id))
    if (is_statue(b)) {
        b.data(type<StatueData>).service = uint8(settings.full_service)
    }
}

[script_call]
function statue_style(id : int) : int {
    return int(get_building(id).data(type<StatueData>).style)
}

struct Statue : BuildingBase {
    d : StatueData?

    function saved_bytes() : int {
        return typeinfo sizeof(type<StatueData>)
    }

    function looks_count() : int {
        return 0
    }

    function look(index : int) : StatueLook {
        return StatueLook()
    }

    function look_image(orientation, style : int) : int {
        let count = self.looks_count()
        if (count == 0) {
            return 0
        }
        let turns = settings.orientations
        let picked = self.look((style < 0 ? wrapped(style, turns) : style) % count)
        return pack_image(picked.pack, picked.id, picked.offset + wrapped(orientation, turns))
    }

    function place_look(style : int) {
        b.place_tiles(self.look_image(view_orientation(b.orientation), style))
    }

    function on_create(value : int) {
        b.orientation = value
        d.statue_offset = uint8(b.tick_roll(RANDOM_SALT_STATUE_OFFSET, settings.orientations))
    }

    function on_place_update_tiles(orientation, style : int) {
        b.orientation = orientation
        d.style = uint8(style)
        self.place_look(style)
    }

    function update_map_orientation(orientation : int) {
        self.place_look(int(d.style))
    }

    function update_day() {
        b.base_update_day()
        if (int(d.service) > 0) {
            d.service = uint8(int(d.service) - 1)
        }
    }

    function statue_config(var p : building_static_params) {
        p {
            city_sound = "statue"
            info_sound = "Wavs/STATUE1.WAV"

            meta { text_id = 80; help_link = "message_building_garden_plaze_statue" }
            flags {
                is_statue = true
                is_beautification = true
                allow_rotate = true
                auto_cycle_variant = true
                no_road_access = true
            }
        }
    }

    function og_variants() : bool {
        return !game_feature.gameplay_change_statue_variants
    }

    function next_og_look(var p : PlannerPreview) {
        let looks = settings.og_looks
        let step = (p.global_rotation * looks + p.building_variant % looks + 1) % (looks * 4)
        p.custom_variant = step % looks
        p.global_rotation = step / looks
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let image = self.look_image(p.relative_orientation, p.building_variant)
        p.set_tiles(image_exists(image) ? image : 0, building_params(p.building_type).building_size)
    }

    function setup_building_variant(var p : PlannerPreview) {
        p.custom_variant = self.og_variants() ? p.building_variant % settings.og_looks : crt_random(self.looks_count())
    }

    function next_building_variant(var p : PlannerPreview) {
        if (self.og_variants()) {
            self.next_og_look(p)
            return
        }
        let count = self.looks_count()
        if (p.current_variant < 0) {
            p.custom_variant = 0
        } else {
            p.custom_variant = count == 0 ? p.current_variant : (p.current_variant + 1) % count
        }
    }

    function update_relative_orientation(var p : PlannerPreview) {
        p.relative_orientation = (p.global_rotation + 1) % 4
    }

    function update_building_variant(var p : PlannerPreview) {
        p.building_variant = p.custom_variant
    }

    function ghost_allow_tile(var p : PlannerPreview) {
        p.allow = p.allow && (p.tile.terrain() & TERRAIN_FLOODPLAIN) == 0
        if (p.allow && !editor_is_active()) {
            let size = map_size()
            let margin = settings.edge_margin
            p.allow = p.tile.x >= margin && p.tile.y >= margin && p.tile.x < size.x - margin && p.tile.y < size.y - margin
        }
    }
}
