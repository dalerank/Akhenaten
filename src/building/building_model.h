#pragma once

#include "core/log.h"
#include "core/archive.h"
#include "building_static_params.h"
#include "building_planer_renderer.h"
#include "building_fwd.h"

class building_impl;

namespace buildings {

    using create_building_function_cb = building_impl*(e_building_type, building&);
    using load_building_static_params_cb = void();

    struct BuildingModelTag {};
    using BuildingParamIterator = FuncLinkedList<load_building_static_params_cb*, BuildingModelTag>;

    void register_ctor(e_building_type e, create_building_function_cb *fn);
    void unregister_ctor(e_building_type e);
    bool has_ctor(e_building_type e);

    template<typename T>
    struct model_t {
        using building_type = T;
        static constexpr e_building_type TYPE = T::TYPE;
        static constexpr pcstr CLSID = T::CLSID;

        static typename T::static_params &static_params() {
            static typename T::static_params _instance;
            return _instance;
        }

        model_t() {
            static_params().name = CLSID;
            static_params().type = TYPE;

            static BuildingParamIterator static_params_handler(&static_params_load);

            static typename T::preview planer_renderer;

            building_static_params::register_model(TYPE, static_params());
            building_static_params::config_model(TYPE)
              = {config_reflect::reflect<typename T::static_params>::template info<>(), &static_params(),
                &read_script_params};
            building_planer_renderer::register_model(TYPE, planer_renderer);
            register_ctor(TYPE, &create);
        }

        static const void* read_script_params() {
            static typename T::static_params params;
            params = typename T::static_params{};
            building_static_params& base = params;
            if (!g_config_arch.r(CLSID, base)) {
                return nullptr;
            }
            g_config_arch.r(CLSID, params);
            base.initialize();
            return &params;
        }

        static void static_params_load() {
            building_static_params &base = building_static_params::ref(TYPE);

            if (building_static_params::has_das_config(TYPE)) {
                static_params() = typename T::static_params{};
                base.name = CLSID;
                base.type = TYPE;
                building_static_params::load_das_config(TYPE, base);
                static_params().script_loaded();
            } else {
                const bool loaded = g_config_arch.r(CLSID, base);
                if (!loaded) {
                    logs::error("Failed to load building static params TYPE=%d CLSID=%s vm=%p", (int)TYPE, CLSID,
                      g_config_arch.state);
                }
                verify_no_crash(loaded);
                g_config_arch.r(CLSID, static_params());
            }

            base.initialize();
        }

        static building_impl *create(e_building_type e, building &b);
    };

} // buildings
