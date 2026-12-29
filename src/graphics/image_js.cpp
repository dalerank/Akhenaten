#include "graphics/imagepak_holder.h"

#include "core/log.h"
#include "core/profiler.h"
#include "core/xstring.h"
#include "js/js_game.h"
#include "js/js.h"
#include "mujs/mujs.h"

static bool __image_request_pak(e_pack pack) {
    return images().request(pack);
}
ANK_FUNCTION_1(__image_request_pak)

static bool __image_pak_is_loaded(js_State *J) {
    if (J->isstring(1)) {
        xstring name = js_toxstring(J, 1);
        return images().is_loaded(images().find_pak(name));
    }

    if (J->isnumber(1) || J->iscnumber(1)) {
        return images().is_loaded(static_cast<int>(js_tonumber(J, 1)));
    }

    logs::warn("VFS: pak-queue: __image_pak_is_loaded expects id or name");
    return false;
}
ANK_FUNCTION_RAW(__image_pak_is_loaded)
