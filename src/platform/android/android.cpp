#include "android.h"

#include "core/bstring.h"
#include "core/vfs/dir.h"
#include "core/vfs/vfs.h"
#include "platform/android/asset_handler.h"
#include "platform/android/jni.h"
#include "core/vfs/file_manager.h"

#include <SDL.h>
#include <string.h>

static volatile int has_directory;
static bstring1024 selected_path;

static const char *get_pharaoh_path()
{
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "getPharaohPath", "(L" CLASS_AKHENATEN_ACTIVITY ";)Ljava/lang/String;", &handler)) {
        jni_destroy_function_handler(&handler);
        return NULL;
    }

    jobject result = handler.env->CallStaticObjectMethod(handler.nclass, handler.method, handler.activity);
    const char *temp_path = handler.env->GetStringUTFChars((jstring) result, NULL);
    selected_path = temp_path;
    handler.env->ReleaseStringUTFChars((jstring) result, temp_path);
    handler.env->DeleteLocalRef(result);

    jni_destroy_function_handler(&handler);

    return !selected_path.empty() ? selected_path.c_str() : nullptr;
}

const char *android_show_pharaoh_path_dialog(int again)
{
    if (!again) {
        const char *selected = get_pharaoh_path();
        if (selected && *selected) {
            return selected;
        }
    }

    jni_function_handler handler;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "showDirectorySelection", "(Z)V", &handler)) {
        handler.env->CallVoidMethod(handler.activity, handler.method, again ? JNI_TRUE : JNI_FALSE);
    }
    jni_destroy_function_handler(&handler);

    has_directory = 0;

    while (!has_directory) {
        SDL_WaitEventTimeout(NULL, 2000);
    }

    const char *selected = get_pharaoh_path();
    return selected ? selected : "";
}

bool android_has_other_engine() {
    jni_function_handler handler;
    bool result = false;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "hasOtherEngine", "()Z", &handler)) {
        result = handler.env->CallBooleanMethod(handler.activity, handler.method) == JNI_TRUE;
    }
    jni_destroy_function_handler(&handler);
    return result;
}

bool android_switch_engine() {
    const char* folder = get_pharaoh_path();
    jni_function_handler handler;
    bool result = false;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "switchEngine", "(Ljava/lang/String;)Z", &handler)) {
        jstring jfolder = handler.env->NewStringUTF(folder ? folder : "");
        result = handler.env->CallBooleanMethod(handler.activity, handler.method, jfolder) == JNI_TRUE;
        handler.env->DeleteLocalRef(jfolder);
    }
    jni_destroy_function_handler(&handler);
    return result;
}

float android_get_screen_density()
{
    jni_function_handler handler;
    float result = 1.0f;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "getScreenDensity", "()F", &handler)) {
        result = (float) handler.env->CallFloatMethod(handler.activity, handler.method);
    }
    jni_destroy_function_handler(&handler);
    return result;
}

void android_clear_startup_log()
{
    jni_function_handler handler;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "clearStartupLog", "()V", &handler)) {
        handler.env->CallVoidMethod(handler.activity, handler.method);
    }
    jni_destroy_function_handler(&handler);
}

void android_append_startup_log(const char *message)
{
    if (!message) {
        return;
    }

    jni_function_handler handler;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "appendStartupLog", "(Ljava/lang/String;)V", &handler)) {
        jstring jmessage = handler.env->NewStringUTF(message);
        handler.env->CallVoidMethod(handler.activity, handler.method, jmessage);
        handler.env->DeleteLocalRef(jmessage);
    }
    jni_destroy_function_handler(&handler);
}

void android_set_startup_log_visible(int visible)
{
    jni_function_handler handler;
    if (jni_get_method_handler(CLASS_AKHENATEN_ACTIVITY, "setStartupLogVisible", "(Z)V", &handler)) {
        handler.env->CallVoidMethod(handler.activity, handler.method, visible ? JNI_TRUE : JNI_FALSE);
    }
    jni_destroy_function_handler(&handler);
}

int android_get_file_descriptor(const char *filename, const char *mode)
{
    int result = 0;
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "openFileDescriptor",
        "(L" CLASS_AKHENATEN_ACTIVITY ";Ljava/lang/String;Ljava/lang/String;)I", &handler)) {
        jni_destroy_function_handler(&handler);
        return 0;
    }
    jstring jfilename = handler.env->NewStringUTF(filename);
    jstring jmode = handler.env->NewStringUTF(mode);
    result = (int) handler.env->CallStaticIntMethod(handler.nclass, handler.method, handler.activity, jfilename, jmode);
    handler.env->DeleteLocalRef(jfilename);
    handler.env->DeleteLocalRef(jmode);
    jni_destroy_function_handler(&handler);

    return result;
}

void *android_open_asset(const char *asset, const char *mode)
{
    // Prefer direct APK assets for engine data paths (data/, Data/).
    void *apk = asset_handler_open_apk_asset(asset, mode);
    if (apk) {
        return apk;
    }
    return asset_handler_open_asset(asset, mode);
}

int android_set_base_path(const char *path)
{
    int result = 0;
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "setBaseUri", "(Ljava/lang/String;)I", &handler)) {
        jni_destroy_function_handler(&handler);
        return 0;
    }
    jstring jpath = handler.env->NewStringUTF(path);
    result = (int) handler.env->CallStaticIntMethod(handler.nclass, handler.method, jpath);
    handler.env->DeleteLocalRef(jpath);
    jni_destroy_function_handler(&handler);

    return result;
}

