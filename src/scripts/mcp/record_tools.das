module record_tools

require daslib/enum_trait
require daslib/json_boost
require daslib/strings_boost
require engine_natives
require mcp_natives
require game/windows/house_needs
require tool_table public

let ROWS_LIMIT = 50
let MOST_ROWS = 500
let MOST_AREA_SIDE = 100
let OUTSIDE = "-"
let STATE_PREFIX = "BUILDING_STATE_"

enum TerrainBit : uint {
    tree = 0x1
    rock = 0x2
    water = 0x4
    building = 0x8
    shrub = 0x10
    garden = 0x20
    road = 0x40
    groundwater = 0x80
    canal = 0x100
    elevation = 0x200
    access_ramp = 0x400
    meadow = 0x800
    rubble = 0x1000
    fountain_range = 0x2000
    wall = 0x4000
    gatehouse = 0x8000
    floodplain = 0x10000
    ferry_route = 0x20000
    marshland = 0x40000
    dike = 0x80000
    ore = 0x100000
    irrigation_range = 0x1000000
    dune = 0x2000000
    deep_water = 0x4000000
    submerged_road = 0x8000000
    cliffs = 0x20000000
    shore = 0x80000000
}

struct BuildingRow {
    id : int
    kind : string
    state : string
    tile : int2
    size : int
    workers : int
    people : int
    road_access : bool
}

struct FigureRow {
    id : int
    kind : string
    tile : int2
    action : int
    home : int
    destination : int
    goods : string
    amount : int
}

struct HouseReport {
    people : int
    room_left : int
    happiness : int
    needs : string
}

struct Place {
    center : int2
    radius : int

    function const has(tile : int2) : bool {
        let away = abs(tile - center)
        return radius < 0 || max(away.x, away.y) <= radius
    }
}

function place_of(args : Arguments) : Place {
    return args.has("x") && args.has("y") ? Place(center = args.tile(), radius = args.integer("radius", 0)) : Place(radius = -1)
}

function as_resource(value : int) : Resource {
    return unsafe(reinterpret<Resource>(value))
}

function has_part(name, part : string) : bool {
    return empty(part) || find(to_lower(name), to_lower(part)) >= 0
}

function at(tile : Tile) : int2 {
    return int2(tile.x, tile.y)
}

function state_of(b : BuildingFields) : string {
    return to_lower(replace(b.state_name, STATE_PREFIX, ""))
}

function fields_without(text : string; dropped : auto(T)[]) : string {
    var problem : string
    var fields = read_json(text, problem)
    for (name in dropped) {
        erase(fields.value as _object, name)
    }
    return write_json_compact(fields)
}

function found_rows(rows; total, offset : int) : ToolReply {
    let list = sprint_json(rows, false)
    return done("\{\"total\":{total},\"offset\":{offset},\"rows\":{list}}")
}

function buildings_find(args : Arguments) : ToolReply {
    let place = place_of(args)
    let part = args.text("kind")
    let offset = args.integer("offset")
    let limit = args.integer("limit", ROWS_LIMIT)
    var rows : array<BuildingRow>
    var total = 0
    for (id in range(1, MAX_BUILDINGS)) {
        if (!building_is_valid(id)) {
            continue
        }
        let b & = unsafe(building_fields(id))
        let kind = "{b.kind}"
        let tile = at(b.tile)
        if (!has_part(kind, part) || !place.has(tile)) {
            continue
        }
        if (total >= offset && length(rows) < limit) {
            rows.push(BuildingRow(id = id, kind = kind, state = state_of(b), tile = tile, size = int(b.size),
                workers = int(b.num_workers), people = get_building(id).house_population,
                road_access = b.road_access.x >= 0 || int(b.road_network_id) > 0))
        }
        total++
    }
    return found_rows(rows, total, offset)
}

function figures_find(args : Arguments) : ToolReply {
    let place = place_of(args)
    let part = args.text("kind")
    let offset = args.integer("offset")
    let limit = args.integer("limit", ROWS_LIMIT)
    let building = args.integer("building")
    var rows : array<FigureRow>
    var total = 0
    for (id in range(1, MAX_FIGURES)) {
        if (!figure_is_valid(id)) {
            continue
        }
        let f & = unsafe(figure_fields(id))
        let kind = "{f.kind}"
        let tile = at(f.tile)
        let home = int(f.home_building_id)
        let destination = int(f.destination_building_id)
        let is_near = place.has(tile) && (building == 0 || home == building || destination == building)
        if (!is_near || !has_part(kind, part)) {
            continue
        }
        if (total >= offset && length(rows) < limit) {
            rows.push(FigureRow(id = id, kind = kind, tile = tile, action = int(f.action_state), home = home,
                destination = destination, goods = "{as_resource(int(f.resource_id))}",
                amount = int(f.resource_amount_full)))
        }
        total++
    }
    return found_rows(rows, total, offset)
}

