#include "content/mods.h"

#include "core/profiler.h"
#include "core/vfs/file_manager.h"
#include "js/js_game.h"

int __mods_count() {
    return (int)mods_manager().entries().size();
}
ANK_FUNCTION(__mods_count)

pcstr __mods_name(int index) {
    int i = 0;
    for (auto& p : mods_manager().entries()) {
        if (i == index)
            return p->name.c_str();
        ++i;
    }
    return "";
}
ANK_FUNCTION_1(__mods_name)

xstring __mods_unpack_scripts() { return vfs::platform_unpack_scripts(); } ANK_FUNCTION(__mods_unpack_scripts)

pcstr __mods_display_name(pcstr mod_id) {
    return mods_manager().info(mod_id).name.c_str();
}
ANK_FUNCTION_1(__mods_display_name)
bool __mods_downloaded(pcstr mod_id) {
    return mods_manager().info(mod_id).downloaded;
}
ANK_FUNCTION_1(__mods_downloaded)
int __mods_download_progress(pcstr mod_id) {
    return mods_manager().info(mod_id).download_progress;
}
ANK_FUNCTION_1(__mods_download_progress)
bool __mods_enabled(pcstr mod_id) {
    return mods_manager().info(mod_id).enabled;
}
ANK_FUNCTION_1(__mods_enabled)
bool __mods_broken(pcstr mod_id) {
    return mods_manager().info(mod_id).broken;
}
ANK_FUNCTION_1(__mods_broken)

void __mods_download_mod_async(pcstr mod_id) {
    mods_manager().download_mod_async(mod_id);
}
ANK_FUNCTION_1(__mods_download_mod_async)
void __mods_download_info_async() {
    mods_manager().download_info_async();
}
ANK_FUNCTION(__mods_download_info_async)
void __mods_toggle(pcstr mod_id) {
    mods_manager().toggle(mod_id);
}
ANK_FUNCTION_1(__mods_toggle)
void __mods_remount() {
    mods_manager().remount();
}
ANK_FUNCTION(__mods_remount)
bool __mods_inupdate() {
    return mods_manager().in_update();
}
ANK_FUNCTION(__mods_inupdate)