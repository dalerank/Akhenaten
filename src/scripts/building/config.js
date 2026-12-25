log_info("akhenaten: building info started")

function get_building_config(name) {
    return __js_global(name)
}

function get_building_config_by_id(type) {
    return get_building_config(__building_static_config_name(type))
}
function building_is_unique_built(type) {
    if (!city.get_building_params_by_type(type).unique_building) return false
    if (type == BUILDING_PERSONAL_MANSION || type == BUILDING_FAMILY_MANSION || type == BUILDING_DYNASTY_MANSION) {
        return __city_get_mansion_id() > 0
    }
    if (type == BUILDING_VILLAGE_PALACE || type == BUILDING_TOWN_PALACE || type == BUILDING_CITY_PALACE
        || type == BUILDING_VILLAGE_PALACE_UP || type == BUILDING_TOWN_PALACE_UP) {
        return __city_get_palace_id() > 0
    }
    if (type == BUILDING_MILITARY_ACADEMY || type == BUILDING_MILITARY_ACADEMY_2 || type == BUILDING_MILITARY_ACADEMY_3) {
        return __city_count_total_buildings(BUILDING_MILITARY_ACADEMY) > 0
            || __city_count_total_buildings(BUILDING_MILITARY_ACADEMY_2) > 0
            || __city_count_total_buildings(BUILDING_MILITARY_ACADEMY_3) > 0
    }
    return __city_count_total_buildings(type) > 0
}

build_planner_clear_land {
  show_in_debug: false
  planner_update_rule {
    is_draggable : true
  }
  building_size : 1
}

building_strong_gatehouse = {
  animations : {
    preview : { pack:PACK_GENERAL, id:218 },
    base_n : { pack:PACK_GENERAL, id:218 },
    base_second_n : { pack:PACK_GENERAL, id:219 },
    base_cover_n : { pack:PACK_GENERAL, id:220 },

    base_w : { pack:PACK_GENERAL, id:218, offset:1 }
    base_second_w : { pack:PACK_GENERAL, id:219, offset:1 }
    base_cover_w : { pack:PACK_GENERAL, id:220, offset:1 }
  }

  ghost : {
      main_view_offset : [[-55, 20], [-55, -35], [-55, -35], [-60, -40]]
      part_view_offset : [[35, 65], [5, -70], [-200, -55], [-180, 46]]
  }

  building_size : 1
  meta : { text_id:90, help_link:"message_building_defensive_structures" }
  cost : [ 60, 90, 150, 250, 300 ]
  desirability : { value:[-5], step:[1], step_size:[1], radius: [5] }
  laborers:[9], fire_risk:[0], damage_risk: [2]
  flags {
    no_map_edge_margin: true
    is_wall: true
    is_gatehouse: true
  }
}

building_brick_gatehouse = {
  animations : {
    preview : { pack:PACK_GENERAL, id:218 },
    base_n : { pack:PACK_GENERAL, id:218 },
    base_second_n : { pack:PACK_GENERAL, id:219 },
    base_cover_n : { pack:PACK_GENERAL, id:220 },

    base_w : { pack:PACK_GENERAL, id:218, offset:1 },
    base_second_w : { pack:PACK_GENERAL, id:219, offset:1 },
    base_cover_w : { pack:PACK_GENERAL, id:220, offset:1 },
  }
  
  ghost : {
      main_view_offset : [[-55, 20], [-55, -35], [-55, -35], [-60, -40]]
      part_view_offset : [[35, 65], [5, -70], [-200, -55], [-180, 46]]
  }

  building_size : 1
  meta : { text_id:90, help_link:"message_building_defensive_structures" }
  cost : [ 60, 90, 150, 250, 300 ]
  desirability : { value:[-7], step:[1], step_size:[1], radius: [6] }
  laborers:[9], fire_risk:[0], damage_risk: [2]
  flags {
    no_map_edge_margin: true
    is_defense: true
    is_wall: true
    is_gatehouse: true
  }
}

building_tower_gatehouse = {
   animations : {
    preview : { pack:PACK_GENERAL, id:213 },
    base : { pack:PACK_GENERAL, id:213 },
    base_osiris : { pack:PACK_GENERAL, id:213 },
    base_ra : { pack:PACK_GENERAL, id:214 },
    base_ptah : { pack:PACK_GENERAL, id:215 },
    base_seth : { pack:PACK_GENERAL, id:216 },
    base_bast : { pack:PACK_GENERAL, id:217 },
  }

  info_title_id:"#tower_gatehouse"
  building_size : 2
  meta : { text_id:90, help_link:"message_building_defensive_structures" }
  cost : [ 200, 300, 400, 500, 600 ]
  desirability : { value:[4], step:[1], step_size:[1], radius: [3] }
  laborers:[6], fire_risk:[0], damage_risk: [2]
  flags {
    no_map_edge_margin: true
    is_defense: true
    is_wall: true
  }
}

