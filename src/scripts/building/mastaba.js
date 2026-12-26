log_info("akhenaten: building mastaba started")

building_small_mastaba {
    animations {
      _pack { pack:PACK_MASTABA }
      preview { id:2, offset:7 }
      base { id:2, offset:7 }
      base_bricks { id:1, offset:0 }
      base_grounded { path:"mastaba/pyramid_phase_one_00013" }
      clear_land { id:2, offset:12 }
      image_stick { path:"pharaoh_general/plazatiles_00064" }
      empty_land { path:"mastaba/mastaba_00109" }
      enter { id:114 }
    }
    building_size : 2
    part_count : 10
    brick_layers : 6
    entry_part : 8
    // OG mastaba_entry.entry_points size 0
    entry_points [
      {part:8, height:1}, {part:8, height:2}, {part:8, height:3},
      {part:8, height:4}, {part:8, height:5}, {part:8, height:6}
    ]
    // OG part_pair_table for this size
    part_pairs [
      {first:1, second:2}, {first:3, second:4}, {first:0, second:5}, {first:6, second:7}, {first:8, second:9}
    ]
    part_layout [
      { part:0, hint:"door", x:0, y:0, layers:0 }
      { part:1, hint:"top-right end", x:-2, y:-4, layers:0 }
      { part:2, hint:"top-right end", x:0, y:-4, layers:0 }
      { part:3, hint:"inner", x:-2, y:-2, layers:0 }
      { part:4, hint:"inner", x:0, y:-2, layers:0 }
      { part:5, hint:"inner", x:-2, y:0, layers:0 }
      { part:6, hint:"inner", x:-2, y:2, layers:0 }
      { part:7, hint:"inner", x:0, y:2, layers:0 }
      { part:8, hint:"bottom-left end", x:-2, y:4, layers:0 }
      { part:9, hint:"bottom-left end", x:0, y:4, layers:0 }
    ]

    info_title_id[198, 18]
    fire_proof :  true
    damage_proof : true
    meta { text_id:178, help_link:"message_building_mastaba" }
    info_sound : "Wavs/rock3.wav"
    init_tiles [10, 4]

    // RESOURCE_NONE count = architects (ARCHITECTS). Phase 8 = finished.
    // Brick phases: blocks = OG block quota; BRICKS = blocks*200; workers drive guild spawn.
    // CLAY quotas are remake-only (gameplay_change_mastaba_clay_delivery); OG hauled bricks only.
    construction {
        phases [
            { id: 0, resources: [ { resource: RESOURCE_NONE, count: 1 } ] }
            { id: 1, resources: [ { resource: RESOURCE_NONE, count: 1 } ] }
            { id: 2, blocks: 9,  resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_BRICKS, count: 1800 } ],  workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 3, blocks: 9,  resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 2000 }, { resource: RESOURCE_BRICKS, count: 1800 } ],  workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 4, blocks: 9,  resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 1600 }, { resource: RESOURCE_BRICKS, count: 1800 } ],  workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 5, blocks: 9,  resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 1200 }, { resource: RESOURCE_BRICKS, count: 1800 } ],  workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 6, blocks: 9,  resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 800 },  { resource: RESOURCE_BRICKS, count: 1800 } ],  workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 7, blocks: 10, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 400 },  { resource: RESOURCE_BRICKS, count: 2000 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 8, resources: [ { resource: RESOURCE_NONE, count: 0 } ] }
        ]
    }

    flags {
        is_monument: true
        non_deletable: true
        allow_rotate: true
    }

    config_north [
        { part_type: BUILDING_SMALL_MASTABA,      offset[-1, -1], base:true }, { part_type: BUILDING_SMALL_MASTABA,      offset[2, 0] },  
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, 2] },              { part_type: BUILDING_SMALL_MASTABA_WALL, offset[2, 2] },
        { part_type: BUILDING_SMALL_MASTABA_ENTRANCE, offset[2, 4]},           { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, 4] },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, 6] },              { part_type: BUILDING_SMALL_MASTABA_WALL, offset[2, 6] },
        { part_type: BUILDING_SMALL_MASTABA_SIDE, offset[0, 8] },              { part_type: BUILDING_SMALL_MASTABA_SIDE, offset[2, 8] }
    ]

    config_east [
        { part_type: BUILDING_SMALL_MASTABA,      offset[-2, 0]},     { part_type: BUILDING_SMALL_MASTABA,      offset[-1, -1], base:true },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, 2] },     { part_type: BUILDING_SMALL_MASTABA_WALL, offset[-2, 2] },
        { part_type: BUILDING_SMALL_MASTABA_ENTRANCE, offset[0, 4] }, { part_type: BUILDING_SMALL_MASTABA_WALL, offset[-2, 4] },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, 6] },     { part_type: BUILDING_SMALL_MASTABA_WALL, offset[-2, 6] },
        { part_type: BUILDING_SMALL_MASTABA_SIDE, offset[0, 8] },     { part_type: BUILDING_SMALL_MASTABA_SIDE, offset[-2, 8] }
    ]

    config_south [
        { part_type: BUILDING_SMALL_MASTABA,      offset[-2, -8] },    { part_type: BUILDING_SMALL_MASTABA,      offset[0, -8] },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, -2] },     { part_type: BUILDING_SMALL_MASTABA_WALL, offset[-2, -2] },
        { part_type: BUILDING_SMALL_MASTABA_ENTRANCE, offset[0, -4] }, { part_type: BUILDING_SMALL_MASTABA_WALL, offset[-2, -4] },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, -6] },     { part_type: BUILDING_SMALL_MASTABA_WALL, offset[-2, -6] },
        { part_type: BUILDING_SMALL_MASTABA_SIDE, offset[-2, 0] },     { part_type: BUILDING_SMALL_MASTABA,      offset[-1, -1], base:true }
    ]

    config_west [
        { part_type: BUILDING_SMALL_MASTABA,      offset[0, -8] },     { part_type: BUILDING_SMALL_MASTABA,      offset[2, -8] },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, -6] },     { part_type: BUILDING_SMALL_MASTABA_WALL, offset[2, -6] },
        { part_type: BUILDING_SMALL_MASTABA_ENTRANCE, offset[2, -4] }, { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, -4] },
        { part_type: BUILDING_SMALL_MASTABA_WALL, offset[0, -2] },     { part_type: BUILDING_SMALL_MASTABA_WALL, offset[2, -2] },
        { part_type: BUILDING_SMALL_MASTABA_SIDE, offset[2, 0] },      { part_type: BUILDING_SMALL_MASTABA, offset[-1, -1], base:true }
    ]
  }

  // Parts are 2×2 blocks on the init_tiles grid — without building_size they stay
  // size 0, claim no map tiles, and only the main-type pieces render (thin strip).
  building_small_mastaba_part_side { building_size: 2, show_in_debug: false }
  building_small_mastaba_part_wall { building_size: 2, show_in_debug: false }
  building_small_mastaba_part_entrance { building_size: 2, show_in_debug: false }

  building_medium_mastaba  {
    animations {
      _pack { pack:PACK_MASTABA }
      preview { id:2, offset:7 }
      base { id:2, offset:7 }
      base_bricks { id:1, offset:0 }
      base_grounded { path:"mastaba/pyramid_phase_one_00013" }
      clear_land { id:2, offset:12 }
      image_stick { path:"pharaoh_general/plazatiles_00064" }
      empty_land {path:"mastaba/mastaba_00109"}
      enter {id:114}
    }

    building_size : 2
    part_count : 21
    brick_layers : 6
    entry_part : 19
    // OG mastaba_entry.entry_points size 1
    entry_points [
      {part:19, height:1}, {part:19, height:2}, {part:19, height:3},
      {part:19, height:4}, {part:19, height:5}, {part:19, height:6}
    ]
    // OG part_pair_table for this size
    part_pairs [
      {first:11, second:12}, {first:13, second:10}, {first:1, second:2}, {first:3, second:4}, {first:15, second:14}, {first:0, second:5},
      {first:6, second:7}, {first:8, second:9}, {first:17, second:16}, {first:19, second:20}
    ]
    part_layout [
      { part:0, hint:"door", x:0, y:0, layers:0 }
      { part:1, hint:"inner", x:-2, y:-4, layers:0 }
      { part:2, hint:"inner", x:0, y:-4, layers:0 }
      { part:3, hint:"inner", x:-2, y:-2, layers:0 }
      { part:4, hint:"inner", x:0, y:-2, layers:0 }
      { part:5, hint:"inner", x:-2, y:0, layers:0 }
      { part:6, hint:"inner", x:-2, y:2, layers:0 }
      { part:7, hint:"inner", x:0, y:2, layers:0 }
      { part:8, hint:"inner", x:-2, y:4, layers:0 }
      { part:9, hint:"inner", x:0, y:4, layers:0 }
      { part:10, hint:"top-right end", x:-4, y:-6, layers:0 }
      { part:11, hint:"top-right end", x:-2, y:-6, layers:0 }
      { part:12, hint:"top-right end", x:0, y:-6, layers:0 }
      { part:13, hint:"inner", x:-4, y:-4, layers:0 }
      { part:14, hint:"inner", x:-4, y:-2, layers:0 }
      { part:15, hint:"inner", x:-4, y:0, layers:0 }
      { part:16, hint:"inner", x:-4, y:2, layers:0 }
      { part:17, hint:"inner", x:-4, y:4, layers:0 }
      { part:18, hint:"bottom-left end", x:-4, y:6, layers:0 }
      { part:19, hint:"bottom-left end", x:-2, y:6, layers:0 }
      { part:20, hint:"bottom-left end", x:0, y:6, layers:0 }
    ]

    info_title_id [198, 19]
    fire_proof :  true
    damage_proof : true
    meta { text_id:178, help_link:"message_building_mastaba" }
    info_sound : "Wavs/rock3.wav"
    init_tiles [14, 6]

    // Brick phases sum to OG medium block total 121.
    construction {
        phases [
            { id: 0, resources: [ { resource: RESOURCE_NONE, count: 1 } ] }
            { id: 1, resources: [ { resource: RESOURCE_NONE, count: 1 } ] }
            { id: 2, blocks: 20, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_BRICKS, count: 4000 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 3, blocks: 20, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 4000 }, { resource: RESOURCE_BRICKS, count: 4000 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 4, blocks: 20, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 3200 }, { resource: RESOURCE_BRICKS, count: 4000 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 5, blocks: 20, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 2400 }, { resource: RESOURCE_BRICKS, count: 4000 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 6, blocks: 20, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 1600 }, { resource: RESOURCE_BRICKS, count: 4000 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 7, blocks: 21, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 800 },  { resource: RESOURCE_BRICKS, count: 4200 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 8, resources: [ { resource: RESOURCE_NONE, count: 0 } ] }
        ]
    }

    flags {
        is_monument: true
        non_deletable: true
        allow_rotate: true
    }

    config_north [
        { part_type: BUILDING_MEDIUM_MASTABA, offset[-1, -1], base:true }, { part_type: BUILDING_MEDIUM_MASTABA,      offset[2, 0] },  { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[4, 0] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 2] },         { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, 2] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, 2] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 4] },         { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, 4] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, 4] },
        { part_type: BUILDING_MEDIUM_MASTABA_ENTRANCE, offset[4, 6] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 6] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, 6] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 8] },         { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, 8] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, 8] },
        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[0, 10] },        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[2, 10] }, { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[4, 10] },
        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[0, 12] },        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[2, 12] }, { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[4, 12] }
    ]

    config_east [
        { part_type: BUILDING_MEDIUM_MASTABA,      offset[-2, 0]},     { part_type: BUILDING_MEDIUM_MASTABA,      offset[-4, 0] },  { part_type: BUILDING_MEDIUM_MASTABA,      offset[-1, -1], base:true }
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 2] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, 2] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, 2] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 4] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, 4] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, 4] },
        { part_type: BUILDING_MEDIUM_MASTABA_ENTRANCE, offset[0, 6] }, { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, 6] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, 6] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, 8] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, 8] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, 8] },
        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[0, 10] },    { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-2, 10] }, { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-4, 10] },
        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[0, 12] },    { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-2, 12] }, { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-4, 12] }
    ]

    config_south [
        { part_type: BUILDING_MEDIUM_MASTABA,      offset[-4, -12] },   { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-2, -12] }, { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[0, -12] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -10] },    { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, -10] }, { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, -10] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -8] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, -8] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, -8] },
        { part_type: BUILDING_MEDIUM_MASTABA_ENTRANCE, offset[0, -6] }, { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, -6] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, -6] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -4] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, -4] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, -4] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -2] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-2, -2] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[-4, -2] },
        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-2, 0] },     { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[-4, 0] },   { part_type: BUILDING_MEDIUM_MASTABA, offset[-1, -1], base:true }
    ]

    config_west [
        { part_type: BUILDING_MEDIUM_MASTABA,      offset[0, -12] },    { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[2, -12] },  { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[4, -12] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -10] },    { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, -10] },  { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, -10] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -8] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, -8] },   { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, -8] },
        { part_type: BUILDING_MEDIUM_MASTABA_ENTRANCE, offset[4, -6] }, { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, -6] },   { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -6] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -4] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, -4] },   { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, -4] },
        { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[0, -2] },     { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[2, -2] },   { part_type: BUILDING_MEDIUM_MASTABA_WALL, offset[4, -2] },
        { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[2, 0] },      { part_type: BUILDING_MEDIUM_MASTABA_SIDE, offset[4, 0] },   { part_type: BUILDING_MEDIUM_MASTABA, offset[-1, -1], base:true }
    ]
  }

  building_medium_mastaba_part_side { building_size: 2, show_in_debug: false }
  building_medium_mastaba_part_wall { building_size: 2, show_in_debug: false }
  building_medium_mastaba_part_entrance { building_size: 2, show_in_debug: false }

  building_large_mastaba {
    animations {
      _pack { pack:PACK_MASTABA }
      preview { id:2, offset:7 }
      base { id:2, offset:7 }
      base_bricks { id:1, offset:0 }
      base_grounded { path:"mastaba/pyramid_phase_one_00013" }
      clear_land { id:2, offset:12 }
      image_stick { path:"pharaoh_general/plazatiles_00064" }
      empty_land { path:"mastaba/mastaba_00109" }
      enter { id:114 }
    }

    building_size : 2
    part_count : 36
    brick_layers : 12
    entry_part : 33
    // OG mastaba_entry.entry_points size 2
    entry_points [
      {part:33, height:1}, {part:33, height:2}, {part:33, height:3}, {part:33, height:4},
      {part:33, height:5}, {part:33, height:6}, {part:18, height:7}, {part:18, height:8},
      {part:18, height:9}, {part:18, height:10}, {part:18, height:11}, {part:18, height:12}
    ]
    // OG part_pair_table for this size
    part_pairs [
      {first:21, second:22}, {first:23, second:24}, {first:25, second:10}, {first:11, second:12}, {first:26, second:13}, {first:1, second:2},
      {first:27, second:14}, {first:3, second:4}, {first:28, second:15}, {first:0, second:5}, {first:29, second:16}, {first:6, second:7},
      {first:30, second:17}, {first:8, second:9}, {first:31, second:18}, {first:19, second:20}, {first:32, second:33}, {first:34, second:35},
    ]
    part_layout [
      { part:0, hint:"door", x:0, y:0, layers:0 }
      { part:1, hint:"inner, two layers", x:-2, y:-4, layers:1 }
      { part:2, hint:"inner, two layers", x:0, y:-4, layers:1, decor:true }
      { part:3, hint:"inner, two layers", x:-2, y:-2, layers:1 }
      { part:4, hint:"inner, two layers", x:0, y:-2, layers:1, decor:true }
      { part:5, hint:"inner, two layers", x:-2, y:0, layers:1, decor:true }
      { part:6, hint:"inner, two layers", x:-2, y:2, layers:1 }
      { part:7, hint:"inner, two layers", x:0, y:2, layers:1, decor:true }
      { part:8, hint:"inner, two layers", x:-2, y:4, layers:1 }
      { part:9, hint:"inner, two layers", x:0, y:4, layers:1, decor:true }
      { part:10, hint:"top-right end, two layers", x:-4, y:-6, layers:1 }
      { part:11, hint:"top-right end, two layers", x:-2, y:-6, layers:1 }
      { part:12, hint:"top-right end, two layers", x:0, y:-6, layers:1, decor:true }
      { part:13, hint:"inner, two layers", x:-4, y:-4, layers:1 }
      { part:14, hint:"inner, two layers", x:-4, y:-2, layers:1 }
      { part:15, hint:"inner, two layers", x:-4, y:0, layers:1 }
      { part:16, hint:"inner, two layers", x:-4, y:2, layers:1 }
      { part:17, hint:"inner, two layers", x:-4, y:4, layers:1 }
      { part:18, hint:"bottom-left end, two layers", x:-4, y:6, layers:1 }
      { part:19, hint:"bottom-left end, two layers", x:-2, y:6, layers:1 }
      { part:20, hint:"bottom-left end, two layers", x:0, y:6, layers:1, decor:true }
      { part:21, hint:"top-right end", x:-6, y:-8, layers:0 }
      { part:22, hint:"top-right end", x:-4, y:-8, layers:0 }
      { part:23, hint:"top-right end", x:-2, y:-8, layers:0 }
      { part:24, hint:"top-right end", x:0, y:-8, layers:0 }
      { part:25, hint:"top-right end, two layers", x:-6, y:-6, layers:1, decor:true }
      { part:26, hint:"inner, two layers", x:-6, y:-4, layers:1, decor:true }
      { part:27, hint:"inner, two layers", x:-6, y:-2, layers:1, decor:true }
      { part:28, hint:"inner, two layers", x:-6, y:0, layers:1, decor:true }
      { part:29, hint:"inner, two layers", x:-6, y:2, layers:1, decor:true }
      { part:30, hint:"inner, two layers", x:-6, y:4, layers:1, decor:true }
      { part:31, hint:"bottom-left end, two layers", x:-6, y:6, layers:1, decor:true }
      { part:32, hint:"bottom-left end", x:-6, y:8, layers:0 }
      { part:33, hint:"bottom-left end", x:-4, y:8, layers:0 }
      { part:34, hint:"bottom-left end", x:-2, y:8, layers:0 }
      { part:35, hint:"bottom-left end", x:0, y:8, layers:0 }
    ]

    info_title_id [198, 20]
    fire_proof :  true
    damage_proof : true
    meta { text_id:178, help_link:"message_building_mastaba" }
    info_sound : "Wavs/rock3.wav"
    init_tiles [18, 8]

    // Brick phases sum to OG large block total 373.
    construction {
        phases [
            { id: 0, resources: [ { resource: RESOURCE_NONE, count: 1 } ] }
            { id: 1, resources: [ { resource: RESOURCE_NONE, count: 1 } ] }
            { id: 2, blocks: 62, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_BRICKS, count: 12400 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 3, blocks: 62, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 6800 }, { resource: RESOURCE_BRICKS, count: 12400 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 4, blocks: 62, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 5600 }, { resource: RESOURCE_BRICKS, count: 12400 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 5, blocks: 62, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 4000 }, { resource: RESOURCE_BRICKS, count: 12400 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 6, blocks: 62, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 2800 }, { resource: RESOURCE_BRICKS, count: 12400 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 7, blocks: 63, resources: [ { resource: RESOURCE_NONE, count: 1 }, { resource: RESOURCE_CLAY, count: 1400 }, { resource: RESOURCE_BRICKS, count: 12600 } ], workers: [ { figure: FIGURE_BRICKLAYER, count: 1 }, { figure: FIGURE_LABORER, count: 1 } ] }
            { id: 8, resources: [ { resource: RESOURCE_NONE, count: 0 } ] }
        ]
    }

    flags {
        is_monument: true
        non_deletable: true
        allow_rotate: true
    }

    // 4×9 parts on 8×18 footprint (mirror medium pattern scaled).
    config_north [
        { part_type: BUILDING_LARGE_MASTABA, offset[-1, -1], base:true }, { part_type: BUILDING_LARGE_MASTABA, offset[2, 0] }, { part_type: BUILDING_LARGE_MASTABA, offset[4, 0] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[6, 0] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, 2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, 2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, 2] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, 4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, 4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, 4] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, 6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, 6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, 6] },
        { part_type: BUILDING_LARGE_MASTABA_ENTRANCE, offset[6, 8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, 8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, 8] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, 10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, 10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, 10] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, 12] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[2, 12] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[4, 12] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[6, 12] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, 14] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[2, 14] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[4, 14] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[6, 14] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, 16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[2, 16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[4, 16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[6, 16] }
    ]

    config_east [
        { part_type: BUILDING_LARGE_MASTABA, offset[-2, 0] }, { part_type: BUILDING_LARGE_MASTABA, offset[-4, 0] }, { part_type: BUILDING_LARGE_MASTABA, offset[-6, 0] }, { part_type: BUILDING_LARGE_MASTABA, offset[-1, -1], base:true },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, 2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, 2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, 2] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, 4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, 4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, 4] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, 6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, 6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, 6] },
        { part_type: BUILDING_LARGE_MASTABA_ENTRANCE, offset[0, 8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, 8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, 8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, 8] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, 10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, 10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, 10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, 10] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, 12] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-2, 12] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-4, 12] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-6, 12] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, 14] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-2, 14] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-4, 14] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-6, 14] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, 16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-2, 16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-4, 16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-6, 16] }
    ]

    config_south [
        { part_type: BUILDING_LARGE_MASTABA, offset[-6, -16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-4, -16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-2, -16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[0, -16] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -14] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -14] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -14] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -14] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -12] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -12] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -12] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -12] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -10] },
        { part_type: BUILDING_LARGE_MASTABA_ENTRANCE, offset[0, -8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -8] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -6] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -4] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-2, -2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-4, -2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[-6, -2] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-2, 0] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-4, 0] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[-6, 0] }, { part_type: BUILDING_LARGE_MASTABA, offset[-1, -1], base:true }
    ]

    config_west [
        { part_type: BUILDING_LARGE_MASTABA, offset[0, -16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[2, -16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[4, -16] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[6, -16] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -14] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -14] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -14] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, -14] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -12] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -12] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -12] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, -12] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -10] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, -10] },
        { part_type: BUILDING_LARGE_MASTABA_ENTRANCE, offset[6, -8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -8] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -8] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -6] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, -6] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -4] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, -4] },
        { part_type: BUILDING_LARGE_MASTABA_WALL, offset[0, -2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[2, -2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[4, -2] }, { part_type: BUILDING_LARGE_MASTABA_WALL, offset[6, -2] },
        { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[2, 0] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[4, 0] }, { part_type: BUILDING_LARGE_MASTABA_SIDE, offset[6, 0] }, { part_type: BUILDING_LARGE_MASTABA, offset[-1, -1], base:true }
    ]
  }

  building_large_mastaba_part_side { building_size: 2, show_in_debug: false }
  building_large_mastaba_part_wall { building_size: 2, show_in_debug: false }
  building_large_mastaba_part_entrance { building_size: 2, show_in_debug: false }

