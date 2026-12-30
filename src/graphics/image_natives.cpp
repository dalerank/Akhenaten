#include "graphics/imagepak_holder.h"

#include "core/log.h"
#include "core/profiler.h"
#include "core/xstring.h"
#include "core/script_native.h"

static bool __image_request_pak(e_pack pack) {
    return images().request(pack);
}
ANK_FUNCTION(__image_request_pak)
