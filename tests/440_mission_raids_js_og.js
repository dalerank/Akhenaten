// The events[] invasions of Migdol (46), Tanis (47), Alexandria (48), Maritis (50) and Cleopatra's Alexandria (51)
// never ran: only a favour chain reaches the OG invasion cycle. They are raids from mission JS that follow it
// (OG scenario_events.c scenario_event_process_invasion): from the event's date (a chained one `time.year` months
// after its parent attacks) the OG warning messages with the invader's phrases (the announcement, then the
// reminders at 24 / 12 / 6 / 1 months left), then the attack months_initial months later with the event's size,
// invader, point (9+ = sea point point - 9 with phrase_var warships, 1..8 = land point, the map exit without one),
// rolled from its location_fields like an OG reset, and target; the attack alert and its on_completed chain come
// with it (invasion_attack).
// Markers:
//   [test-marker] raids_migdol_ok
//   [test-marker] raids_tanis_ok
//   [test-marker] raids_alexandria_ok
//   [test-marker] raids_maritis_ok
//   [test-marker] raids_alexandria3_ok

var test440_failed = false
var test440_started = []
var test440_warned = []

function test440_fail(msg) {
    test440_failed = true
    __log_info_native('[test:440] FAIL: ' + msg)
}

function test440_capture() {
    var start = city.start_foreign_army_invasion
    city.start_foreign_army_invasion = function(opts) {
        var seq = start(opts)
        var n = __city_message_count()
        test440_started.push({ opts: opts, seq: seq, title: __city_message_eventmsg_title_id(n - 1),
            body: __city_message_eventmsg_body_id(n - 1) })
        return seq
    }
    var warn = __city_invasion_warning
    __city_invasion_warning = function(opts) {
        var before = __city_message_count()
        var slot = warn(opts)
        test440_warned.push({ opts: opts, slot: slot, posted: __city_message_count() - before,
            title: __city_message_eventmsg_title_id(__city_message_count() - 1) })
        return slot
    }
    return { start: start, warn: warn }
}

function test440_attacked(invader) {
    if (invader == EVENT_INVADER_EGYPT) {
        return PHRASE_eg_city_attacks_you_city_attacked_alert
    }
    if (invader == EVENT_INVADER_PHARAOH) {
        return PHRASE_pharaoh_attacks_you_city_attacked_alert
    }
    if (invader == EVENT_INVADER_BEDUINS) {
        return PHRASE_bedouin_attacks_you_city_attacked_alert
    }
    return PHRASE_foreign_army_attacks_you_city_attacked_alert
}

function test440_title(invader) {
    if (invader == EVENT_INVADER_EGYPT) {
        return PHRASE_eg_city_attacks_you_title
    }
    if (invader == EVENT_INVADER_PHARAOH) {
        return PHRASE_pharaoh_attacks_you_title
    }
    if (invader == EVENT_INVADER_BEDUINS) {
        return PHRASE_bedouin_attacks_you_title
    }
    return PHRASE_foreign_army_attacks_you_title
}

// OG scenario_value_randomize: the values a location_fields roll can give.
function test440_candidates(l) {
    if (l[1] >= 0 && l[2] < 0) {
        return [l[1]]
    }
    if (l[1] < 0) {
        var out = []
        for (var v = l[2]; v < Math.max(l[3], l[2] + 1); v++) {
            out.push(v)
        }
        return out
    }
    return l[3] >= 0 ? [l[1], l[2], l[3]] : [l[1], l[2]]
}

// OG invasion_warning_for: the slot of `since` months after the date, -1 = none.
function test440_slot(since, months_initial) {
    var left = months_initial - since
    var reminders = [24, 12, 6, 1]
    for (var i = 0; i < reminders.length; i++) {
        if (reminders[i] == left) {
            return i + 1
        }
    }
    return (since == 0 && left > 1) ? 0 : -1
}

function test440_check_attack(name, config, got, want) {
    var o = got.opts
    var what = name + ' raid ' + want.id
    if (o.invasion_id != want.id || o.enemy != want.enemy || o.invader != want.invader || o.size != want.amount
        || o.invasion_attack_target != want.target) {
        test440_fail(what + ': id=' + o.invasion_id + ' enemy=' + o.enemy + ' invader=' + o.invader + ' size='
            + o.size + ' target=' + o.invasion_attack_target)
        return false
    }
    if (test440_candidates(want.loc).indexOf(o.location) < 0) {
        test440_fail(what + ': location ' + o.location + ' not in ' + test440_candidates(want.loc))
        return false
    }
    if (o.location >= 9) {
        if (!o.via_sea || o.sea_point != o.location - 9 || o.warships != want.warships) {
            test440_fail(what + ': sea=' + o.via_sea + ' sea_point=' + o.sea_point + ' warships=' + o.warships)
            return false
        }
    } else {
        var tile = mission_raid_land_tile(config, o.location)
        if (o.via_sea || o.tilex != tile[0] || o.tiley != tile[1]) {
            test440_fail(what + ': tile=' + o.tilex + ',' + o.tiley + ' want ' + tile)
            return false
        }
    }
    if (!got.seq) {
        test440_fail(what + ': nothing spawned')
        return false
    }
    if (got.title != test440_title(want.invader) || got.body != test440_attacked(want.invader)) {
        test440_fail(what + ': attack alert title=' + got.title + ' body=' + got.body)
        return false
    }
    return true
}

function test440_check_chain(when, events, warships, attacks, calendar) {
    var want_ships = 0
    var want_chain = 0
    for (var a = 0; a < attacks.length; a++) {
        want_ships += test440_candidates(attacks[a].loc)[0] >= 9 ? attacks[a].warships : 0
        if (attacks[a].chain < 0) {
            want_chain = -1000
        }
        want_chain += attacks[a].chain === true ? 1 : (attacks[a].chain || 0)
    }
    if (__test_count_enemy_warships() - warships != want_ships) {
        test440_fail(when + ': warships +' + (__test_count_enemy_warships() - warships) + ' want +' + want_ships)
        return false
    }
    if (!calendar && want_chain >= 0 && __test_events_count() - events != want_chain) {
        test440_fail(when + ': chained events +' + (__test_events_count() - events) + ' want +' + want_chain)
        return false
    }
    return true
}

