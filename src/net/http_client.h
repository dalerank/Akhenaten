#pragma once

#include "core/bstring.h"

#include <atomic>
#include <cstdint>
#include <string>

struct http_get_result {
    bool ok = false;
    long http_code = 0;
    std::string body;
    std::string headers;
};

struct http_progress {
    std::atomic<int64_t> received{0};
    std::atomic<int64_t> total{0};
    void (*changed)() = nullptr;
};

http_get_result http_get(pcstr url, long timeout_sec = 10, bool capture_headers = false,
  http_progress* progress = nullptr);
