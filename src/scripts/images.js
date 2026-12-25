log_info("akhenaten: images started")

// icon resources
//{img: IMG_RESOURCE_ICONS, pack:PACK_GENERAL, id:129},
//{img: IMG_MINIMAP_COLOR, pack:PACK_GENERAL, id:149, offset:0},

cart_images = [
	{resource: RESOURCE_NONE, pack:PACK_SPR_MAIN, id:77 },
	{resource: RESOURCE_GRAIN, pack:PACK_SPR_MAIN, id:78 },
	{resource: RESOURCE_MEAT, pack:PACK_SPR_MAIN, id:79 },
	{resource: RESOURCE_LETTUCE, pack:PACK_SPR_MAIN, id:80 },
	{resource: RESOURCE_CHICKPEAS, pack:PACK_SPR_MAIN, id:81 },
	{resource: RESOURCE_POMEGRANATES, pack:PACK_SPR_MAIN, id:82 },
	{resource: RESOURCE_FIGS, pack:PACK_SPR_MAIN, id:83 },
	{resource: RESOURCE_FISH, pack:PACK_SPR_MAIN, id:84 },
	{resource: RESOURCE_GAMEMEAT, pack:PACK_SPR_MAIN, id:85 },
	{resource: RESOURCE_STRAW, pack:PACK_SPR_MAIN, id:86 },
	{resource: RESOURCE_WEAPONS, pack:PACK_SPR_MAIN, id:87 },
	{resource: RESOURCE_CLAY, pack:PACK_SPR_MAIN, id:88 },
	{resource: RESOURCE_POTTERY, pack:PACK_SPR_MAIN, id:90 },
	{resource: RESOURCE_BARLEY, pack:PACK_SPR_MAIN, id:91 },
	{resource: RESOURCE_BEER, pack:PACK_SPR_MAIN, id:92 },
	{resource: RESOURCE_FLAX, pack:PACK_SPR_MAIN, id:93 },
	{resource: RESOURCE_LINEN, pack:PACK_SPR_MAIN, id:94 },
	{resource: RESOURCE_GEMS, pack:PACK_SPR_MAIN, id:95 },
	{resource: RESOURCE_LUXURY_GOODS, pack:PACK_SPR_MAIN, id:96 },
	{resource: RESOURCE_TIMBER, pack:PACK_SPR_MAIN, id:97 },
	{resource: RESOURCE_GOLD, pack:PACK_SPR_MAIN, id:98 },
	{resource: RESOURCE_REEDS, pack:PACK_SPR_MAIN, id:99 },
	{resource: RESOURCE_PAPYRUS, pack:PACK_SPR_MAIN, id:100 },
	{resource: RESOURCE_CHARIOTS, pack:PACK_SPR_MAIN, id:105 },
	{resource: RESOURCE_COPPER, pack:PACK_SPR_MAIN, id:107 },
	{resource: RESOURCE_OIL, pack:PACK_EXPANSION_SPR, id:15 },
	{resource: RESOURCE_HENNA, pack:PACK_EXPANSION_SPR, id:16 },
	{resource: RESOURCE_PAINT, pack:PACK_EXPANSION_SPR, id:17 },
	{resource: RESOURCE_LAMPS, pack:PACK_EXPANSION_SPR, id:18 },
]

sled_images = [
	{resource: RESOURCE_NONE, pack:PACK_SPR_MAIN, id:106 },
	{resource: RESOURCE_BRICKS, pack:PACK_SPR_MAIN, id:89 },
	{resource: RESOURCE_STONE, pack:PACK_SPR_MAIN, id:101 },
	{resource: RESOURCE_LIMESTONE, pack:PACK_SPR_MAIN, id:102 },
	{resource: RESOURCE_GRANITE, pack:PACK_SPR_MAIN, id:103 },
	{resource: RESOURCE_SANDSTONE, pack:PACK_SPR_MAIN, id:108 },
	{resource: RESOURCE_MARBLE, pack:PACK_EXPANSION_SPR, id:19 },
]

cartpusher_cart_offsets = [
  {x:17, y:-7},
  {x:22, y:-1},
  {x:17, y:7},
  {x:0, 	y:11},
  {x:-17, y:6},
  {x:-22, y:-1},
  {x:-17, y:-7},
  {x:0, y:-12}
]

immigrant_cart_offsets = [
  {x:17, y:-7},
  {x:22, y:-1},
  {x:17, y:7},
  {x:0, 	y:11},
  {x:-17, y:6},
  {x:-22, y:-1},
  {x:-17, y:-7},
  {x:0, y:-12}
]

docker_cart_offsets = [
  {x:17, y:-7},
  {x:22, y:-1},
  {x:17, y:7},
  {x:0, 	y:11},
  {x:-17, y:6},
  {x:-22, y:-1},
  {x:-17, y:-7},
  {x:0, y:-12}
]

cartpusher_sled_offsets = [
  {x:-17, y:9},
  {x:22, y:-1},
  {x:-15, y:-5},
  {x:0, 	y:11},
  {x:12, y:-2},
  {x:-22, y:-1},
  {x:17, y:7},
  {x:0, y:-12}
]

// OG enemy_cart_offsets (FIG_ENEMY_HEAVY / enemy chariot trailer).
enemy_chariot_cart_offsets = [
  {x:22, y:-18},
  {x:27, y:-3},
  {x:23, y:17},
  {x:0, y:11},
  {x:-21, y:17},
  {x:-25, y:-1},
  {x:-17, y:-17},
  {x:0, y:-12}
]
