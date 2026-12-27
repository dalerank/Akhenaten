#pragma once

#include "core/tokenum.h"

enum e_climate : int { CLIMATE_CENTRAL = 0, CLIMATE_NORTHERN = 1, CLIMATE_DESERT = 2, CLIMATE_MAX };
using e_climate_tokens_t = token_holder<e_climate, CLIMATE_CENTRAL, CLIMATE_MAX>;
