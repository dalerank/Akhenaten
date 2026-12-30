#include "game/simulation_time.h"
#include "core/profiler.h"
#include "core/random.h"
#include "core/script_native.h"

int __game_absolute_day() {
    return simtime().absolute_day(true);
}
ANK_FUNCTION(__game_absolute_day)
int __game_simtime_absolute_day(bool since_start) {
    return simtime().absolute_day(since_start);
}
ANK_FUNCTION(__game_simtime_absolute_day)
int __game_simtime_absolute_tick(bool since_start) {
    return simtime().absolute_tick(since_start);
}
ANK_FUNCTION(__game_simtime_absolute_tick)
int __random_hash(int a, int b, int c) {
    return (int)(random_hash(a, b, c) >> 1);
}
ANK_FUNCTION(__random_hash)

ANK_GLOBAL_OBJECT(simtime(), __game_simtime, tick, day, month, year);
