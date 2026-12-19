log_info("akhenaten: building_clay_pit started")

building_clay_pit {
  animations {
    preview { pack:PACK_GENERAL, id:40 }
    base { pack:PACK_GENERAL, id:40 }
    work { pos[18, -20], pack:PACK_GENERAL, id:40, offset:1, max_frames:23, duration:2 }
    flooded { pack:PACK_GENERAL, id:40 }
  }
  overlay_anims {
    clay {
      pos : [65, 3]
      pack:PACK_GENERAL
      id:208
      resource : RESOURCE_CLAY
      default_active : true
    }
  }
  output {
    resource : RESOURCE_CLAY
  }
  progress_max : 200,
  building_size : 2,
  production_rate : 100,
  meta { text_id:121, help_link:"message_building_clay_pit" }
  info_sound : "Wavs/clay.wav"
  city_sound : "clay_pit"
  needs {
    nearby_water : true
  }
  flags {
    is_extractor: true
    is_industry: true
    work_anim: true
  }
  labor_category : LABOR_CATEGORY_INDUSTRY_COMMERCE
  cost[ 8, 15, 30, 50, 100 ]
  desirability { value[-3], step[1], step_size[1], range[2] }
  laborers[8]
  fire_risk[0]
  damage_risk[1]
}
