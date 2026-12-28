#include "platform/program_path.h"

#include "platform/platform.h"

#if defined(GAME_PLATFORM_WIN)
#include <windows.h>
#elif defined(GAME_PLATFORM_MACOSX) && !defined(GAME_PLATFORM_IOS)
#include <mach-o/dyld.h>
#endif

namespace fs = std::filesystem;

fs::path platform_program_path() {
#if defined(GAME_PLATFORM_WIN)
    wchar_t buffer[32768];
    const DWORD length = GetModuleFileNameW(nullptr, buffer, (DWORD)(sizeof(buffer) / sizeof(buffer[0])));
    if (length == 0 || length >= sizeof(buffer) / sizeof(buffer[0])) {
        return {};
    }
    return fs::path(std::wstring(buffer, length));
#elif defined(GAME_PLATFORM_LINUX)
    std::error_code ec;
    fs::path path = fs::read_symlink("/proc/self/exe", ec);
    return ec ? fs::path() : path;
#elif defined(GAME_PLATFORM_MACOSX) && !defined(GAME_PLATFORM_IOS)
    char buffer[4096] = {0};
    uint32_t size = sizeof(buffer);
    if (_NSGetExecutablePath(buffer, &size) != 0) {
        return {};
    }
    std::error_code ec;
    fs::path path = fs::canonical(buffer, ec);
    return ec ? fs::path(buffer) : path;
#else
    return {};
#endif
}
