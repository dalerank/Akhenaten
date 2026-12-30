#pragma once

#include "core/log.h"
#include "core/config_reflect.h"
#include "building_static_params.h"
#include "building_planer_renderer.h"
#include "building_fwd.h"

class building_impl;

namespace buildings {

    using create_building_function_cb = building_impl*(e_building_type, building&);
    using load_building_static_params_cb = void();

    struct BuildingModelTag {};
    using BuildingParamIterator = FuncLinkedList<load_building_static_params_cb*, BuildingModelTag>;

    void register_ctor(e_building_type e, create_building_function_cb* fn);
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
              = {config_reflect::reflect<typename T::static_params>::template info<>(), &static_params()};
            building_planer_renderer::register_model(TYPE, planer_renderer);
            register_ctor(TYPE, &create);
        }

        static void static_params_load() {
            building_static_params& base = building_static_params::ref(TYPE);
            static_params() = typename T::static_params{};
            base.name = CLSID;
            base.type = TYPE;
            const bool has_config = building_static_params::has_das_config(TYPE);
            if (!has_config) {
                logs::error("Building %s has no config", CLSID);
            }
            verify_no_crash(has_config);
            building_static_params::load_das_config(TYPE, base);
            static_params().script_loaded();
            base.initialize();
        }

        static building_impl *create(e_building_type e, building &b);
    };

} // buildings
