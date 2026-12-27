module caesareum

require monument

[building(type=caesareum)]
struct Caesareum : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_caesareum")
        self.stage_art(p, Pack.caesareum_1, 20)
        p {
            building_size = 5
            cost = (0, 0, 0, 0, 0)
            info_title_id = "#building_caesareum"
            guild_worker_terrain = TerrainUsage.any

            caesareum {
                spots.add(stage = 0, figure = FigureType.stonemason, work = 700)
                spots.add(stage = 1, figure = FigureType.stonemason, work = 700)
                spots.add(stage = 2, figure = FigureType.carpenter, work = 400)
                spots.add(stage = 2, figure = FigureType.stonemason, work = 700)
                spots.add(stage = 3, figure = FigureType.carpenter, work = 400)
                spots.add(stage = 3, figure = FigureType.stonemason, work = 600)
                spots.add(stage = 4, figure = FigureType.carpenter, work = 400)
                spots.add(stage = 4, figure = FigureType.stonemason, work = 700)
                spots.add(stage = 5, figure = FigureType.carpenter, work = 300)
                spots.add(stage = 5, figure = FigureType.stonemason, work = 400)
                spots.add(stage = 6, figure = FigureType.carpenter, work = 300)
                spots.add(stage = 6, figure = FigureType.stonemason, work = 725)
                spots.add(stage = 7, figure = FigureType.stonemason, work = 560)
                spots.add(stage = 8, figure = FigureType.stonemason, work = 600)
                spots.add(stage = 9, figure = FigureType.stonemason, work = 600)
                spots.add(stage = 9, figure = FigureType.carpenter, work = 400)
                spots.add(stage = 10, figure = FigureType.stonemason, work = 400)
                spots.add(stage = 10, figure = FigureType.carpenter, work = 400)
                spots.add(stage = 11, figure = FigureType.stonemason, work = 700)
                spots.add(stage = 11, figure = FigureType.carpenter, work = 400)
                spots.add(stage = 12, figure = FigureType.stonemason, work = 525)
                spots.add(stage = 13, figure = FigureType.stonemason, work = 600)
                spots.add(stage = 14, figure = FigureType.stonemason, work = 500)
                spots.add(stage = 15, figure = FigureType.stonemason, work = 600)
                spots.add(stage = 16, figure = FigureType.stonemason, work = 500)
                spots.add(stage = 17, figure = FigureType.stonemason, work = 500)
                spots.add(stage = 18, figure = FigureType.stonemason, work = 550)
            }
        }
    }
}
