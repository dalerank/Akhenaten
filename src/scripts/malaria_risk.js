log_info("akhenaten: malaria_risk config started")

malaria_risk {
    max_risk : 100
    max_range : 6

    water_risk : 0
    water_step_delta : 0
    water_risk_range : 0

    floodplain_risk : 5
    floodplain_step_delta : -1
    floodplain_risk_range : 4

    marshland_risk : 6
    marshland_step_delta : -1
    marshland_risk_range : 6

    tree_risk : -2
    tree_step_delta : 0
    tree_risk_range : 3

    physician_risk_reduction : 25

    outside_map_risk : 0
}