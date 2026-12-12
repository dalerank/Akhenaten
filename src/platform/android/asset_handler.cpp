#include "asset_handler.h"

#include "core/bstring.h"
#include "core/vfs/vfs.h"
#include "platform/android/android.h"
#include "platform/android/jni.h"
#include "core/vfs/file_manager.h"
#include "core/xvalue.h"

#include "android/asset_manager.h"
#include "android/asset_manager_jni.h"

#include <SDL.h>
#include <stdio.h>
#include <string.h>

static const char* ASSETS_DIR_NAME = "Assets";

enum { ASSETS_LOCATION_NONE = 0, ASSETS_LOCATION_DIRECTORY = 1, ASSETS_LOCATION_APK = 2 };

struct android_assets_t {
    int location = ASSETS_LOCATION_NONE;
    jobject java_asset_manager = nullptr;
    AAssetManager* asset_manager = nullptr;
};

static android_assets_t& android_assets() {
    return xvalue<android_assets_t>::ref();
}

static int assets_directory_found(const char *dummy, long unused)
{
    return vfs::LIST_MATCH;
}

static void determine_assets_location(void)
{
    //if (android_get_directory_contents(ASSETS_DIR_NAME, TYPE_DIR, "images", assets_directory_found) == LIST_MATCH) {
    android_assets().location = ASSETS_LOCATION_DIRECTORY;
    //} else {
    //   assets_location = ASSETS_LOCATION_APK;
    //}
}

static AAssetManager *get_asset_manager(void)
{
    auto& assets = android_assets();
    if (assets.asset_manager) {
        return assets.asset_manager;
    }
    jni_function_handler handler;
    if (jni_get_method_handler(0, "getAssets", "()Landroid/content/res/AssetManager;", &handler)) {
        jobject local_asset_manager = (jobject) handler.env->CallObjectMethod(handler.activity, handler.method);
        assets.java_asset_manager = (jobject)handler.env->NewGlobalRef(local_asset_manager);
        assets.asset_manager = AAssetManager_fromJava(handler.env, assets.java_asset_manager);
        if (!assets.asset_manager) {
            handler.env->DeleteGlobalRef(assets.java_asset_manager);
        }
    }
    jni_destroy_function_handler(&handler);
    return assets.asset_manager;
}

// Mask AAsset handler as file pointer
// Courtesy of http://www.50ply.com/blog/2013/01/19/loading-compressed-android-assets-with-file-pointer/
static int asset_read(void *asset, char *buf, int size)
{
    return AAsset_read((AAsset *) asset, buf, size);
}

static fpos_t asset_seek(void *asset, fpos_t offset, int whence)
{
    return AAsset_seek((AAsset *) asset, offset, whence);
}

static int asset_close(void *asset)
{
    AAsset_close((AAsset *) asset);
    return 0;
}

void *asset_handler_open_apk_asset(const char *asset_name, const char *mode)
{
    if (!asset_name || !*asset_name || !mode || !strchr(mode, 'r') || strchr(mode, 'w') || strchr(mode, 'a')) {
        return 0;
    }

    if (!get_asset_manager()) {
        return 0;
    }

    // APK assets are rooted at assets/; accept optional leading "./"
    const char *path = asset_name;
    if (path[0] == '.' && (path[1] == '/' || path[1] == '\\')) {
        path += 2;
    }
    while (*path == '/' || *path == '\\') {
        ++path;
    }

    AAsset *asset = AAssetManager_open(get_asset_manager(), path, AASSET_MODE_STREAMING);
    return asset ? funopen(asset, asset_read, 0, asset_seek, asset_close) : 0;
}

void *asset_handler_open_asset(const char *asset_name, const char *mode)
{
    static bstring256 location;
    location = bstring256(ASSETS_DIR_NAME, "/");

    if (android_assets().location == ASSETS_LOCATION_NONE) {
        determine_assets_location();
    }

    switch (android_assets().location) {
    case ASSETS_LOCATION_DIRECTORY: {
        location.append_fmt("%s", asset_name);
        int fd = android_get_file_descriptor(location, mode);
        if (!fd) {
            return asset_handler_open_apk_asset(asset_name, mode);
        }
        return fdopen(fd, mode);
    }
        case ASSETS_LOCATION_APK:
            return asset_handler_open_apk_asset(asset_name, mode);
        default:
            return 0;
        }
}

int asset_handler_get_directory_contents(const char *dir_name, int type, const char *extension, int (*callback)(const char *))
{
    if (*dir_name == '\\' || *dir_name == '/') {
        dir_name++;
    }
    if (android_assets().location == ASSETS_LOCATION_NONE) {
        determine_assets_location();
    }
    if (android_assets().location == ASSETS_LOCATION_DIRECTORY) {
        bstring256 full_path(ASSETS_DIR_NAME, "/", dir_name);
        return android_get_directory_contents(full_path, type, extension, callback);
    }
    AAssetManager *manager = get_asset_manager();
    if (!manager) {
        return vfs::LIST_ERROR;
    }
    AAssetDir *dir = AAssetManager_openDir(manager, dir_name);
    int match = vfs::LIST_NO_MATCH;
    const char *asset_name = 0;
    while ((asset_name = AAssetDir_getNextFileName(dir))) {
        const char *asset_extension = strrchr(asset_name, '.');
        if (asset_extension && strcmp(asset_extension + 1, extension) == 0) {
            match = callback(asset_name);
        }
        if (match == vfs::LIST_MATCH) {
            break;
        }
    }
    AAssetDir_close(dir);
    return match;
}

extern "C" JNIEXPORT void JNICALL Java_com_github_dalerank_akhenaten_AkhenatenMainActivity_releaseAssetManager(JNIEnv *env, jobject thiz)
{
    if (android_assets().asset_manager) {
        JNIEnv *env = (JNIEnv *)SDL_AndroidGetJNIEnv();
        env->DeleteGlobalRef(android_assets().java_asset_manager);
        android_assets().asset_manager = 0;
    }
}
