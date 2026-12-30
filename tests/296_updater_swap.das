require tests/integral_test
require strings

let STREAMED_ZIP = ("504b0304140008000800dcbc6b5d00000000000000000000000026000000616b68656e6174656e2e6170702f436f6e74656e"
    + "74732f4d61634f532f416b68656e6174656e2b28ca4f2f4acc552818a43400504b07086570e3620d000000a0000000504b03"
    + "04140008000800dcbc6b5d0000000000000000000000000d000000646174612f5061636b2e7367782b484cce5648492c4904"
    + "00504b0708c4ddf09f0b00000009000000504b01021400140008000800dcbc6b5d6570e3620d000000a00000002600000000"
    + "00000000000000800100000000616b68656e6174656e2e6170702f436f6e74656e74732f4d61634f532f416b68656e617465"
    + "6e504b01021400140008000800dcbc6b5dc4ddf09f0b000000090000000d0000000000000000000000800161000000646174"
    + "612f5061636b2e736778504b050600000000020002008f000000a70000000000")

function check_file(path, want : string) {
    check_equal(test_updater_read(path), want, "the file {path}")
}

function check_no_file(path : string) {
    check(!test_updater_exists(path), "no file {path}")
}

function check_swap(install, staging : string) {
    test_updater_write("{install}/akhenaten.exe", "old program")
    test_updater_write("{install}/data/pack.sgx", "old pack")
    test_updater_write("{install}/data/maps/m_000.map", "old map")
    test_updater_write("{install}/keep.cfg", "player settings")
    test_updater_write("{staging}/akhenaten.exe", "new program")
    test_updater_write("{staging}/data/pack.sgx", "new pack")
    test_updater_write("{staging}/data/maps/m_000.map", "new map")
    test_updater_write("{staging}/data/new_file.txt", "added")

    check(test_updater_swap(staging, install), "the files are swapped")
    check_file("{install}/akhenaten.exe", "new program")
    check_file("{install}/data/pack.sgx", "new pack")
    check_file("{install}/data/maps/m_000.map", "new map")
    check_file("{install}/data/new_file.txt", "added")
    check_file("{install}/keep.cfg", "player settings")
    check_file("{install}/akhenaten.exe.old", "old program")
    check_file("{install}/data/pack.sgx.old", "old pack")
    check_file("{install}/data/maps/m_000.map.old", "old map")
    check_no_file("{install}/data/new_file.txt.old")
    check_no_file("{staging}/akhenaten.exe")
}

function check_old_files_dropped(root : string) {
    test_updater_drop_asides("{root}/update_old.txt")
    check_no_file("{root}/install/akhenaten.exe.old")
    check_no_file("{root}/install/data/maps/m_000.map.old")
    check_no_file("{root}/update_old.txt")
}

function check_failed_swap(install, staging : string) {
    test_updater_write("{install}/akhenaten.exe", "old program")
    test_updater_write("{install}/data/pack.sgx", "old pack")
    test_updater_write("{install}/zz", "a file, not a folder")
    test_updater_write("{staging}/akhenaten.exe", "new program")
    test_updater_write("{staging}/data/pack.sgx", "new pack")
    test_updater_write("{staging}/data/new_file.txt", "added")
    test_updater_write("{staging}/zz/blocked.txt", "cannot land")

    check(!test_updater_swap(staging, install), "the swap fails on the file zz")
    check_file("{install}/akhenaten.exe", "old program")
    check_file("{install}/data/pack.sgx", "old pack")
    check_no_file("{install}/data/new_file.txt")
    check_file("{install}/zz", "a file, not a folder")
    check_no_file("{install}/akhenaten.exe.old")
    check_no_file("{install}/data/pack.sgx.old")
}

function check_leftovers(install : string) {
    let list = "{install}/update_old.txt"
    test_updater_write("{install}/akhenaten.exe.old", "locked last time")
    test_updater_write("{install}/old_bundle.app.old/Contents/x", "a folder")
    test_updater_write(list, "{install}/akhenaten.exe.old\r\n{install}/old_bundle.app.old\n")
    test_updater_remove_leftovers(list)
    check_no_file("{install}/akhenaten.exe.old")
    check_no_file("{install}/old_bundle.app.old")
    check_no_file(list)
    check_file("{install}/akhenaten.exe", "new program")
}

function check_streamed_zip(zip : string) {
    check(test_updater_write_hex(zip, STREAMED_ZIP), "the zip is written")
    check_equal(test_updater_zip_names(zip), "akhenaten.app/Contents/MacOS/Akhenaten|data/Pack.sgx", "the names of the zip")
    check_equal(test_updater_zip_read(zip, 0), repeat("program ", 20), "the first file of the zip")
    check_equal(test_updater_zip_read(zip, 1), "pack data", "the second file of the zip")
}

[export]
function run_test() {
    let root = test_updater_scratch()
    check_swap("{root}/install", "{root}/staging")
    check_old_files_dropped(root)
    check_failed_swap("{root}/install2", "{root}/staging2")
    check_leftovers("{root}/install")
    check_streamed_zip("{root}/streamed.zip")
    test_updater_scratch()
}
