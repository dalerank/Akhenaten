module info_window_rules

[config_table]
function info_window_rules(var rules : info_window_rules_t) {
    with (rules) {
        hidden_figures.push(FigureType.none)
        hidden_figures.push(FigureType.explosion)
        hidden_figures.push(FigureType.map_flag)
        hidden_figures.push(FigureType.arrow)
        hidden_figures.push(FigureType.javelin)
        hidden_figures.push(FigureType.bolt)
        hidden_figures.push(FigureType.ballista)
        hidden_figures.push(FigureType.creature)
        hidden_figures.push(FigureType.fishing_point)
        hidden_figures.push(FigureType.spear)
        hidden_figures.push(FigureType.charior_racer)
    }
}