pcstr ASSETS_DIRECTORY = "Assets";
int android_get_directory_contents(const char *dir, int type, const char *extension, int (*callback)(const char *))
{
    if (strncmp(dir, ASSETS_DIRECTORY, strlen(ASSETS_DIRECTORY)) == 0) {
        return asset_handler_get_directory_contents(dir + strlen(ASSETS_DIRECTORY), type, extension, callback);
    }
    jni_function_handler handler;
    jni_function_handler get_name;
    jni_function_handler get_last_modified_time;

    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "getDirectoryFileList",
        "(L" CLASS_AKHENATEN_ACTIVITY ";Ljava/lang/String;ILjava/lang/String;)[L" CLASS_FILE_MANAGER "$FileInfo;", &handler)) {
        jni_destroy_function_handler(&handler);
        return vfs::LIST_ERROR;
    }
    if (!jni_get_method_handler(CLASS_FILE_MANAGER "$FileInfo", "getName", "()Ljava/lang/String;", &get_name)) {
        jni_destroy_function_handler(&get_name);
        jni_destroy_function_handler(&handler);
        return vfs::LIST_ERROR;
    }
    if (!jni_get_method_handler(CLASS_FILE_MANAGER "$FileInfo", "getModifiedTime", "()J", &get_last_modified_time)) {
        jni_destroy_function_handler(&get_last_modified_time);
        jni_destroy_function_handler(&get_name);
        jni_destroy_function_handler(&handler);
        return vfs::LIST_ERROR;
    }

    jstring jdir = handler.env->NewStringUTF(dir);
    jstring jextension = handler.env->NewStringUTF(extension);
    jobjectArray result = (jobjectArray) handler.env->CallStaticObjectMethod(handler.nclass, handler.method, handler.activity, jdir, type, jextension);
    handler.env->DeleteLocalRef(jdir);
    handler.env->DeleteLocalRef(jextension);
    int match = vfs::LIST_NO_MATCH;
    int len = handler.env->GetArrayLength(result);
    for (int i = 0; i < len; ++i) {
        jobject jfile_info = (jobject) handler.env->GetObjectArrayElement(result, i);
        jstring jfilename = (jstring) handler.env->CallObjectMethod(jfile_info, get_name.method);
        const char *filename = handler.env->GetStringUTFChars(jfilename, NULL);
        long last_modified = (long) handler.env->CallLongMethod(jfile_info, get_last_modified_time.method);
        match = callback(filename);
        handler.env->ReleaseStringUTFChars((jstring) jfilename, filename);
        handler.env->DeleteLocalRef(jfilename);
        handler.env->DeleteLocalRef(jfile_info);
        if (match == vfs::LIST_MATCH) {
            break;
        }
    }
    handler.env->DeleteLocalRef(result);
    jni_destroy_function_handler(&get_last_modified_time);
    jni_destroy_function_handler(&get_name);
    jni_destroy_function_handler(&handler);
    return match;
}

int android_remove_file(const char *filename)
{
    int result = 0;
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "deleteFile",
        "(L" CLASS_AKHENATEN_ACTIVITY ";Ljava/lang/String;)Z", &handler)) {
        jni_destroy_function_handler(&handler);
        return 0;
    }
    jstring jfilename = handler.env->NewStringUTF(filename);
    result = (int) handler.env->CallStaticBooleanMethod(handler.nclass, handler.method, handler.activity, jfilename);
    handler.env->DeleteLocalRef(jfilename);
    jni_destroy_function_handler(&handler);

    return result;
}

bool android_rename_file(const char *from, const char *to)
{
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "renameFile",
        "(L" CLASS_AKHENATEN_ACTIVITY ";Ljava/lang/String;Ljava/lang/String;)Z", &handler)) {
        jni_destroy_function_handler(&handler);
        return false;
    }
    jstring jfrom = handler.env->NewStringUTF(from ? from : "");
    jstring jto = handler.env->NewStringUTF(to ? to : "");
    jboolean result = handler.env->CallStaticBooleanMethod(handler.nclass, handler.method, handler.activity, jfrom, jto);
    handler.env->DeleteLocalRef(jfrom);
    handler.env->DeleteLocalRef(jto);
    jni_destroy_function_handler(&handler);

    return result != 0;
}

int android_create_directories(const char *path)
{
    int result = 0;
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "createDirectories",
        "(L" CLASS_AKHENATEN_ACTIVITY ";Ljava/lang/String;)Z", &handler)) {
        jni_destroy_function_handler(&handler);
        return 0;
    }
    jstring jpath = handler.env->NewStringUTF(path ? path : "");
    result = (int) handler.env->CallStaticBooleanMethod(handler.nclass, handler.method, handler.activity, jpath);
    handler.env->DeleteLocalRef(jpath);
    jni_destroy_function_handler(&handler);

    return result;
}

int android_remove_directory(const char *path)
{
    int result = 0;
    jni_function_handler handler;
    if (!jni_get_static_method_handler(CLASS_FILE_MANAGER, "deleteDirectory",
        "(L" CLASS_AKHENATEN_ACTIVITY ";Ljava/lang/String;)Z", &handler)) {
        jni_destroy_function_handler(&handler);
        return 0;
    }
    jstring jpath = handler.env->NewStringUTF(path ? path : "");
    result = (int) handler.env->CallStaticBooleanMethod(handler.nclass, handler.method, handler.activity, jpath);
    handler.env->DeleteLocalRef(jpath);
    jni_destroy_function_handler(&handler);

    return result;
}

extern "C" JNIEXPORT void JNICALL Java_com_github_dalerank_akhenaten_AkhenatenMainActivity_gotDirectory(JNIEnv *env, jobject thiz)
{
    has_directory = 1;
}

