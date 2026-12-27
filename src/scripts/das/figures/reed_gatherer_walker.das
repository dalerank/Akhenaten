module reed_gatherer_walker

require gatherer
require figure_config

struct Config {
    first_wait_ticks : int = 10
    grown_reeds : int = 255
}

let settings = Config()

function advance_action(var f : Figure; action : ReedGathererAction) {
    f.advance_action(int(action))
}

[figure(type=reed_gatherer)]
struct ReedGathererWalker : Gatherer {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 37, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 38, max_frames = 8, loop = false)
            animations.work = Anim(pack = Pack.spr_main, id = 39, max_frames = 15)
            animations.back = Anim(pack = Pack.spr_main, id = 40, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.reed_gatherer))
            sounds.reed_to_the_marsh_i_march = Sound(file = "REED_E01.WAV", text = "#reed_to_the_marsh_i_march")
            sounds.reed_will_make_some_fine_papyrus = Sound(file = "REED_E02.WAV", text = "#reed_will_make_some_fine_papyrus")
            sounds.reed_disease_risk = Sound(file = "reed_disease_risk.wav", text = "#reed_disease_risk")
            sounds.reed_no_food_in_city = Sound(file = "reed_no_food_in_city.wav", text = "#reed_no_food_in_city")
            sounds.reed_city_have_no_army = Sound(file = "reed_city_have_no_army.wav", text = "#reed_city_have_no_army")
            sounds.reed_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.reed_gods_are_angry = Sound(file = "reed_gods_are_angry.wav", text = "#reed_gods_are_angry")
            sounds.reed_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.reed_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.reed_low_entertainment = Sound(file = "reed_low_entertainment.wav", text = "#reed_low_entertainment")
            sounds.reed_city_is_good = Sound(file = "reed_city_is_good.wav", text = "#reed_city_is_good")
            sounds.reed_city_is_amazing = Sound(file = "reed_city_is_amazing.wav", text = "#reed_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
            boards_ferry = true
        }
    }

    function find_reeds() {
        f.set_animation_frame(0)
        let waited = int(f.wait_ticks)
        f.wait_ticks = int16(waited + 1)
        if (waited < settings.first_wait_ticks) {
            return
        }
        let reeds = blood_river_active() ? Tile() : f.find_resource_tile(Resource.reeds)
        if (!reeds.valid) {
            f.poof()
            return
        }
        f.do_goto(reeds, int(TerrainUsage.prefer_roads), -1, -1)
        f.advance_action(ReedGathererAction.goto_resource)
    }

    function find_other_reeds() {
        f.wait_ticks = int16(0)
        f.advance_action(ReedGathererAction.recalculate)
    }

    function action() {
        if (self.use_ferry(int(ReedGathererAction.recalculate))) {
            return
        }
        let state = int(f.action_state)
        if (state == int(ReedGathererAction.recalculate) || state == int(ReedGathererAction.created)) {
            self.find_reeds()
        } elif (state == int(ReedGathererAction.goto_resource)) {
            if (f.do_goto(f.destination, int(TerrainUsage.prefer_roads), -1, -1)) {
                if (f.destination.can_harvest()) {
                    f.advance_action(ReedGathererAction.work)
                } else {
                    self.find_other_reeds()
                }
            }
        } elif (state == int(ReedGathererAction.work)) {
            if (f.tile.vegetation_growth() < settings.grown_reeds) {
                self.find_other_reeds()
            } else {
                self.harvest(int(ReedGathererAction.return_home))
            }
        } elif (state == int(ReedGathererAction.return_home)) {
            if (f.return_home(TerrainUsage.prefer_roads, -1)) {
                f.home.store_resource(Resource.reeds, gatherer_settings.reeds_load)
            }
        }
    }

    function animation() {
        let state = int(f.action_state)
        if (state == int(ReedGathererAction.work)) {
            f.set_animation("work")
        } elif (state == int(ReedGathererAction.return_home)) {
            f.set_animation("back")
        } else {
            f.set_animation("walk")
        }
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(ReedGathererAction.recalculate) || state == int(ReedGathererAction.created)
                || state == int(ReedGathererAction.goto_resource)) {
            return "reed_to_the_marsh_i_march"
        } elif (state == int(ReedGathererAction.work) || state == int(ReedGathererAction.return_home)) {
            return "reed_will_make_some_fine_papyrus"
        }
        return ""
    }

    function phrase_key() : string {
        var keys : array<string>
        let key = self.action_phrase()
        keys.add_if(!empty(key), key)
        keys.add_city_phrases("reed")
        keys.add_if(empty(keys), "reed_to_the_marsh_i_march")
        return keys.pick("")
    }
}
