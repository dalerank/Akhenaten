require tests/integral_test

let MISSING_IMAGE = 66000
let PACK = "Pharaoh_General"

[export]
function run_test() {
    check(!test_image_exists(MISSING_IMAGE), "the image {MISSING_IMAGE} does not exist")
    check(!test_image_exists(MISSING_IMAGE), "the image {MISSING_IMAGE} does not exist after a lookup")
    check(!test_image_cached(MISSING_IMAGE), "the image {MISSING_IMAGE} is not in the cache")

    let image = test_image_id_from_group(int(Pack.general), 0, 5)
    if (!test_pak_loaded(PACK)) {
        check_equal(image, -1, "the image of a missing pack")
        return
    }
    check(image > 0, "the image of the pack, got {image}")
    check(test_image_exists(image), "the image exists")
    check(test_image_cached(image), "the image is in the cache")
    test_image_unload_pak(PACK)
    check(!test_pak_loaded(PACK), "the pack is unloaded")
    check(!test_image_cached(image), "the image of the unloaded pack is not in the cache")
    check(test_image_exists(image), "a lookup finds the image again")
    check(test_pak_loaded(PACK), "the lookup loads the pack")
}
