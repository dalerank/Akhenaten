#pragma once

#include <cstdint>
#include "core/core.h"
#include "core/xstring.h"
#include "core/bstring.h"
#include "core/vec2i.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/hvector.h"
#include "core/stable_array.h"
#include "core/image_desc.h"

#include <vector>
#include <string>
#include <unordered_set>
#include <unordered_map>
#include <variant>
#include <optional>
#include <type_traits>
#include <typeinfo>
#include "core/variant.h"

struct animation_t;
struct token;

namespace archive_check {
    void forget(const void* object, size_t size);
} // namespace archive_check

struct archive {
    void *state = nullptr;
    inline archive(void *_vm) : state(_vm) {}

    xstring r_string(pcstr name, pcstr def = "");
    xstring r_string(const xstring& name, pcstr def = "");
    std::vector<xstring> r_array_str(pcstr name);
    std::vector<xstring> to_array_str();
    static void log_slot_out_of_range(pcstr name, size_t slot, size_t slots);
    int r_int(pcstr name, int def = 0);
    float r_float(pcstr name, float def = 0.f);
    uint32_t r_uint(pcstr name, uint32_t def = 0);
    bool r_bool(pcstr name, bool def = false);
    vec2i r_size2i(pcstr name, vec2i def = {0, 0}, pcstr w = "w", pcstr h = "h");
    vec2i r_vec2i(pcstr name, vec2i def = {0, 0}, pcstr x = "x", pcstr y = "y");
    tile2i r_tile2i(pcstr name, pcstr i = "i", pcstr j = "j");
    bool r_anim(pcstr name, animation_t &anim);
    bool r_desc(pcstr name, image_desc &desc);
    xstring r_function(pcstr name);

    enum e_variant_type {
        vt_none = 0,
        vt_float,
        vt_bool,
        vt_string,
        vt_vec2i,
        vt_array,
        vt_object
    };
    struct variant_none_t { xstring name; }; // fake type for none
    struct variant_array_t { xstring name; }; // fake type for array
    struct variant_object_t { xstring name; }; // fake type for object

    using variant_t = std::variant<variant_none_t, float, bool, xstring, vec2i, variant_array_t, variant_object_t>;
    variant_t r_variant(pcstr name);
    variant_t to_variant();
    xstring to_string();

    std::vector<vec2i> r_array_vec2i(pcstr name, pcstr px = "x", pcstr py = "y");

    template<typename T, typename C>
    inline void r_array_num(pcstr name, C &arr) {
        arr.clear();
        getproperty(-1, name);
        if (isarray(-1)) {
            int length = getlength(-1);

            for (int i = 0; i < length; ++i) {
                getindex(-1, i);
                double v = isnumber(-1) ? tonumber(-1) : 0.0;
                arr.push_back(static_cast<T>(v));
                pop(1);
            }
        }
        pop(1);
    }

    template<class T>
    inline T r_type(pcstr name, T def = (T)0) { return (T)r_int(name, def); }

    template<bool global, size_t S, typename T = int>
    inline bool r_sarray_impl(pcstr name, std::array<T, S> &v);

    template<size_t S, typename T = int>
    inline bool r_sarray(pcstr name, std::array<T, S> &v) {
        return r_sarray_impl<false>(name, v);
    }

    template<typename T, std::size_t N>
    inline void r(pcstr name, std::array<T, N>& v) { this->r_sarray<N, T>(name, v); }

    template<bool global, typename T>
    inline bool r_vector_impl(pcstr name, T &v, int max_size = -1);

    template<bool blobal, typename T>
    inline bool r_stable_array_impl(pcstr name, T &arr);

    template<typename T>
    inline bool r_vector(pcstr name, T &v, int max_size) {
        return r_vector_impl<false>(name, v, max_size);
    }

    template<typename T>
    inline bool r_stable_array(pcstr name, T &arr) {
        return r_stable_array_impl<false>(name, arr);
    }

    template<typename T, std::size_t N>
    inline void r(pcstr name, svector<T, N> &v) { r_vector_impl<false>(name, v, N); }

    template<std::size_t N>
    inline void r(pcstr name, svector<xstring, N> &v) { this->r_array_str(name, v); }

    template<typename T, std::size_t N>
    inline void r(pcstr name, hvector<T, N> &v) { r_vector_impl<false>(name, v, (int)N); }

    template<typename T>
    void r(T& s);

    template<typename T>
    void r(pcstr name, T& v);

    template<typename T>
    inline void r(pcstr name, std::unordered_set<T> &v) {
        v.clear();
        this->r_array(name, [&] (archive arch) {
            T itemv{};
            arch.r(itemv);
            v.insert(itemv);
        });
    }

    template<typename N, typename T>
    inline void r(pcstr name, std::unordered_map<N, T> &v) {
        v.clear();
        this->r_objects(name, [&] (pcstr key, archive arch) {
            auto &itemv = v[key];
            archive_check::forget(&itemv, sizeof(itemv));
            arch.r(itemv);
            itemv.key = key;
        });
    }

    template<typename N, typename T>
    inline bool insert(pcstr name, std::unordered_map<N, T> &v) {
        this->r_objects(name, [&](pcstr key, archive arch) {
            T itemv{};
            archive_check::forget(&itemv, sizeof(itemv));
            arch.r(itemv);
            v.insert({ key, itemv });
        });
        return true;
    }

    template<typename T = int>
    inline std::vector<T> r_array_num(pcstr name) {
        getproperty(-1, name);
        std::vector<T> result;
        if (isarray(-1)) {
            int length = getlength(-1);

            for (int i = 0; i < length; ++i) {
                getindex(-1, i);
                float v = isnumber(-1) ? (float)tonumber(-1) : 0.f;
                result.push_back((T)v);
                pop(1);
            }
        }
        pop(1);
        return result;
    }

    template<typename T>
    inline void r_array_str(pcstr name, T& arr) {
        arr.clear();
        getproperty(-1, name);
        if (isarray(-1)) {
            int length = getlength(-1);

            for (int i = 0; i < length; ++i) {
                getindex(-1, i);
                xstring v = tostring(-1);
                arr.push_back(v.c_str());
                pop(1);
            }
        }
        pop(1);
    }

    template<typename T = int>
    static inline std::vector<T> r_array_num(archive arch) {
        std::vector<T> result;
        if (arch.isarray(-1)) {
            int length = arch.getlength(-1);

            for (int i = 0; i < length; ++i) {
                arch.getindex(-1, i);
                float v = arch.isnumber(-1) ? (float)arch.tonumber(-1) : 0.f;
                result.push_back((T)v);
                arch.pop(1);
            }
        }
        return result;
    }

    template<bool global, typename T>
    inline bool r_section_impl(std::string_view name, T read_func) {
        bool ok = false;
        if constexpr (global) {
            getglobal(name);
        } else {
            getproperty(-1, name);
        }
        
        if (isobject(-1)) {
            read_func(state);
            ok = true;
        }
        pop(1);
        return ok;
    }

