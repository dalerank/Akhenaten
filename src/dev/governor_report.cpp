#include "dev/governor_report.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>

bool governor_report_t::parse_fields(const std::string& line, fields_t& fields) {
    size_t i = line.find('{');
    if (i == std::string::npos) {
        return false;
    }
    ++i;
    const auto skip_space = [&] {
        while (i < line.size() && (line[i] == ' ' || line[i] == '\t' || line[i] == '\r')) {
            ++i;
        }
    };
    const auto read_string = [&](std::string& out) {
        out.clear();
        for (++i; i < line.size() && line[i] != '"'; ++i) {
            if (line[i] == '\\' && i + 1 < line.size()) {
                ++i;
            }
            out += line[i];
        }
        ++i;
    };
    while (i < line.size()) {
        skip_space();
        if (i >= line.size() || line[i] == '}') {
            return true;
        }
        if (line[i] == ',') {
            ++i;
            continue;
        }
        if (line[i] != '"') {
            return false;
        }
        std::string key;
        read_string(key);
        skip_space();
        if (i >= line.size() || line[i] != ':') {
            return false;
        }
        ++i;
        skip_space();
        std::string value;
        if (i < line.size() && line[i] == '"') {
            read_string(value);
        } else if (i < line.size() && (line[i] == '[' || line[i] == '{')) {
            const size_t start = i;
            int depth = 0;
            bool quoted = false;
            for (; i < line.size(); ++i) {
                const char c = line[i];
                if (quoted) {
                    if (c == '\\') {
                        ++i;
                    } else if (c == '"') {
                        quoted = false;
                    }
                    continue;
                }
                if (c == '"') {
                    quoted = true;
                } else if (c == '[' || c == '{') {
                    ++depth;
                } else if ((c == ']' || c == '}') && --depth == 0) {
                    ++i;
                    break;
                }
            }
            value = line.substr(start, i - start);
        } else {
            const size_t start = i;
            while (i < line.size() && line[i] != ',' && line[i] != '}') {
                ++i;
            }
            value = line.substr(start, i - start);
        }
        fields[key] = value;
    }
    return true;
}

int governor_report_t::number(const fields_t& fields, pcstr key, int fallback) {
    const auto it = fields.find(key);
    return it == fields.end() || it->second.empty() ? fallback : std::atoi(it->second.c_str());
}

std::string governor_report_t::text(const fields_t& fields, pcstr key) {
    const auto it = fields.find(key);
    return it == fields.end() ? std::string() : it->second;
}

bool governor_report_t::refusal(const std::string& out) {
    return out != "placed" && out != "done";
}

std::string governor_report_t::summary(const std::map<std::string, int>& counts) {
    std::vector<std::pair<std::string, int>> sorted(counts.begin(), counts.end());
    std::stable_sort(sorted.begin(), sorted.end(), [](const auto& a, const auto& b) { return a.second > b.second; });
    std::string out;
    for (const auto& [name, count] : sorted) {
        out += out.empty() ? "" : " ";
        out += name + "=" + std::to_string(count);
    }
    return out;
}

std::string governor_report_t::describe(const entry_t& entry) {
    std::string out = "day " + std::to_string(entry.day) + " " + entry.date + " " + entry.rule;
    if (!entry.what.empty()) {
        out += " " + entry.what;
    }
    out += " " + entry.out;
    if (!entry.at.empty()) {
        out += " at " + entry.at;
    }
    const std::string why = text(entry.fields, "why");
    if (!why.empty()) {
        out += " why " + why;
    }
    const std::string detail = text(entry.fields, "detail");
    if (!detail.empty()) {
        out += " (" + detail + ")";
    }
    return out;
}