function test440_raid_line(raid, point) {
    return ' id=' + raid.id + ' enemy=' + raid.enemy + ' size=' + raid.amount + ' location=' + point + ' warships='
        + (point >= 9 ? raid.warships : 0) + ' seq='
}

function test440_raid_lines(raids) {
    var lines = {}
    for (var i = 0; i < raids.length; i++) {
        var points = test440_candidates(raids[i].loc)
        for (var p = 0; p < points.length; p++) {
            var line = test440_raid_line(raids[i], points[p])
            lines[line] = __test_count_inlog(line)
        }
    }
    return lines
}

function test440_raid_messages(from, raids, attacked) {
    var found = []
    for (var i = from; i < __city_message_count(); i++) {
        for (var r = 0; r < raids.length; r++) {
            if (__city_message_eventmsg_title_id(i) == test440_title(raids[r].invader)) {
                if ((__city_message_eventmsg_body_id(i) == test440_attacked(raids[r].invader)) == attacked) {
                    found.push(raids[r].invader)
                }
                break
            }
        }
    }
    return found.sort().join()
}

function test440_invaders(raids) {
    return raids.map(function(raid) { return raid.invader }).sort().join()
}

// A mission in das raids from C++, so the raids are read from the log and the messages.
function test440_das_month(when, y, m, raids, attacks, warned) {
    var lines = test440_raid_lines(raids)
    var all = __test_count_inlog('akhenaten: mission raid ') - __test_count_inlog(' due m')
    var messages = __city_message_count()
    __test_mission_advance_month(y, m)
    var got = __test_count_inlog('akhenaten: mission raid ') - __test_count_inlog(' due m') - all
    if (got != attacks.length) {
        test440_fail(when + ': ' + got + ' attacks, want ' + attacks.length)
        return false
    }
    for (var a = 0; a < attacks.length; a++) {
        var found = test440_candidates(attacks[a].loc).some(function(point) {
            var line = test440_raid_line(attacks[a], point)
            return __test_count_inlog(line) == lines[line] + 1 && __test_count_inlog(line + '0') == 0
        })
        if (!found) {
            test440_fail(when + ': raid ' + attacks[a].id + ' did not attack as wanted')
            return false
        }
    }
    var alerts = test440_raid_messages(messages, raids, true)
    var warnings = test440_raid_messages(messages, raids, false)
    if (alerts != test440_invaders(attacks) || warnings != test440_invaders(warned)) {
        test440_fail(when + ': alerts of ' + alerts + ', want ' + test440_invaders(attacks) + '; warnings of '
            + warnings + ', want ' + test440_invaders(warned))
        return false
    }
    return true
}

// Runs the mission's monthly handler from y0m0 to the last attack; `refusals` call its request-cleared handler
// with a refused request at the start of the given month. Each raid `want` gives its event date [y, m].
function test440_mission(name, id, month_fn, cleared_fn, raids, refusals) {
    __game_load_mission(id, 1)
    __test_clear_enemy_formations()
    var das = get_mission_config(id) === undefined && __mission_exists(id)
    if (!das && (eval('typeof ' + month_fn) !== 'function' || (cleared_fn && eval('typeof ' + cleared_fn) !== 'function'))) {
        test440_fail(name + ': ' + month_fn + (cleared_fn ? ' / ' + cleared_fn : '') + ' missing')
        return
    }
    var config = get_mission_config(id)
    var on_month = das ? null : eval(month_fn)
    var on_cleared = das ? function(ev) { __test_mission_request_cleared(ev.tag_id, ev.fulfilled, ev.was_overdue) }
        : cleared_fn ? eval(cleared_fn) : null
    var last = 0
    for (var r = 0; r < raids.length; r++) {
        raids[r].date_abs = raids[r].date[0] * 12 + raids[r].date[1]
        raids[r].attack_abs = raids[r].date_abs + raids[r].mi
        last = Math.max(last, raids[r].attack_abs)
    }
    for (var abs = 0; abs <= last; abs++) {
        var y = (abs / 12) | 0
        var m = abs % 12
        __test_simtime_set(y, m)
        // No fighting happens here, so armies would pile up into the formation limit over the decades.
        __test_clear_enemy_formations()
        for (var f = 0; f < (refusals || []).length; f++) {
            if (refusals[f].y == y && refusals[f].m == m) {
                on_cleared({ tag_id: refusals[f].tag, resource: 0, fulfilled: refusals[f].ok ? 1 : 0, was_overdue: 0 })
            }
        }
        test440_started = []
        test440_warned = []
        var warships = __test_count_enemy_warships()
        var events = __test_events_count()
        if (on_month) {
            on_month({ years_since_start: y, month: m, year: y, day: 0 })
        }
        var when = name + ' y' + y + 'm' + m
        var attacks = []
        var warnings = []
        for (var i = 0; i < raids.length; i++) {
            var w = raids[i]
            if (abs == w.attack_abs) {
                attacks.push(w)
            } else if (abs >= w.date_abs && abs < w.attack_abs) {
                var slot = test440_slot(abs - w.date_abs, w.mi)
                if (slot >= 0) {
                    warnings.push({ raid: w, slot: slot })
                }
            }
        }
        warnings.sort(function(a, b) { return a.raid.id - b.raid.id })
        attacks.sort(function(a, b) { return a.id - b.id })
        if (das) {
            var calendar = __test_mission_events_due(id, y, m)
            if (!test440_das_month(when, y, m, raids, attacks, warnings.map(function(w) { return w.raid }))) {
                return
            }
            if (!test440_check_chain(when, events, warships, attacks, calendar)) {
                return
            }
            continue
        }
        test440_warned.sort(function(a, b) { return a.opts.invasion_id - b.opts.invasion_id })
        test440_started.sort(function(a, b) { return a.opts.invasion_id - b.opts.invasion_id })
        var posted = 0
        for (var k = 0; k < test440_warned.length; k++) {
            posted += test440_warned[k].slot >= 0 ? 1 : 0
        }
        if (posted != warnings.length) {
            test440_fail(when + ': ' + posted + ' warnings, want ' + warnings.length)
            return
        }
        for (var j = 0, p = 0; j < test440_warned.length; j++) {
            var got = test440_warned[j]
            if (got.slot < 0) {
                continue
            }
            var ww = warnings[p++]
            if (got.slot != ww.slot || got.opts.invasion_id != ww.raid.id || got.posted != 1
                || got.title != test440_title(ww.raid.invader)) {
                test440_fail(when + ': warning raid ' + got.opts.invasion_id + ' slot ' + got.slot + ' posted '
                    + got.posted + ' title ' + got.title + ', want raid ' + ww.raid.id + ' slot ' + ww.slot)
                return
            }
        }
        if (test440_started.length != attacks.length) {
            test440_fail(when + ': ' + test440_started.length + ' attacks, want ' + attacks.length)
            return
        }
        for (var a = 0; a < attacks.length; a++) {
            if (!test440_check_attack(name, config, test440_started[a], attacks[a])) {
                return
            }
        }
        if (!test440_check_chain(when, events, warships, attacks, 0)) {
            return
        }
    }
    __log_marker('raids_' + name + '_ok')
}

