module advisors

require engine_natives public

function advisor_portrait(advisor : Advisor) : int {
    let offset = (
        advisor == Advisor.labor ? 0
        : advisor == Advisor.military || advisor == Advisor.fleet ? 3
        : advisor == Advisor.kingdom ? 6
        : advisor == Advisor.ratings ? 9
        : advisor == Advisor.trade ? 12
        : advisor == Advisor.population ? 15
        : advisor == Advisor.health ? 18
        : advisor == Advisor.education ? 21
        : advisor == Advisor.entertainment ? 24
        : advisor == Advisor.religion ? 27
        : advisor == Advisor.financial ? 30
        : advisor == Advisor.chief ? 33
        : advisor == Advisor.monuments ? 36
        : -1
    )
    return offset < 0 ? 0 : image_id(Pack.general, 106, offset)
}

function advisor_available(advisor : Advisor) : bool {
    return advisor != Advisor.none && city_is_advisor_available(advisor) != 0
}

function show_advisor(advisor : Advisor) {
    if (advisor_available(advisor)) {
        js_call("window_advisors_show_advisor", int(advisor))
    }
}

function show_advisors() {
    js_call("window_advisors_show", 0)
}
