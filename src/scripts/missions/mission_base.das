module mission_base public

require engine_natives public

let NO_LIMIT = -1
let CARD_POS = int2(192, 144)

enum RequestOutcome {
    ok
    late
    refused
    defeat
}

struct ChainedRaid {
    index : int
    delay : int
    cause : int
}

struct MissionBase {
    plan : mission_timeline_t?

    function config(var m : mission_config_t) {
    }

    function empire(var m : mission_config_t) {
    }

    function timeline(var t : mission_timeline_t) {
    }

    function on_start() {
    }

    function on_month(year, month : int) {
    }

    function on_due(tag : int) {
    }

    function on_raid(id, seq : int) {
    }

    function on_request_cleared(tag : int; outcome : RequestOutcome) {
    }

    function update_victory() {
    }

    function goal_tooltip() : string {
        return ""
    }

    function load(var m : mission_config_t; var t : mission_timeline_t) {
        self.config(m)
        self.empire(m)
        self.timeline(t)
        if (length(m.choice) > 0) {
            m.choice_background.set(Pack.unloaded, 12, 0)
            m.choice_image.set(Pack.unloaded, 13, 0)
            m.choice_image_pos = CARD_POS
            for (i in 0..length(m.choice)) {
                m.choice[i].image.set(Pack.unloaded, 20, 0)
            }
        }
    }

    function on_event_mission_start() {
        plan.request_image_packs()
        plan.apply_settings()
        plan.show_start_message()
        if (plan.empire_map >= 0) {
            empire_set_id(plan.empire_map)
            empire_set_expanded(false)
        }
        if (plan.empire_access != EmpireAccess.unchanged) {
            city_set_empire_available(plan.empire_access == EmpireAccess.open ? 1 : -1)
        }
        if (plan.enemy != EnemyType.count) {
            city_set_scenario_enemy_id(int(plan.enemy))
        }
        self.create_groups()
        self.on_start()
    }

    function on_event_advance_month(years_since_start, month : int) {
        let now = years_since_start * 12 + month
        for (i in 0..length(plan.gates)) {
            plan.gates[i].update(now)
        }
        for (i in 0..length(plan.calendar)) {
            let row & = unsafe(plan.calendar[i])
            if (row.is_due(years_since_start, month)) {
                row.mark_done(years_since_start)
                self.run_event(row, row.every_year ? row.tag + years_since_start : row.tag)
            }
        }
        self.on_month(years_since_start, month)
        if (length(plan.raids) > 0) {
            self.raids_month(years_since_start, month)
        }
    }

    function on_event_request_cleared(tag_id, fulfilled, was_overdue, defeated : int) {
        if (defeated != 0) {
            self.request_cleared(tag_id, RequestOutcome.defeat, EventAction.defeat)
        } elif (fulfilled == 0) {
            self.request_cleared(tag_id, RequestOutcome.refused, EventAction.refused)
        } elif (was_overdue != 0) {
            self.request_cleared(tag_id, RequestOutcome.late, EventAction.toolate)
        } else {
            self.request_cleared(tag_id, RequestOutcome.ok, EventAction.completed)
        }
    }

    function request_cleared(tag : int; outcome : RequestOutcome; action : EventAction) {
        set_event_cause(tag, action)
        self.on_request_cleared(tag, outcome)
        clear_event_cause()
    }

    function on_event_update_victory_state() {
        self.update_victory()
    }

    function run_event(row : mission_event_t; tag : int) {
        if (row.fires != 0) {
            self.fire(row.fires)
        } elif (row.event == EventType.none) {
            self.on_due(tag)
        } else {
            row.create(tag, false)
            self.link(row, tag)
            if (!row.queued) {
                city_request_execute(tag)
            }
        }
    }

    function link(row : mission_event_t; tag : int) {
        for (next in fixed_array(row.ok, row.refused, row.late, row.defeat)) {
            self.create_loose(next)
        }
        row.link(tag)
    }

    function create_loose(tag : int) {
        for (i in 0..plan.first_grouped()) {
            let row & = unsafe(plan.chained[i])
            if (tag != 0 && row.tag == tag) {
                row.create(tag, true)
                self.link(row, tag)
            }
        }
    }

