require tests/integral_test

function check_name(slots, slot : int; want : string) {
    check_equal(test_autosave_format(slots, slot), want, "the name of the slot {slot} of {slots}")
}

function check_next(present : int; written : int3; want : int; what : string) {
    check_equal(test_autosave_pick(3, present, written.x, written.y, written.z), want, "the next slot, {what}")
}

[export]
function run_test() {
    check_name(1, 1, "autosave_month.svx")
    check_name(1, 9, "autosave_month.svx")
    check_name(3, 1, "autosave_month_1.svx")
    check_name(3, 2, "autosave_month_2.svx")
    check_name(3, 3, "autosave_month_3.svx")

    check_next(0, int3(0), 1, "all missing")
    check_next(1, int3(10, 0, 0), 2, "the second and the third missing")
    check_next(3, int3(10, 20, 0), 3, "the third missing")
    check_next(7, int3(10, 5, 20), 2, "the second is the oldest")
    check_next(7, int3(5, 5, 20), 1, "two of the same age")
}
