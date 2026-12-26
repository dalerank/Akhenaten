module workshop_window

require building_info_window public

struct WorkshopWindow : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.add("background", OuterPanel(size = int2(29, 16)))
        p.add("title", Text(pos = int2(0, 12), size = int2(px(29), 20), text = "$\{building.name\}",
            font = Font.large_black_on_light, align = "center"))
        p.add("produce_icon", ResourceIcon(pos = int2(10, 10), prop = "$\{building.output_resource\}"))
        p.add("ready_prod", Text(pos = int2(32, 40), size = int2(px(27), 20), font = Font.normal_black_on_light))
        p.add("resource_icon", ResourceIcon(pos = int2(32, 56), prop = "$\{building.first_material\}"))
        p.add("resource_stored", Text(pos = int2(60, 60), size = int2(px(27), 20),
            font = Font.normal_black_on_light))
        p.add("warning_text", Text(pos = int2(32, 86), size = int2(px(27), 60), wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("workers_panel", InnerPanel(pos = int2(16, 136), size = int2(27, 4)))
        p.add("workers_img", Image(pos = int2(40, 148), pack = Pack.general, id = 134, offset = 14))
        p.add("workers_text", Text(pos = int2(60, 158), font = Font.normal_black_on_dark))
        p.add("button_help", HelpButton())
        for (slot, left in 0..3, fixed_array(40, 65, 96)) {
            p.add("advisor_btn_{slot}", ImageButton(margin = Margin(left = left, bottom = -40), size = int2(28, 28),
                enabled = false))
        }
        p.add("industry_button", Button(margin = Margin(right = -120, bottom = -40), size = int2(23, 23), text = "i"))
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
        p.add("button_close", CloseButton())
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
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.brewery_workshop)
        p.add_related(BuildingType.pottery_workshop)
        p.add_related(BuildingType.weaver_workshop)
        p.add_related(BuildingType.papyrus_workshop)
        p.add_related(BuildingType.chariots_workshop)
        p.add_related(BuildingType.cattle_ranch)
        p.add_related(BuildingType.paint_workshop)
        p.add_related(BuildingType.weaponsmith)
        p.add_related(BuildingType.jewels_workshop)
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
