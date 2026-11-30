#include "scenario/criteria_chunks.h"

#include "scenario/criteria.h"
#include "io/io_buffer.h"

void max_year_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_UINT32, &scenario_criteria()._max_game_year);
}