    template<typename T>
    inline bool r_section(std::string_view name, T read_func) {
        return r_section_impl<false>(name, read_func);
    }

    template<typename T>
    inline void r_array(std::string_view name, T read_func) {
        getproperty(-1, name);
        r_array_impl(read_func);
        pop(1);
    }

    template<typename T, typename F>
    inline void r_array(std::string_view name, T &arr, F read_func) {
        getproperty(-1, name);
        r_array_impl(arr, read_func);
        pop(1);
    }

    vec2i r_vec2i_impl(vec2i def, pcstr x, pcstr y);
    bool r_desc_impl(image_desc &desc);

    template<typename T>
    inline void r_objects(std::string_view name, T read_func) {
        this->r_section(name, [this, &read_func] (archive s_arch) {
            hvector<xstring_value*, 512, false> keys;
            {
                xstring_value* key;
                pushiterator(s_arch, -1, 1);
                while ((key = nextiterator(s_arch, -1))) {
                    keys.push_back(key);
                }
                pop(s_arch, 1);
            }

            for (const auto &key : keys) {
                getproperty(s_arch, -1, key);
                //const bool isobj = isobject(s_arch, -1);
                read_func(key->value.c_str(), s_arch);
                pop(s_arch, 1);
            }
        });
    }

    template<typename T>
    inline void r_variants_impl(archive s_arch, T &container) {
        hvector<xstring, 128, false> keys;
        {
            xstring_value* key;
            pushiterator(s_arch, -1, 1);
            while ((key = nextiterator(s_arch, -1))) {
                xstring keyp;
                keyp._set(key);
                keys.push_back(keyp);
            }
            pop(s_arch, 1);
        }

        for (const auto &key : keys) {
            getproperty(s_arch, -1, key);
            if (isstring(-1)) {
                const xstring str = tostring(-1);
                container.set(key, str);
            } else if (isboolean(-1)) {
                const bool v = toboolean(-1);
                container.set(key, v);
            } else if (isnumber(-1)) {
                const float f = tonumber(-1);
                container.set(key, f);
            } else if (isobject(-1)) {
                ;
                // result = variant_t(variant_object_t{ name });
            } else if (isarray(-1)) {
                ;
                //result = variant_t(variant_array_t{ name });
            }
            pop(s_arch, 1);
        }
    }

    template<typename T>
    inline void r_variants(pcstr name, T &container) {
        this->r_section(name, [&] (archive s_arch) {
            r_variants_impl(s_arch, container);
        });
    }

protected:
    xstring r_string_impl(pcstr name, pcstr def = "");

    template<typename T>
    inline bool r_array_impl(T read_func) {
        if (!isarray(-1)) {
            return false;
        }

        int length = getlength(-1);
        for (int i = 0; i < length; ++i) {
            getindex(-1, i);

            if (isobject(-1)) {
                read_func(state);
            }

            pop(1);
        }
        return true;
    }

    template<typename T, typename F>
    inline bool r_array_impl(T &arr, F read_func) {
        if (!isarray(-1)) {
            return false;
        }

        arr.clear();
        int length = getlength(-1);
        using value_type = typename T::value_type;
        for (int i = 0; i < length; ++i) {
            getindex(-1, i);

            if (isobject(-1)) {
                arr.push_back(value_type());
                archive_check::forget(&arr.back(), sizeof(value_type));
                read_func(state, arr.back());
            }

            pop(1);
        }
        return true;
    }

    template<typename T>
    inline void r_struct(pcstr name, T &v);

    template<typename T>
    inline void r_struct(pcstr name, std::unordered_map<xstring, T> &v) {
        this->r_objects(name, [&] (pcstr key, archive sarch) {
            auto &item = v[key];
            sarch.r<T>(item);
        });
    }

    template<typename T>
    inline void r_struct(pcstr name, std::vector<T> &v) {
        if constexpr (std::is_integral_v<T> || std::is_floating_point_v<T> || std::is_enum_v<T>) {
            this->r_array_num<T>(name, v);
        } else {
            this->r_array(name, v, [] (archive it_arch, T &it) {
                it_arch.r<T>(it);
            });
        }
    }

    template<typename T>
    inline void r_struct(pcstr name, stable_array<T> &v) {
        this->r_stable_array(name, v);
    }

    template<typename T, std::size_t N>
    inline void r_struct(pcstr name, std::array<T, N> &v) { this->r_sarray<N, T>(name, v); }

    template<typename T, std::size_t N>
    inline void r_struct(pcstr name, svector<T, N> &v) {
        if constexpr (std::is_integral_v<T> || std::is_floating_point_v<T> || std::is_enum_v<T>) {
            this->r_array_num<T>(name, v);
        } else {
            this->r_array(name, v, [] (archive it_arch, T &it) {
                it_arch.r<T>(it);
            });
        }
    }

    void getproperty(int idx, std::string_view name);
    void getproperty(int idx, xstring_value* name);
    static void getproperty(archive arch, int idx, std::string_view name);
    static void getproperty(archive arch, int idx, xstring_value* name);
    bool isarray(int idx);
    int getlength(int idx);
    void getindex(int idx, int i);
    bool isnumber(int idx);
    bool isstring(int idx);
    bool isboolean(int idx);
    double tonumber(int idx);
    xstring tostring(int idx);
    bool toboolean(int idx);
    void pop(int num);
    static void pop(archive arch, int n);
    bool isobject(int idx);
    static bool isobject(archive arch, int idx);
    static void pushiterator(archive arch, int idx, int own);
    static xstring_value* nextiterator(archive arch, int idx);
    void getglobal(std::string_view name);
};

struct g_archive : public archive {
    template<typename T>
    inline bool r_array(std::string_view name, T read_func) {
        if (!state) {
            return false;
        }

        getglobal(name);
        r_array_impl(read_func);
        pop(1);
        return true;
    }

    template<typename T, typename F>
    inline bool r_array(std::string_view name, T &arr, F read_func) {
        if (!state) {
            return false;
        }

        getglobal(name);
        r_array_impl(arr, read_func);
        pop(1);
        return true;
    }

    template<typename T>
    inline bool r_vector(pcstr name, T &arr, int max_size = -1) {
        return r_vector_impl<true>(name, arr, max_size);
    }

    template<typename T, std::size_t N>
    inline bool r(pcstr name, svector<T, N> &v) {
        return r_vector(name, v, N);
    }

    template<typename T, std::size_t N>
    inline bool r(pcstr name, hvector<T, N> &v) {
        return r_vector(name, v, N);
    }

    template<typename T>
    inline bool r(pcstr name, std::unordered_set<T>& v) {
        v.clear();
        this->r_array(name, [&](archive arch) {
            T itemv{};
            archive_check::forget(&itemv, sizeof(itemv));
            arch.r(itemv);
            v.insert(itemv);
        });
        return true;
    }

