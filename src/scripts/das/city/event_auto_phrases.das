module event_auto_phrases

require engine_natives

[script_call]
function load_event_auto_phrases() {
    add_event_auto_phrases(0, "Eg. City under attack - comply",
        [4, 1, 1, 1, 1, 1, 3, 1, 1, 0, 1, 1, 0, 1, 1, 3, 2, 2, 1, 0, 2, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(1, "Eg. City under attack - lose",
        [0, 1, 1, 1, 1, 1, 3, 0, 1, 1, 0, 1, 2, 1, 1, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(2, "Eg. City under attack - too late",
        [0, 1, 1, 1, 1, 2, 1, 0, 1, 1, 0, 0, 2, 1, 1, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(3, "Eg. City under attack - refuse",
        [0, 1, 1, 1, 1, 2, 1, 0, 1, 1, 0, 0, 2, 1, 1, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(4, "Distant Battle - comply",
        [1, 4, 1, 1, 1, 1, 3, 1, 0, 0, 1, 1, 1, 0, 3, 3, 2, 2, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(5, "Distant Battle - lose",
        [1, 0, 1, 1, 1, 1, 3, 0, 2, 1, 1, 1, 1, 2, 0, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(6, "Distant Battle - too late",
        [1, 0, 1, 1, 1, 1, 3, 0, 2, 1, 1, 1, 1, 2, 0, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(7, "Distant Battle - refuse",
        [1, 0, 1, 1, 1, 1, 3, 0, 2, 1, 1, 1, 1, 2, 0, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(8, "General request - comply",
        [1, 1, 4, 4, 4, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(9, "General request - too late",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(10, "General request - fail",
        [3, 3, 4, 4, 4, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(11, "Great festival - comply",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(12, "Great festival - too late",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(13, "Great festival - fail",
        [3, 3, 4, 4, 4, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(14, "Construction project - comply",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(15, "Construction project - too late",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(16, "Construction project - fail",
        [3, 3, 4, 4, 4, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(17, "Famine relief - comply",
        [3, 3, 4, 4, 4, 4, 1, 2, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(18, "Famine relief - too late",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(19, "Famine relief - fail",
        [3, 3, 4, 4, 4, 4, 0, 0, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(20, "Threat - comply",
        [1, 1, 0, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 2, 2, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(21, "Threat - too late",
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(22, "Threat - fail",
        [1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 0, 2, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(23, "Eg. City falls",
        [1, 0, 1, 1, 1, 1, 0, 4, 1, 1, 0, 4, 1, 1, 1, 3, 1, 1, 1, 2, 0, 0, 0, 0, 2, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_auto_phrases(24, "Foreign city conquered",
        [1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 1, 4, 1, 1, 1, 3, 1, 1, 1, 0, 2, 4, 4, 2, 0, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(25, "Trade route becomes available",
        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 0, 2, 4, 4, 2, 0, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_auto_phrases(26, "Trade route shuts down",
        [1, 1, 0, 0, 0, 0, 1, 4, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 2, 0, 4, 4, 0, 2, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_auto_phrases(27, "Trade city under siege",
        [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 2, 0, 0, 0, 0, 2, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_auto_phrases(28, "Egyptian city saved",
        [2, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 4, 1, 1, 1, 3, 1, 1, 2, 0, 2, 0, 0, 2, 0, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(29, "Distant Battle won",
        [1, 4, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 4, 4, 3, 1, 1, 1, 0, 2, 3, 3, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(30, "Distant Battle lost",
        [1, 4, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 4, 4, 3, 1, 1, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(31, "Acknowledgement",
        [1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_auto_phrases(32, "Pharaoh attacks",
        [1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 4, 3, 3, 5, 5, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 5])
    add_event_auto_phrases(33, "Egyptian army attacks",
        [1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 3, 4, 3, 5, 5, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 5])
    add_event_auto_phrases(34, "Foreign army attacks",
        [1, 0, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 3, 3, 4, 5, 5, 3, 3, 0, 2, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 5])
    add_event_auto_phrases(35, "Kingdom rating increases",
        [3, 3, 4, 4, 4, 4, 2, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 2, 0, 4, 4, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(36, "Kingdom rating decreases",
        [4, 4, 4, 4, 4, 4, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 2, 4, 4, 4, 4, 4, 4, 3, 4, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(37, "Demand increase",
        [3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_auto_phrases(38, "Demand decrease",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_auto_phrases(39, "Price increase",
        [3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(40, "Price decrease",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_auto_phrases(41, "Wage increase",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 2, 3, 3, 0, 2, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(42, "Wage decrease",
        [3, 3, 3, 3, 3, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 0, 3, 3, 2, 0, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_auto_phrases(43, "Earthquake",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(44, "Stormy seas",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(45, "sandstorm",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(46, "Contaminated water",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(47, "Gold mine collapses",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(48, "Flood fails",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(49, "Flood perfect",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(50, "Bedouin attack",
        [1, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 5, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(51, "Gift - refuse",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_auto_phrases(52, "Gift - forefeit",
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_auto_phrases(53, "Gift - accept",
        [3, 3, 0, 0, 0, 0, 0, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4])
}
