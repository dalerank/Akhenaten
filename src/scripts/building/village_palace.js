log_info("akhenaten: building_village_palace started")

[es=building]
building_village_palace {
  type: BUILDING_VILLAGE_PALACE
  animations {
    preview { pack:PACK_GENERAL, id:47 },
    base { pack:PACK_GENERAL, id:47 },
    work { pos : [24, -20], pack:PACK_GENERAL, id:47, offset:1, max_frames:5, duration:5, can_reverse:true }
    // Optional flat-view sprite (Shift+F). Drawn once on main's draw-tile.
    // Multi-part complexes: parts are skipped when flat is set (provide a full-complex sprite).
    // Single multi-tile buildings (palace): one draw-tile → full footprint sprite is fine.
    // If omitted, city keeps isometric foot.
    // flat { pack:PACK_GENERAL, id:47 }
  }

  labor_category : LABOR_CATEGORY_GOVERNMENT
  planner_update_rule {
    unique_building : true
  }
  meta { text_id:105, help_link:"message_building_palace" }
  info_sound : "Wavs/palace.wav"
  building_size : 4
  needs {
    groundwater : true
  }
  flags {
    is_palace: true
    is_administration: true
    keeps_visitor_paths: true
    work_anim: true
    draw_normal_anim: true
  }
  cost [ 100, 200, 300, 400, 500 ]
  desirability { value:[8], step:[2], step_size:[-2], radius: [6] }
  laborers[20]
  fire_risk[4]
  damage_risk [1]
}

[es=(building_village_palace, spawn_figure)]
function building_village_palace_spawn_figure(ev) {
    city.get_building(ev.bid).common_spawn_figure_trigger(50)
}

[es=(building_village_palace, add_resource)]
function building_village_palace_add_resource(ev) {
    building_palace_add_resource(ev)
}

[es=(building_village_palace, update_animation)]
function building_village_palace_on_update_animation(ev) {
    var b = city.get_building(ev.bid)
    b.play_animation = b.worker_percentage > 50
}

[es=(building_village_palace, draw_tooltip)]
function building_village_palace_draw_tooltip(ev) {
    building_palace_show_tooltip(ev)
}

[es=(building_village_palace, draw_usable_paths)]
function building_village_palace_draw_usable_paths(ev) {
    city.get_building(ev.bid).draw_usable_paths()
}
