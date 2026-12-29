#include "das/das_script.h"

#include "daScript/simulate/fs_file_info.h"

#include "cmrc/cmrc.hpp"
#include "core/log.h"
#include "das/das_test.h"
#include "das/das_types.h"
#include "das/das_value.h"

#include <cstring>
#include <filesystem>
#include <system_error>

CMRC_DECLARE(akhenaten_das);
CMRC_DECLARE(akhenaten_das_scripts);

namespace {

    constexpr const char* game_scripts_folder = "das_scripts";
    constexpr const char* game_scripts_root = "das_scripts/";
    constexpr const char* script_events_file = "das_scripts/script_events.das";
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
            const std::string path = folder + "/das/" + (file_name.c_str() + prefix.size());
            return das::FsFileSystem::tryOpenFile(path.c_str());
        }

    private:
        std::string folder;
    };

    class das_file_access : public das::FsFileAccess {
    public:
        das_file_access(pcstr scripts_folder, std::string tests_folder) : tests(std::move(tests_folder)) {
            addFileSystem(new das_embedded_fs(game_scripts_root, cmrc::akhenaten_das_scripts::get_filesystem()), true,
              false);
            if (scripts_folder && *scripts_folder) {
                addFileSystem(new das_folder_fs(scripts_folder), true, false);
            }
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

        bool isModuleAllowed(const das::string& module, const das::string&) const override {
            return !tests.empty() || !das_tests_t::is_test_module(module.c_str());
        }

        bool isOptionAllowed(const das::string& option, const das::string& from) const override {
            const std::string prefix = daslib_prefix();
            if (from.compare(0, prefix.size(), prefix.c_str()) == 0) {
                return true;
            }
            return option != "persistent_heap" && option != "no_global_heap" && option != "no_global_variables"
                   && option != "no_global_variables_at_all";
        }

    private:
        static std::string daslib_prefix() { return std::string(das::getDasRoot().c_str()) + "/"; }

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

das_script::das_script() = default;
das_script::~das_script() = default;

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
    if (load_flags & LOAD_CACHED) {
        cache.open(path);
    }
    program = das::compileDaScript(path, files, tout, group, policies);
    cache.close();
    const double compile_ms = ms_since(t0);
    if (program->failed()) {
        logs::error("[das] compile failed: %s", path);
        log_compile_output(tout);
        return false;
    }

    t0 = das_clock::now();
    ctx = std::make_unique<das_log_context>(program->getContextStackSize());
    if (!program->simulate(*ctx, tout)) {
        logs::error("[das] simulate failed: %s", path);
        log_compile_output(tout);
        return false;
    }
    logs::info("[das] compiled %s in %.1f ms, simulated in %.1f ms (%s)", path, compile_ms, ms_since(t0),
      cache.summary().c_str());
    return true;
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
        const std::filesystem::path path = std::filesystem::path(scripts_folder) / "das" / folder;
        for (const auto& entry : std::filesystem::directory_iterator(path, error)) {
            names.insert(entry.path().filename().string());
        }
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
