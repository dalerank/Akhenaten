module workshop_window

require building_info_window public

struct WorkshopWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            OuterPanel background { size = (29, 16) }

            Text title {
                pos = (0, 12)
                size = (px(29), 20)
                text = "$\{building.name\}"
                font = Font.large_black_on_light
                align = "center"
            }

            ResourceIcon produce_icon {
                pos = (10, 10)
                prop = "$\{building.output_resource\}"
            }

            Text ready_prod {
                pos = (32, 40)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }

            ResourceIcon resource_icon {
                pos = (32, 56)
                prop = "$\{building.first_material\}"
            }

            Text resource_stored {
                pos = (60, 60)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }

            Text warning_text {
                pos = (32, 86)
                size = (px(27), 60)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            InnerPanel workers_panel {
                pos = (16, 136)
                size = (27, 4)
            }

            Image workers_img {
                pos = (40, 148)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (60, 158)
                font = Font.normal_black_on_dark
            }

            HelpButton button_help {}

            for (slot, left in 0..3, fixed_array(40, 65, 96)) {
                ImageButton "advisor_btn_{slot}" {
                    margin = Margin(left = left, bottom = -40)
                    size = (28, 28)
                    enabled = false
                }
            }

            Button industry_button {
                margin = Margin(right = -120, bottom = -40)
                size = (23, 23)
                text = "i"
            }

            Button mothball {
                margin = Margin(right = -90, bottom = -40)
                size = (23, 23)
                textfn = "mothball_text"
            }

            CloseButton button_close {}
        }
    }

    function status(b : Building) : string {
        return (
            !b.has_road_access ? loc("#building_no_road_access")
            : self.is_mothballed(b) ? loc(b.meta_text_id, 4)
            : b.num_workers <= 0 ? loc(b.meta_text_id, 5)
            : self.lacks_material(b) ? loc(b.meta_text_id, 11)
            : self.lacks_water(b) ? loc("#brewery_needs_water")
            : loc(b.meta_text_id, by_share(b.worker_percentage, fixed_array(10, 9, 8, 7, 6)))
        )
    }

    function is_mothballed(b : Building) : bool {
        return resource_is_mothballed(b.output_resource)
    }

    function lacks_material(b : Building) : bool {
        return false
    }

    function lacks_water(b : Building) : bool {
        return false
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.mothball.enabled = game_feature("gameui_building_mothball_button") && int(b.max_workers) > 0
        w.mothball.tooltip = loc(54, b.state == BuildingState.valid ? 16 : 17)
        for (slot in 0..3) {
            let advisor = b.info_advisor(slot)
            let button = "advisor_btn_{slot}"
            let show = advisor_available(advisor)
            w.element(button).enabled = show
            if (show) {
                w.element(button).image = advisor_portrait(advisor)
            }
        }
        w.warning_text.text = self.status(b)
        let employee = loc(8, b.num_workers == 1 ? 12 : 13)
        w.workers_text.text = "{b.num_workers} {employee} ({int(b.max_workers)} {loc(69, 0)}"
    }

    function show_info_advisor(slot : int) {
        show_advisor(object_info().building.info_advisor(slot))
    }

    function on_advisor_btn_0() {
        self.show_info_advisor(0)
    }

    function on_advisor_btn_1() {
        self.show_info_advisor(1)
    }

    function on_advisor_btn_2() {
        self.show_info_advisor(2)
    }

    function on_industry_button() {
        open_window("trade_resource_settings_window", int(object_info().building.output_resource))
    }
}

[window(kind=building_info_window)]
struct WorkshopInfoWindow : WorkshopWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.brewery_workshop)
        ui.add_related(BuildingType.pottery_workshop)
        ui.add_related(BuildingType.weaver_workshop)
        ui.add_related(BuildingType.papyrus_workshop)
        ui.add_related(BuildingType.chariots_workshop)
        ui.add_related(BuildingType.cattle_ranch)
        ui.add_related(BuildingType.paint_workshop)
        ui.add_related(BuildingType.weaponsmith)
        ui.add_related(BuildingType.jewels_workshop)
    }

    function lacks_material(b : Building) : bool {
        return building_first_material_stored(int(b.id)) < 100
    }

    function lacks_water(b : Building) : bool {
        return (b.building_type == BuildingType.brewery_workshop && game_feature("gameplay_brewery_requires_water")
            && b.stored_resource(Resource.water) < 50)
    }

    function init(bid : int) {
        super.init(bid)
        let b & = get_building(bid)
        w.ready_prod.text = industry_progress(b)
        w.resource_stored.text = "{loc(b.meta_text_id, 12)} {stored_amount(building_first_material_stored(bid))}"
    }
}

function stored_amount(amount : int) : string {
    return "{amount} {loc(8, amount == 1 ? 10 : 11)}"
}

function industry_progress(b : Building; percent : string = "%") : string {
    return "{loc(b.meta_text_id, 2)} {building_industry_progress_pct(int(b.id))}{percent} {loc(b.meta_text_id, 3)}"
}