    template<typename T>
    inline bool insert(pcstr name, std::unordered_set<T> &v) {
        this->r_array(name, [&](archive arch) {
            T itemv{};
            archive_check::forget(&itemv, sizeof(itemv));
            arch.r(itemv);
            v.insert(itemv);
        });
        return true;
    }

    template<typename T>
    inline bool r(pcstr name, std::unordered_map<xstring, T> &v) {
        v.clear();

        getglobal(name);
        if (isarray(-1)) {
            r_array_impl([&] (void* arch_state) {
                T itemv{};
                archive_check::forget(&itemv, sizeof(itemv));
                archive arch(arch_state);
                arch.r(itemv);
                v[itemv.key] = itemv;
            });
            pop(1);
        } else if (isobject(-1)) {
            this->r_objects(name, [&] (xstring key, archive arch) {
                auto &itemv = v[key];
                itemv.key = key;
                archive_check::forget(&itemv, sizeof(itemv));
                arch.r(itemv);
            });
        } else {
            pop(1);
        }

        return true;

    }

    template<typename T>
    inline bool r(pcstr name, std::unordered_map<xstring_hash, T> &v) {
        v.clear();

        getglobal(name);
        if (isarray(-1)) {
            r_array_impl([&] (void* arch_state) {
                T itemv{};
                archive_check::forget(&itemv, sizeof(itemv));
                archive arch(arch_state);
                arch.r(itemv);
                verify_no_crash(!itemv.key.empty());
                v[str_hash(itemv.key)] = itemv;
            });
            pop(1);
        } else if (isobject(-1)) {
            pop(1);
            this->r_objects(name, [&] (xstring key, archive arch) {
                auto &itemv = v[str_hash(key)];
                itemv.key = key;
                archive_check::forget(&itemv, sizeof(itemv));
                arch.r(itemv);
            });
        } else {
            pop(1);
        }
        return true;
    }

    template<typename T, std::size_t N>
    inline bool r(pcstr name, std::array<T, N> &v) {
        return r_sarray_impl<true>(name, v);
    }

    template<typename T>
    inline bool r_stable_array(pcstr name, T &arr) {
        return r_stable_array_impl<true>(name, arr);
    }

    template<typename T>
    inline bool r(pcstr name, stable_array<T>& arr) {
        return r_stable_array_impl<true>(name, arr);
    }

    template<typename T>
    inline bool r_section(pcstr name, T read_func) {
        if (!state) {
            return true;
        }

        return r_section_impl<true>(name, read_func);
    }

    template<typename T>
    inline bool r(pcstr name, T &obj);

    void w_property(pcstr name, pcstr prop, const xstring& value);
    void w_property(pcstr name, pcstr prop, bool value);
    void w_property(pcstr name, pcstr prop, float value);
    void w_property(pcstr name, pcstr prop, vec2i value);

    bool p_isobject() {
        return state ? isobject(-1) : false;
    }

    template<typename T>
    inline bool r_objects(pcstr name, T read_func) {
        if (!state) {
            return false;
        }

        getglobal(name);
        if (isobject(-1)) {
            xstring_value* key;

            hvector<xstring, 256, false> keys;
            pushiterator(state, -1, 1);
            while ((key = nextiterator(state, -1))) {
                xstring keyp;
                keyp._set(key);
                keys.push_back(keyp);
            }
            pop(state, 1);

            for (const auto &key : keys) {
                getproperty(state, -1, key);
                read_func(key, state);
                pop(state, 1);
            }
        }
        pop(1);
        return true;
    }
};

extern g_archive g_config_arch;

struct g_archive_section {
    xstring name;

    inline int r_int(pcstr prop_name, int def = 0) {
        int result = def;
        g_config_arch.r_section(name.c_str(), [&](archive arch) {
            result = arch.r_int(prop_name, def);
        });
        return result;
    }

    inline xstring r_string(pcstr prop_name, pcstr def = "") {
        xstring result = def;
        g_config_arch.r_section(name.c_str(), [&](archive arch) {
            result = arch.r_string(prop_name, def);
        });
        return result;
    }
};

#define ANK_CONFIG_STRUCT_EXPAND( x ) x
#define ANK_CONFIG_STRUCT_GET_MACRO(_1, _2, _3, _4, _5, _6, _7, _8, _9, _10, _11, _12, _13, _14, _15, _16, _17, _18, _19, _20, _21, _22, _23, _24, _25, _26, _27, _28, _29, _30, _31, _32, _33, _34, _35, _36, _37, _38, _39, _40, _41, _42, _43, _44, _45, _46, _47, _48, _49, _50, _51, _52, _53, _54, _55, _56, _57, _58, _59, _60, _61, _62, _63, _64, NAME,...) NAME
#define ANK_CONFIG_STRUCT_PASTE(...) ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_GET_MACRO(__VA_ARGS__, \
        ANK_CONFIG_STRUCT_PASTE64, \
        ANK_CONFIG_STRUCT_PASTE63, \
        ANK_CONFIG_STRUCT_PASTE62, \
        ANK_CONFIG_STRUCT_PASTE61, \
        ANK_CONFIG_STRUCT_PASTE60, \
        ANK_CONFIG_STRUCT_PASTE59, \
        ANK_CONFIG_STRUCT_PASTE58, \
        ANK_CONFIG_STRUCT_PASTE57, \
        ANK_CONFIG_STRUCT_PASTE56, \
        ANK_CONFIG_STRUCT_PASTE55, \
        ANK_CONFIG_STRUCT_PASTE54, \
        ANK_CONFIG_STRUCT_PASTE53, \
        ANK_CONFIG_STRUCT_PASTE52, \
        ANK_CONFIG_STRUCT_PASTE51, \
        ANK_CONFIG_STRUCT_PASTE50, \
        ANK_CONFIG_STRUCT_PASTE49, \
        ANK_CONFIG_STRUCT_PASTE48, \
        ANK_CONFIG_STRUCT_PASTE47, \
        ANK_CONFIG_STRUCT_PASTE46, \
        ANK_CONFIG_STRUCT_PASTE45, \
        ANK_CONFIG_STRUCT_PASTE44, \
        ANK_CONFIG_STRUCT_PASTE43, \
        ANK_CONFIG_STRUCT_PASTE42, \
        ANK_CONFIG_STRUCT_PASTE41, \
        ANK_CONFIG_STRUCT_PASTE40, \
        ANK_CONFIG_STRUCT_PASTE39, \
        ANK_CONFIG_STRUCT_PASTE38, \
        ANK_CONFIG_STRUCT_PASTE37, \
        ANK_CONFIG_STRUCT_PASTE36, \
        ANK_CONFIG_STRUCT_PASTE35, \
        ANK_CONFIG_STRUCT_PASTE34, \
        ANK_CONFIG_STRUCT_PASTE33, \
        ANK_CONFIG_STRUCT_PASTE32, \
        ANK_CONFIG_STRUCT_PASTE31, \
        ANK_CONFIG_STRUCT_PASTE30, \
        ANK_CONFIG_STRUCT_PASTE29, \
        ANK_CONFIG_STRUCT_PASTE28, \
        ANK_CONFIG_STRUCT_PASTE27, \
        ANK_CONFIG_STRUCT_PASTE26, \
        ANK_CONFIG_STRUCT_PASTE25, \
        ANK_CONFIG_STRUCT_PASTE24, \
        ANK_CONFIG_STRUCT_PASTE23, \
        ANK_CONFIG_STRUCT_PASTE22, \
        ANK_CONFIG_STRUCT_PASTE21, \
        ANK_CONFIG_STRUCT_PASTE20, \
        ANK_CONFIG_STRUCT_PASTE19, \
        ANK_CONFIG_STRUCT_PASTE18, \
        ANK_CONFIG_STRUCT_PASTE17, \
        ANK_CONFIG_STRUCT_PASTE16, \
        ANK_CONFIG_STRUCT_PASTE15, \
        ANK_CONFIG_STRUCT_PASTE14, \
        ANK_CONFIG_STRUCT_PASTE13, \
        ANK_CONFIG_STRUCT_PASTE12, \
        ANK_CONFIG_STRUCT_PASTE11, \
        ANK_CONFIG_STRUCT_PASTE10, \
        ANK_CONFIG_STRUCT_PASTE9, \
        ANK_CONFIG_STRUCT_PASTE8, \
        ANK_CONFIG_STRUCT_PASTE7, \
        ANK_CONFIG_STRUCT_PASTE6, \
        ANK_CONFIG_STRUCT_PASTE5, \
        ANK_CONFIG_STRUCT_PASTE4, \
        ANK_CONFIG_STRUCT_PASTE3, \
        ANK_CONFIG_STRUCT_PASTE2, \
        ANK_CONFIG_STRUCT_PASTE1)(__VA_ARGS__))
