log_info("akhenaten: building_bricks_workshop started")

[es=building_industry]
building_bricks_workshop = {
  type: BUILDING_BRICKS_WORKSHOP
  animations : {
    preview : { pack:PACK_GENERAL, id:124 }
    base : { pack:PACK_GENERAL, id:124 }
    work : { pos:[46, -20], pack:PACK_GENERAL, id:124, offset:1, max_frames:10, duration:5 }
  }

  overlay_anims {
    clay {
      pos:[46, 25]
      pack:PACK_GENERAL
      id:207
      resource: RESOURCE_CLAY
      stack: true
      step: [5, -5]
      max_count: 8
      default_active: true
    }
    straw {
      pos:[51, 18]
      pack:PACK_GENERAL
      id:206
      resource: RESOURCE_STRAW
      stack: true
      step: [5, -5]
      max_count: 8
      default_active: true
    }
  }

  input : {
    resource : RESOURCE_CLAY
    resource_second : RESOURCE_STRAW
  }

  output : {
    resource : RESOURCE_BRICKS
  }

  progress_max : 400
  production_rate : 20
  production_rate_dcy : [100, 80, 70, 60, 50]
  second_input_load : 25
  labor_category : LABOR_CATEGORY_INDUSTRY_COMMERCE
  building_size : 2
  meta : { text_id:180, help_link:"message_building_brickworks" }
  info_sound : "Wavs/brick.wav"
  cost: [ 12, 20, 30, 40, 50 ]
  desirability : { value:[-4], step:[1], step_size:[1], radius: [4] }
  laborers:[12], fire_risk:[2], damage_risk: [3]
  info_advisors [ADVISOR_LABOR]

  flags {
    is_workshop: true
    is_industry: true
    work_anim: true
  }
}

[es=(building_bricks_workshop, produce_uptick_per_day)]
function building_bricks_workshop_produce_uptick_per_day(ev) {
    var b = city.get_building(ev.bid)
    b.produce_uptick += industry_ptah_altar_bonus(b)
}

[es=(building_bricks_workshop, update_animation)]
function building_bricks_workshop_on_update_animation(ev) {
    var b = city.get_building(ev.bid)
    if (!b.play_animation) {
        return
    }
    if (__building_industry_progress_pct(b.id) != 0) {
        return
    }
    if (b.stored_resource(RESOURCE_CLAY) < 100 || b.stored_resource(RESOURCE_STRAW) < b.params.second_input_load) {
        b.play_animation = false
    }
}
