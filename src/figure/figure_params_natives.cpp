#include "figure/figure_static_params.h"
#include "figure/figure_type.h"
#include "core/script_native.h"

#include <cstdio>
#include <cstring>

static const figure_static_params* figure_params_for_type(int type) {
    if (type <= FIGURE_NONE || type >= FIGURE_MAX) {
        return nullptr;
    }
    return &figure_static_params::get((e_figure_type)type);
}

static std::optional<bvariant> figure_own_number(const figure_static_params& params, int type, pcstr property) {
    const figure_config_model& model = figure_static_params::config_model((e_figure_type)type);
    const config_reflect::struct_info* own = model.own_params;
    if (!own) {
        return {};
    }
    for (const config_reflect::field_info& field : own->fields) {
        const bool is_unsigned = field.kind == config_reflect::kind_uint || field.kind == config_reflect::kind_bool;
        if (
          strcmp(field.name, property) || field.size > 4 || (field.kind != config_reflect::kind_int && !is_unsigned)) {
            continue;
        }
        uint32_t bits = 0;
        memcpy(&bits, model.own_data(params) + field.offset, field.size);
        const int unused_bits = 32 - field.size * 8;
        return is_unsigned ? bvariant(bits) : bvariant((int32_t)(bits << unused_bits) >> unused_bits);
    }
    return {};
}

std::optional<bvariant> __figure_get_static_params_property(int type, pcstr property) {
    const figure_static_params* params = figure_params_for_type(type);
    if (!params) {
        return {};
    }
    const std::optional<bvariant> common = archive_helper::get(*params, property, true);
    return common ? common : figure_own_number(*params, type, property);
}
ANK_FUNCTION(__figure_get_static_params_property)