bool governor_report_t::load(pcstr path, journal_t& journal) const {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        std::printf("cannot read %s\n", path);
        return false;
    }
    journal.path = path;
    std::string line;
    while (std::getline(in, line)) {
        entry_t entry;
        if (!parse_fields(line, entry.fields)) {
            continue;
        }
        entry.kind = text(entry.fields, "kind");
        entry.day = number(entry.fields, "day", 0);
        entry.date = text(entry.fields, "date");
        entry.rule = text(entry.fields, "rule");
        entry.what = text(entry.fields, "want");
        if (entry.what.empty()) {
            entry.what = text(entry.fields, "act");
        }
        entry.out = text(entry.fields, "out");
        entry.at = text(entry.fields, "at");
        entry.from = number(entry.fields, "from", entry.day);
        entry.to = number(entry.fields, "to", entry.day);
        entry.count = number(entry.fields, "count", 1);
        journal.entries.push_back(std::move(entry));
    }
    return true;
}

void governor_report_t::print_result(const journal_t& journal) const {
    std::printf("== %s\n", journal.path.c_str());
    int decisions = 0;
    int months = 0;
    for (const entry_t& entry : journal.entries) {
        decisions += entry.kind == "decision" ? 1 : 0;
        months += entry.kind == "month" ? 1 : 0;
        if (entry.kind == "start") {
            std::printf("start: governor=%s mission=%s seed=%s city=%s\n", text(entry.fields, "governor").c_str(),
              text(entry.fields, "mission").c_str(), text(entry.fields, "seed").c_str(),
              text(entry.fields, "city").c_str());
        } else if (entry.kind == "result") {
            std::printf("result: won_month=%s failed=%s day=%d\n", text(entry.fields, "won_month").c_str(),
              text(entry.fields, "failed").c_str(), entry.day);
        }
    }
    std::printf("lines: %d decisions, %d months\n", decisions, months);
}

void governor_report_t::print_rules(const journal_t& journal) const {
    std::map<std::string, rule_stats_t> rules;
    for (const entry_t& entry : journal.entries) {
        if (entry.kind != "decision" && entry.kind != "repeat") {
            continue;
        }
        rule_stats_t& stats = rules[entry.rule];
        const int attempts = entry.kind == "repeat" ? entry.count - 1 : 1;
        stats.attempts += attempts;
        if (entry.out == "placed") {
            stats.placed += attempts;
        } else if (entry.out == "done") {
            stats.done += attempts;
        } else {
            stats.refusals[entry.out] += attempts;
        }
    }
    std::printf("\n%-12s %8s %7s %6s  refusals\n", "rule", "attempts", "placed", "done");
    for (const auto& [rule, stats] : rules) {
        std::printf("%-12s %8d %7d %6d  %s\n", rule.c_str(), stats.attempts, stats.placed, stats.done,
          summary(stats.refusals).c_str());
    }
}

void governor_report_t::print_stretches(const journal_t& journal) const {
    std::vector<const entry_t*> marks;
    for (const entry_t& entry : journal.entries) {
        if (entry.kind == "decision" || entry.kind == "repeat") {
            marks.push_back(&entry);
        }
    }
    std::stable_sort(marks.begin(), marks.end(), [](const entry_t* a, const entry_t* b) { return a->to < b->to; });
    std::map<std::string, stretch_t> open;
    std::map<std::string, int> last_success;
    std::vector<stretch_t> closed;
    const auto close = [&](const std::string& rule) {
        auto it = open.find(rule);
        if (it != open.end()) {
            closed.push_back(it->second);
            open.erase(it);
        }
    };
    for (const entry_t* entry : marks) {
        if (!refusal(entry->out)) {
            close(entry->rule);
            last_success[entry->rule] = entry->to;
            continue;
        }
        const auto success = last_success.find(entry->rule);
        const int from = success == last_success.end() ? entry->from : std::max(entry->from, success->second + 1);
        stretch_t& stretch = open[entry->rule];
        if (stretch.from < 0 || from < stretch.from) {
            stretch.rule = entry->rule;
            stretch.from = from;
        }
        stretch.to = std::max(stretch.to, entry->to);
        const int attempts = entry->kind == "repeat" ? entry->count - 1 : 1;
        stretch.attempts += attempts;
        stretch.reasons[entry->out] += attempts;
        stretch.wants[entry->what.empty() ? std::string("-") : entry->what] += attempts;
    }
    while (!open.empty()) {
        close(open.begin()->first);
    }
    std::stable_sort(closed.begin(), closed.end(),
      [](const stretch_t& a, const stretch_t& b) { return a.to - a.from > b.to - b.from; });
    std::printf("\nlongest refusal stretches (days without a placement or action of the rule)\n");
    for (size_t i = 0; i < closed.size() && i < 12; ++i) {
        const stretch_t& stretch = closed[i];
        std::printf("%-12s days %d-%d (%d) attempts=%d reasons: %s wants: %s\n", stretch.rule.c_str(), stretch.from,
          stretch.to, stretch.to - stretch.from + 1, stretch.attempts, summary(stretch.reasons).c_str(),
          summary(stretch.wants).c_str());
    }
}

