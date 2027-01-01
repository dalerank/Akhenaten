#pragma once

#include <memory>

struct das_mcp_program;

class das_mcp_t {
public:
    das_mcp_t();
    ~das_mcp_t();

    static bool available();
    bool is_on() const { return program != nullptr; }
    void request(bool enabled) { wanted = enabled; }
    void update();
    void shutdown();

private:
    std::unique_ptr<das_mcp_program> program;
    bool wanted = false;
};

das_mcp_t& das_mcp();
