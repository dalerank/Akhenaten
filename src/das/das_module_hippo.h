#pragma once

#include "das/das_types.h"

#include "figuretype/animal_hippo.h"

struct das_hippo_bindings {
    static void add(das::Module& module, das::ModuleLibrary& lib);

private:
    static const figure_hippo::static_params* params();
    static figure_hippo::runtime_data_t* data(figure& f);
    static bool forbidden_prey(int32_t type);
};