// Rows [y, m, months_initial, id, invader, enemy, amount, location_fields, warships, target, chain]: the event
// date of each raid's first cycle; chain = events its on_completed adds (-1 = not counted).
function test440_rows(rows) {
    var out = []
    for (var i = 0; i < rows.length; i++) {
        var r = rows[i]
        out.push({ date: [r[0], r[1]], mi: r[2], id: r[3], invader: r[4], enemy: r[5], amount: r[6], loc: r[7],
            warships: r[8], target: r[9], chain: r[10] || 0 })
    }
    return out
}

// An invasion that runs from the event table of the mission, a row of the original event:
// [first, last, month, months_initial, id, invader, amount, location_fields, warships, target, ok].
// Its event comes in `month` of the years first..last; a linked one (month -1) first..last months after its cause.
// amount = the size, or [least, most] of a rolled one. ok = the event its attack starts, -1 = none.
function test440_table_rows(rows) {
    return rows.map(function(r) {
        return { first: r[0], last: r[1], month: r[2], mi: r[3], id: r[4], invader: r[5], amount: r[6], loc: r[7],
            warships: r[8], target: r[9], ok: r[10] }
    })
}

function test440_table_raid(name, raid, event, since, unit) {
    var date = __test_event_date(event)
    var first = since + raid.first * unit
    var last = since + raid.last * unit
    if (date < first || date > last) {
        test440_fail(name + ' event ' + raid.id + ': comes in month ' + date + ', want ' + first + ' to ' + last)
    }
    return { raid: raid, invader: raid.invader, event: event, date: date, attack: date + raid.mi }
}

function test440_table_attacks(raid, event, end) {
    var sizes = [].concat(raid.amount)
    var sum = 0
    for (var size = sizes[0]; size <= sizes[sizes.length - 1]; size++) {
        var attack = '[invasion-event] attack event=' + event + ' invader=' + raid.invader + ' size=' + size + ' '
        if (__test_count_inlog(attack)) {
            sum += test440_candidates(raid.loc).reduce(function(count, point) {
                return count + __test_count_inlog(attack + 'route=' + point + ' seq=' + end)
            }, 0)
        }
    }
    return sum
}

function test440_logged_attacks(raids, due, events) {
    var logged = {}
    function count(raid, event) {
        logged[raid.id + '/' + event] = test440_table_attacks(raid, event, '')
    }
    due.forEach(function(run) { count(run.raid, run.event) })
    raids.forEach(function(raid) {
        for (var i = 0; due.length && raid.month < 0 && raid.first + raid.mi == 0 && i < raids.length; i++) {
            count(raid, events + i)
        }
    })
    return logged
}

function test440_linked_event(cause) {
    var id = __test_events_count() - 1
    while (id >= 0 && __test_event_parent(id) != cause) {
        id--
    }
    return id
}