#define ANK_CONFIG_STRUCT_PASTE2(func, v1) func(v1)
#define ANK_CONFIG_STRUCT_PASTE3(func, v1, v2) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE2(func, v2)
#define ANK_CONFIG_STRUCT_PASTE4(func, v1, v2, v3) ANK_CONFIG_STRUCT_PASTE2(func, v1)  ANK_CONFIG_STRUCT_PASTE3(func, v2, v3)
#define ANK_CONFIG_STRUCT_PASTE5(func, v1, v2, v3, v4) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE4(func, v2, v3, v4)
#define ANK_CONFIG_STRUCT_PASTE6(func, v1, v2, v3, v4, v5) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE5(func, v2, v3, v4, v5)
#define ANK_CONFIG_STRUCT_PASTE7(func, v1, v2, v3, v4, v5, v6) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE6(func, v2, v3, v4, v5, v6)
#define ANK_CONFIG_STRUCT_PASTE8(func, v1, v2, v3, v4, v5, v6, v7) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE7(func, v2, v3, v4, v5, v6, v7)
#define ANK_CONFIG_STRUCT_PASTE9(func, v1, v2, v3, v4, v5, v6, v7, v8) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE8(func, v2, v3, v4, v5, v6, v7, v8)
#define ANK_CONFIG_STRUCT_PASTE10(func, v1, v2, v3, v4, v5, v6, v7, v8, v9) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE9(func, v2, v3, v4, v5, v6, v7, v8, v9)
#define ANK_CONFIG_STRUCT_PASTE11(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE10(func, v2, v3, v4, v5, v6, v7, v8, v9, v10)
#define ANK_CONFIG_STRUCT_PASTE12(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE11(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11)
#define ANK_CONFIG_STRUCT_PASTE13(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE12(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12)
#define ANK_CONFIG_STRUCT_PASTE14(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE13(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13)
#define ANK_CONFIG_STRUCT_PASTE15(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE14(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14)
#define ANK_CONFIG_STRUCT_PASTE16(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE15(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15)
#define ANK_CONFIG_STRUCT_PASTE17(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE16(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16)
#define ANK_CONFIG_STRUCT_PASTE18(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE17(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17)
#define ANK_CONFIG_STRUCT_PASTE19(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE18(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18)
#define ANK_CONFIG_STRUCT_PASTE20(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE19(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19)
#define ANK_CONFIG_STRUCT_PASTE21(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE20(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20)
#define ANK_CONFIG_STRUCT_PASTE22(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE21(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21)
#define ANK_CONFIG_STRUCT_PASTE23(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE22(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22)
#define ANK_CONFIG_STRUCT_PASTE24(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE23(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23)
#define ANK_CONFIG_STRUCT_PASTE25(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE24(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24)
#define ANK_CONFIG_STRUCT_PASTE26(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE25(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25)
#define ANK_CONFIG_STRUCT_PASTE27(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE26(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26)
#define ANK_CONFIG_STRUCT_PASTE28(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE27(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27)
#define ANK_CONFIG_STRUCT_PASTE29(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE28(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28)
#define ANK_CONFIG_STRUCT_PASTE30(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE29(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29)
#define ANK_CONFIG_STRUCT_PASTE31(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE30(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30)
#define ANK_CONFIG_STRUCT_PASTE32(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE31(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31)
#define ANK_CONFIG_STRUCT_PASTE33(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE32(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32)
#define ANK_CONFIG_STRUCT_PASTE34(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE33(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33)
#define ANK_CONFIG_STRUCT_PASTE35(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE34(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34)
#define ANK_CONFIG_STRUCT_PASTE36(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE35(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35)
#define ANK_CONFIG_STRUCT_PASTE37(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE36(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36)
#define ANK_CONFIG_STRUCT_PASTE38(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE37(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37)
#define ANK_CONFIG_STRUCT_PASTE39(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE38(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38)
#define ANK_CONFIG_STRUCT_PASTE40(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE39(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39)
#define ANK_CONFIG_STRUCT_PASTE41(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE40(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40)
#define ANK_CONFIG_STRUCT_PASTE42(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE41(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41)
#define ANK_CONFIG_STRUCT_PASTE43(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE42(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42)
#define ANK_CONFIG_STRUCT_PASTE44(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE43(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43)
#define ANK_CONFIG_STRUCT_PASTE45(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE44(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44)
#define ANK_CONFIG_STRUCT_PASTE46(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE45(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45)
#define ANK_CONFIG_STRUCT_PASTE47(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE46(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46)
#define ANK_CONFIG_STRUCT_PASTE48(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE47(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47)
#define ANK_CONFIG_STRUCT_PASTE49(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE48(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48)
#define ANK_CONFIG_STRUCT_PASTE50(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE49(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49)
#define ANK_CONFIG_STRUCT_PASTE51(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE50(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50)
#define ANK_CONFIG_STRUCT_PASTE52(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE51(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51)
#define ANK_CONFIG_STRUCT_PASTE53(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE52(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52)
#define ANK_CONFIG_STRUCT_PASTE54(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE53(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53)
#define ANK_CONFIG_STRUCT_PASTE55(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE54(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54)
#define ANK_CONFIG_STRUCT_PASTE56(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE55(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55)
#define ANK_CONFIG_STRUCT_PASTE57(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE56(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56)
#define ANK_CONFIG_STRUCT_PASTE58(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE57(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57)
#define ANK_CONFIG_STRUCT_PASTE59(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE58(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58)
#define ANK_CONFIG_STRUCT_PASTE60(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE59(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59)
#define ANK_CONFIG_STRUCT_PASTE61(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE60(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60)
#define ANK_CONFIG_STRUCT_PASTE62(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE61(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61)
#define ANK_CONFIG_STRUCT_PASTE63(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE62(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62)
#define ANK_CONFIG_STRUCT_PASTE64(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE63(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63)

