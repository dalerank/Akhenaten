#pragma once

// Every native registered from a file that includes this header first exists only for the das tests.
#ifdef ANK_TEST_NATIVES
#error "das/test/test_natives.h must be the first include of a test-binding file"
#endif
#define ANK_TEST_NATIVES true

#include "figure/figure_type.h"
#include "core/script_native.h"

// Bindings that other test-binding files also call directly.
int __test_count_figures(e_figure_type type);