// Runs the invasions of the event table month by month until each row has attacked. `links` [year, month, id, cause]
// start a linked invasion as its request or message would.
function test440_table_mission(name, id, rows, links) {
    __game_load_mission(id, 1)
    __test_clear_enemy_formations()
    var raids = test440_table_rows(rows)
    var by_id = {}
    var runs = []
    var waiting = {}
    raids.forEach(function(raid) {
        by_id[raid.id] = raid
        waiting[raid.id] = true
        if (raid.month >= 0) {
            runs.push(test440_table_raid(name, raid, raid.id, raid.month, 12))
        }
    })
    for (var abs = 0; Object.keys(waiting).length; abs++) {
        var when = name + ' y' + ((abs / 12) | 0) + 'm' + abs % 12
        if (abs > 1200 || test440_failed) {
            test440_fail(when + ': no attack of ' + Object.keys(waiting))
            return
        }
        __test_simtime_set((abs / 12) | 0, abs % 12)
        __test_clear_enemy_formations()
        var warships = __test_count_enemy_warships()
        var messages = __city_message_count()
        var lines = __test_count_inlog('[invasion-event] attack event=')
        var events = __test_events_count()
        for (var l = 0; l < links.length; l++) {
            if (links[l][0] * 12 + links[l][1] == abs) {
                var linked = __test_event_chain(links[l][2], links[l][3])
                runs.push(test440_table_raid(name, by_id[links[l][2]], linked, abs, 1))
                events++
            }
        }
        var logged = test440_logged_attacks(raids, runs.filter(function(run) { return run.attack == abs }), events)
        __test_process_invasions()
        var attacks = []
        var warned = []
        var want_ships = 0
        for (var i = 0; i < runs.length; i++) {
            var run = runs[i]
            if (run.attack == abs) {
                attacks.push(run)
                delete waiting[run.raid.id]
                want_ships += test440_candidates(run.raid.loc)[0] >= 9 ? run.raid.warships : 0
                if (test440_table_attacks(run.raid, run.event, '') != logged[run.raid.id + '/' + run.event] + 1
                    || test440_table_attacks(run.raid, run.event, '0') != 0) {
                    test440_fail(when + ': event ' + run.raid.id + ' did not attack as wanted')
                }
                if (run.raid.ok >= 0) {
                    events++
                    if (by_id[run.raid.ok]) {
                        runs.push(test440_table_raid(name, by_id[run.raid.ok], test440_linked_event(run.event), abs, 1))
                    }
                }
            } else if (abs >= run.date && abs < run.attack && test440_slot(abs - run.date, run.raid.mi) >= 0) {
                warned.push(run)
            } else if (abs > run.attack && __test_event_date(run.event) != run.date) {
                runs[i] = test440_table_raid(name, run.raid, run.event, abs - abs % 12 + run.raid.month, 12)
            }
        }
        var got = __test_count_inlog('[invasion-event] attack event=') - lines
        var alerts = test440_raid_messages(messages, raids, true)
        var warnings = test440_raid_messages(messages, raids, false)
        if (got != attacks.length || alerts != test440_invaders(attacks) || warnings != test440_invaders(warned)) {
            test440_fail(when + ': ' + got + ' attacks, want ' + attacks.length + '; alerts of ' + alerts + ', want '
                + test440_invaders(attacks) + '; warnings of ' + warnings + ', want ' + test440_invaders(warned))
        }
        if (__test_count_enemy_warships() - warships != want_ships || __test_events_count() != events) {
            test440_fail(when + ': warships +' + (__test_count_enemy_warships() - warships) + ' want +' + want_ships
                + ', events ' + __test_events_count() + ' want ' + events)
        }
    }
    __log_marker('raids_' + name + '_ok')
}