#define ANK_CONFIG_STRUCT_FROM(v1)                         \
    archive_check::before_field(js_j.state, #v1, js_t.v1); \
    js_j.r(#v1, js_t.v1);
#define ANK_PROPERTY_FROM(v1) if (name == #v1) { return std::make_optional<bvariant>(bvariant(data.v1)); }
#define ANK_PROPERTY_SET(v1) if (name == #v1) { data.v1 = archive_helper::coerce<std::decay_t<decltype(data.v1)>>(value); return true; }
#define ANK_PROPERTY_NAME(v1) out.push_back(#v1);

namespace archive_helper {
    template<typename T>
    std::optional<bvariant> get(const T &data, const xstring &name, bool check);

    // Generic property write: declared here, specialized by ANK_CONFIG_PROPERTY.
    template<typename T>
    bool set(T &data, const xstring &name, const bvariant &value, bool check);

    // Generic property name enumeration: declared here, specialized by ANK_CONFIG_PROPERTY.
    template<typename T>
    void names(std::vector<xstring> &out);

    inline double bvariant_to_number(const bvariant &v) {
        switch (v.value_type()) {
        case bvariant::etype_bool: return v.as_bool() ? 1.0 : 0.0;
        case bvariant::etype_u16: return (double)v.as_u16();
        case bvariant::etype_int32: return (double)v.as_int32();
        case bvariant::etype_uint32: return (double)v.as_uint32();
        case bvariant::etype_uint64: return (double)v.as_uint64();
        case bvariant::etype_float: return (double)v.as_float();
        default: return 0.0;
        }
    }

    template<typename F>
    inline F coerce(const bvariant &v) {
        if constexpr (std::is_same_v<F, bool>) {
            return bvariant_to_number(v) != 0.0;
        } else if constexpr (std::is_same_v<F, xstring>) {
            return v.is_str() ? v.as_str() : xstring();
        } else if constexpr (std::is_same_v<F, vec2i>) {
            return v.is_vec2i() ? v.as_vec2i() : vec2i{};
        } else if constexpr (std::is_same_v<F, tile2i>) {
            return v.is_tile2i() ? v.as_tile2i() : tile2i{};
        } else if constexpr (std::is_floating_point_v<F>) {
            return (F)bvariant_to_number(v);
        } else if constexpr (std::is_integral_v<F> || std::is_enum_v<F>) {
            return (F)(int64_t)bvariant_to_number(v);
        } else {
            return F{};
        }
    }
}

template<typename, typename = void> struct class_has_load_function : std::false_type {};
template<typename T> struct class_has_load_function<T, std::void_t<decltype(std::declval<T &>().archive_load(nullptr))>> : std::true_type {};
template<typename T> constexpr bool class_has_load_function_v = class_has_load_function<T>::value;

template<typename, typename = void> struct class_has_unload_function : std::false_type {};
template<typename T> struct class_has_unload_function<T, std::void_t<decltype(std::declval<T &>().archive_unload(nullptr))>> : std::true_type {};
template<typename T> constexpr bool class_has_unload_function_v = class_has_unload_function<T>::value;

template<typename, typename = void> struct class_has_init_function : std::false_type {};
template<typename T> struct class_has_init_function<T, std::void_t<decltype(std::declval<T &>().archive_init())>> : std::true_type {};
template<typename T> constexpr bool class_has_init_function_v = class_has_init_function<T>::value;

namespace archive_helper {
    template<typename T>
    inline void reader(archive js_j, T &js_t);

    template<>
    inline void reader<vec2i>(archive arch, vec2i &v) { v = arch.r_vec2i_impl({ 0, 0 }, "x", "y"); }

    template<>
    inline void reader<tile2i>(archive arch, tile2i &v) { vec2i t = arch.r_vec2i_impl({ 0, 0 }, "i", "j"); v = { t.x, t.y }; }

    template<>
    inline void reader<image_desc>(archive arch, image_desc &v) { arch.r_desc_impl(v); }

    template<>
    inline void reader<xstring>(archive arch, xstring &v) { v = arch.to_string(); }

    template<typename T> constexpr bool class_has_archive_reader() { return false; }
}

namespace config_reflect {
    enum e_kind : uint8_t { kind_int, kind_uint, kind_float, kind_bool, kind_struct, kind_custom };

    struct struct_info;
    struct container_info;

    struct field_info {
        pcstr name;
        uint32_t offset;
        e_kind kind;
        uint32_t size;
        const struct_info* nested;
        const std::type_info* custom;
        const container_info* container;
    };

    enum e_shape : uint8_t { shape_list, shape_array, shape_map, shape_keyed };

    struct container_info {
        using visit_fn = void(void* context, pcstr key, const void* item);
        using fill_fn = void(void* context, void* row);

        e_shape shape;
        uint32_t size;
        uint32_t align;
        uint32_t capacity;
        field_info item;
        const void* defaults;
        size_t (*count)(const void* container);
        void* (*at)(void* container, size_t index);
        void* (*add)(void* container, pcstr key);
        const void* (*find)(const void* container, pcstr key);
        void (*clear)(void* container);
        void (*each)(const void* container, void* context, visit_fn* visit);
        void* (*place)(void* container, void* context, fill_fn* fill);
    };

    struct struct_info {
        pcstr name;
        uint32_t size;
        uint32_t align;
        std::vector<field_info> fields;
    };

    template <typename T>
    struct reflect {
        static constexpr bool defined = false;
        template <typename R = T>
        static const struct_info* info() {
            return nullptr;
        }
    };

    template <typename F>
    const container_info* container_of();

    template <typename F>
    field_info describe(pcstr name, uint32_t offset) {
        field_info result{name, offset, kind_custom, uint32_t(sizeof(F)), nullptr, &typeid(F), nullptr};
        if constexpr (std::is_same_v<F, bool>) {
            result.kind = kind_bool;
        } else if constexpr (std::is_enum_v<F>) {
            result.kind = std::is_signed_v<std::underlying_type_t<F>> ? kind_int : kind_uint;
        } else if constexpr (std::is_integral_v<F>) {
            result.kind = std::is_signed_v<F> ? kind_int : kind_uint;
        } else if constexpr (std::is_floating_point_v<F>) {
            result.kind = kind_float;
        } else if constexpr (reflect<F>::defined) {
            result.kind = kind_struct;
            result.nested = reflect<F>::template info<>();
        } else {
            result.container = container_of<F>();
        }
        return result;
    }

    template <typename S, typename B, typename F>
    field_info field(pcstr name, F B::* member) {
        alignas(S) static unsigned char storage[sizeof(S)];
        S* object = reinterpret_cast<S*>(storage);
        const auto* address = reinterpret_cast<const unsigned char*>(&(static_cast<B*>(object)->*member));
        return describe<F>(name, uint32_t(address - storage));
    }

    template <typename C, typename T>
    struct container_base {
        using item_t = T;

        static const void* defaults() {
            static const T value = T();
            return &value;
        }
        static size_t count(const void* c) { return ((const C*)c)->size(); }
        static void* at(void* c, size_t index) { return &(*(C*)c)[index]; }
        static const void* find(const void*, pcstr) { return nullptr; }
        static void each(const void* c, void* context, container_info::visit_fn* visit) {
            for (const T& item : *(const C*)c) {
                visit(context, nullptr, &item);
            }
        }
        static void* place(void*, void*, container_info::fill_fn*) { return nullptr; }
    };

    template <typename C, typename T, size_t N>
    struct list_ops : container_base<C, T> {
        static constexpr e_shape shape = shape_list;
        static constexpr size_t capacity = N;

        static void* add(void* c, pcstr) {
            C& list = *(C*)c;
            return list.size() < N ? &list.emplace_back() : nullptr;
        }
        static void clear(void* c) { ((C*)c)->clear(); }
    };

    template <typename F>
    struct container_ops;

    template <typename T, size_t N>
    struct container_ops<svector<T, N>> : list_ops<svector<T, N>, T, N> {};

    template <typename T, size_t N, bool W>
    struct container_ops<hvector<T, N, W>> : list_ops<hvector<T, N, W>, T, N> {};

    template <typename T, size_t N>
    struct container_ops<std::array<T, N>> : container_base<std::array<T, N>, T> {
        static constexpr e_shape shape = shape_array;
        static constexpr size_t capacity = N;

        static void* add(void*, pcstr) { return nullptr; }
        static void clear(void* c) { *(std::array<T, N>*)c = std::array<T, N>(); }
    };

    template <typename T>
    struct container_ops<stable_array<T>> : container_base<stable_array<T>, T> {
        static constexpr e_shape shape = shape_keyed;
        static constexpr size_t capacity = stable_array_max_elements<T>::max_elements;

        static void* add(void*, pcstr) { return nullptr; }
        static void clear(void* c) { ((stable_array<T>*)c)->fill(T()); }
        static void* place(void* c, void* context, container_info::fill_fn* fill) {
            T row = T();
            fill(context, &row);
            const size_t slot = std::hash<T>()(row);
            if (slot >= capacity) {
                return nullptr;
            }
            T& item = (*(stable_array<T>*)c)[slot];
            item = row;
            return &item;
        }
    };

    template <typename T>
    struct container_ops<std::unordered_map<xstring, T>> : container_base<std::unordered_map<xstring, T>, T> {
        using map_t = std::unordered_map<xstring, T>;
        static constexpr e_shape shape = shape_map;
        static constexpr size_t capacity = 0;

        static void* at(void*, size_t) { return nullptr; }
        static void* add(void* c, pcstr key) {
            T& item = (*(map_t*)c)[xstring(key)];
            item = T();
            item.key = xstring(key);
            return &item;
        }
        static const void* find(const void* c, pcstr key) {
            const auto it = ((const map_t*)c)->find(xstring(key));
            return it == ((const map_t*)c)->end() ? nullptr : &it->second;
        }
        static void clear(void* c) { ((map_t*)c)->clear(); }
        static void each(const void* c, void* context, container_info::visit_fn* visit) {
            for (const auto& [key, item] : *(const map_t*)c) {
                visit(context, key.c_str(), &item);
            }
        }
    };

    template <typename F, typename = void>
    struct is_container : std::false_type {};

    template <typename F>
    struct is_container<F, std::void_t<typename container_ops<F>::item_t>> : std::true_type {};

    template <typename F>
    const container_info* container_of() {
        if constexpr (is_container<F>::value) {
            using ops = container_ops<F>;
            static const container_info info{ops::shape, uint32_t(sizeof(F)), uint32_t(alignof(F)),
              uint32_t(ops::capacity), describe<typename ops::item_t>("", 0), ops::defaults(), &ops::count, &ops::at,
              &ops::add, &ops::find, &ops::clear, &ops::each, &ops::place};
            return &info;
        } else {
            return nullptr;
        }
    }
} // namespace config_reflect

#define ANK_REFLECT_FIELD(v1) result.fields.push_back(::config_reflect::field<reflected_t>(#v1, &reflected_t::v1));

// The problem is that  clang SFINAE trait class_has_load_function is working incorrectly. 
// Clang checks constexpr if more strictly, and even when the condition is false, it still checks 
// the syntactic correctness of the code inside the block.
template<typename ArchiveT, typename Type> inline void call_load_if_exists_impl(ArchiveT js_j, Type &js_t, std::true_type) { js_t.archive_load(js_j); }
template<typename ArchiveT, typename Type> inline void call_load_if_exists_impl(ArchiveT js_j, Type &js_t, std::false_type) { /*nothing to do, class has no load function*/ }
template<typename ArchiveT, typename Type> inline void call_load_if_exists(ArchiveT js_j, Type &js_t) { call_load_if_exists_impl(js_j, js_t, std::bool_constant<class_has_load_function_v<Type>>{}); }

template<typename Type> inline void call_unload_if_exists_impl(Type &js_t, std::true_type) { js_t.archive_unload(); }
template<typename Type> inline void call_unload_if_exists_impl(Type &js_t, std::false_type) { /* nothing to do, class has no load function */ }
template<typename Type> inline void call_unload_if_exists(Type &js_t) { call_unload_if_exists_impl(js_t, std::bool_constant<class_has_unload_function_v<Type>>{}); }

template<typename Type> inline void call_init_if_exists_impl(Type &js_t, std::true_type) { js_t.archive_init(); }
template<typename Type> inline void call_init_if_exists_impl(Type &js_t, std::false_type) { /*nothing to do, class has no load function*/ }
template<typename Type> inline void call_init_if_exists(Type &js_t) { call_init_if_exists_impl(js_t, std::bool_constant<class_has_init_function_v<Type>>{}); }

// Strict config checks: they only report, reading behaviour is unchanged.
// A value of the wrong type is always reported; with --log-config-keys also keys of a config
// object nothing read, and non-zero C++ defaults that a missing key resets to zero.
namespace archive_check {
    extern bool report_keys;

    // A JS error longjmps past destructors, so each frame/root remembers its depth and
    // truncates to it instead of popping whatever is on top.
    struct frame {
        frame(pcstr type_name, void* js_state);
        ~frame();
        frame(const frame&) = delete;
        frame& operator=(const frame&) = delete;
        size_t depth;
    };

    struct root {
        explicit root(pcstr name);
        ~root();
        root(const root&) = delete;
        root& operator=(const root&) = delete;
        size_t depth;
    };

    void note_key(pcstr key);
    // Reports keys of the config objects read since the last flush that no reader consumed.
    void flush();
    bool first_read(const void* field_addr);
    bool key_missing(void* js_state, pcstr key);
    void zeroed_default(pcstr field, const std::string& value, const void* addr);
    void wrong_type(pcstr key, pcstr expected);
    // Compares the issues collected so far with a baseline file (or rewrites it with update);
    // returns the number of new issues plus wrong-typed values.
    int check_baseline(pcstr path, bool update);

    template <typename T>
    inline void before_field(void* js_state, pcstr field, const T& v) {
        if (!report_keys || !first_read(&v)) {
            return;
        }
        std::string value;
        if constexpr (std::is_enum_v<T>) {
            if ((int64_t)v != 0)
                value = std::to_string((int64_t)v);
        } else if constexpr (std::is_same_v<T, bool>) {
            if (v)
                value = "true";
        } else if constexpr (std::is_arithmetic_v<T>) {
            if (v != T{})
                value = std::to_string(v);
        } else if constexpr (std::is_same_v<T, xstring>) {
            if (!v.empty())
                value = v.c_str();
        }
        if (!value.empty() && key_missing(js_state, field)) {
            zeroed_default(field, value, &v);
        }
    }
} // namespace archive_check

// ANK_CONFIG_STRUCT / ANK_CONFIG_PROPERTY open `namespace archive_helper` and specialize
// ::archive_helper::{reader,get,set,...}. Use them only at global (or named) namespace scope —
// never inside an anonymous namespace (MSVC: C2988 / nested archive_helper).
#define ANK_CONFIG_REFLECT(Type, ...)                                                                  \
    namespace config_reflect {                                                                         \
        template <>                                                                                    \
        struct reflect<Type> {                                                                         \
            static constexpr bool defined = true;                                                      \
            template <typename R = Type>                                                               \
            static const struct_info* info() {                                                         \
                using reflected_t = R;                                                                 \
                static const struct_info table = [] {                                                  \
                    struct_info result{#Type, uint32_t(sizeof(R)), uint32_t(alignof(R)), {}};          \
                    ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_REFLECT_FIELD, __VA_ARGS__)); \
                    return result;                                                                     \
                }();                                                                                   \
                return &table;                                                                         \
            }                                                                                          \
        };                                                                                             \
    }

#define ANK_CONFIG_STRUCT(Type, ...)                                                                \
    namespace archive_helper {                                                                      \
        template <>                                                                                 \
        constexpr bool class_has_archive_reader<Type>() {                                           \
            return true;                                                                            \
        }                                                                                           \
        template <>                                                                                 \
        inline void reader<Type>(archive js_j, Type& js_t) {                                        \
            archive_check::frame js_check(#Type, js_j.state);                                       \
            call_unload_if_exists(js_t);                                                            \
            ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_CONFIG_STRUCT_FROM, __VA_ARGS__)); \
            call_load_if_exists(js_j, js_t);                                                        \
        }                                                                                           \
    }                                                                                               \
    ANK_CONFIG_REFLECT(Type, __VA_ARGS__)

