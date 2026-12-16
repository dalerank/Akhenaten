module figure_data

require akhenaten

function data(var f : Figure; t : type<auto(TT)>) : TT -const? {
    concept_assert(typeinfo is_raw(type<TT>), "figure data is saved as raw bytes: numbers and structs of numbers only")
    concept_assert(typeinfo sizeof(type<TT>) <= FIGURE_DATA_SIZE, "figure data does not fit into the figure record")
    return unsafe(reinterpret<TT -const?>(f.runtime_data()))
}
