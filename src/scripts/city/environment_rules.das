module environment_rules

[config_table]
function malaria_risk(var risk : malaria_risk_t) {
    with (risk) {
        max_risk = uint8(100)
        max_range = uint8(6)

        floodplain_risk = uint8(5)
        floodplain_step_delta = int8(-1)
        floodplain_risk_range = uint8(4)

        marshland_risk = uint8(6)
        marshland_step_delta = int8(-1)
        marshland_risk_range = uint8(6)

        tree_risk = int8(-2)
        tree_risk_range = uint8(3)

        physician_risk_reduction = uint8(25)
    }
}

function set_influence(var influence : desirability_t_influence_t; value, step_size, radius : int) {
    influence.size = 1
    influence.value = value
    influence.step = 1
    influence.step_size = step_size
    influence.radius = radius
}

[config_table]
function desirability(var rules : desirability_t) {
    with (rules.env_influence) {
        plaza.set_influence(4, -2, 2)
        earthquake.set_influence(-2, 1, 3)
        garden.set_influence(3, -1, 3)
        rubble.set_influence(-2, -1, 2)
    }
}

[config_table]
function crime(var rules : crime_t) {
    with (rules.env_influence.gold_rock) {
        size = 0
        value = 0
        step = 0
        step_size = 0
        radius = 0
    }
}