// See note on ANK_CONFIG_STRUCT above (global scope only).
#define ANK_CONFIG_PROPERTY(Type, ...)                                                            \
namespace archive_helper {                                                                        \
    template<> inline std::optional<bvariant> get<Type>(const Type &data, const xstring &name, bool c) { \
        if (!c) return {};                                                                        \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_PROPERTY_FROM, __VA_ARGS__));        \
        return {};                                                                                \
    }                                                                                             \
    template<> inline bool set<Type>(Type &data, const xstring &name, const bvariant &value, bool c) { \
        if (!c) return false;                                                                     \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_PROPERTY_SET, __VA_ARGS__));         \
        return false;                                                                             \
    }                                                                                             \
    template<> inline void names<Type>(std::vector<xstring> &out) {                               \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_PROPERTY_NAME, __VA_ARGS__));        \
    }                                                                                             \
}

#define ANK_DECLARE_CONFIG_ITERATOR(func) void func(); \
    namespace config {int ANK_CONFIG_PULL_VAR_NAME(func) = 1;} \
    static config::ArchiveIterator ANK_CONFIG_CC1(config_handler, __LINE__)(func)


#define ANK_REGISTER_CONFIG_ITERATOR(func) func(); \
    namespace config {int ANK_CONFIG_PULL_VAR_NAME(func) = 1;} \
    static config::ArchiveIterator ANK_CONFIG_CC1(config_handler, __LINE__)(func); void func() 

