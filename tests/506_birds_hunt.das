require tests/animals

// The birds hunter takes birds only, a nearer ostrich and a nearer antelope are not its prey.

[export]
function run_test() {
    var hunt = start_hunt(FigureType.birds_hunter, FigureType.birds, 3)
    hunt.others.x = hunt.add_animal(FigureType.ostrich, int2(2, 0))
    hunt.others.y = hunt.add_animal(FigureType.antelope, int2(2, 1))
    let lodge = hunt.lodge
    let stored = lodge_meat(lodge)
    hunt.run() {
        return lodge_meat(lodge) >= stored + 100
    }
    check(lodge_meat(lodge) >= stored + 100, "the meat of the lodge, {lodge_meat(lodge)}")
    check(hunt.prey_is_gone(), "the bird is dead")
    check(!hunt.wrong_target, "the hunter aims only at the bird")
    check(figure_is_valid(hunt.others.x), "the ostrich is alive")
    check(figure_is_valid(hunt.others.y), "the antelope is alive")
}
