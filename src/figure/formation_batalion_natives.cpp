#include "figure/formation.h"

#include "core/script_native.h"
#include "core/profiler.h"

void __formation_batalion_idx_return_to_fort(int legion_insdex) {
    int formation_id = formations().get_battalion_id_from_index(legion_insdex + 1);
    formation* m = formations().get(formation_id);
    if (!m->in_distant_battle) {
        m->return_home();
    }
}
ANK_FUNCTION(__formation_batalion_idx_return_to_fort)

void __formation_batalion_idx_set_empire_service(int legion_insdex, bool value) {
    int formation_id = formations().get_battalion_id_from_index(legion_insdex + 1);
    formation* m = formations().get(formation_id);
    m->empire_service = value;
    formations().calculate_figures();
}
ANK_FUNCTION(__formation_batalion_idx_set_empire_service)