building_mud_gatehouse = {
  animations : {
    preview : { pack:PACK_GENERAL, id:218 },
    base_n : { pack:PACK_GENERAL, id:218 },
    base_second_n : { pack:PACK_GENERAL, id:219 },
    base_cover_n : { pack:PACK_GENERAL, id:220 },

    base_w : { pack:PACK_GENERAL, id:218, offset:1 },
    base_second_w : { pack:PACK_GENERAL, id:219, offset:1 },
    base_cover_w : { pack:PACK_GENERAL, id:220, offset:1 },
  }

  ghost : {
      main_view_offset : [[0, 0], [0, 2], [-28, -14], [0, 0], [0, 0], [-28, -15], [-28, -15]]
      part_view_offset : [[28, -15], [28, 15], [0, 0], [28, -15], [28, -15], [-0, -2], [0, -2]]
  }

  building_size : 1
  meta : { text_id:90, help_link:"message_building_defensive_structures" }
  cost : [ 50, 200, 250, 300, 375 ]
  desirability : { value:[-6], step:[1], step_size:[2], radius: [6] }
  laborers:[3], fire_risk:[0], damage_risk: [3, 12, 15, 18, 22]
  flags {
    no_map_edge_margin: true
    is_defense: true
    is_wall: true
    is_gatehouse: true
  }
}

building_decorative_gatehouse = {
  animations : {
    preview : { pack:PACK_GENERAL, id:218 },
    tower_ra : { pack:PACK_GENERAL, id:213 },
    tower_seth : { pack:PACK_GENERAL, id:214 },
    tower_bast : { pack:PACK_GENERAL, id:215 },
    tower_ptah : { pack:PACK_GENERAL, id:216 },
    tower_osiris : { pack:PACK_GENERAL, id:217 },
    gate_back : { pack:PACK_GENERAL, id:219 },
    gate_front : { pack:PACK_GENERAL, id:218 },
    arch : { pack:PACK_GENERAL, id:220 },
  }

  parts [
    { part:0, hint:"first tower",      x:0, y:0, size:2, road:false }
    { part:1, hint:"gate, left half",  x:0, y:2, size:1, road:true }
    { part:2, hint:"gate, right half", x:1, y:2, size:1, road:true }
    { part:3, hint:"second tower",     x:0, y:3, size:2, road:false }
  ]

  views [
    { facing:0, hint:"map from the north, gate along y", order[0, 1, 2, 3], image_offset:1, arch[-1, -65] }
    { facing:1, hint:"map from the north, gate along x", order[0, 1, 2, 3], image_offset:0, arch[12, -64] }
    { facing:2, hint:"map from the east, gate along y",  order[0, 2, 1, 3], image_offset:0, arch[12, -64] }
    { facing:3, hint:"map from the east, gate along x",  order[3, 1, 2, 0], image_offset:1, arch[-1, -65] }
    { facing:4, hint:"map from the south, gate along y", order[3, 2, 1, 0], image_offset:1, arch[-1, -65] }
    { facing:5, hint:"map from the south, gate along x", order[3, 2, 1, 0], image_offset:0, arch[12, -64] }
    { facing:6, hint:"map from the west, gate along y",  order[3, 1, 2, 0], image_offset:0, arch[12, -64] }
    { facing:7, hint:"map from the west, gate along x",  order[0, 2, 1, 3], image_offset:1, arch[-1, -65] }
  ]

  towers [
    { god:GOD_OSIRIS, anim:"tower_osiris" }
    { god:GOD_RA,     anim:"tower_ra" }
    { god:GOD_PTAH,   anim:"tower_ptah" }
    { god:GOD_SETH,   anim:"tower_seth" }
    { god:GOD_BAST,   anim:"tower_bast" }
  ]

  building_size : 2
  fire_proof : true
  meta : { text_id:168, help_link:"message_building_defensive_structures" }
  cost : [ 80, 320, 400, 480, 600 ]
  desirability : { value:[-4], step:[1], step_size:[1], radius: [4] }
  laborers:[0], fire_risk:[0], damage_risk: [0]
  flags {
    allow_rotate: true
    is_defense: true
    is_wall: true
    is_gatehouse: true
  }
}
