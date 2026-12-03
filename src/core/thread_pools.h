#pragma once

#include "core/threading.h"

namespace threading {

    thread_pool& task_pool();
    thread_pool& rpc_pool();

} // namespace threading
