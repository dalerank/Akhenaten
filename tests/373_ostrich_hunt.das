require tests/animals

// The hunter kills an ostrich and brings its meat to the lodge.

[export]
function run_test() {
    var hunt = start_hunt(FigureType.ostrich_hunter, FigureType.ostrich, 2)
    let lodge = hunt.lodge
    let stored = lodge_meat(lodge)
    hunt.run() {
        return lodge_meat(lodge) >= stored + 100
    }
    check(lodge_meat(lodge) >= stored + 100, "the meat of the lodge, {lodge_meat(lodge)}")
}