    function create_groups() {
        for (group in 0..length(plan.chained_groups)) {
            if (plan.group_done(group)) {
                continue
            }
            let rows = plan.group_rows(group)
            for (i in rows.x..rows.y) {
                plan.chained[i].create(plan.chained[i].tag, true)
            }
            for (i in rows.x..rows.y) {
                plan.chained[i].link(plan.chained[i].tag)
            }
            plan.mark_group(group)
        }
    }

    function fire(tag : int) {
        self.create_loose(tag)
        city_event_fire_chain(tag)
    }

    function schedule_raid(key : string; delay : int; cause : int = 0) {
        if (cause != 0) {
            set_event_cause(cause, EventAction.completed)
        }
        load_mission_raids()
        plan.raids[plan.raid_index(key)].arm(months_since_start() + delay)
        save_mission_raids()
    }

    function raids_month(year, month : int) {
        let now = year * 12 + month
        load_mission_raids()
        var chained : array<ChainedRaid>
        for (i in 0..length(plan.raids)) {
            let raid & = unsafe(plan.raids[i])
            if (!raid.is_armed() && raid.starts_at(now)) {
                raid.arm(now)
            }
            if (!raid.is_armed()) {
                continue
            }
            if (!mission_raid_state(raid).done) {
                self.raid_month(raid, now, chained)
            } elif (raid.recurring && raid_over(mission_raid_state(raid).seq)) {
                raid.arm((raid.year + year) * 12 + int(raid.month))
            }
        }
        while (length(chained) > 0) {
            let next = chained[0]
            chained.erase(0)
            let raid & = unsafe(plan.raids[next.index])
            set_event_cause(plan.raids[next.cause])
            raid.arm(now + next.delay)
            clear_event_cause()
            if (next.delay == 0) {
                self.raid_month(raid, now, chained)
            }
        }
        save_mission_raids()
    }

    function raid_month(raid : mission_raid_t; now : int; var chained : array<ChainedRaid>) {
        var state & = unsafe(mission_raid_state(raid))
        let since = now - state.date
        if (since < 0) {
            return
        }
        if (since < raid.months) {
            raid.warn(state, since)
            return
        }
        state.done = true
        if (since > raid.months) {
            return
        }
        state.seq = plan.attack(raid, state)
        save_mission_raids()
        set_event_cause(raid)
        if (raid.fires != 0) {
            self.fire(raid.fires)
        }
        self.on_raid(raid.id, state.seq)
        clear_event_cause()
        if (raid.has_next()) {
            chained.push(ChainedRaid(index = plan.next_index(raid), delay = raid.next_delay,
                cause = plan.raid_index(raid)))
        }
    }
}

function add_region_labels(var m : mission_config_t) {
    m.labels.add(text = "#crete", pos = int2(83, 159))
    m.labels.add(text = "#cyprus", pos = int2(594, 107))
    m.labels.add(text = "#eastern_africa", pos = int2(1051, 1561))
    m.labels.add(text = "#eastern_desert", pos = int2(702, 773))
    m.labels.add(text = "#greece", pos = int2(1, 67))
    m.labels.add(text = "#libya", pos = int2(17, 425))
    m.labels.add(text = "#lower_egypt", pos = int2(440, 480))
    m.labels.add(text = "#delta", pos = int2(518, 362))
    m.labels.add(text = "#fayuum", pos = int2(428, 580))
    m.labels.add(text = "#nubia", pos = int2(806, 1445))
    m.labels.add(text = "#palestine", pos = int2(833, 182))
    m.labels.add(text = "#sinai", pos = int2(787, 478))
    m.labels.add(text = "#syria", pos = int2(1003, 46))
    m.labels.add(text = "#upper_egypt", pos = int2(696, 993))
    m.labels.add(text = "#western_desert", pos = int2(230, 774))
    m.labels.add(text = "#lebanon", pos = int2(877, 109))
    m.labels.add(text = "#canaan", pos = int2(850, 271))
}

function allow_advisor(advisor : Advisor) {
    city_set_advisor_available(int(advisor), 1)
}

function granary_stored(resource : Resource) : int {
    return city_granary_stored(int(resource))
}

function months_since_start() : int {
    return (city().year - city().start_year) * 12 + city().month
}

function raid_over(seq : int) : bool {
    for (i in 0..city_invasion_history_count()) {
        if (seq != 0 && city_invasion_history_seq(i) == seq) {
            return city_invasion_history_outcome(i) != 0
        }
    }
    return true
}
