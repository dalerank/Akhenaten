require tests/integral_test

struct Portrait {
    kind : FigureType
    offset : int
}

let PORTRAITS = fixed_array(
    Portrait(kind = FigureType.asp, offset = 4),
    Portrait(kind = FigureType.lion, offset = 5),
    Portrait(kind = FigureType.scorpion, offset = 2),
    Portrait(kind = FigureType.zookeeper, offset = 0),
    Portrait(kind = FigureType.frog, offset = 6),
    Portrait(kind = FigureType.locust, offset = 7),
    Portrait(kind = FigureType.tomb_artisan, offset = 1),
    Portrait(kind = FigureType.mummy, offset = 8)
)

[export]
function run_test() {
    test_reload_city_session()
    image_request_pak(Pack.expansion)
    test_pump_frames(30)
    let first = image_id(Pack.expansion, 1, 0)
    for (portrait in PORTRAITS) {
        let id = create_figure(portrait.kind, map_center())
        if (image_exists(first)) {
            check_equal(figure_at(id).portrait, first + portrait.offset, "the picture of {portrait.kind}")
        }
    }
}
