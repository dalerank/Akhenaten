require tests/integral_test
require strings

let NONE = "!"
let SHA = "fed341e419eb3f6a8dbed1776a34dba16909b4b6"
let OTHER_SHA = "8b5efd08d11f1e5eb5497a21a33e32859d7d7c27"
let LOCAL_TIME = "1794344369"
let RUN_ANSWER = "\{
  \"total_count\": 1199,
  \"workflow_runs\": [
    \{
      \"id\": 42909862239,
      \"name\": \"Akhenaten Build Windows\",
      \"node_id\": \"WFR_kwLOJz_Dcs8AAAAJ_aCJXw\",
      \"head_branch\": \"master\",
      \"head_sha\": \"{SHA}\",
      \"pull_requests\": [ \{ \"id\": 3575805647, \"number\": 466 \} ],
      \"created_at\": \"2026-11-10T21:56:37Z\",
      \"updated_at\": \"2026-11-10T22:15:09Z\",
      \"head_commit\": \{ \"id\": \"{SHA}\", \"timestamp\": \"2026-11-10T20:59:29Z\" \}
    \}
  ]
\}
"

function check_time(text, want : string) {
    check_equal(test_updater_parse_time(text), want, "the time '{text}'")
}

function check_newer(sha, time, local_sha, local_time : string; want : bool; what : string) {
    check_equal(test_updater_is_newer(sha, time, local_sha, local_time), want, "a newer build: {what}")
}

function check_asset(platform : UpdaterPlatform; want : string) {
    check_equal(test_updater_asset(int(platform)), want, "the files of {platform}")
}

function check_path(path, want : string) {
    check_equal(test_updater_safe_path(path), want, "the entry '{path}'")
}

function check_next(state : UpdaterState; event : UpdaterEvent; want : UpdaterState) {
    check_equal(test_updater_next_state(int(state), int(event)), int(want), "{state} after {event}, want {want}")
}

function check_button(state : UpdaterState; want : UpdaterButton) {
    check_equal(test_updater_button(int(state)), int(want), "the button of {state}")
}

function check_progress(received, total, want : string) {
    check_equal(test_updater_progress_text(received, total), want, "the progress {received} of {total}")
}

function check_times() {
    check_time("1970-01-01T00:00:00Z", "0")
    check_time("2026-11-10T21:56:37Z", "1794347797")
    check_time("2024-02-29T12:00:00Z", "1709208000")
    check_time("2026-11-10T21:56:37", NONE)
    check_time("2026-13-10T21:56:37Z", NONE)
    check_time("", NONE)
}

function check_runs() {
    check_equal(test_updater_parse_run(RUN_ANSWER), "42909862239|{SHA}|1794347797", "the run of the answer")
    check_equal(test_updater_parse_run("\{ \"total_count\": 0, \"workflow_runs\": [] \}"), NONE, "an answer without runs")
    check_equal(test_updater_parse_run("\{ \"message\": \"API rate limit exceeded\" \}"), NONE, "too many questions")
    check_equal(test_updater_parse_run(replace(RUN_ANSWER, SHA, "fed341e")), NONE, "a short sha")
    check_equal(test_updater_parse_run("<html>"), NONE, "an answer that is no json")
}

function check_builds() {
    check_newer(SHA, "1794347797", SHA, LOCAL_TIME, false, "the same commit")
    check_newer(OTHER_SHA, "1794400000", SHA, LOCAL_TIME, true, "a later run")
    check_newer(OTHER_SHA, "1794300000", SHA, LOCAL_TIME, false, "an older run")
    check_newer(OTHER_SHA, LOCAL_TIME, SHA, LOCAL_TIME, false, "the same time")
    check_newer(OTHER_SHA, "1794400000", "", "0", true, "an unknown local build")
    check_newer("", "1794400000", SHA, "0", false, "no sha of the run")
}

