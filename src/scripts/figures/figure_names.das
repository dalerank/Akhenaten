module figure_names

require engine_natives

[on_load]
function load_figure_names() {
    figure_name_starts([
        "Ak", "Be", "Ge", "He", "Iy", "Kh", "Me", "Mi", "Na", "Nd", "Nl", "Ni", "Os", "Pa", "Pt", "Se", "Ta", "We",
        "Ya", "Za", "Fe", "Ab", "Ba", "Du", "En", "He", "He", "Ir", "Is", "Kl", "Ki", "Me", "Mu", "Ne", "No", "Pe",
        "Re", "Su", "Te", "Ub", "Wr", "Pr", "Sa", "At", "Bt", "Gr", "He", "In", "Kz", "Me", "Mi", "Nq", "Nu", "Np"
    ])
    figure_name_middles([
        "uno", "nermer", "nuba", "ma", "ar", "enstho", "ntuemh", "nnak", "bhot", "ferme", "s", "ml", "ork", "she",
        "ahsheps", "nnedj", "hr", "pawetmo", "nha", "zamou", "nam", "a", "ktwer", "ath", "e", "rnei", "tepheneb",
        "etemkh", "ama", "retseg", "tnodjm", "feru", "ferti", "sh", "ddjed", "tail", "tishe", "ast", "pwaw"
    ])
    figure_name_endings([
        "sh", "ut", "th", "ka", "us", "th", "at", "ht", "ep", "nu", "hi", "ot", "on", "du", "es", "em", "qa", "se",
        "mu", "kh", "es", "na", "el", "or", "hy", "th", "ti", "as", "eb", "at", "ya", "er", "et", "ra", "ri", "et",
        "et", "ja", "ri", "et", "et", "ro", "ru", "pu", "po", "ee", "aa", "yt", "or", "ot", "da"
    ])
    figures_without_name([
        FigureType.explosion, FigureType.standard_bearer, FigureType.fishing_point, FigureType.seagulls,
        FigureType.bubbles, FigureType.creature, FigureType.charior_racer
    ])
}
