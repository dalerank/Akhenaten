#include "core/thread_pools.h"

namespace threading {

    thread_pool& task_pool() {
        static thread_pool instance;
        return instance;
    }

    thread_pool& rpc_pool() {
        static thread_pool instance;
        return instance;
    }

} // namespace threading
