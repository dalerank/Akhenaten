#pragma once

class building;

struct event_rioter_created {
    int id;
};

struct city_crime_t {
    void create_robber(building& house);
    void generate_criminals();
    void update_day();
};

city_crime_t& city_crime();