function check_assets() {
    let mac_program = "akhenaten.app/Contents/MacOS/akhenaten"
    check_asset(UpdaterPlatform.windows, "akhenaten_windows|windows_build|akhenaten.exe")
    check_asset(UpdaterPlatform.linux, "akhenaten_linux|linux_build|akhenaten.linux")
    check_asset(UpdaterPlatform.macos_arm, "akhenaten_mac_arm|macos_arm_build|{mac_program}")
    check_asset(UpdaterPlatform.macos_x64, "akhenaten_mac_x64|macos_x64_build|{mac_program}")
    check_asset(UpdaterPlatform.none, NONE)
    let actions = "https://api.github.com/repos/dalerank/Akhenaten/actions/workflows"
    check_equal(test_updater_runs_url(int(UpdaterPlatform.windows)),
        "{actions}/akhenaten_windows.yml/runs?branch=master&event=push&status=success&per_page=1", "the address of the runs")
    check_equal(test_updater_download_url(int(UpdaterPlatform.linux), "42909862239"),
        "https://nightly.link/dalerank/Akhenaten/actions/runs/42909862239/linux_build.zip", "the address of the build")
    let platform = test_updater_current_platform()
    check(platform == int(UpdaterPlatform.none) || test_updater_asset(platform) != NONE, "this platform has builds")
}

function check_paths() {
    check_path("akhenaten.exe", "akhenaten.exe")
    check_path("data/maps/m_000_nubt.map", "data/maps/m_000_nubt.map")
    check_path("./data/default.map", "data/default.map")
    check_path("data\\default.map", "data/default.map")
    check_path("a..b/c", "a..b/c")
    for (path in fixed_array("../evil.exe", "data/../../evil.exe", "data\\..\\..\\evil.exe", "/etc/passwd",
            "C:/Windows/evil.dll", "\\\\host\\share\\evil.dll", "data//x", "data/", "")) {
        check_path(path, NONE)
    }
    check(test_updater_has_program("akhenaten.pdb|akhenaten.exe|data/default.map", "akhenaten.exe"),
        "a zip with the program")
    check(!test_updater_has_program("akhenaten.pdb|data/akhenaten.exe", "akhenaten.exe"), "a zip without the program")
}

function check_states() {
    check_next(UpdaterState.off, UpdaterEvent.start, UpdaterState.checking)
    check_next(UpdaterState.off, UpdaterEvent.newer_build, UpdaterState.off)
    check_next(UpdaterState.checking, UpdaterEvent.no_answer, UpdaterState.no_answer)
    check_next(UpdaterState.checking, UpdaterEvent.same_build, UpdaterState.up_to_date)
    check_next(UpdaterState.checking, UpdaterEvent.newer_build, UpdaterState.available)
    check_next(UpdaterState.checking, UpdaterEvent.download, UpdaterState.checking)
    check_next(UpdaterState.available, UpdaterEvent.download, UpdaterState.downloading)
    check_next(UpdaterState.downloading, UpdaterEvent.download, UpdaterState.downloading)
    check_next(UpdaterState.downloading, UpdaterEvent.download_ok, UpdaterState.ready)
    check_next(UpdaterState.downloading, UpdaterEvent.download_failed, UpdaterState.failed)
    check_next(UpdaterState.failed, UpdaterEvent.download, UpdaterState.downloading)
    check_next(UpdaterState.ready, UpdaterEvent.download, UpdaterState.ready)
    check_next(UpdaterState.up_to_date, UpdaterEvent.download, UpdaterState.up_to_date)

    check_button(UpdaterState.ready, UpdaterButton.restart)
    check_button(UpdaterState.available, UpdaterButton.download_then_restart)
    check_button(UpdaterState.failed, UpdaterButton.download_then_restart)
    check_button(UpdaterState.downloading, UpdaterButton.restart_when_ready)
    check_button(UpdaterState.up_to_date, UpdaterButton.none)
    check_button(UpdaterState.off, UpdaterButton.none)
}

[export]
function run_test() {
    check_equal(updater_state(), int(UpdaterState.off), "the updater in the tests")
    check_times()
    check_runs()
    check_builds()
    check_assets()
    check_paths()
    check_states()
    check_progress("0", "0", "0.0 MB")
    check_progress("5767168", "0", "5.5 MB")
    check_progress("12582912", "50331648", "12.0 / 48.0 MB (25%)")
    check_progress("50331648", "50331648", "48.0 / 48.0 MB (100%)")
    check_progress("60000000", "50331648", "48.0 / 48.0 MB (100%)")
}
