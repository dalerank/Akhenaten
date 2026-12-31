module fort_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowFort : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.fort_infantry)
            ui.add_related(BuildingType.fort_archers)
            ui.add_related(BuildingType.fort_charioteers)
            ui.add_related(BuildingType.fort_ground)

            OuterPanel background { size = (34, 18) }

            Text title {
                pos = (0, 16)
                size = (px(31), 20)
                font = Font.large_black_on_light
                align = "center"
            }

            Image batalion_icon {
                pos = (30, 30)
                pack = Pack.general
                id = 127
            }

            Image flag_img {
                pos = (30, 50)
                pack = Pack.general
                id = 126
            }

            Image morale_img {
                pos = (30, 70)
                pack = Pack.general
                id = 54
            }

            self.add_row(ui, "soldiers_lb", "soldiers_num", 23, 60)
            self.add_row(ui, "health_lb", "health_num", 24, 80)
            ui.add("training_lb", self.caption(25, 100))

            Image experience_img {
                pos = (265, 96)
                path = "pharaoh_general/paneling_00537"
            }

            Text training_num {
                pos = (300, 100)
                font = Font.normal_black_on_light
            }

            self.add_row(ui, "morale_lb", "morale_num", 36, 120)

            Text describe {
                pos = (32, 160)
                font = Font.normal_black_on_light
                multiline = true
                wrap = px(28)
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function caption(text_id, y : int) : Text {
        return Text(pos = int2(100, y), text = "$\{138.{text_id}\}", font = Font.normal_black_on_light)
    }

    function add_row(var ui : WindowParams; caption_id, value_id : string; text_id, y : int) {
        ui {
            ui.add(caption_id, self.caption(text_id, y))

            Text "{value_id}" {
                pos = (290, y)
                font = Font.normal_black_on_light
            }
        }
    }

    function init(bid : int) {
        let company = get_building(bid).formation
        for (id in fixed_array("batalion_icon", "flag_img", "morale_img", "experience_img")) {
            w.element(id).enabled = company != null
        }
        if (company == null) {
            w.title.text = loc(89, 0)
            w.describe.text = loc(89, 2)
            for (id in fixed_array("soldiers_num", "health_num", "training_num", "morale_num")) {
                w.element(id).text = ""
            }
            return
        }
        let archers = company.figure_type == FigureType.archer
        let charioteers = company.figure_type == FigureType.fcharioteer
        let infantry = company.figure_type == FigureType.infantry
        let kind = infantry ? 74 : archers ? 75 : charioteers ? 76 : 73
        let morale = int(company.morale) / 5
        let banner = int(company.batalion_id) - 1
        w.title.text = "{loc(138, banner)} {loc(138, kind)}"
        var y = 16
        y += self.place_standard("batalion_icon", image_id(Pack.general, 127, banner), y)
        y += self.place_standard("flag_img", image_id(Pack.general, 126, archers ? 10 : charioteers ? 20 : 0), y)
        self.place_standard("morale_img", image_id(Pack.general, 54, 20 - morale), y)

        w.soldiers_num.text = "{int(company.num_figures)}"
        w.health_num.text = loc(138, health_text(calc_percentage(int(company.total_damage),
            int(company.max_total_damage))))
        let experience = clamp((int(company.experience) + 10) / 20, 0, 5)
        w.experience_img.image = image_id("pharaoh_general/paneling_00537") + experience
        w.training_num.text = loc(138, 60 + experience)

        let cursed = int(company.cursed_by_seth) != 0
        w.morale_lb.text = loc(138, cursed ? 59 : 36)
        w.morale_num.text = cursed ? "" : loc(138, 37 + morale)
        w.describe.text = (
            cursed ? loc(89, 1)
            : int(company.num_figures) > 0 ? loc(89, 2)
            : loc(138, city_count_active_buildings(int(BuildingType.recruiter)) > 0 ? 10 : 11)
        )
    }

    function place_standard(id : string; image, y : int) : int {
        let size = image_size(image)
        w.element(id).image = image
        w.element(id).pos = int2(16 + (40 - size.x) / 2, y)
        return size.y
    }
}

function health_text(damage_pct : int) : int {
    return (
        damage_pct <= 0 ? 26
        : damage_pct <= 20 ? 27
        : damage_pct <= 40 ? 28
        : damage_pct <= 55 ? 29
        : damage_pct <= 70 ? 30
        : damage_pct <= 90 ? 31
        : 32
    )
}
