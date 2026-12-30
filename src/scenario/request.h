#pragma once

#include "game/resource.h"
#include "scenario/scenario_event_manager.h"
#include "core/bstring.h"
#include <functional>

struct event_player_request_dispatch {
    int index;
};
// Factual request close signal for scripts. C++ stores/emits facts only —
// ok/late/refuse policy and chain reactions live in scripts.
struct event_request_cleared {
    int tag_id = 0;
    int resource = 0;
    int fulfilled = 0;   // 1 = player dispatched goods/troops/deben
    int was_overdue = 0; // 1 = past initial deadline (grace or refuse)
    int defeated = 0;
};

inline void describe_into(bstring256 &s, const event_request_cleared &ev) {
    s.printf("tag=%d res=%d fulfilled=%d overdue=%d defeated=%d", ev.tag_id, ev.resource, ev.fulfilled, ev.was_overdue,
      ev.defeated);
}

struct scenario_request {
    int event_id = -1;
    int state = 0;
    e_resource resource = RESOURCE_NONE;
    int amount = 0;
    int months_to_comply = 0;

    bool is_valid() const { return event_id >= 0; }
    int resource_amount() const { return resource == RESOURCE_DEBEN ? amount : amount * 100; }
};

// Last cleared snapshot for integral tests / debug (updated on every emit).
struct request_cleared_snapshot_t {
    int tag_id = 0;
    int resource = 0;
    int fulfilled = 0;
    int was_overdue = 0;
    int seq = 0;
};

class scenario_requests_t {
public:
    const request_cleared_snapshot_t& last_cleared() const { return _last_cleared; }

    // Emit factual close for scripts (ok/late/refuse policy stays in scripts).
    void emit_cleared(const event_ph_t& event, bool fulfilled, bool defeated = false);

    void dispatch(int index);
    // Dispatch by event_id (finds visible slot). Returns false if not visible/active.
    bool dispatch_event(int event_id);

    int active_count() const;
    void handle(event_ph_t& event, int caller_event_id, e_event_action& next_action);
    void activate(event_ph_t& event);

    // The empire route of the request city, -1 without one.
    int route(const event_ph_t& e) const;
    // OG event_helpers.c scenario_event_travel_months for a request; 0 without a route.
    int travel_months(const event_ph_t& e) const;

    scenario_request visible_at(int index) const;
    std::vector<scenario_request> visible() const;
    bool can_comply(const scenario_request& request) const;

private:
    static scenario_request request_from_event(const event_ph_t& event);
    static int request_pharaoh_shift(const event_ph_t& event);
    static void request_post(const event_ph_t& event, int caller_event_id, int body_p);
    static bool request_can_comply(const event_ph_t& event);
    void request_check_compliance(event_ph_t& event);
    void request_dispatched(event_ph_t& event);
    void request_active(event_ph_t& event, int caller_event_id);
    int request_travel_months_or_default(const event_ph_t& e) const;
    static int request_months_to_deadline(const event_ph_t& e);
    static int troops_losses_by_surplus(int percent);
    static bool troops_request_won(const event_ph_t& e);
    static void troops_request_finish(event_ph_t& e);
    void troops_request_months_up(event_ph_t& e);
    static void troops_request_post(const event_ph_t& e, int phrase_offset);
    void troops_request_waiting(event_ph_t& e, int months) const;
    static void troops_request_returning(event_ph_t& e);
    void troops_request_process(event_ph_t& e);
    static void troops_request_start(event_ph_t& e);

    request_cleared_snapshot_t _last_cleared;
};

scenario_requests_t& scenario_requests();