function terrain_list(terrain : int) : string {
    var names : array<string>
    for (bit in type<TerrainBit>) {
        if ((uint(terrain) & uint(bit)) != 0u) {
            names.push("{bit}")
        }
    }
    return quoted(join(names, ","))
}

function terrain_legend(terrain : int) : string {
    var names : array<string>
    for (bit in type<TerrainBit>) {
        if ((uint(terrain) & uint(bit)) != 0u) {
            names.push("{int64(uint(bit))} {bit}")
        }
    }
    return join(names, ", ")
}

function stored_goods(b : Building) : array<string> {
    var goods : array<string>
    for (kind in type<Resource>) {
        let amount = kind == Resource.none ? 0 : b.stored_resource(kind) + bazaar_stock(b, kind)
        if (amount > 0) {
            goods.push("\"{kind}\":{amount}")
        }
    }
    return <- goods
}

function house_report(b : Building) : HouseReport {
    return HouseReport(people = b.house_population, room_left = b.house_room, happiness = int(b.house.happiness),
        needs = b.house_population > 0 ? without_marks(loc(evolve_reason(b))) : "")
}

function building_get(args : Arguments) : ToolReply {
    let id = args.integer("id")
    if (id >= MAX_BUILDINGS || !building_is_valid(id)) {
        return refuse("there is no building {id}")
    }
    let b & = unsafe(building_fields(id))
    let fields = fields_without(sprint_json(b, false), fixed_array("anim", "tile", "road_access", "state_name"))
    var parts <- ["\"kind_name\":\"{b.kind}\"", "\"state_name\":\"{state_of(b)}\"",
        "\"name\":{quoted(building_display_name(id))}", "\"tile\":{sprint_json(at(b.tile), false)}",
        "\"road_access\":{sprint_json(at(b.road_access), false)}", "\"fields\":{fields}"]
    let building & = unsafe(get_building(id))
    let industry = industry_fields(building)
    if (industry != null) {
        parts.push("\"industry\":{sprint_json(*industry, false)}")
    }
    parts.push("\"stored\":\{{join(stored_goods(building), ",")}}")
    if (building.house != null) {
        parts.push("\"house\":{sprint_json(house_report(building), false)}")
    }
    return done("\{{join(parts, ",")}}")
}

function figure_get(args : Arguments) : ToolReply {
    let id = args.integer("id")
    if (id >= MAX_FIGURES || !figure_is_valid(id)) {
        return refuse("there is no figure {id}")
    }
    let f & = unsafe(figure_fields(id))
    let fields = fields_without(sprint_json(f, false), fixed_array("animctx", "tile", "previous_tile", "source_tile",
        "destination_tile", "runtime_byte"))
    let parts <- ["\"kind_name\":\"{f.kind}\"", "\"name\":{quoted(f.name_text)}",
        "\"goods\":\"{as_resource(int(f.resource_id))}\"", "\"terrain\":{terrain_list(int(f.terrain_type))}",
        "\"tile\":{sprint_json(at(f.tile), false)}", "\"source_tile\":{sprint_json(at(f.source_tile), false)}",
        "\"destination_tile\":{sprint_json(at(f.destination_tile), false)}", "\"fields\":{fields}"]
    return done("\{{join(parts, ",")}}")
}

function tile_get(args : Arguments) : ToolReply {
    let place = args.tile()
    let tile = Tile(place.x, place.y)
    if (!on_map(tile)) {
        return refuse("the tile {place.x}, {place.y} is outside the map")
    }
    var layers : array<string>
    for (layer in type<GridId>) {
        layers.push("\"{layer}\":{grid_value(tile, layer)}")
    }
    let id = grid_value(tile, GridId.building)
    let building = id > 0 && building_is_valid(id) ? "\"{building_fields(id).kind}\"" : "null"
    let terrain = terrain_list(int(tile.terrain()))
    return done("\{\"building_kind\":{building},\"terrain_names\":{terrain},\"layers\":\{{join(layers, ",")}}}")
}

function layer_of(name : string; var found : GridId&) : bool {
    for (layer in type<GridId>) {
        if ("{layer}" == name) {
            found = layer
            return true
        }
    }
    return false
}

