#pragma once

#include "core/bstring.h"

#include <cstdio>
#include <string>

struct capture_file {
    FILE* file = nullptr;
    std::string path;

    static capture_file create(pcstr name_format);
    void notify(pcstr text_key) const;
};
