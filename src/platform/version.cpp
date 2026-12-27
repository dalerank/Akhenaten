#include "version.hpp"

#include "build_info.h"
#include "core/version.h"
#include "platform.h"

xstring get_version() {
    static const xstring version = [] {
        xstring v;
        v.printf("%u.%u.%u b%u %s %s %s", GAME_VERSION_MAJOR, GAME_VERSION_MINOR, GAME_VERSION_REVSN, GAME_BUILD_NUMBER,
          GAME_BUILD_DATE, GAME_BUILD_TIME, GAME_PLATFORM_NAME);
        return v;
    }();
    return version;
}