function building_mastaba_site(cfg) {
  var parts = [cfg.config_north, cfg.config_east, cfg.config_south, cfg.config_west][city_planner.absolute_orientation]
  var min_x = 0, min_y = 0, max_x = 0, max_y = 0
  for (var i = 0; i < parts.length; i++) {
    if (parts[i].base) {
      continue
    }
    min_x = Math.min(min_x, parts[i].offset[0])
    min_y = Math.min(min_y, parts[i].offset[1])
    max_x = Math.max(max_x, parts[i].offset[0])
    max_y = Math.max(max_y, parts[i].offset[1])
  }

  var width = max_x - min_x + cfg.building_size
  var height = max_y - min_y + cfg.building_size
  switch (Math.floor(__camera.orientation / 2)) {
  case 1: return { size: { x: height, y: width }, pivot: { x: -min_y, y: max_x } }
  case 2: return { size: { x: width, y: height }, pivot: { x: max_x, y: max_y } }
  case 3: return { size: { x: height, y: width }, pivot: { x: max_y, y: -min_x } }
  }
  return { size: { x: width, y: height }, pivot: { x: -min_x, y: -min_y } }
}

function building_mastaba_setup_preview_graphics(ev) {
  var site = building_mastaba_site(get_building_config_by_id(city_planner.build_type))
  city_planner.pivot.x = site.pivot.x
  city_planner.pivot.y = site.pivot.y
  city_planner.init_tiles(site.size.x, site.size.y)
}

