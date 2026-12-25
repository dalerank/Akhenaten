log_info("akhenaten: building_recruiter started")

[es=event_player_recruiter_set_priority]
function building_recruiter_on_player_set_priority(ev) {
    __building_recruiter_set_priority(ev.bid, ev.priority)
}
