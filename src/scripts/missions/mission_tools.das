module mission_tools public

require mission_base public
require game/script_events public

function built(building : BuildingType) : bool {
    return city_count_total_buildings(int(building)) > 0
}

function use_building(building : BuildingType; on : bool) {
    emit(event_use_building(kind = building, en = on))
}

function set_advisor(advisor : Advisor; on : bool) {
    city_set_advisor_available(int(advisor), on ? 1 : 0)
}

// An event that fires creates the chained rows it leads to, each once and in the order of the rows, then links them. If
// its tag moves with the year, their tags move with it.
struct ChainMission : MissionBase {
    function link(row : mission_event_t; tag : int) {
        let shift = tag - row.tag
        var led_to : array<bool>
        led_to.resize(plan.first_grouped())
        self.follow(row, led_to)
        for (i in 0..length(led_to)) {
            if (led_to[i]) {
                plan.chained[i].create(plan.chained[i].tag + shift, true)
            }
        }
        for (i in 0..length(led_to)) {
            if (led_to[i]) {
                self.set_links(plan.chained[i], shift)
            }
        }
        self.set_links(row, shift)
    }

    function follow(row : mission_event_t; var led_to : array<bool>) {
        for (tag in fixed_array(row.ok, row.refused, row.late, row.defeat)) {
            for (next in 0..length(led_to)) {
                if (tag != 0 && plan.chained[next].tag == tag && !led_to[next]) {
                    led_to[next] = true
                    self.follow(plan.chained[next], led_to)
                }
            }
        }
    }

    function set_links(row : mission_event_t; shift : int) {
        let tag = row.tag + shift
        if (row.ok != 0) {
            city_request_set_completed_action(tag, self.moved(row.ok, shift))
        }
        if (row.refused != 0) {
            city_request_set_refusal_action(tag, self.moved(row.refused, shift))
        }
        if (row.late != 0) {
            city_request_set_too_late_action(tag, self.moved(row.late, shift))
        }
        if (row.defeat != 0) {
            city_request_set_defeat_action(tag, self.moved(row.defeat, shift))
        }
    }

    function moved(tag, shift : int) : int {
        return self.loose_row(tag) < 0 ? tag : tag + shift
    }

    function loose_row(tag : int) : int {
        for (i in 0..plan.first_grouped()) {
            if (plan.chained[i].tag == tag) {
                return i
            }
        }
        return -1
    }
}
