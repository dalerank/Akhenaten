#include "core/archive.h"
#include "core/log.h"
#include "mujs/jsi.h"
#include "mujs/mujs.h"

#include <fstream>
#include <set>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace archive_check {
    bool report_keys = false;

    namespace {
        struct frame_data {
            pcstr type;
            void* state;
            std::unordered_set<std::string> keys;
        };
        std::vector<frame_data> g_frames;
        std::vector<std::string> g_roots;
        std::unordered_set<std::string> g_reported;
        std::unordered_set<const void*> g_seen_fields;

        struct object_range {
            const char* begin;
            const char* end;
        };
        std::vector<object_range> g_fresh_objects;

        // One config object can be read by several readers (building params: base fields, then the
        // derived type), so read keys are collected per object and compared once per refresh.
        struct object_keys {
            std::string where;
            std::vector<std::string> own;
            std::unordered_set<std::string> read;
        };
        std::unordered_map<const void*, object_keys> g_objects;

        // "zeroed | ctx.field" / "unknown | ctx.key", the keys of tools/config_keys_baseline.txt.
        std::set<std::string> g_issues;
        std::set<std::string> g_wrong_type;

        std::string context() {
            std::string c = g_roots.empty() ? std::string() : g_roots.back();
            if (!g_frames.empty()) {
                if (!c.empty()) {
                    c += ':';
                }
                c += g_frames.back().type;
            }
            return c;
        }

        void report(const std::string& msg) {
            if (g_reported.insert(msg).second) {
                logs::warn("%s", msg.c_str());
            }
        }
    } // namespace

    frame::frame(pcstr type_name, void* js_state) : depth(g_frames.size()) {
        g_frames.push_back({type_name, js_state, {}});
    }

    frame::~frame() {
        if (g_frames.size() <= depth) {
            return;
        }
        g_frames.resize(depth + 1);
        frame_data& f = g_frames.back();
        js_State* J = (js_State*)f.state;
        if (report_keys && J && J->isobject(-1) && !J->isarray(-1)) {
            object_keys& obj = g_objects[J->toobject(-1)];
            if (obj.where.empty()) {
                obj.where = context();
                js_pushiterator(J, -1, 1);
                js_StringNode key;
                while ((key = js_nextiterator(J, -1))) {
                    if (pcstr k = js_strnode_cstr(key)) {
                        obj.own.emplace_back(k);
                    }
                }
                js_pop(J, 1);
            }
            obj.read.insert(f.keys.begin(), f.keys.end());
        }
        g_frames.pop_back();
    }

    root::root(pcstr name) : depth(g_roots.size()) {
        g_roots.emplace_back(name ? name : "");
    }

    root::~root() {
        if (g_roots.size() > depth) {
            g_roots.resize(depth);
        }
    }

    void flush() {
        for (const auto& [ptr, obj] : g_objects) {
            for (const auto& k : obj.own) {
                if (!obj.read.count(k)) {
                    report("[config] unknown key " + obj.where + "." + k);
                    g_issues.insert("unknown | " + obj.where + "." + k);
                }
            }
        }
        g_objects.clear();
    }

    void note_key(pcstr key) {
        if (report_keys && !g_frames.empty() && key) {
            g_frames.back().keys.insert(key);
        }
    }

    fresh_object::fresh_object(const void* object, size_t size) : depth(g_fresh_objects.size()) {
        const char* begin = (const char*)object;
        g_fresh_objects.push_back({begin, begin + size});
    }

    fresh_object::~fresh_object() {
        if (g_fresh_objects.size() > depth) {
            g_fresh_objects.resize(depth);
        }
    }

    bool first_read(const void* field_addr) {
        const char* addr = (const char*)field_addr;
        for (const object_range& range : g_fresh_objects) {
            if (addr >= range.begin && addr < range.end) {
                return true;
            }
        }
        return g_seen_fields.insert(field_addr).second;
    }

    bool key_missing(void* js_state, pcstr key) {
        auto vm = (js_State*)js_state;
        vm->getproperty(-1, js_intern(key));
        const bool missing = vm->isundefined(-1);
        js_pop(vm, 1);
        return missing;
    }

    void zeroed_default(pcstr field, const std::string& value, const void*) {
        report("[config] missing key " + context() + "." + field + " resets C++ default " + value + " to 0");
        g_issues.insert("zeroed | " + context() + "." + field);
    }

    void wrong_type(pcstr key, pcstr expected) {
        report("[config] " + context() + "." + key + ": expected " + expected);
        g_wrong_type.insert(context() + "." + key + ": expected " + expected);
    }

    int check_baseline(pcstr path, bool update) {
        flush();
        if (update) {
            std::ofstream out(path, std::ios::binary);
            out
              << "# Known config key issues (category | context.key) from a full integral suite run with\n"
                 "# --no-resource. Regenerate with --integraltests --config-keys-baseline PATH --config-keys-update.\n"
                 "# Remove lines as issues get fixed; never add lines by hand to silence a new one.\n";
            for (const auto& v : g_issues) {
                out << v << "\n";
            }
            logs::info("[config-keys] baseline updated: %d entries", (int)g_issues.size());
            return out ? 0 : 1;
        }

        std::set<std::string> baseline;
        std::ifstream in(path, std::ios::binary);
        if (!in) {
            logs::error("[config-keys] FAIL: baseline not found: %s", path);
            return 1;
        }
        for (std::string line; std::getline(in, line);) {
            while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) {
                line.pop_back();
            }
            if (!line.empty() && line[0] != '#') {
                baseline.insert(line);
            }
        }

        int failures = 0;
        for (const auto& v : baseline) {
            if (!g_issues.count(v)) {
                logs::info("[config-keys] fixed, remove from baseline: %s", v.c_str());
            }
        }
        for (const auto& v : g_issues) {
            if (!baseline.count(v)) {
                logs::error("[config-keys] FAIL: new: %s", v.c_str());
                ++failures;
            }
        }
        for (const auto& v : g_wrong_type) {
            logs::error("[config-keys] FAIL: wrong type: %s", v.c_str());
            ++failures;
        }
        if (failures == 0) {
            logs::info("[config-keys] passed: %d known entries, 0 new", (int)g_issues.size());
        }
        return failures;
    }
} // namespace archive_check
