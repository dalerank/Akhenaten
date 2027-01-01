#include "das/das_script.h"

#include "daScript/simulate/fs_file_info.h"

#include "cmrc/cmrc.hpp"
#include "content/mods.h"
#include "core/log.h"
#include "das/das_debugger.h"
#include "das/das_profiler.h"
#include "das/das_test.h"
#include "das/das_types.h"
#include "das/das_value.h"

#include <algorithm>
#include <cstring>
#include <filesystem>
#include <system_error>

CMRC_DECLARE(akhenaten_das);
CMRC_DECLARE(akhenaten_das_scripts);

namespace {

    constexpr const char* game_scripts_folder = "das_scripts";
    constexpr const char* game_scripts_root = das_mod_files::scripts_root;
    constexpr const char* script_events_file = "das_scripts/script_events.das";
    constexpr const char* mcp_scripts = "das_scripts/mcp/";
    constexpr const char* test_events_file = "/test_events.das";

    class das_embedded_fs : public das::AnyFileSystem {
    public:
        das_embedded_fs(std::string path_prefix, cmrc::embedded_filesystem files)
          : prefix(std::move(path_prefix)), embedded(files) {}

        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            if (file_name.compare(0, prefix.size(), prefix.c_str()) != 0) {
                return nullptr;
            }
            const std::string path(file_name.c_str() + prefix.size());
            if (!embedded.is_file(path)) {
                return nullptr;
            }
            const cmrc::file file = embedded.open(path);
            return new das::TextFileInfo(file.begin(), (uint32_t)file.size(), false);
        }

    private:
        std::string prefix;
        cmrc::embedded_filesystem embedded;
    };

    class das_events_fs : public das::AnyFileSystem {
    public:
        using source_t = const das::string& (*)();

        das_events_fs(std::string events_file, source_t events_source)
          : file(std::move(events_file)), source(events_source) {}

        static const das::string& game_events() {
            static const das::string text = das_script_events_source("script_events");
            return text;
        }

        static const das::string& test_events() {
            static const das::string text = das_script_events_source("test_events shared");
            return text;
        }

        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            if (file.compare(file_name.c_str()) != 0) {
                return nullptr;
            }
            return new das::TextFileInfo(source().c_str(), (uint32_t)source().size(), false);
        }

    private:
        std::string file;
        source_t source;
    };

    class das_folder_fs : public das::FsFileSystem {
    public:
        explicit das_folder_fs(std::string scripts_folder) : folder(std::move(scripts_folder)) {}

        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            const std::string prefix = game_scripts_root;
            if (file_name.compare(0, prefix.size(), prefix.c_str()) != 0) {
                return nullptr;
            }
            const std::string path = folder + "/" + (file_name.c_str() + prefix.size());
            return das::FsFileSystem::tryOpenFile(path.c_str());
        }

    private:
        std::string folder;
    };

    class das_mods_fs : public das::AnyFileSystem {
    public:
        das::FileInfo* tryOpenFile(const das::string& file_name) override {
            for (const char* list : {das_mod_files::game_modules, das_mod_files::window_modules}) {
                if (file_name == das::string(game_scripts_root) + list + ".das") {
                    return text_file(module_list(list));
                }
            }
            const std::string path = das_mod_files::path_in_mod(file_name);
            const mod_reader file = mods_manager().find_script(path.c_str(), true);
            return file.reader ? text_file({(const char*)file.reader->data(), (size_t)file.reader->size()}) : nullptr;
        }

    private:
        static std::string module_list(const char* name) {
            std::string text = std::string("module ") + name + "\n\n";
            for (const std::string& module : das_mod_files::modules(!strcmp(name, das_mod_files::window_modules))) {
                text += "require " + module + "\n";
            }
            return text;
        }

        static das::FileInfo* text_file(std::string_view text) {
            if (text.empty()) {
                return new das::TextFileInfo("", 0, false);
            }
            char* source = (char*)das_aligned_alloc16(text.size());
            memcpy(source, text.data(), text.size());
            return new das::TextFileInfo(source, (uint32_t)text.size(), true);
        }
    };

    class das_file_access : public das::FsFileAccess {
    public:
        das_file_access(pcstr scripts_folder, std::string tests_folder) : tests(std::move(tests_folder)) {
            addFileSystem(new das_embedded_fs(game_scripts_root, cmrc::akhenaten_das_scripts::get_filesystem()), true,
              false);
            if (scripts_folder && *scripts_folder) {
                addFileSystem(new das_folder_fs(scripts_folder), true, false);
            }
            addFileSystem(new das_mods_fs(), true, false);
            addFileSystem(new das_embedded_fs(daslib_prefix(), cmrc::akhenaten_das::get_filesystem()), true, false);
            addFileSystem(new das_events_fs(script_events_file, &das_events_fs::game_events), true, false);
            addFsRoot("game", game_scripts_folder);
            if (!tests.empty()) {
                addFileSystem(new das_events_fs(tests + test_events_file, &das_events_fs::test_events), true, false);
                addFsRoot("tests", tests.c_str());
            }
            addAutoRequiredModule("akhenaten");
            addAutoRequiredModule("math");
            addAutoRequiredModule("strings");
        }

        bool autoRequireIn(const das::string& file_name, bool is_dep) const override {
            return !is_dep || file_name.compare(0, strlen(game_scripts_root), game_scripts_root) == 0
                   || (!tests.empty() && file_name.compare(0, tests.size(), tests.c_str()) == 0);
        }

        bool isModuleAllowed(const das::string& module, const das::string& from) const override {
            static const std::set<das::string> open_to_mods = {"$", "akhenaten", "engine_natives", "math", "strings"};
            if (is_mod_file(from) && das::Module::require(module) && !open_to_mods.count(module)) {
                return false;
            }
            return !tests.empty() || !das_tests_t::is_test_module(module.c_str());
        }

        bool canBeRequired(const das::string& name, const das::string& from, bool) const override {
            static const std::set<das::string> open_to_mods
              = {"daslib/algorithm", "daslib/array_boost", "daslib/strings_boost"};
            if (!is_mod_file(from)) {
                return true;
            }
            if (name.compare(0, strlen("daslib/"), "daslib/") == 0) {
                return open_to_mods.count(name) != 0;
            }
            const std::filesystem::path file = getModuleInfo(name, from).fileName.c_str();
            return file.lexically_normal().generic_string().compare(0, strlen(mcp_scripts), mcp_scripts) != 0;
        }

        bool canModuleBeUnsafe(const das::string&, const das::string& file_name) const override {
            return !is_mod_file(file_name);
        }

        bool isOptionAllowed(const das::string& option, const das::string& from) const override {
            if (is_mod_file(from)) {
                return false;
            }
            const std::string prefix = daslib_prefix();
            if (from.compare(0, prefix.size(), prefix.c_str()) == 0) {
                return true;
            }
            return option != "persistent_heap" && option != "no_global_heap" && option != "no_global_variables"
                   && option != "no_global_variables_at_all";
        }

    private:
        static std::string daslib_prefix() { return std::string(das::getDasRoot().c_str()) + "/"; }
        static bool is_mod_file(const das::string& file_name) { return !das_mod_files::owner(file_name).empty(); }

        std::string tests;
    };

    class das_log_context : public das::Context {
    public:
        explicit das_log_context(uint32_t stack_size) : das::Context(stack_size) {}

        void to_out(const das::LineInfo*, int level, const char* message) override { log_lines(level, message); }

        void to_err(const das::LineInfo*, const char* message) override { log_lines(das::LogLevel::error, message); }

        static void log_lines(int level, const char* text) {
            std::string all = text ? text : "";
            size_t start = 0;
            while (start < all.size()) {
                size_t end = all.find('\n', start);
                if (end == std::string::npos) {
                    end = all.size();
                }
                const std::string line = all.substr(start, end - start);
                if (!line.empty()) {
                    if (level >= das::LogLevel::error) {
                        logs::error("[das] %s", line.c_str());
                    } else if (level >= das::LogLevel::warning) {
                        logs::warn("[das] %s", line.c_str());
                    } else {
                        logs::info("[das] %s", line.c_str());
                    }
                }
                start = end + 1;
            }
        }
    };

} // namespace

