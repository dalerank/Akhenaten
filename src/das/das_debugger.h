#pragma once

#include "daScript/daScript.h"

#include <string>

class das_debugger_t {
public:
    static bool available();
    bool is_on() const { return on; }
    void request(bool enabled) { wanted = enabled; }
    void apply();
    void attach_to(das::CodeOfPolicies& policies, das::FileAccess& files) const;
    void release();

private:
    void set_arguments();

    bool on = false;
    bool wanted = false;
    std::string port;
    char* arguments[3] = {};
};

das_debugger_t& das_debugger();
