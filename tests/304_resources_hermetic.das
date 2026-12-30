require tests/integral_test
require strings

[export]
function run_test() {
    let given = test_data_dir_from_cli()
    let folder = test_data_dir()
    check(given || !test_pak_loaded("SprMain"), "no art without a folder on the command line, the folder is {folder}")
    check(given || find(to_lower(folder), "steamapps") < 0, "the folder is not the one of Steam: {folder}")
}
