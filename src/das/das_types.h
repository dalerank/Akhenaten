#pragma once

#include "daScript/daScript.h"

#include "das/das_vm.h"
#include "figure/figure.h"

#include <array>
#include <vector>

MAKE_TYPE_FACTORY(Figure, figure);

struct das_figure_hook_spec {
    pcstr name;
    int int_args;
};

extern const std::array<das_figure_hook_spec, DAS_FIGURE_HOOKS> das_figure_hook_specs;

struct das_es_target {
    std::vector<e_figure_type> types;
    e_das_figure_hook hook = DAS_FIGURE_HOOKS;

    bool parse(const das::AnnotationArgumentList& args, das::string& err);
    bool parse_types(const das::AnnotationArgumentList& args, das::string& err);
    bool add_type(const das::AnnotationArgument& arg, pcstr annotation, das::string& err);
    static e_figure_type figure_type(const das::string& name);
};