function building_mastaba_preview_image_id(image_id, tile, start, size) {
  if (tile.x == start.x && tile.y == start.y) {
    return image_id
  }
  if (tile.x == start.x && tile.y == start.y + size.y - 1) {
    return image_id - 2
  }
  if (tile.x == start.x + size.x - 1 && tile.y == start.y + size.y - 1) {
    return image_id - 4
  }
  if (tile.x == start.x + size.x - 1 && tile.y == start.y) {
    return image_id - 6
  }
  if (tile.x == start.x) {
    return image_id - 1
  }
  if (tile.x == start.x + size.x - 1) {
    return image_id - 5
  }
  if (tile.y == start.y) {
    return image_id - 7
  }
  if (tile.y == start.y + size.y - 1) {
    return image_id - 3
  }
  return image_id + 5 + ((tile.x + tile.y) % 7)
}

function building_mastaba_ghost_preview(ev) {
  var params = city.get_building_params_by_type(city_planner.build_type)
  var cfg = get_building_config_by_id(city_planner.build_type)
  var site = building_mastaba_site(cfg)
  var image_id = params.first_img("base")
  var origin = { x: 0, y: 0 }

  for (var i = 0; i < site.size.x; i++) {
    for (var j = 0; j < site.size.y; j++) {
      var dx = i - site.pivot.x
      var dy = j - site.pivot.y
      var p = { x: ev.pixel.x + 30 * dx - 30 * dy, y: ev.pixel.y + 15 * dx + 15 * dy }
      city_planner.draw_ghost(p, building_mastaba_preview_image_id(image_id, { x: i, y: j }, origin, site.size))
    }
  }
}


[es=(building_small_mastaba, setup_preview_graphics), es=(building_medium_mastaba, setup_preview_graphics), es=(building_large_mastaba, setup_preview_graphics)]
function building_mastaba_setup_preview_graphics_es(ev) {
  building_mastaba_setup_preview_graphics(ev)
}

[es=(building_small_mastaba, ghost_preview), es=(building_medium_mastaba, ghost_preview), es=(building_large_mastaba, ghost_preview)]
function building_mastaba_ghost_preview_es(ev) {
  building_mastaba_ghost_preview(ev)
}

[es=(building_small_mastaba, complete_construction), es=(building_medium_mastaba, complete_construction), es=(building_large_mastaba, complete_construction)]
function building_mastaba_complete_construction(ev) {
  var b = city.get_building(ev.bid)
  __city_message_post_with_popup_delay(MESSAGE_CAT_MONUMENTS, true, "message_history_mastaba", b.type, __map_grid_offset(b.tile), true, "message_building_mastaba")
}