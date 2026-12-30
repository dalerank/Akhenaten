require tests/integral_test

[export]
function run_test() {
    check(test_vfs_utf8_roundtrip(), "a file has its UTF-8 name")
    check(test_vfs_case_probe(), "a file is found in another case")
    let length = test_vfs_path_len(300)
    check(test_find_inlog("probably truncated"), "a path cut to {length} is reported")
}
