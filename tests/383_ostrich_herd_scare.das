require tests/animals

// Ostriches near a hunted ostrich are scared.

[export]
function run_test() {
    var hunt = start_hunt(FigureType.ostrich_hunter, FigureType.ostrich, 2)
    let mate = hunt.add_animal(FigureType.ostrich, int2(1, 0))
    hunt.others.x = mate
    check(!figure_is_scared(mate), "the other ostrich is calm before the hunt")
    hunt.run() {
        return figure_is_scared(mate)
    }
    check(figure_is_scared(mate), "the other ostrich is scared after the hunt")
}
