module overlay_base

require game/anim public

struct OverlayBase {
    o : OverlayView?
}

function columns(var p : city_overlay_params; column : ColumnType) {
    p.column_type = column
    p.column_anim.fill(Anim(pack = Pack.general, id = 103))
}

function show_walkers(var p : city_overlay_params; types : FigureType[]) {
    for (figure_type in types) {
        p.walkers.push(figure_type)
    }
}

function show_buildings(var p : city_overlay_params; types : BuildingType[]) {
    for (building_type in types) {
        p.buildings.push(building_type)
    }
}

function is_one_of(b : Building?; types : BuildingType[]) : bool {
    for (building_type in types) {
        if (b.building_type == building_type) {
            return true
        }
    }
    return false
}

function is_sick(b : Building?) : bool {
    return b.has_plague || b.disease_days > 0
}
