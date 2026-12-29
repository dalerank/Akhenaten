require tests/animals

// Birds near a hunted bird are scared.

[export]
function run_test() {
    var hunt = start_hunt(FigureType.birds_hunter, FigureType.birds, 2)
    let mate = hunt.add_animal(FigureType.birds, int2(1, 0))
    hunt.others.x = mate
    check(!figure_is_scared(mate), "the other bird is calm before the hunt")
    hunt.run() {
        return figure_is_scared(mate)
    }
    check(figure_is_scared(mate), "the other bird is scared after the hunt")
}
