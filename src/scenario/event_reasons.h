#pragma once

#include "core/xstring.h"
#include "scenario/event_phrases.h"
#include "scenario/scenario_event_manager.h"

#include <array>
#include <vector>

struct event_reasons_t {
    static constexpr int follow_ups_count = 36;

    struct event_kind_t {
        e_event_type type = EVENT_TYPE_NONE;
        int variant = 0;

        static event_kind_t of(const event_ph_t& event);
        bool operator==(const event_kind_t& other) const { return type == other.type && variant == other.variant; }
    };

    void clear();
    void add_follow_up(int id, const xstring& hint, event_kind_t kind, e_phrase_message text);
    void add_outcome(const xstring& hint, event_kind_t kind, e_event_action action, e_phrase_message text,
      const std::vector<int>& choices);

    uint16_t phrase(const event_ph_t& cause, e_event_action action, const event_ph_t& follow_up) const;

    void set_cause(const event_ph_t& event, e_event_action action);
    void clear_cause() { cause = {}; }
    uint16_t cause_tag() const { return cause.event.tag_id; }
    void explain(event_ph_t& follow_up) const;

private:
    struct texts_t {
        static constexpr int variants_count = 3;
        std::array<std::array<uint16_t, variants_count>, 2> by_sender = {};

        bool read(e_phrase_message text);
        uint16_t of(const event_ph_t& event, int variant) const {
            return by_sender[event.sender_faction != 0][variant];
        }
    };
    struct follow_up_t {
        event_kind_t kind;
        texts_t texts;
    };
    struct outcome_t {
        event_kind_t kind;
        e_event_action action = EVENT_ACTION_NONE;
        texts_t texts;
        std::array<e_event_reason, follow_ups_count> choices = {};
    };

    struct cause_t {
        event_ph_t event = {};
        e_event_action action = EVENT_ACTION_NONE;
    };

    const follow_up_t* find_follow_up(event_kind_t kind) const;
    const outcome_t* find_outcome(event_kind_t kind, e_event_action action) const;

    std::array<follow_up_t, follow_ups_count> follow_ups;
    std::vector<outcome_t> outcomes;
    cause_t cause;
};

event_reasons_t& event_reasons();
