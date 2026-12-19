#pragma once

#include "core/bstring.h"

#include <map>
#include <string>
#include <vector>

class governor_report_t {
public:
    int run(pcstr first, pcstr second);

private:
    using fields_t = std::map<std::string, std::string>;

    struct entry_t {
        std::string kind;
        int day = 0;
        std::string date;
        std::string rule;
        std::string what;
        std::string out;
        std::string at;
        int from = 0;
        int to = 0;
        int count = 1;
        fields_t fields;
    };

    struct rule_stats_t {
        int attempts = 0;
        int placed = 0;
        int done = 0;
        std::map<std::string, int> refusals;
    };

    struct stretch_t {
        std::string rule;
        int from = -1;
        int to = -1;
        int attempts = 0;
        std::map<std::string, int> reasons;
        std::map<std::string, int> wants;
    };

    struct journal_t {
        std::string path;
        std::vector<entry_t> entries;
    };

    static bool parse_fields(const std::string& line, fields_t& fields);
    static int number(const fields_t& fields, pcstr key, int fallback);
    static std::string text(const fields_t& fields, pcstr key);
    static bool refusal(const std::string& out);
    static std::string summary(const std::map<std::string, int>& counts);
    static std::string describe(const entry_t& entry);
    bool load(pcstr path, journal_t& journal) const;
    void print_rules(const journal_t& journal) const;
    void print_stretches(const journal_t& journal) const;
    void print_result(const journal_t& journal) const;
    void print_divergence(const journal_t& a, const journal_t& b) const;
    void print_month_divergence(const journal_t& a, const journal_t& b) const;
};
