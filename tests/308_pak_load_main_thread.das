require tests/integral_test

let PACK = "Pharaoh_General"

[export]
function run_test() {
    let art = test_pak_loaded(PACK)
    check(test_pak_ensure_from_worker(PACK), "the worker queues the pack")
    test_pump_frames(2)
    check_equal(test_pak_loaded(PACK), art, "the pack is loaded after a frame")
}
