# Governor journal

`governor_journal_t` (`governor_journal.h/.cpp`) writes what the governors decided, one JSON object per line,
so a run can be read back and compared. It only reads city state: no RNG, no state changes; the reference
months stay the same with the journal on or off.

## Files

`<user-dir>/governor/`

- `m<mission>_<seed>.jsonl` — the reference playthrough (`reference_playthrough.cpp`), rewritten on each start.
- `city_<scenario name>.jsonl` (`city_m<mission>.jsonl` for a campaign mission without a name) — the in-city AI governor (`ai_governor.cpp`), appended while it is active.

Lines are buffered and written on each month line, when the journal closes (reference result, governor off,
city reset, game exit) and by the console command `gov_journal flush`.

## On / off

- Game setting `gameopt_governor_journal` (default off).
- Console: `gov_journal on | off | flush`.
- Always on under `--integraltests` (`integral_tests.cpp`), so every gate run leaves journals in its user dir.

## Lines

Every line has `kind`, `day` (absolute day since the start) and `date` (`[year, month, day]`).

| kind | meaning |
|------|---------|
| `start` | journal opened: `governor` (`reference` / `city`), `mission`, and `seed` or `city` |
| `decision` | one decision attempt of a rule |
| `repeat` | the same refusal (`rule` + `want` + `out`) came `count` times from day `from` to day `to`; only the first one has a `decision` line. Written when the rule places or does that `want` again, before the `result` line, or when the journal closes |
| `month` | city snapshot at the first day of a month |
| `result` | reference result: `won_month` (-1 = not won), `failed` |

`decision` fields:

- `rule` — the governor job (`e_journal_rule`): `plan` (reference plan rows), `housing`, `districts`, `services`,
  `town`, `hamlets`, `workforce`, `food`, `farming`, `supply`, `works`, `keep_works`, `guard_works`, `income`,
  `beauty`, `shrines`, `architects` (an architect post for the targets the architect coverage grid leaves uncovered;
  `why` has `uncovered` and `pending`, targets next to a post placed less than `grace_days` ago or without workers;
  `out` is `waiting` while no target needs a post),
  `street`, `roads`, `camps`, `square`, `gods`, `health`, `crime`, `requests`, `damage`, `repair`, `ruins`, `army`,
  `defend`, `funds`, `labour`, `jobs`, `trade`, `mood`, `tax`, `wages`, `salary`, `festival`, `gifts`, `monument`,
  `goal`, `exports`, `other` (a placement outside any rule).
- `want` — building type (lower case, without `BUILDING_`; a vacant lot is `house_crude_hut`, the enum alias) for placements; `act` — the action name for decisions
  that change a setting (tax, wages, trade, army orders...).
- `out` — `e_journal_outcome`: `placed`, `done`, `no_site`, `no_road`, `no_funds`, `no_labour` (hire reserve),
  `not_allowed` (build mode refused), `blocked`, `waiting`, `failed` (plan rows, with `detail` = the row error).
- `at` — `[x, y]` of the placed building.
- `why` — the numbers that triggered the rule (houses in need, population, funds, unemployment, god mood...);
  building, god and resource names in it are lower case without the enum prefix.
- `detail` — planner warning or plan row error.
- `tries` — placement searches in this attempt; `search` — the last three: `type`, `near`, `r`, `tried`
  (tiles handed to the planner), skipped tiles by reason (`off_map`, `no_road`, `zone`, `kept`), and for the
  scored chooser (`place_linked`) `cand` (candidate count) and `best` (`[x, y, cost]`, lowest cost first),
  `hire_refused` / `mode_refused`, `at`.

`month` fields: `pop`, `room`, `funds`, `tax`, `taxed_people` (percent of the people a tax collector reaches),
`wages`, `unemployment`, `unemployed`, `workers_needed`, `mood`, `health`, `food_stored`, `food_months`, `food_needed`,
`ratings` (`culture`, `prosperity`, `monument`, `kingdom`), `houses`
(count per house level), `buildings` (count per other type), `labour_short` (missing workers per labour category),
`unstaffed` (count per building type that has jobs but no worker at all), `services` (`[count, distance between the two
closest ones, people not reached]` per service building), `gods` (`[mood, wrath bolts]` per known god), `money`
(income and expenses of the year so far in deben; the January line has the whole last year as `last_year`), `goods`
(`[in the yards, sold this year, yearly quota of the open cities]` per resource).

## Hooks

- Rules: the job table in `reference_governor_t::daily` opens a scope per job; `check_army`, `check_ruins` and
  per-attempt scopes (damage cover, town services, repair, plan rows, AI needs) open their own.
- Searches: `reference_playthrough_t::place_near` / `place_building_at` / `lay_road`,
  `reference_governor_t::place_linked`, `ai_governor_t::place_near`.
- Settings changes: `governor_journal().act(...)` next to each governor report line.

## Report

`akhenaten.exe --governor-report <file.jsonl> [<other.jsonl>]` (`src/dev/governor_report.cpp`) prints and exits:
the start and result lines, per rule the attempts, placements, actions and refusals by reason, the longest
stretches in which a rule only refused (between two placements or actions of the rule; a `repeat` line counts in
the stretch its last day falls in), and with a second journal the first decision where the two runs differ
(three decisions before and after it from each run) and the first month line that differs.
