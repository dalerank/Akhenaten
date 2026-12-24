#include "building/building_das.h"
#include "building/building_house.h"
#include "building/building_static_params.h"
#include "core/animation.h"
#include "core/archive.h"
#include "core/log.h"
#include "das/das_vm.h"
#include "game/difficulty.h"

#include <cstring>
#include <string>

namespace {

    using overlay_anims_t = std::unordered_map<xstring, building_overlay_anim>;
    using int8_list = svector<int8_t, 6>;

    struct config_compare_t {
        pcstr clsid;
        int diffs = 0;

        void report(const std::string& path, const std::string& das_value, const std::string& js_value) {
            diffs++;
            logs::info("[config-compare] %s%s: das=%s js=%s", clsid, path.c_str(), das_value.c_str(), js_value.c_str());
        }

        template <typename T>
        static std::string list_text(const T& list) {
            std::string text;
            for (const auto& item : list) {
                text += (text.empty() ? "" : " ") + std::to_string((int)item);
            }
            return "[" + text + "]";
        }

        template <typename T>
        void compare_list(const T& a, const T& b, const std::string& path) {
            bool same = a.size() == b.size();
            for (size_t i = 0; same && i < a.size(); i++) {
                same = a[i] == b[i];
            }
            if (!same) {
                report(path, list_text(a), list_text(b));
            }
        }

        template <typename V, typename M>
        void compare_map(const M& a, const M& b, const std::string& path) {
            for (const auto& [key, value] : a) {
                const std::string item = path + "[" + key.c_str() + "]";
                const auto it = b.find(key);
                if (it == b.end()) {
                    report(item, "present", "missing");
                    continue;
                }
                compare(config_reflect::reflect<V>::template info<>(), (const uint8_t*)&value,
                  (const uint8_t*)&it->second, item);
                if (value.loop != it->second.loop) {
                    report(item + ".loop", std::to_string(value.loop), std::to_string(it->second.loop));
                }
                if (value.flags != it->second.flags) {
                    report(item + ".flags", std::to_string(value.flags), std::to_string(it->second.flags));
                }
                if (value.duration != it->second.duration) {
                    report(item + ".duration", std::to_string(value.duration), std::to_string(it->second.duration));
                }
            }
            for (const auto& [key, value] : b) {
                if (a.find(key) == a.end()) {
                    report(path + "[" + key.c_str() + "]", "missing", "present");
                }
            }
        }

        void compare_custom(const config_reflect::field_info& f, const uint8_t* a, const uint8_t* b,
          const std::string& path) {
            const std::type_info& type = *f.custom;
            if (type == typeid(xstring)) {
                const xstring& xa = *(const xstring*)a;
                const xstring& xb = *(const xstring*)b;
                if (xa != xb && !(xa.empty() && xb.empty())) {
                    report(path, xa.c_str(), xb.c_str());
                }
            } else if (type == typeid(vec2i)) {
                const vec2i& va = *(const vec2i*)a;
                const vec2i& vb = *(const vec2i*)b;
                if (va.x != vb.x || va.y != vb.y) {
                    report(path, std::to_string(va.x) + "," + std::to_string(va.y),
                      std::to_string(vb.x) + "," + std::to_string(vb.y));
                }
            } else if (type == typeid(int_dcy)) {
                compare_list(((const int_dcy*)a)->value, ((const int_dcy*)b)->value, path);
            } else if (type == typeid(int8_dcy)) {
                compare_list(((const int8_dcy*)a)->value, ((const int8_dcy*)b)->value, path);
            } else if (type == typeid(int8_list)) {
                compare_list(*(const int8_list*)a, *(const int8_list*)b, path);
            } else if (type == typeid(animations_t)) {
                compare_map<animation_t>(((const animations_t*)a)->data, ((const animations_t*)b)->data, path);
            } else if (type == typeid(overlay_anims_t)) {
                compare_map<building_overlay_anim>(*(const overlay_anims_t*)a, *(const overlay_anims_t*)b, path);
            } else {
                logs::info("[config-compare] %s%s: not compared (%s)", clsid, path.c_str(), type.name());
            }
        }

        void compare(const config_reflect::struct_info* info, const uint8_t* a, const uint8_t* b,
          const std::string& path) {
            using namespace config_reflect;
            for (const field_info& f : info->fields) {
                const uint8_t* fa = a + f.offset;
                const uint8_t* fb = b + f.offset;
                const std::string field = path + "." + f.name;
                switch (f.kind) {
                case kind_int:
                case kind_uint:
                case kind_bool:
                case kind_float:
                    if (memcmp(fa, fb, f.size) != 0) {
                        int64_t va = 0;
                        int64_t vb = 0;
                        memcpy(&va, fa, f.size);
                        memcpy(&vb, fb, f.size);
                        report(field, std::to_string(va), std::to_string(vb));
                    }
                    break;
                case kind_struct:
                    compare(f.nested, fa, fb, field);
                    break;
                case kind_custom:
                    compare_custom(f, fa, fb, field);
                    break;
                }
            }
        }
    };

} // namespace

int das_vm_t::config_compare(pcstr name) {
    const bool all = !strcmp(name, "all");
    int differing = 0;
    int compared = 0;
    for (int i = BUILDING_NONE + 1; i < BUILDING_MAX; i++) {
        const e_building_type type = (e_building_type)i;
        const building_static_params& das_params = building_static_params::get(type);
        if (!has_building_config(type) || !das_params.name) {
            continue;
        }
        const pcstr es_section = building_js_section(type);
        const pcstr js_name = (es_section && *es_section) ? es_section : das_params.name;
        if (!all && strcmp(das_params.name, name) && strcmp(js_name, name)) {
            continue;
        }

        static building_static_params js_params;
        js_params = building_static_params{};
        if (!g_config_arch.r(js_name, js_params)) {
            logs::info("[config-compare] %s: no JS config to compare with", das_params.name);
            continue;
        }
        js_params.initialize();

        config_compare_t cmp{das_params.name};
        cmp.compare(config_reflect::reflect<building_static_params>::info<>(), (const uint8_t*)&das_params,
          (const uint8_t*)&js_params, "");
        if (das_params.guild_worker_terrain != js_params.guild_worker_terrain) {
            cmp.report(".guild_worker_terrain", std::to_string(das_params.guild_worker_terrain),
              std::to_string(js_params.guild_worker_terrain));
        }
        if (das_params.flags.is_house) {
            building_house::house_params_t js_house;
            g_config_arch.r(js_name, js_house);
            const building_house::house_params_t& das_house
              = static_cast<const building_house_crude_hut::static_params&>(das_params);
            cmp.compare(config_reflect::reflect<building_house::house_params_t>::info<>(), (const uint8_t*)&das_house,
              (const uint8_t*)&js_house, "");
        }
        logs::info("[config-compare] %s: %d difference(s)", das_params.name, cmp.diffs);
        compared++;
        differing += cmp.diffs ? 1 : 0;
    }
    logs::info("[config-compare] %d building(s) compared, %d differ", compared, differing);
    return differing;
}