#define ANK_CONFIG_OBJECT_VARIABLE(a) \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_ ## a); \
    void config_load_ ## a() { a.archive_unload(); const bool ok = g_config_arch.r_section(a.archive_section(), [] (archive arch) { a.archive_load(arch); }); verify_no_crash(ok && "Variable not exist in config:" #a); a.archive_init(); }

#define ANK_CONFIG_OBJECT_VARIABLE_N(a, name)                              \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_##a);                          \
    void config_load_##a() {                                               \
        call_unload_if_exists(a);                                          \
        const bool ok = g_config_arch.r(name, a);                          \
        call_init_if_exists(a);                                            \
        verify_no_crash_var(ok, "Variable not exist in config: %s", name); \
    }

#define ANK_CONFIG_ACCESSOR_N(accessor, name)                              \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_##accessor);                   \
    void config_load_##accessor() {                                        \
        auto& a = accessor();                                              \
        call_unload_if_exists(a);                                          \
        const bool ok = g_config_arch.r(name, a);                          \
        call_init_if_exists(a);                                            \
        verify_no_crash_var(ok, "Variable not exist in config: %s", name); \
    }

#define ANK_CONFIG_ARRAY_VARIABLE(a, name)             \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_##a);      \
    void config_load_##a() {                           \
        a.archive_unload();                            \
        g_config_arch.r_array(name, [](archive arch) { \
            auto& it = a.emplace_back();               \
            archive_check::forget(&it, sizeof(it));    \
            a.archive_load(it, arch);                  \
        });                                            \
        a.archive_init();                              \
    }

#define ANK_CONFIG_OBJECTS_VARIABLE(a, name) \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_ ## a); \
    void config_load_ ## a() { g_config_arch.r(name, a); call_init_if_exists(a); }

