#include "figure_shipwreck.h"

#include "core/archive.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_shipwreck);

void figure_shipwreck::create(tile2i tile) {
    das_vm().script_call("spawn_shipwreck", {bvariant(tile)});
}
