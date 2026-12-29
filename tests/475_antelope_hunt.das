require tests/animals

// The antelope hunter takes antelopes only, a nearer ostrich is not its prey.

[export]
function run_test() {
    var hunt = start_hunt(FigureType.antelope_hunter, FigureType.antelope, 3)
    hunt.others.x = hunt.add_animal(FigureType.ostrich, int2(1, 0))
    city_remove_figures(int(FigureType.ostrich_hunter))
    city_remove_figures(int(FigureType.birds_hunter))
    let lodge = hunt.lodge
    let stored = lodge_meat(lodge)
    hunt.run() {
        return lodge_meat(lodge) >= stored + 100
    }
    check(lodge_meat(lodge) >= stored + 100, "the meat of the lodge, {lodge_meat(lodge)}")
    check(!hunt.wrong_target, "the hunter aims only at the antelope")
    check(figure_is_valid(hunt.others.x), "the ostrich is alive")
}
