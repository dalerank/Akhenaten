#pragma once

#include "core/bstring.h"

struct das_vm_t {
    int run_file(pcstr path);
};

das_vm_t& das_vm();
