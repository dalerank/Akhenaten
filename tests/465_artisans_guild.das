require tests/tombs
require math

let PAINTING = 16
let WORKING = 14
let GUILD = BuildingType.artisans_guild

struct Guild {
    id : int
    workers : int

    function const goods(resource : Resource) : int {
        return building_at(self.id).stored_resource(resource)
    }

    function const pump() {
        building_at(self.id).has_road_access = true
        building_at(self.id).num_workers = self.workers
        test_run_ticks(1)
    }

    function const wait_for_artisan(ticks : int) : int {
        let stock = self.goods(Resource.clay) + self.goods(Resource.paint)
        for (_ in range(ticks)) {
            self.pump()
            if (self.goods(Resource.clay) + self.goods(Resource.paint) < stock) {
                return guild_artisan(self.id)
            }
        }
        return 0
    }

    function const check_trip(resource : Resource; clay, paint : int) {
        let artisan = self.wait_for_artisan(400)
        if (check(artisan != 0, "an artisan with {resource}")) {
            check_equal(test_figure_resource(artisan), int(resource), "the goods of the artisan")
        }
        check_equal(self.goods(Resource.clay), clay, "the clay after the trip with {resource}")
        check_equal(self.goods(Resource.paint), paint, "the paint after the trip with {resource}")
    }

    function const most_out(ticks : int) : int {
        var out : array<int>
        var most = 0
        for (_ in range(ticks)) {
            let artisan = self.wait_for_artisan(1)
            if (artisan != 0) {
                out.push(artisan)
            }
            for (busy in out) {
                if (figure_at(busy) != null) {
                    test_figure_set_action(busy, WORKING)
                    test_figure_set_wait_ticks(busy, 0)
                }
            }
            most = max(most, test_count_figures(FigureType.tomb_artisan))
        }
        return most
    }

    function const plays(paint : int) : bool {
        stock_guild(self.id, self.workers, 200, paint)
        building_at(self.id).has_road_access = true
        test_building_update_day(self.id)
        return building_at(self.id).play_animation
    }
}

[export]
function run_test() {
    set_feature("gameplay_sphinx_artisans", true)
    start_monument_city()
    let sphinx = place_monument(BuildingType.sphinx, int2(67, 61), 3)
    test_sphinx_set_stage(sphinx, PAINTING)
    test_pump_frames(2)
    check_equal(test_monument_phase(sphinx), PAINTING, "the stage of the sphinx")

    var guild = Guild(id = test_building_place(GUILD))
    check_building_placed(guild.id, GUILD)
    let staff = int(building_at(guild.id).max_workers)
    guild.workers = staff
    city_remove_figures(int(FigureType.tomb_artisan))
    stock_guild(guild.id, staff, 100, 100)
    guild.check_trip(Resource.clay, 0, 100)
    guild.check_trip(Resource.paint, 0, 0)

    city_remove_figures(int(FigureType.tomb_artisan))
    check_equal(guild.wait_for_artisan(200), 0, "an artisan without clay and paint")

    city_remove_figures(int(FigureType.tomb_artisan))
    guild.workers = (staff + 1) / 2
    stock_guild(guild.id, guild.workers, 400, 0)
    check_equal(guild.most_out(600), 2, "the artisans of a guild with half its staff")

    city_remove_figures(int(FigureType.tomb_artisan))
    guild.workers = staff
    check(!guild.plays(0), "no animation without paint")
    check(guild.plays(100), "the animation with paint")
}