void governor_report_t::print_divergence(const journal_t& a, const journal_t& b) const {
    std::vector<const entry_t*> left;
    std::vector<const entry_t*> right;
    for (const entry_t& entry : a.entries) {
        if (entry.kind == "decision") {
            left.push_back(&entry);
        }
    }
    for (const entry_t& entry : b.entries) {
        if (entry.kind == "decision") {
            right.push_back(&entry);
        }
    }
    const auto same = [](const entry_t* x, const entry_t* y) {
        return x->day == y->day && x->rule == y->rule && x->what == y->what && x->out == y->out && x->at == y->at;
    };
    size_t first = 0;
    while (first < left.size() && first < right.size() && same(left[first], right[first])) {
        ++first;
    }
    std::printf("\n== divergence\n");
    if (first == left.size() && first == right.size()) {
        std::printf("the decisions are the same (%d)\n", (int)left.size());
        return;
    }
    const int day = first < left.size() && first < right.size() ? std::min(left[first]->day, right[first]->day)
                    : first < left.size()                       ? left[first]->day
                                                                : right[first]->day;
    std::printf("first different decision #%d, day %d\n", (int)first + 1, day);
    const size_t from = first > 3 ? first - 3 : 0;
    for (const auto& [name, list] : {std::make_pair(&a.path, &left), std::make_pair(&b.path, &right)}) {
        std::printf("-- %s\n", name->c_str());
        for (size_t i = from; i < list->size() && i < first + 4; ++i) {
            std::printf("%s %s\n", i == first ? ">" : " ", describe(*(*list)[i]).c_str());
        }
    }
}

void governor_report_t::print_month_divergence(const journal_t& a, const journal_t& b) const {
    std::vector<const entry_t*> left;
    std::vector<const entry_t*> right;
    for (const entry_t& entry : a.entries) {
        if (entry.kind == "month") {
            left.push_back(&entry);
        }
    }
    for (const entry_t& entry : b.entries) {
        if (entry.kind == "month") {
            right.push_back(&entry);
        }
    }
    static const pcstr keys[] = {"pop", "funds", "unemployment", "food_stored", "ratings"};
    for (size_t i = 0; i < left.size() && i < right.size(); ++i) {
        for (pcstr key : keys) {
            const std::string x = text(left[i]->fields, key);
            const std::string y = text(right[i]->fields, key);
            if (x != y) {
                std::printf("first different month line #%d %s: %s %s vs %s\n", (int)i + 1, left[i]->date.c_str(), key,
                  x.c_str(), y.c_str());
                return;
            }
        }
    }
    std::printf("month lines agree on pop/funds/unemployment/food/ratings for %d months\n",
      (int)std::min(left.size(), right.size()));
}

int governor_report_t::run(pcstr first, pcstr second) {
    journal_t a;
    if (!load(first, a)) {
        return 1;
    }
    print_result(a);
    print_rules(a);
    print_stretches(a);
    if (!second || !*second) {
        return 0;
    }
    journal_t b;
    if (!load(second, b)) {
        return 1;
    }
    std::printf("\n");
    print_result(b);
    print_rules(b);
    print_divergence(a, b);
    print_month_divergence(a, b);
    return 0;
}
