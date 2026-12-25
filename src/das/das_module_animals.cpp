#include "daScript/daScript.h"
#include "daScript/ast/ast_handle.h"

#include "das/das_types.h"
#include "grid/terrain.h"

void das_bind_animals(das::Module& module, das::ModuleLibrary& lib) {
    using namespace das;

    addConstant(module, "TERRAIN_IMPASSABLE_ANTELOPE", (int32_t)TERRAIN_IMPASSABLE_ANTELOPE);
}
