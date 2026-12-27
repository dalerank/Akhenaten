#pragma once

#include "graphics/elements/ui.h"
#include "core/typename.h"
#include "core/log.h"
#include "city/constants.h"
#include "window/autoconfig_window.h"

using advisor_window = autoconfig_window;

struct advisors_state {
    e_advisor last_shown = ADVISOR_LABOR;
};
advisors_state& advisors();

template<typename T>
using advisor_window_t = autoconfig_window_t<T>;