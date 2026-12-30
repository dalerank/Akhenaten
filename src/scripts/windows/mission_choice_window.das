module mission_choice_window

require window_base
require game/city/mission_flow

let MAX_BRANCHES = 4

[window(kind=window)]
struct MissionChoiceWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-1024) / 2, sh(-768) / 2)

            Image background {
                pack = Pack.unloaded
                id = 12
            }

            Image map {}

            Text title {
                pos = (204, 548)
                font = Font.large_black_on_light
            }

            Text prompt {
                pos = (214, 580)
                size = (px(32), 20)
                wrap = px(32)
                text = "#ui_mission_choice_prompt"
            }

            for (i in 0..MAX_BRANCHES) {
                ImageButton "point{i}" {
                    param1 = i
                    enabled = false
                    onclick_event = "choose"
                }
            }
        }
    }

    function init() {
        let card & = unsafe(mission_card(mission_fork_host()))
        w.background.image = card.choice_background
        w.map.image = card.choice_image
        w.map.pos = card.choice_image_pos
        w.title.text = loc(card.choice_title.x, card.choice_title.y)
        for (i in 0..MAX_BRANCHES) {
            w.element("point{i}").enabled = false
        }
        for (index, i in fork_branches(mission_fork_host()), 0..MAX_BRANCHES) {
            let branch & = unsafe(card.branch(index))
            var point & = unsafe(w.element("point{i}"))
            point.enabled = true
            point.image = branch.image
            point.pos = branch.pos
            point.tooltip = loc(branch.tooltip.x, branch.tooltip.y)
        }
    }

    function on_choose(param1 : int) {
        let host = mission_fork_host()
        game_load_mission(mission_card(host).branch(fork_branches(host)[param1]).id, 1)
    }
}