// The older JS raids moved onto the shared cycle, with the OG events' fields.
function test440_older_missions() {
    var E = EVENT_INVADER_ENEMY
    var B = EVENT_INVADER_BEDUINS
    var EG = EVENT_INVADER_EGYPT
    var PH = EVENT_INVADER_PHARAOH
    var D = ENEMY_13_BEDOUIN
    var T = { food: EVENT_ATTACK_TARGET_FOOD, vaults: EVENT_ATTACK_TARGET_VAULTS,
        best: EVENT_ATTACK_TARGET_BEST_BUILDINGS, troops: EVENT_ATTACK_TARGET_TROOPS, random: EVENT_ATTACK_TARGET_RANDOM }
    test440_mission('timna', 5, 'mission5_raids', null, test440_rows([
        [2, 7, 12, 4, B, D, 9, [2, 2, -1, -1], 0, T.random],
        [3, 9, 9, 8, B, D, 16, [1, 1, -1, -1], 0, T.vaults],
        [5, 0, 7, 9, B, D, 24, [3, -1, 1, 4], 0, T.vaults]
    ]))
    test440_mission('behdet', 6, 'mission6_raids', null, test440_rows([
        [5, 1, 18, 9, E, ENEMY_6_NUBIAN, 5, [9, 9, -1, -1], 2, T.random],
        [15, 0, 16, 13, E, ENEMY_6_NUBIAN, 16, [9, 9, -1, -1], 3, T.troops, 2],
        [19, 4, 16, 18, E, ENEMY_6_NUBIAN, 4, [9, 9, -1, -1], 2, T.best]
    ]))
    test440_mission('abydos', 7, 'mission7_raids', null, test440_rows([
        [14, 9, 16, 13, E, ENEMY_6_NUBIAN, 3, [9, 9, -1, -1], 1, T.random]
    ]))
    test440_mission('selima', 8, 'mission8_raids', null, test440_rows([
        [2, 4, 12, 5, E, ENEMY_5_LIBIAN, 9, [2, 2, -1, -1], 0, T.troops, 2],
        [7, 0, 4, 25, E, ENEMY_5_LIBIAN, 22, [2, 2, -1, -1], 0, T.troops, -1]
    ]))
    test440_table_mission('serabit', 11, [
        [1, 2, 4, 0, 5, B, [12, 19], [1, -1, 1, 4], 0, T.random, -1],
        [1, 1, 10, 24, 6, E, 8, [4, 4, -1, -1], 0, T.vaults, -1],
        [3, 3, 3, 12, 8, E, 12, [3, 3, -1, -1], 0, T.best, -1],
        [4, 4, 8, 24, 9, E, [20, 23], [4, 4, -1, -1], 0, T.food, -1],
        [6, 6, 0, 24, 12, E, [24, 29], [1, 1, -1, -1], 0, T.vaults, -1],
        [7, 8, 6, 18, 14, E, 28, [2, 2, -1, -1], 0, T.random, -1],
        [10, 10, 1, 24, 15, E, 32, [3, -1, 3, 4], 0, T.best, -1]
    ], [])
    test440_table_mission('meidum', 12, [
        [4, 9, 6, 12, 70, E, [16, 23], [1, 1, -1, -1], 0, T.random, -1]
    ], [])
    test440_table_mission('north_dahshur', 15, [
        [4, 7, 8, 2, 6, B, [8, 11], [1, -1, 1, 3], 0, T.random, -1],
        [3, 3, 11, 18, 7, E, [3, 5], [1, -1, 1, 2], 0, T.food, 8],
        [36, 53, -1, 24, 8, E, [4, 7], [1, -1, 1, 2], 0, T.best, 9],
        [40, 59, -1, 24, 9, E, [6, 9], [1, -1, 1, 2], 0, T.food, 8],
        [20, 20, 7, 24, 10, E, [6, 11], [1, -1, 1, 2], 0, T.vaults, -1],
        [36, 36, -1, 30, 30, E, [10, 15], [1, -1, 1, 2], 0, T.best, -1]
    ], [[2, 3, 30, 13]])
    test440_table_mission('iunet', 16, [
        [2, 2, 7, 9, 3, E, 0, [9, 9, -1, -1], 1, T.random, -1],
        [4, 4, 0, 9, 8, E, 10, [9, 9, -1, -1], 2, T.random, -1],
        [5, 5, 10, 9, 12, E, 20, [9, 9, -1, -1], 4, T.random, -1],
        [8, 8, 0, 12, 13, E, 32, [9, 9, -1, -1], 5, T.food, -1],
        [2, 2, -1, 2, 16, EG, 24, [10, 10, -1, -1], 6, T.food, -1],
        [16, 16, 10, 18, 17, E, 48, [9, 9, -1, -1], 8, T.food, 11]
    ], [[10, 6, 16, 18]])
    test440_table_mission('rostja', 18, [
        [5, 5, 7, 10, 26, E, [6, 11], [1, -1, 1, 8], 0, T.best, -1],
        [6, 9, -1, 6, 29, E, [8, 15], [1, -1, 1, 8], 0, T.vaults, -1],
        [6, 8, -1, 9, 35, E, [8, 15], [1, -1, 1, 8], 0, T.food, 34],
        [22, 27, 10, 2, 37, E, [8, 15], [1, -1, 1, 8], 0, T.food, 3]
    ], [[7, 1, 29, 27], [9, 0, 35, 30]])
    test440_table_mission('bahariya', 19, [
        [5, 5, 9, 0, 0, E, 8, [1, 1, -1, -1], 0, T.random, 1],
        [7, 7, 4, 2, 1, E, 16, [1, 1, -1, -1], 0, T.food, 2],
        [8, 8, 10, 2, 3, B, 16, [8, 8, -1, -1], 0, T.food, -1],
        [9, 9, 2, 12, 4, E, 32, [3, 3, -1, -1], 0, T.vaults, 2],
        [11, 11, 6, 2, 5, E, 64, [2, 2, -1, -1], 0, T.best, -1],
        [12, 12, 3, 2, 7, B, 32, [7, 7, -1, -1], 0, T.food, -1],
        [14, 14, 0, 2, 9, B, 64, [6, -1, 6, 8], 0, T.food, -1],
        [17, 17, 4, 2, 11, E, 80, [1, -1, 1, 4], 0, T.troops, -1],
        [17, 17, 9, 2, 12, B, 32, [4, -1, 4, 8], 0, T.food, -1],
        [21, 21, 2, 2, 13, E, 96, [1, -1, 1, 4], 0, T.vaults, -1],
        [22, 22, 1, 2, 14, E, 48, [1, -1, 1, 4], 0, T.best, -1],
        [22, 22, 6, 2, 15, B, 32, [4, -1, 4, 8], 0, T.food, -1],
        [26, 26, 3, 2, 17, E, 80, [1, -1, 1, 4], 0, T.troops, -1],
        [26, 26, 10, 2, 18, E, 48, [1, -1, 1, 4], 0, T.food, -1],
        [27, 27, 3, 2, 19, B, 32, [4, -1, 4, 8], 0, T.food, -1],
        [31, 31, 1, 2, 21, E, 64, [1, -1, 1, 4], 0, T.vaults, -1],
        [31, 31, 4, 2, 22, E, 96, [1, -1, 1, 4], 0, T.best, -1],
        [31, 31, 10, 2, 23, B, 48, [4, -1, 4, 8], 0, T.food, -1],
        [35, 69, 5, 6, 24, E, 64, [1, -1, 1, 4], 0, T.food, -1],
        [2, 2, 0, 12, 26, E, [8, 11], [1, -1, 1, 8], 0, T.best, 27]
    ], [])
    test440_table_mission('dunqul', 21, [
        [1, 1, 0, 6, 11, B, [5, 9], [8, 8, -1, -1], 0, T.random, -1],
        [3, 4, 0, 3, 12, B, [10, 15], [1, -1, 1, 8], 0, T.random, 1],
        [4, 5, 4, 12, 14, E, [16, 47], [3, -1, 3, 6], 0, T.random, 15]
    ], [])
    test440_table_mission('sawu', 29, [
        [4, 4, 10, 8, 23, B, [8, 9], [3, 3, -1, -1], 0, T.random, -1],
        [12, 12, 0, 12, 24, E, 5, [9, 9, -1, -1], 2, T.troops, -1],
        [20, 20, 0, 8, 25, B, [8, 11], [1, -1, 1, 2], 0, T.random, -1],
        [23, 23, 11, 12, 26, E, [8, 11], [9, 9, -1, -1], 2, T.food, -1],
        [30, 30, 0, 8, 27, B, [8, 11], [1, -1, 1, 2], 0, T.random, -1],
        [45, 45, 4, 12, 28, E, [8, 11], [9, 9, -1, -1], 2, T.troops, -1]
    ], [])
    test440_table_mission('heh', 30, [
        [6, 6, 11, 6, 18, E, 16, [10, 10, -1, -1], 2, T.random, -1],
        [8, 8, 4, 9, 20, E, [36, 47], [9, 9, -1, -1], 6, T.random, -1],
        [10, 10, 0, 9, 21, E, 40, [9, 9, -1, -1], 4, T.random, -1],
        [12, 12, 6, 9, 22, E, 40, [1, -1, 1, 3], 0, T.random, 23],
        [0, 0, -1, 0, 23, E, 20, [9, 9, -1, -1], 2, T.random, -1],
        [16, 16, 0, 9, 24, E, 60, [9, 9, -1, -1], 6, T.random, -1],
        [19, 19, 6, 12, 25, E, 40, [1, -1, 1, 8], 0, T.random, -1],
        [21, 24, 0, 3, 27, E, [16, 31], [8, 8, -1, -1], 0, T.random, -1],
        [8, 14, 0, 6, 28, E, [16, 23], [1, -1, 1, 8], 0, T.random, -1],
        [40, 40, 0, 12, 29, E, 72, [1, -1, 1, 8], 0, T.random, -1],
        [50, 50, 7, 12, 30, E, 72, [9, 9, -1, -1], 6, T.random, -1],
        [60, 60, 10, 12, 31, E, 72, [9, 9, -1, -1], 7, T.random, -1]
    ], [])
    test440_table_mission('byblos', 34, [
        [2, 2, 0, 6, 0, E, [16, 31], [1, -1, 1, 4], 0, T.best, -1],
        [9, 14, -1, 9, 4, E, 64, [1, -1, 1, 4], 0, T.food, 2],
        [6, 6, 4, 2, 5, E, 64, [5, -1, 5, 8], 0, T.food, -1],
        [8, 8, -1, 2, 12, E, [48, 71], [5, -1, 5, 8], 0, T.food, -1],
        [11, 12, 3, 6, 24, B, [72, 103], [1, -1, 1, 8], 0, T.food, -1],
        [12, 23, -1, 2, 27, E, [96, 143], [5, -1, 5, 8], 0, T.food, 45],
        [13, 16, 0, 6, 29, E, [96, 143], [9, -1, 9, 13], 12, T.random, -1],
        [22, 22, 8, 18, 33, E, [112, 143], [1, -1, 1, 8], 0, T.vaults, -1],
        [28, 30, 8, 6, 37, E, [112, 143], [9, -1, 9, 13], 12, T.food, -1]
    ], [[4, 1, 4, 1], [7, 2, 12, 9], [13, 5, 27, 25]])
    test440_table_mission('sumur', 41, [
        [0, 0, -1, 10, 11, E, [40, 44], [1, -1, 1, 3], 0, T.random, -1],
        [11, 12, 3, 7, 31, E, [30, 36], [5, 5, -1, -1], 0, T.best, -1]
    ], [[5, 2, 11, 12]])
    test440_table_mission('qadesh', 42, [
        [1, 1, 4, 12, 1, E, 50, [1, -1, 1, 3], 0, T.troops, 19],
        [0, 0, -1, 0, 19, E, 30, [4, -1, 4, 5], 0, T.troops, 22],
        [2, 2, -1, 0, 22, E, 35, [1, -1, 1, 5], 0, T.random, -1]
    ], [])
    test440_mission('abu_simbel', 43, 'mission43_raids', 'mission43_on_request_cleared', test440_rows([
        [5, 10, 6, 12, E, ENEMY_6_NUBIAN, 25, [2, -1, 1, 3], 0, T.random],
        [8, 1, 9, 20, E, ENEMY_6_NUBIAN, 27, [3, 3, -1, -1], 0, T.troops, -1]
    ]), [{ y: 5, m: 9, tag: 2010 }])
    var S = ENEMY_1_SEAPEOPLE
    test440_table_mission('pi_yer', 45, [
        [1, 1, -1, 8, 4, E, [17, 23], [9, 9, -1, -1], 3, T.best, 9],
        [1, 1, -1, 2, 9, E, [11, 13], [1, 1, -1, -1], 0, T.food, -1],
        [4, 5, -1, 12, 29, PH, [12, 15], [2, 2, -1, -1], 0, T.best, -1],
        [9, 14, -1, 6, 39, E, [24, 27], [9, 9, -1, -1], 3, T.random, -1]
    ], [[1, 3, 4, 11], [8, 6, 39, 37], [13, 6, 29, 28]])
    test440_mission('actium', 52, 'mission52_raids', null, test440_rows([
        [4, 4, 4, 12, E, ENEMY_9_ROMAN, 19, [9, -1, 9, 11], 5, T.troops],
        [4, 10, 1, 17, E, ENEMY_9_ROMAN, 40, [9, -1, 9, 11], 4, T.troops, 1]
    ]))
    test440_mission('rowarty', 36, 'mission36_raids', 'mission36_on_request_cleared', test440_rows([
        [2, 8, 5, 8, E, S, 38, [9, -1, 9, 13], 5, T.vaults, -1],
        [3, 1, 6, 0, E, S, 20, [11, -1, 9, 13], 2, T.food],
        [5, 8, 6, 1, E, S, 35, [11, -1, 9, 15], 6, T.random],
        [7, 1, 6, 5, E, S, 44, [10, -1, 9, 13], 8, T.food],
        [45, 10, 6, 11, E, S, 56, [12, -1, 9, 13], 6, T.random],
        [53, 1, 6, 56, E, S, 72, [10, -1, 9, 16], 12, T.random]
    ]), [{ y: 52, m: 4, tag: 54 }])
    test440_table_mission('waset', 24, [
        [3, 4, -1, 2, 7, EG, [4, 7], [9, 9, -1, -1], 1, T.vaults, -1],
        [4, 5, -1, 3, 21, EG, [4, 7], [9, 9, -1, -1], 1, T.vaults, -1]
    ], [[4, 10, 7, 4], [11, 4, 21, 18]])
    test440_table_mission('kebet', 25, [
        [2, 2, -1, 6, 19, EG, 60, [1, 1, -1, -1], 0, T.best, 20],
        [0, 0, -1, 0, 20, EG, 60, [8, 8, -1, -1], 0, T.best, -1],
        [2, 2, 4, 6, 24, EG, [16, 19], [1, 1, -1, -1], 0, T.best, -1],
        [5, 5, 1, 6, 25, EG, [32, 39], [1, 1, -1, -1], 0, T.best, -1],
        [7, 7, 9, 6, 26, EG, [50, 63], [3, 3, -1, -1], 0, T.random, -1],
        [10, 10, 0, 6, 27, EG, [64, 71], [1, -1, 1, 3], 0, T.random, 28],
        [0, 0, -1, 0, 28, EG, 0, [9, 9, -1, -1], 5, T.food, -1]
    ], [[11, 2, 19, 15]])
    test440_table_mission('itjtawy', 27, [
        [5, 7, -1, 5, 3, EG, [5, 10], [1, -1, 1, 5], 0, T.random, 5],
        [6, 7, -1, 8, 22, EG, [5, 9], [1, -1, 1, 5], 0, T.random, 23],
        [8, 9, -1, 8, 34, EG, [10, 14], [1, -1, 1, 5], 0, T.random, 41],
        [5, 7, -1, 8, 64, EG, [5, 7], [1, -1, 1, 5], 0, T.random, 65],
        [3, 5, -1, 6, 76, EG, [6, 9], [1, -1, 1, 5], 0, T.food, 77]
    ], [[2, 10, 3, 2], [5, 7, 22, 21], [7, 4, 34, 33], [8, 3, 64, 63], [9, 1, 76, 74]])
    test440_table_mission('iken', 28, [
        [6, 6, -1, 6, 5, EG, 64, [4, 4, -1, -1], 0, T.best, -1],
        [2, 2, 8, 6, 6, B, 12, [3, 3, -1, -1], 0, T.random, -1],
        [10, 10, 7, 4, 7, E, 12, [9, 9, -1, -1], 2, T.random, -1],
        [6, 6, -1, 9, 18, E, 32, [9, 9, -1, -1], 5, T.random, 19],
        [3, 3, -1, 12, 19, E, 64, [1, -1, 1, 3], 0, T.food, 21],
        [3, 3, -1, 12, 21, E, 72, [3, 3, -1, -1], 0, T.troops, 22],
        [9, 9, -1, 9, 22, E, 24, [9, 9, -1, -1], 6, T.food, 23],
        [2, 2, -1, 4, 23, E, 96, [3, 3, -1, -1], 0, T.random, 25],
        [12, 12, 9, 6, 36, B, 64, [1, -1, 1, 8], 0, T.random, -1],
        [15, 15, 3, 6, 37, B, 64, [1, -1, 1, 8], 0, T.random, -1],
        [20, 20, 10, 4, 38, B, 64, [1, -1, 1, 8], 0, T.random, -1],
        [23, 23, 7, 6, 39, B, 96, [1, -1, 1, 8], 0, T.random, -1],
        [27, 27, 0, 4, 40, B, 96, [1, -1, 1, 8], 0, T.random, -1]
    ], [[1, 2, 18, 17], [2, 0, 5, 3]])
    test440_table_mission('khmun', 32, [
        [12, 12, -1, 9, 4, E, 16, [1, 1, -1, -1], 0, T.best, 5],
        [3, 5, -1, 3, 10, E, 32, [2, 2, -1, -1], 0, T.best, 8],
        [6, 8, -1, 6, 13, E, 48, [2, 2, -1, -1], 0, T.best, 14],
        [6, 23, -1, 6, 18, E, [16, 47], [2, 2, -1, -1], 0, T.random, 19],
        [6, 23, -1, 6, 19, E, [16, 47], [2, 2, -1, -1], 0, T.random, 18]
    ], [[2, 1, 4, 3], [5, 3, 10, 8], [6, 0, 13, 12], [6, 11, 18, 17]])
    test440_table_mission('thinis', 23, [
        [1, 1, -1, 4, 19, EG, [32, 47], [1, 1, -1, -1], 0, T.random, 27],
        [7, 7, 0, 10, 20, E, [24, 31], [10, 10, -1, -1], 1, T.random, 28],
        [1, 1, -1, 4, 38, E, [16, 31], [10, 10, -1, -1], 2, T.random, 43],
        [3, 3, -1, 2, 40, EG, 72, [10, 10, -1, -1], 4, T.random, 42],
        [1, 1, -1, 4, 43, EG, [32, 47], [9, 9, -1, -1], 4, T.random, 44],
        [4, 4, -1, 1, 47, EG, 32, [2, 2, -1, -1], 0, T.random, 48],
        [1, 1, -1, 2, 48, E, 48, [10, 10, -1, -1], 3, T.random, 49],
        [1, 1, -1, 2, 51, EG, 72, [9, 9, -1, -1], 5, T.random, 52],
        [1, 1, -1, 2, 52, E, 48, [13, 13, -1, -1], 3, T.random, 53],
        [5, 5, 0, 5, 61, E, [16, 31], [3, -1, 3, 4], 0, T.random, -1]
    ], [[6, 1, 19, 10], [9, 2, 38, 37], [10, 4, 40, 39], [12, 1, 47, 46], [14, 6, 51, 50]])
    test440_table_mission('buhen', 13, [
        [6, 6, 5, 24, 9, E, 8, [1, 1, -1, -1], 0, T.best, -1],
        [10, 10, 6, 24, 14, E, 16, [2, 2, -1, -1], 0, T.best, -1],
        [12, 12, 8, 24, 16, E, 16, [3, 3, -1, -1], 0, T.random, -1],
        [13, 13, 3, 24, 17, E, 24, [2, 2, -1, -1], 0, T.random, -1],
        [15, 15, 5, 24, 18, E, 24, [1, 1, -1, -1], 0, T.vaults, -1],
        [17, 17, 1, 24, 19, E, 32, [3, 3, -1, -1], 0, T.food, -1],
        [18, 18, 1, 24, 20, E, 32, [2, 2, -1, -1], 0, T.best, -1],
        [20, 20, 8, 18, 21, E, 36, [1, -1, 1, 3], 0, T.random, -1]
    ], [])
}

