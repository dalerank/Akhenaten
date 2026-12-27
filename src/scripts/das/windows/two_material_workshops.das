module two_material_workshops

require workshop_window

struct TwoMaterialWorkshopWindow : WorkshopWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)

            OuterPanel background { size = (29, 18) }

            Text warning_text {
                pos = (32, 110)
                size = (px(27), 60)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            InnerPanel workers_panel {
                pos = (16, 150)
                size = (27, 4)
            }

            Image workers_img {
                pos = (40, 162)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (60, 172)
                font = Font.normal_black_on_dark
            }

            ResourceIcon resource_icon_b {
                pos = (32, 80)
                prop = "$\{building.second_material\}"
            }

            Text resource_stored_b {
                pos = (60, 84)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function show_materials(b : Building; first, second : int) {
        w.ready_prod.text = industry_progress(b)
        w.resource_stored.text = "{loc(b.meta_text_id, 13)} {stored_amount(first)}"
        w.resource_stored_b.text = "{loc(b.meta_text_id, 14)} {stored_amount(second)}"
    }
}

[window(kind=building_info_window)]
struct BrickworksInfoWindow : TwoMaterialWorkshopWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.bricks_workshop)
    }

    function lacks_material(b : Building) : bool {
        return b.stored_resource(Resource.clay) < 100 || b.stored_resource(Resource.straw) < 100
    }

    function init(bid : int) {
        super.init(bid)
        let b & = get_building(bid)
        self.show_materials(b, b.stored_resource(Resource.clay), b.stored_resource(Resource.straw))
    }
}

[window(kind=building_info_window)]
struct InfoWindowLampWorkshop : TwoMaterialWorkshopWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.lamp_workshop)
    }

    function status(b : Building) : string {
        let group = b.meta_text_id
        let pct = b.worker_percentage
        return (
            !b.has_road_access ? loc("#building_no_road_access")
            : self.is_mothballed(b) ? loc(group, 4)
            : b.num_workers <= 0 ? loc(group, 5)
            : b.stored_resource(Resource.oil) < 1 ? loc(group, 11)
            : b.stored_resource(Resource.pottery) < 1 ? loc(group, 12)
            : loc(group, pct >= 100 ? 6 : pct >= 75 ? 7 : pct >= 50 ? 8 : pct >= 25 ? 9 : 10)
        )
    }

    function init(bid : int) {
        super.init(bid)
        let b & = get_building(bid)
        self.show_materials(b, b.stored_resource(Resource.oil), b.stored_resource(Resource.pottery))
    }
}

[window(kind=building_info_window)]
struct ArtisansGuildInfoWindow : WorkshopWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.artisans_guild)

            Text resource_stored {
                pos = (60, 60)
                size = (170, 20)
                font = Font.normal_black_on_light
            }

            ResourceIcon resource_icon_b {
                pos = (230, 56)
                prop = "$\{building.second_material\}"
            }

            Text resource_stored_b {
                pos = (260, 60)
                size = (190, 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function status(b : Building) : string {
        let pct = b.worker_percentage
        return (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers < 1 ? loc(312, 2)
            : b.stored_resource(Resource.paint) < 1 ? loc(312, 8)
            : b.stored_resource(Resource.clay) < 1 ? loc(312, 9)
            : loc(312, pct >= 100 ? 3 : pct >= 75 ? 4 : pct >= 50 ? 5 : pct >= 25 ? 6 : 7)
        )
    }

    function init(bid : int) {
        super.init(bid)
        let b & = get_building(bid)
        w.resource_stored.text = "{loc(312, 10)} {stored_amount(b.stored_resource(Resource.paint))}"
        w.resource_stored_b.text = "{loc(312, 11)} {stored_amount(b.stored_resource(Resource.clay))}"
    }
}