function layer_names() : string {
    var names : array<string>
    for (layer in type<GridId>) {
        names.push("{layer}")
    }
    return join(names, ", ")
}

function map_area(args : Arguments) : ToolReply {
    var layer = GridId.terrain
    if (!layer_of(args.text("layer"), layer)) {
        return refuse("there is no such layer, the layers are: {layer_names()}")
    }
    let corner = max(args.tile(), int2(0))
    let end = min(corner + int2(args.integer("width"), args.integer("height")), map_size())
    var rows : array<string>
    var seen = 0
    for (y in range(corner.y, end.y)) {
        var row : array<string>
        for (x in range(corner.x, end.x)) {
            let tile = Tile(x, y)
            let value = on_map(tile) ? grid_value(tile, layer) : 0
            seen |= value
            row.push(on_map(tile) ? "{layer == GridId.terrain ? int64(uint(value)) : int64(value)}" : OUTSIDE)
        }
        rows.push(join(row, " "))
    }
    let legend = layer == GridId.terrain ? "\nsums of: {terrain_legend(seen)}" : ""
    return done("layer {layer}, x {corner.x}..{end.x - 1}, one row for each y from {corner.y}\n{join(rows, "\n")}{legend}")
}

function add_record_tools(var tools : ToolTable) {
    tools {
        Tool buildings_find {
            about = "Finds buildings, houses too (house_...). Without arguments it lists all of them, 50 at a time."
            city = true
            run = @@buildings_find
            Argument kind { about = "a part of the name of the kind: storage_yard, house, temple" }
            Argument x { kind = ArgumentKind.integer; about = "x of the middle of the place to search, together with y" }
            Argument y { kind = ArgumentKind.integer; about = "y of the middle of the place to search" }
            Argument radius { kind = ArgumentKind.integer; about = "how many tiles around x, y"; least = 0; most = 500 }
            Argument offset { kind = ArgumentKind.integer; about = "how many rows to skip"; least = 0 }
            Argument limit { kind = ArgumentKind.integer; about = "how many rows to return"; least = 1; most = MOST_ROWS }
        }

        Tool building_get {
            about = "Everything the game keeps about one building: fields, goods in store, industry; for a house its people (room_left below 0: so many too many) and what it lacks to become better or not to become worse."
            city = true
            run = @@building_get
            Argument id { kind = ArgumentKind.integer; about = "the id of the building"; required = true; least = 1 }
        }

        Tool figures_find {
            about = "Finds figures: people, carts, animals, ships, soldiers."
            city = true
            run = @@figures_find
            Argument kind { about = "a part of the name of the kind: immigrant, cart_pusher, hunter" }
            Argument building { kind = ArgumentKind.integer; about = "only figures with this home or destination building"; least = 1 }
            Argument x { kind = ArgumentKind.integer; about = "x of the middle of the place to search, together with y" }
            Argument y { kind = ArgumentKind.integer; about = "y of the middle of the place to search" }
            Argument radius { kind = ArgumentKind.integer; about = "how many tiles around x, y"; least = 0; most = 500 }
            Argument offset { kind = ArgumentKind.integer; about = "how many rows to skip"; least = 0 }
            Argument limit { kind = ArgumentKind.integer; about = "how many rows to return"; least = 1; most = MOST_ROWS }
        }

        Tool figure_get {
            about = "Everything the game keeps about one figure."
            city = true
            run = @@figure_get
            Argument id { kind = ArgumentKind.integer; about = "the id of the figure"; required = true; least = 1 }
        }

        Tool tile_get {
            about = "What is on a tile: the terrain and the value of every map layer (building and figure are ids)."
            city = true
            run = @@tile_get
            Argument x { kind = ArgumentKind.integer; about = "x of the tile"; required = true }
            Argument y { kind = ArgumentKind.integer; about = "y of the tile"; required = true }
        }

        Tool map_area {
            about = "The values of one map layer in a rectangle: terrain, building, road_network, desirability, elevation and others. The map is a diamond in the square of map_size, - is a tile outside it. A wrong name returns the list of layers."
            city = true
            run = @@map_area
            Argument layer { about = "the name of the layer"; required = true }
            Argument x { kind = ArgumentKind.integer; about = "x of the first tile"; required = true }
            Argument y { kind = ArgumentKind.integer; about = "y of the first tile"; required = true }
            Argument width { kind = ArgumentKind.integer; about = "tiles along x"; required = true; least = 1; most = MOST_AREA_SIDE }
            Argument height { kind = ArgumentKind.integer; about = "tiles along y"; required = true; least = 1; most = MOST_AREA_SIDE }
        }
    }
}
