#include "building/building_das.h"

#include "building/building.h"
#include "building/building_impl.h"
#include "building/building_industry.h"
#include "building/building_model.h"
#include "building/building_planer_renderer.h"
#include "core/log.h"
#include "das/das_vm.h"

#include <array>
#include <cstring>
#include <memory>

namespace {
    struct das_building_model {
        bstring64 name;
        building_static_params params;
    };

    std::array<std::unique_ptr<das_building_model>, BUILDING_MAX> models;
    building_planer_renderer planer;

    building_impl* create(e_building_type, building& b) {
        return b.acquire_impl<building_impl>();
    }

    building_impl* create_industry(e_building_type, building& b) {
        return b.acquire_impl<building_industry>();
    }
} // namespace

void building_das_register_models() {
    for (int i = BUILDING_NONE + 1; i < BUILDING_MAX; i++) {
        const e_building_type type = (e_building_type)i;
        if (models[i] || !das_vm().has_building_config(type) || buildings::has_ctor(type)) {
            continue;
        }

        auto model = std::make_unique<das_building_model>();
        model->name = e_building_type_tokens.name(type);
        model->name.tolower();
        model->params.type = type;
        model->params.name = model->name.c_str();
        das_vm().building_config(type, model->params);
        model->params.script_loaded();
        model->params.initialize();

        building_static_params::register_model(type, model->params);
        building_planer_renderer::register_model(type, planer);
        const bool industry = !strcmp(das_vm().building_base(type), "Industry");
        buildings::register_ctor(type, industry ? &create_industry : &create);
        logs::info("[das] building %s registered", model->name.c_str());
        models[i] = std::move(model);
    }
}
