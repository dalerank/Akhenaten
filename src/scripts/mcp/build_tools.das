module build_tools

require daslib/enum_trait
require daslib/strings_boost
require engine_natives
require game/city/build_menu
require mcp_natives
require tool_table public

struct KindRow {
    kind : string
    size : int
    price : int
}

struct Built {
    spent : int
    treasury : int
    buildings_added : int
    last_building : int
}

function build_kinds(args : Arguments) : ToolReply {
    let part = to_lower(args.text("kind"))
    var rows : array<KindRow>
    for (kind in type<BuildingType>) {
        let name = "{kind}"
        let is_kind = !is_build_menu(kind) && scenario_building_allowed(int(kind))
        if (is_kind && (empty(part) || find(name, part) >= 0)) {
            let params & = unsafe(building_params(kind))
            rows.push(KindRow(kind = name, size = int(params.building_size), price = int(params.price)))
        }
    }
    return answer(rows)
}

function kind_of(name : string) : BuildingType {
    for (kind in type<BuildingType>) {
        if ("{kind}" == name) {
            return kind
        }
    }
    return BuildingType.none
}

function build_at(args : Arguments) : ToolReply {
    let kind = kind_of(args.text("kind"))
    if (kind == BuildingType.none) {
        return refuse("there is no building kind {args.text("kind")}, build_kinds lists them")
    }
    let start = args.tile()
    let end = int2(args.integer("x2", start.x), args.integer("y2", start.y))
    for (corner in fixed_array(start, end)) {
        if (!on_map(Tile(corner.x, corner.y))) {
            return refuse("the tile {corner.x}, {corner.y} is outside the map")
        }
    }
    let money = city_finance_treasury()
    let count = city_count_total_buildings(int(kind))
    let problem = build(kind, start, end)
    if (!empty(problem)) {
        return refuse(starts_with(problem, "#") ? loc(problem) : problem)
    }
    return answer(Built(spent = money - city_finance_treasury(), treasury = city_finance_treasury(),
        buildings_added = city_count_total_buildings(int(kind)) - count,
        last_building = city_planner_last_created_building_id()))
}

function add_build_tools(var tools : ToolTable) {
    tools {
        Tool build_kinds {
            about = "What may be built in this mission now: the name of the kind, the size in tiles and the price."
            city = true
            run = @@build_kinds
            Argument kind { about = "a part of the name, to shorten the list" }
        }

        Tool build {
            about = "Builds what the player could build, by the same rules and for the same money: a building with its first corner at x, y, or a line or a rectangle from x, y to x2, y2 (road, house plots, gardens, walls). house_crude_hut is a house plot, clear_land removes what stands there (the game asks the player before a fort or a bridge goes). Check the result with tile_get or buildings_find."
            city = true
            changes = true
            run = @@build_at
            Argument kind { about = "a name from build_kinds"; required = true }
            Argument x { kind = ArgumentKind.integer; about = "x of the first tile"; required = true }
            Argument y { kind = ArgumentKind.integer; about = "y of the first tile"; required = true }
            Argument x2 { kind = ArgumentKind.integer; about = "x of the last tile, x when it is not given" }
            Argument y2 { kind = ArgumentKind.integer; about = "y of the last tile, y when it is not given" }
        }
    }
}