std::string das_mod_files::path_in_mod(const das::string& file) {
    const size_t root = strlen(scripts_root);
    return file.compare(0, root, scripts_root) == 0 ? std::string(folder) + (file.c_str() + root) : std::string();
}

std::vector<std::string> das_mod_files::modules(bool windows) {
    std::vector<std::string> found;
    for (const xstring& script : mods_manager().scripts_in(folder)) {
        const std::string path = script.c_str() + strlen(folder);
        const std::string part = path.substr(0, path.find('/') + 1);
        if (part.empty() || part == "missions/" || (part == "windows/") != windows
            || !vfs::file_has_extension(path.c_str(), "das")) {
            continue;
        }
        found.push_back(path.substr(0, path.rfind('.')));
    }
    return found;
}

xstring das_mod_files::owner(const das::string& file) {
    const std::string path = path_in_mod(file);
    return path.empty() ? xstring() : mods_manager().script_owner(path.c_str());
}

bool das_mod_files::blame(const das::string& file, pcstr reason) {
    const xstring mod = owner(file);
    return !mod.empty() && mods_manager().mark_broken(mod, reason);
}

das_script::das_script() = default;
das_script::~das_script() {
    if (ctx) {
        das_profiler().detach(*ctx);
    }
}

bool das_script::load(pcstr path, pcstr scripts_folder, uint32_t load_flags) {
    das::TextWriter tout;
    das::CodeOfPolicies policies;
    policies.no_global_variables = true;
    policies.no_global_heap = true;
    policies.persistent_heap = (load_flags & LOAD_PERSISTENT_HEAP) != 0;
    policies.no_fast_call = (load_flags & LOAD_TEST) != 0;

    auto t0 = das_clock::now();
    const std::string file = path;
    const std::string tests = (load_flags & LOAD_TEST) ? file.substr(0, file.find_last_of("/\\")) + "/das" : "";
    files = das::make_smart<das_file_access>(scripts_folder, tests);
    das_debugger().attach_to(policies, *files);
    das::ModuleCacheStream cached;
    if ((load_flags & LOAD_CACHED) && !das_debugger().is_on()) {
        cached = cache.open(path);
    }
    program = das::compileDaScript(path, files, tout, group, policies, cached);
    cache.close();
    const double compile_ms = ms_since(t0);
    if (program->failed()) {
        logs::error("[das] compile failed: %s", path);
        log_compile_output(tout);
        blame_mods();
        return false;
    }

    t0 = das_clock::now();
    if (ctx) {
        das_profiler().detach(*ctx);
    }
    ctx = std::make_unique<das_log_context>(program->getContextStackSize());
    if (!program->simulate(*ctx, tout)) {
        logs::error("[das] simulate failed: %s", path);
        log_compile_output(tout);
        return false;
    }
    das_profiler().attach(*ctx);
    logs::info("[das] compiled %s in %.1f ms, simulated in %.1f ms (%s)", path, compile_ms, ms_since(t0),
      cache.summary().c_str());
    return true;
}

