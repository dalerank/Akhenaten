#pragma once

#include "city/constants.h"
#include "core/xstring.h"

#include <memory>
#include <vector>

struct autoconfig_window;
struct common_info_window;

// Windows whose section and behaviour come from das, by the kind the das class names.
struct script_windows_t {
    script_windows_t();
    ~script_windows_t();

    void reload();
    bool is_advisor_window(const xstring& id) const;

private:
    std::vector<std::unique_ptr<common_info_window>> infos;
    std::vector<std::unique_ptr<autoconfig_window>> windows;
    std::vector<xstring> advisors;

    void clear();
};

script_windows_t& script_windows();
