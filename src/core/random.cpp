#include "core/random.h"
#include "core/xvalue.h"

#include <string.h>
// #include <cmath>

struct anti_scum_data_t {
    uint32_t seed = 1;
    bool clock_reseed = true;
};

static anti_scum_data_t& anti_scum() {
    return xvalue<anti_scum_data_t>::ref();
}

const random_data_t* random_data_struct() {
    return &xvalue<random_data_t>::ref();
}

void random_init() {
    auto& data = xvalue<random_data_t>::ref();
    memset(&data, 0, sizeof(data));
    data.iv1 = 0x54657687;
    data.iv2 = 0x72641663;
}

void random_bits_fill() {
    auto& data = xvalue<random_data_t>::ref();
    data.random1_3bit = data.iv1 & 0x7;
    data.random1_7bit = data.iv1 & 0x7f;
    data.random1_15bit = data.iv1 & 0x7fff;
    data.random2_3bit = data.iv2 & 0x7;
    data.random2_7bit = data.iv2 & 0x7f;
    data.random2_15bit = data.iv2 & 0x7fff;
}
void random_generate_next() {
    auto& data = xvalue<random_data_t>::ref();
    data.pool[data.pool_index++] = data.random1_7bit;
    if (data.pool_index >= MAX_RANDOM)
        data.pool_index = 0;

    for (int i = 0; i < 31; i++) {
        unsigned int r1 = (((data.iv1 & 0x10) >> 4) ^ data.iv1) & 1;
        unsigned int r2 = (((data.iv2 & 0x10) >> 4) ^ data.iv2) & 1;
        data.iv1 = data.iv1 >> 1;
        data.iv2 = data.iv2 >> 1;
        if (r1)
            data.iv1 |= 0x40000000;
        if (r2)
            data.iv2 |= 0x40000000;
    }
    random_bits_fill();
}

void random_generate_pool() {
    auto& data = xvalue<random_data_t>::ref();
    data.pool_index = 0;
    for (int i = 0; i < MAX_RANDOM; i++) {
        random_generate_next();
    }
}

void random_TEMP_SET_DEBUG(uint32_t iv1, uint32_t iv2) {
    auto& data = xvalue<random_data_t>::ref();
    data.iv1 = iv1;
    data.iv2 = iv2;
    random_bits_fill();
}

int8_t random_byte() {
    return xvalue<random_data_t>::ref().random1_7bit;
}
int8_t random_byte_alt() {
    return xvalue<random_data_t>::ref().random2_7bit;
}
int16_t random_short() {
    return xvalue<random_data_t>::ref().random1_15bit;
}
int32_t random_from_pool(int index) {
    auto& data = xvalue<random_data_t>::ref();
    return data.pool[(data.pool_index + index) % MAX_RANDOM];
}

void randomize_event_fields(int16_t field[4], int32_t* seed) {
    // original values
    auto f_fixed = field[1];
    auto f_min = field[2];
    auto f_max = field[3];

    // first operation
    if (f_fixed == -1) {
        if ((f_min > -1) && (f_max > -1) && (f_max == f_min)) {
            field[0] = f_fixed;
            return;
        }
    } else if (f_max == -1 && f_min <= 0) {
        field[0] = f_fixed;
        return;
    }

    // second operation
    random_generate_next();
    unsigned long long random_broche = xvalue<random_data_t>::ref().random1_15bit; //_DAT_00d3a360
    if (f_fixed < 0) {
        int field_range = f_max - f_min;
        // Guard: pak/scripts often leave min=max=-1 (or equal) → range 0. Original would
        // integer-divide-by-zero when cloning ONLY_VIA chain events (B2).
        if (field_range <= 0) {
            return;
        }
        *seed = (uint32_t)(random_broche / field_range);
        field[0] = (random_broche % field_range) + f_min;
        return;
    }

    // final composition
    int determinant;
    if (f_min < 0)
        determinant = 1;
    else
        determinant = (-1 < f_max) + 2;

    *seed = (int32_t)(random_broche / (unsigned long long)determinant);
    determinant = (int32_t)(random_broche % (unsigned long long)determinant);
    if (determinant != 0) {
        if (determinant == 1) {
            field[0] = f_min;
            return;
        }
        *seed = (int32_t)(uint16_t)f_max;
        field[0] = f_max;
        return;
    }

    // default value
    field[0] = f_fixed;
}

tile2i random_around_point(tile2i tile, tile2i src, int step, int bias, int max_dist) {
    random_generate_next();
    int det = 64 / step;
    int rand_x = random_byte() / det - step;
    int rand_y = random_byte_alt() / det - step;

    vec2i result = {src.x() + rand_x, src.y() + rand_y};

    int dist_x = (tile.x() - result.x);
    int dist_y = (tile.y() - result.y);
    if (bias <= 1)
        bias = 1;

    result.x += dist_x / bias;
    result.y += dist_y / bias;

    if (max_dist > 0) {
        dist_x = (tile.x() - result.x);
        dist_y = (tile.y() - result.y);
        if (dist_x > max_dist)
            result.x = tile.x() + max_dist;

        if (dist_x < -max_dist)
            result.x = tile.x() - max_dist;

        if (dist_y > max_dist)
            result.y = tile.y() + max_dist;

        if (dist_y < -max_dist)
            result.y = tile.y() - max_dist;
    }

    return {result.x, result.y};
}

// please email me if you have a better name for this
bool random_bool_lerp_scalar_int(int minimum, int maximum, int v) {
    // let's not make our life harder.
    v -= minimum;
    maximum -= minimum;
    minimum = 0;

    if (v <= minimum)
        return false;
    if (v >= maximum)
        return true;

    int length = maximum - minimum;
    int max_length = uint16_t(-1);
    float det = (float)max_length / (float)length;

    random_generate_next();
    uint16_t rand_short = (uint16_t)random_short();
    rand_short = rand_short / det;

    if (v < rand_short)
        return false;
    else
        return true;
}

// used in OG Pharaoh to get non-deterministic random values
uint16_t anti_scum_random_15bit(bool update) {
    if (update) {
        anti_scum().seed = anti_scum().seed * 214013 + 2531011;
        return anti_scum().seed >> 0x10 & 0x7fff;
    } else
        return anti_scum().seed;
}

bool anti_scum_random_bool() {
    int randm = anti_scum_random_15bit();
    randm = randm & 0x80000001;
    bool rnd_bool_test = randm == 0;
    if ((int)randm < 0) {
        rnd_bool_test = (randm - 1 | 0xfffffffe) == 0xffffffff;
    }
    return rnd_bool_test;
}

void anti_scum_srand(uint32_t seed) {
    anti_scum().seed = seed;
}

void anti_scum_reseed_from_clock(uint32_t millis) {
    if (anti_scum().clock_reseed) {
        anti_scum().seed = millis;
    }
}

void anti_scum_set_clock_reseed(bool enabled) {
    anti_scum().clock_reseed = enabled;
}

int random_int() {
    auto& data = xvalue<random_data_t>::ref();
    time_t t;
    t = time(&t);
    if (data.last_seed != t) {
        srand((unsigned int) t);
        data.last_seed = t;
    }
    return rand();
}

int random_int_between(const int min, const int max) {
    const int diff = max - min;
    int rnd = 0;
    if (diff > 0) {
        rnd = random_int() % diff;
    }
    return min + rnd;
}

double random_fractional() {
    return static_cast<double>(random_int()) / static_cast<double>(RAND_MAX);
}
