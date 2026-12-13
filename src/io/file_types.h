#pragma once

#include "core/vfs/vfs.h"

enum file_type { FILE_TYPE_SAVED_GAME = 0, FILE_TYPE_SCENARIO = 1 };

struct file_type_data {
    char extension[4];
    vfs::path last_loaded_file;
};

struct file_types_t {
    file_type_data saved_game = {"sav"};
    file_type_data saved_game_expanded = {"svx"};
    file_type_data map_file = {"map"};

    file_type_data& of(file_type t) { return t == FILE_TYPE_SCENARIO ? map_file : saved_game; }
};

file_types_t& file_types();
