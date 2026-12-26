#pragma once

#include "window/window_info.h"
#include "figure/figure.h"
#include "core/typename.h"

struct figure_info_window : public common_info_window {
    figure_info_window();

    svector<e_figure_type, 16> related_figures;

    virtual void setup(const ui::window_params& p) override;

    virtual void window_info_foreground(object_info &c) override;

    virtual void init(object_info &c) override;
    virtual bool check(object_info &c) override;
    figure *figure_get(object_info &c);
};

template<typename T>
struct figure_info_window_t : public figure_info_window {
    virtual xstring section() const override {
        static type_name_holder<T> _impl;
        static xstring _section = type_simplified_name(_impl.value.data());
        return _section;
    }
};
