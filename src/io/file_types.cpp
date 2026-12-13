#include "io/file_types.h"

file_types_t& file_types() {
    static file_types_t data;
    return data;
}