#define ANK_ARRAY_VARIABLE(a) a; \
    ANK_CONFIG_ARRAY_VARIABLE(a, #a)

#define ANK_OBJECTS_VARIABLE(a) a; \
    ANK_CONFIG_OBJECTS_VARIABLE(a, #a)

#define ANK_VARIABLE(a) a; \
    ANK_CONFIG_OBJECT_VARIABLE_N(a, #a)

#define ANK_VARIABLE_N(a, name) a; \
    ANK_CONFIG_OBJECT_VARIABLE_N(a, name)

namespace config {

    void refresh(archive);
    archive load(pcstr filename);

    struct ConfigTag {};
    using config_iterator_function_cb = void();
    using ArchiveIterator = FuncLinkedList<config_iterator_function_cb *, ConfigTag>;

    struct type_enum {
        void (*sink)(int id, pcstr name) = nullptr;
        void (*table)(const std::type_info& type, std::string_view cpp_name, int size, bool is_signed,
          const token* values, int count, const token& end)
          = nullptr;
    };
    using config_iterator_enum_function_cb = void(type_enum);
    using EnumIterator = FuncLinkedList<config_iterator_enum_function_cb *, ConfigTag>;

} // end namespace config

template<> inline void archive::r<int>(pcstr name, int &v) { v = r_int(name); }
template<> inline void archive::r<int8_t>(pcstr name, int8_t &v) { v = r_int(name); }
template<> inline void archive::r<uint8_t>(pcstr name, uint8_t &v) { v = r_uint(name); }
template<> inline void archive::r<uint16_t>(pcstr name, uint16_t &v) { v = r_uint(name); }
template<> inline void archive::r<short>(pcstr name, short &v) { v = r_int(name); }
template<> inline void archive::r<uint32_t>(pcstr name, uint32_t &v) { v = r_uint(name); }
template<> inline void archive::r<bool>(pcstr name, bool &v) { v = r_bool(name); }
template<> inline void archive::r<float>(pcstr name, float &v) { v = r_float(name); }
template<> inline void archive::r<vec2i>(pcstr name, vec2i &v) { v = r_vec2i(name); }
template<> inline void archive::r<xstring>(pcstr name, xstring &v) { v = r_string(name); }
template<> inline void archive::r<tile2i>(pcstr name, tile2i &v) { v = r_tile2i(name); }
template<> inline void archive::r<image_desc>(pcstr name, image_desc &v) { r_desc(name, v); }
template<> inline void archive::r<bstring256>(pcstr name, bstring256 &v) { v = r_string(name).c_str(); }
template<> inline void archive::r<bstring32>(pcstr name, bstring32 &v) { v = r_string(name).c_str(); }

template<typename T>
inline void archive::r(T &s) { archive_helper::reader(*this, s); }

template<typename T>
inline void archive::r_struct(pcstr name, T &v) {
    this->r_section(name, [&] (archive sarch) {
        archive_helper::reader(sarch, v);
    });
}

template<bool global, size_t N, typename T>
inline bool archive::r_sarray_impl(pcstr name, std::array<T, N> &v) {
    if constexpr (global) {
        getglobal(name);
    } else {
        getproperty(-1, name);
    }

    auto it = v.begin();
    if (isarray(-1)) {
        int length = getlength(-1);
        length = std::min<int>(N, length);

        for (int i = 0; i < length; ++i) {
            getindex(-1, i);
            if constexpr (std::is_integral_v<T> || std::is_floating_point_v<T> || std::is_enum_v<T>) {
                double v = isnumber(-1) ? tonumber(-1) : 0.0;
                *it = static_cast<T>(v);
            } else {
                if (isobject(-1)) {
                    archive_helper::reader(archive(state), *it);
                }
            }
            it = std::next(it);
            pop(1);
        }
    }
    pop(1);
    return true;
}

template<bool global, typename T>
inline bool archive::r_stable_array_impl(pcstr name, T &arr) {
    using value_type = typename T::value_type;
    if constexpr (global) {
        getglobal(name);
    } else {
        getproperty(-1, name);
    }

    if (isarray(-1)) {
        int length = getlength(-1);
        using value_type = typename T::value_type;
        constexpr bool is_arithmetic = std::is_arithmetic_v<value_type>;
        if constexpr (is_arithmetic) {
            // numbers
            for (int i = 0; i < length; ++i) {
                getindex(-1, i);
                if (isnumber(-1)) {
                    double v = isnumber(-1) ? tonumber(-1) : 0.0;
                    value_type item = value_type(v);
                    const size_t slot = std::hash<value_type>()(item);
                    if (slot < arr.size()) {
                        arr[slot] = item;
                    } else {
                        log_slot_out_of_range(name, slot, arr.size());
                    }
                }
                pop(1);
            }
        } else {
            // objects
            for (int i = 0; i < length; ++i) {
                getindex(-1, i);
                if (isobject(-1)) {
                    value_type item = value_type();
                    archive_check::forget(&item, sizeof(item));
                    archive_helper::reader(*this, item);
                    const size_t slot = std::hash<value_type>()(item);
                    if (slot < arr.size()) {
                        arr[slot] = item;
                    } else {
                        log_slot_out_of_range(name, slot, arr.size());
                    }
                }
                pop(1);
            }
        }
    }
    pop(1);
    return true;
}

template<bool global, typename T>
inline bool archive::r_vector_impl(pcstr name, T &v, int max_size) {
    using value_type = typename T::value_type;
    v.clear();
    
    if constexpr (global) {
        getglobal(name);
    } else {
        getproperty(-1, name);
    }

    if (isarray(-1)) {
        int length = getlength(-1);
        if (max_size > 0) {
            length = std::min<int>(max_size, length);
        }

        for (int i = 0; i < length; ++i) {
            getindex(-1, i);
            if constexpr (std::is_integral_v<value_type> || std::is_floating_point_v<value_type> || std::is_enum_v<value_type>) {
                double item = isnumber(-1) ? tonumber(-1) : 0.0;
                v.push_back(static_cast<value_type>(item));
            } else {
                if (isobject(-1)) {
                    value_type item = value_type();
                    archive_check::forget(&item, sizeof(item));
                    archive_helper::reader(archive(state), item);
                    v.push_back(std::move(item));
                }
            }
            pop(1);
        }
    }
    pop(1);
    return true;
}

template<typename T>
inline void archive::r(pcstr name, T& v) {
    if constexpr (std::is_enum_v<T>) {
        v = this->r_type<T>(name);
    } else if constexpr(std::is_arithmetic_v<T>) {
        v = this->r<T>(name);
    } else {
        this->r_struct(name, v);
    }
}

template<typename T>
inline bool g_archive::r(pcstr name, T &obj) {
    if (!state) {
        return true;
    }

    archive_check::root config_root(name);
    return r_section(name, [&] (archive arch) { arch.r(obj); });
}