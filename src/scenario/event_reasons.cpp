#include "event_reasons.h"

#include "core/log.h"
#include "das/das_vm.h"

#include <algorithm>
#include <string>

static event_reasons_t event_reasons_table;

event_reasons_t& event_reasons() {
    return event_reasons_table;
}

static das_table_reset reset_event_reasons([] { event_reasons().clear(); });

event_reasons_t::event_kind_t event_reasons_t::event_kind_t::of(const event_ph_t& event) {
    switch (event.type) {
    case EVENT_TYPE_REQUEST:
    case EVENT_TYPE_CITY_STATUS_CHANGE:
    case EVENT_TYPE_MESSAGE:
        return {event.type, event.subtype};
    case EVENT_TYPE_INVASION:
        return {event.type, event.item.value};
    default:
        return {event.type, 0};
    }
}

bool event_reasons_t::texts_t::read(e_phrase_message text) {
    static constexpr std::array<char, 2> senders = {'C', 'P'};
    const pcstr first = e_phrase_message_tokens.name(text);
    std::string name = first ? first : "";
    const size_t end = name.size();
    if (end < 4 || name.compare(end - 2, 2, "_A") != 0) {
        return false;
    }
    const bool has_sender = name.compare(end - 4, 2, "_P") == 0;
    for (size_t sender = 0; sender < senders.size(); sender++) {
        if (has_sender) {
            name[end - 3] = senders[sender];
        }
        for (int variant = 0; variant < variants_count; variant++) {
            name[end - 1] = (char)('A' + variant);
            const auto& tokens = e_phrase_message_tokens.values;
            const auto it
              = std::find_if(tokens.begin(), tokens.end() - 1, [&](const token& t) { return name == t.name; });
            if (it == tokens.end() - 1) {
                return false;
            }
            by_sender[sender][variant] = (uint16_t)it->id;
        }
    }
    return true;
}

void event_reasons_t::clear() {
    follow_ups = {};
    outcomes.clear();
    clear_cause();
}

void event_reasons_t::add_follow_up(int id, const xstring& hint, event_kind_t kind, e_phrase_message text) {
    texts_t texts;
    if (id < 0 || id >= follow_ups_count || !texts.read(text)) {
        logs::error("[events] follow-up %d \"%s\" ignored: a wrong id or text", id, hint.c_str());
        return;
    }
    follow_ups[id] = {kind, texts};
}

void event_reasons_t::add_outcome(const xstring& hint, event_kind_t kind, e_event_action action, e_phrase_message text,
  const std::vector<int>& choices) {
    outcome_t outcome{kind, action};
    const auto wrong
      = [](int choice) { return choice < 0 || choice > EVENT_REASON_SPECIFIC - EVENT_REASON_DIRECT_RESULT; };
    if (choices.size() != outcome.choices.size() || std::any_of(choices.begin(), choices.end(), wrong)
        || !outcome.texts.read(text)) {
        logs::error("[events] reasons \"%s\" ignored: a wrong text or not %d choices", hint.c_str(), follow_ups_count);
        return;
    }
    std::transform(choices.begin(), choices.end(), outcome.choices.begin(),
      [](int choice) { return (e_event_reason)(EVENT_REASON_DIRECT_RESULT + choice); });
    outcomes.push_back(outcome);
}

const event_reasons_t::follow_up_t* event_reasons_t::find_follow_up(event_kind_t kind) const {
    const auto it
      = std::find_if(follow_ups.begin(), follow_ups.end(), [&](const follow_up_t& row) { return row.kind == kind; });
    return it == follow_ups.end() ? nullptr : &*it;
}

const event_reasons_t::outcome_t* event_reasons_t::find_outcome(event_kind_t kind, e_event_action action) const {
    const auto it = std::find_if(outcomes.begin(), outcomes.end(),
      [&](const outcome_t& row) { return row.kind == kind && row.action == action; });
    return it == outcomes.end() ? nullptr : &*it;
}

uint16_t event_reasons_t::phrase(const event_ph_t& cause, e_event_action action, const event_ph_t& follow_up) const {
    if (action <= EVENT_ACTION_NONE || action >= EVENT_ACTION_MAX) {
        return 0;
    }
    const outcome_t* outcome = find_outcome(event_kind_t::of(cause), action);
    const follow_up_t* next = find_follow_up(event_kind_t::of(follow_up));
    e_event_reason reason = cause.outcome_reasons[action];
    if (reason == EVENT_REASON_AUTOMATIC) {
        reason = outcome && next ? outcome->choices[next - follow_ups.data()] : EVENT_REASON_DIRECT_RESULT;
    }
    if (reason >= EVENT_REASON_NO_CAUSE) {
        return next ? next->texts.of(follow_up, reason - EVENT_REASON_NO_CAUSE) : 0;
    }
    return outcome ? outcome->texts.of(cause, reason - EVENT_REASON_DIRECT_RESULT) : 0;
}

void event_reasons_t::set_cause(const event_ph_t& event, e_event_action action) {
    cause = {event, action};
}

void event_reasons_t::explain(event_ph_t& follow_up) const {
    if (cause.action == EVENT_ACTION_NONE) {
        return;
    }
    follow_up.parent_phrase = phrase(cause.event, cause.action, follow_up);
    follow_up.remember_cause(cause.event);
    if (cause.event.tag_id) {
        follow_up.parent_id = cause.event.event_id;
    }
}
