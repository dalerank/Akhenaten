require tests/integral_test
require strings

let FILE = "data/akh_test_487_engine_data.txt"
let TEXT = "akhenaten"

function normal_path(path : string) : string {
    return replace(replace(to_lower(path), "\\", "/"), "//", "/")
}

[export]
function run_test() {
    let next_to_exe = test_exe_dir_path(FILE)
    check(test_file_write_text(next_to_exe, TEXT), "{next_to_exe} is written")
    let found = test_vfs_resolve(FILE)
    check_equal(normal_path(found), normal_path(next_to_exe), "the file that is found")
    check_equal(test_file_size(found), length(TEXT), "the size of the file")
    test_file_remove(next_to_exe)
}