function run_test() {
    __log_info_native('[test:440] mission raids for the OG events[] invasions')
    var saved = test440_capture()
    var E = EVENT_INVADER_ENEMY

    test440_mission('migdol', 46, 'mission46_raids', null, [
        { date: [1, 4], mi: 1, id: 6, invader: E, enemy: ENEMY_8_ASSYRIAN, amount: 4, loc: [1, 1, -1, -1],
            target: EVENT_ATTACK_TARGET_TROOPS },
        { date: [2, 8], mi: 4, id: 7, invader: E, enemy: ENEMY_8_ASSYRIAN, amount: 8, loc: [1, -1, 1, 2],
            target: EVENT_ATTACK_TARGET_TROOPS, chain: true },
        { date: [4, 3], mi: 4, id: 8, invader: E, enemy: ENEMY_8_ASSYRIAN, amount: 15, loc: [2, -1, 2, 3],
            target: EVENT_ATTACK_TARGET_FOOD },
        { date: [5, 3], mi: 5, id: 9, invader: E, enemy: ENEMY_8_ASSYRIAN, amount: 25, loc: [4, -1, 4, 5],
            target: EVENT_ATTACK_TARGET_BEST_BUILDINGS }
    ])

    test440_mission('tanis', 47, 'mission47_raids', null, [
        { date: [4, 0], mi: 2, id: 0, invader: E, enemy: ENEMY_11_PERSIAN, amount: 0, loc: [9, -1, 9, 10], warships: 3,
            target: EVENT_ATTACK_TARGET_TROOPS },
        { date: [6, 2], mi: 8, id: 5, invader: E, enemy: ENEMY_11_PERSIAN, amount: 16, loc: [11, 11, -1, -1],
            warships: 5, target: EVENT_ATTACK_TARGET_BEST_BUILDINGS },
        // i=5 attacks y6m10 and chains the i=0 copy 4 months on.
        { date: [7, 2], mi: 2, id: 20, invader: E, enemy: ENEMY_11_PERSIAN, amount: 0, loc: [9, -1, 9, 10], warships: 3,
            target: EVENT_ATTACK_TARGET_TROOPS },
        { date: [8, 2], mi: 10, id: 12, invader: E, enemy: ENEMY_11_PERSIAN, amount: 12, loc: [11, -1, 10, 12],
            warships: 4, target: EVENT_ATTACK_TARGET_RANDOM }
    ])

    test440_mission('alexandria', 48, 'mission48_raids', 'mission48_on_request_cleared', [
        { date: [3, 2], mi: 8, id: 4, invader: E, enemy: ENEMY_10_PHOENICIAN, amount: 7, loc: [9, -1, 9, 11],
            warships: 3, target: EVENT_ATTACK_TARGET_RANDOM, chain: true },
        { date: [8, 8], mi: 6, id: 11, invader: E, enemy: ENEMY_10_PHOENICIAN, amount: 0, loc: [12, -1, 12, 13],
            warships: 3, target: EVENT_ATTACK_TARGET_TROOPS },
        { date: [9, 1], mi: 6, id: 26, invader: EVENT_INVADER_PHARAOH, enemy: ENEMY_12_EGYPTIAN, amount: 20,
            loc: [1, -1, 1, 3], target: EVENT_ATTACK_TARGET_BEST_BUILDINGS, chain: true }
    ], [{ y: 8, m: 9, tag: 1023 }])

    test440_mission('maritis', 50, 'mission50_raids', 'mission50_on_request_cleared', [
        { date: [2, 7], mi: 6, id: 3, invader: EVENT_INVADER_EGYPT, enemy: ENEMY_12_EGYPTIAN, amount: 30,
            loc: [3, -1, 1, 5], target: EVENT_ATTACK_TARGET_TROOPS },
        // i=3 attacks y3m1 and chains i=4 a month on.
        { date: [3, 2], mi: 6, id: 4, invader: EVENT_INVADER_EGYPT, enemy: ENEMY_12_EGYPTIAN, amount: 25,
            loc: [3, -1, 1, 5], target: EVENT_ATTACK_TARGET_TROOPS, chain: true },
        { date: [5, 3], mi: 6, id: 13, invader: EVENT_INVADER_EGYPT, enemy: ENEMY_12_EGYPTIAN, amount: 26,
            loc: [2, -1, 1, 5], target: EVENT_ATTACK_TARGET_RANDOM, chain: true }
    ], [{ y: 5, m: 1, tag: 1009 }])

    test440_mission('alexandria3', 51, 'mission51_raids', 'mission51_on_request_cleared', [
        { date: [5, 0], mi: 12, id: 39, invader: E, enemy: ENEMY_9_ROMAN, amount: 0, loc: [9, -1, 9, 10],
            warships: 2, target: EVENT_ATTACK_TARGET_RANDOM },
        { date: [6, 7], mi: 12, id: 39, invader: E, enemy: ENEMY_9_ROMAN, amount: 0, loc: [9, -1, 9, 10],
            warships: 2, target: EVENT_ATTACK_TARGET_RANDOM }
    ], [{ y: 4, m: 6, tag: 1005 }, { y: 6, m: 1, tag: 1005 }, { y: 6, m: 2, tag: 4242 }])

    test440_older_missions()

    city.start_foreign_army_invasion = saved.start
    __city_invasion_warning = saved.warn
    __test_signal_ready()
}

function check_valid() {
    var markers = ['raids_migdol_ok', 'raids_tanis_ok', 'raids_alexandria_ok', 'raids_maritis_ok', 'raids_alexandria3_ok']
    if (test440_failed) {
        return false
    }
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:440] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