void das_script::blame_mods() const {
    const std::string reason = error.substr(0, error.find('\n'));
    bool found = false;
    for (const das::Error& issue : program->errors) {
        found |= issue.at.fileInfo && das_mod_files::blame(issue.at.fileInfo->name, reason.c_str());
    }
    if (found) {
        return;
    }
    const cmrc::embedded_filesystem embedded = cmrc::akhenaten_das_scripts::get_filesystem();
    for (const xstring& script : mods_manager().scripts_in(das_mod_files::folder)) {
        const std::string file = script.c_str() + strlen(das_mod_files::folder);
        if (embedded.is_file(file)) {
            das_mod_files::blame((das_mod_files::scripts_root + file).c_str(), reason.c_str());
        }
    }
}

void das_script::runtime_error(const das::Context& ctx) {
    runtime_errors++;
    if (ctx.exceptionAt.fileInfo) {
        das_mod_files::blame(ctx.exceptionAt.fileInfo->name, ctx.getException());
    }
}

bool das_script::from_mod(const das::Function& fn) {
    return fn.module && !das_mod_files::owner(fn.module->fileName).empty();
}

std::vector<das::Module*> das_script::modules() {
    std::vector<std::pair<int, das::Module*>> ranked;
    std::set<das::Module*> seen;
    auto add = [&](das::Module* module) {
        if (module && seen.insert(module).second) {
            const std::string path = das_mod_files::path_in_mod(module->fileName);
            ranked.push_back({path.empty() ? -1 : mods_manager().script_rank(path.c_str()), module});
        }
        return true;
    };
    group.foreach (add, "*");
    add(program->thisModule.get());
    std::stable_sort(ranked.begin(), ranked.end(), [](const auto& a, const auto& b) { return a.first < b.first; });

    std::vector<das::Module*> result;
    for (const auto& [rank, module] : ranked) {
        result.push_back(module);
    }
    return result;
}

das::SimFunction* das_script::sim_function(const das::Function& fn) {
    das::SimFunction* function = ctx->fnByMangledName(const_cast<das::Function&>(fn).getMangledNameHash());
    if (!function) {
        logs::error("[das] %s is not in the context", fn.name.c_str());
    }
    return function;
}

std::vector<std::string> das_script::files_in(const std::string& folder, pcstr scripts_folder) {
    std::set<std::string> names;
    const cmrc::embedded_filesystem embedded = cmrc::akhenaten_das_scripts::get_filesystem();
    if (embedded.is_directory(folder)) {
        for (const cmrc::directory_entry& entry : embedded.iterate_directory(folder)) {
            names.insert(entry.filename());
        }
    }
    if (scripts_folder && *scripts_folder) {
        std::error_code error;
        const std::filesystem::path path = std::filesystem::path(scripts_folder) / folder;
        for (const auto& entry : std::filesystem::directory_iterator(path, error)) {
            names.insert(entry.path().filename().string());
        }
    }
    const std::string mod_folder = das_mod_files::folder + folder + "/";
    for (const xstring& script : mods_manager().scripts_in(mod_folder.c_str())) {
        names.insert(script.c_str() + mod_folder.size());
    }
    return {names.begin(), names.end()};
}

void das_script::log_compile_output(das::TextWriter& tout) {
    for (auto& err : program->errors) {
        tout << das::reportError(err.at, err.what, err.extra, err.fixme, err.cerr);
    }
    error = tout.str().c_str();
    error.erase(error.find_last_not_of(" \r\n") + 1);
    das_log_context::log_lines(das::LogLevel::error, error.c_str());
}
