#include "editor/editor.h"

#include "city/city_fog_of_war.h"
#include "core/vfs/vfs.h"
#include "core/xvalue.h"

#define MAX_EDITOR_FILES 9

static const char EDITOR_FILES[MAX_EDITOR_FILES][32] = {"c3_map.eng",
                                                        "c3_map_mm.eng",
                                                        "c3map.sg2",
                                                        "c3map.555",
                                                        "c3map_north.sg2",
                                                        "c3map_north.555",
                                                        "c3map_south.sg2",
                                                        "c3map_south.555",
                                                        "map_panels.555"};

struct editor_state_t {
    int active = 0;
};

int editor_is_present(void) {
    for (int i = 0; i < MAX_EDITOR_FILES; i++) {
        if (!vfs::file_exists(EDITOR_FILES[i]))
            return 0;
    }
    return 1;
}

void editor_set_active(int active) {
    xvalue<editor_state_t>::ref().active = active;
    city_fog_of_war().set_editor(active != 0);
}

int editor_is_active(void) {
    return xvalue<editor_state_t>::ref().active;
}
