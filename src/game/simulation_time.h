#pragma once

#include <cstdint>
#include "core/tokenum.h"

enum e_month {
    MONTH_JANUARY = 0,
    MONTH_FEBRUARY = 1,
    MONTH_MARCH = 2,
    MONTH_APRIL = 3,
    MONTH_MAY = 4,
    MONTH_JUNE = 5,
    MONTH_JULY = 6,
    MONTH_AUGUST = 7,
    MONTH_SEPTEMBER = 8,
    MONTH_OCTOBER = 9,
    MONTH_NOVEMBER = 10,
    MONTH_DECEMBER = 11,
    MONTH_COUNT 
};
using e_month_tokens_t = token_holder<e_month, MONTH_JANUARY, MONTH_COUNT>;
extern e_month_tokens_t e_month_tokens;

/**
 * @file
 * Game time.
 * One year has 12 months.
 * One month has 16 days.
 * One day has 50 ticks.
 */

struct game_date_t {
    int16_t year;
    int16_t month;

    game_date_t(int16_t y, int16_t m) : year(y), month(m) {}
    bool operator==(const game_date_t& o) const { return o.year == year && o.month == month; }
    bool operator<(const game_date_t& o) const { return year != o.year ? year < o.year : month < o.month; }
};

struct day_result {
    bool week_advanced;
    bool month_advanced;
};

struct simulation_time_t {
    enum {
        days_in_month = 16,
        days_in_week = 8,
        weeks_in_month = 2,
        ticks_in_day = 50,
        months_in_year = 12,
    };

    uint8_t tick;  // 50 ticks in a day
    uint8_t day;   // 16 days in a month
    uint8_t month; // 12 months in a year
    int16_t year;
    uint32_t total_days;

    void init(int year);
    int16_t years_since_start() const;
    int absolute_day(bool since_start) const;
    int absolute_tick(bool since_start = false) const;
    int absolute_tick_year_start() const;

    bool advance_tick();
    day_result advance_day();
    bool advance_month();
    void advance_year();

    game_date_t date() const { return {years_since_start(), month}; }
};

simulation_time_t& simtime();

struct event_advance_date {
    int year, month, mday, abdday, years_since_start;
};

struct event_advance_day : public event_advance_date {};
struct event_advance_week : public event_advance_date {};
struct event_advance_month : public event_advance_date {};

template <typename T>
T make_advance_event(const simulation_time_t& tm) {
    T event;
    static_cast<event_advance_date&>(event)
      = {tm.year, tm.month, tm.day, tm.absolute_day(true), tm.years_since_start()};
    return event;
}
