module sphinx

require monument

struct Config {
    art_stages : int = 6
    art_parts : string[3] = fixed_array("a", "b", "c")
    art_packs : Pack[6] = fixed_array(Pack.sphinx_1_a, Pack.sphinx_2_a, Pack.sphinx_3_a, Pack.sphinx_4_a, Pack.sphinx_5_a, Pack.sphinx_6_a)
}

let settings = Config()

[building(type=sphinx)]
struct Sphinx : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_sphinx")
        self.add_art(p)
        with (p) {
            building_size = 6
            info_title_id = "#building_sphinx"
            cost.set(0, 0, 0, 0, 0)
            planner_update_rule.unique_building = true
        }
        with (p.sphinx()) {
            spots.add(stage = 1, figure = FigureType.carpenter, work = 500, script = "stage_1_carpenter")
            spots.add(stage = 2, figure = FigureType.carpenter, work = 700, script = "stage_2_carpenter")
            spots.add(stage = 3, figure = FigureType.carpenter, work = 400, script = "stage_3_carpenter")
            spots.add(stage = 4, figure = FigureType.stonemason, work = 600, script = "stages_4_5_stonemason")
            spots.add(stage = 4, figure = FigureType.stonemason, work = 800, script = "stages_4_to_6_stonemason")
            spots.add(stage = 4, figure = FigureType.stonemason, work = 400, script = "stage_4_stonemason")
            spots.add(stage = 5, figure = FigureType.stonemason, work = 600, script = "stages_4_5_stonemason")
            spots.add(stage = 5, figure = FigureType.stonemason, work = 800, script = "stages_4_to_6_stonemason")
            spots.add(stage = 5, figure = FigureType.stonemason, work = 1200, script = "stages_5_7_8_stonemason")
            spots.add(stage = 6, figure = FigureType.stonemason, work = 800, script = "stages_4_to_6_stonemason")
            spots.add(stage = 7, figure = FigureType.stonemason, work = 1200, script = "stages_5_7_8_stonemason")
            spots.add(stage = 7, figure = FigureType.stonemason, work = 650, script = "stages_7_to_9_stonemason")
            spots.add(stage = 7, figure = FigureType.carpenter, work = 600, script = "stage_7_carpenter")
            spots.add(stage = 8, figure = FigureType.stonemason, work = 650, script = "stages_7_to_9_stonemason")
            spots.add(stage = 8, figure = FigureType.stonemason, work = 1200, script = "stages_5_7_8_stonemason")
            spots.add(stage = 9, figure = FigureType.stonemason, work = 650, script = "stages_7_to_9_stonemason")
            spots.add(stage = 10, figure = FigureType.stonemason, work = 650, script = "stage_10_stonemason")
            spots.add(stage = 11, figure = FigureType.stonemason, work = 900, script = "stage_11_stonemason")
            spots.add(stage = 12, figure = FigureType.stonemason, work = 500, script = "stage_12_stonemason")
            spots.add(stage = 13, figure = FigureType.stonemason, work = 400, script = "stage_13_stonemason")
            spots.add(stage = 14, figure = FigureType.carpenter, work = 540, script = "stage_14_carpenter")
            spots.add(stage = 15, figure = FigureType.stonemason, work = 450, script = "stage_15_stonemason")
            worker_images.add_worker_images()
            anim_offset = int2(189, 123)
        }
        self.stage_1_carpenter(p)
        self.stage_2_carpenter(p)
        self.stage_3_carpenter(p)
        self.stage_4_stonemason(p)
        self.stages_4_5_stonemason(p)
        self.stages_4_to_6_stonemason(p)
        self.stage_7_carpenter(p)
        self.stages_5_7_8_stonemason(p)
        self.stages_7_to_9_stonemason(p)
        self.stage_10_stonemason(p)
        self.stage_11_stonemason(p)
        self.stage_12_stonemason(p)
        self.stage_13_stonemason(p)
        self.stage_14_carpenter(p)
        self.stage_15_stonemason(p)
    }

    function add_art(var p : building_static_params) {
        p.animations.preview = Anim(pack = Pack.sphinx_1_a, id = 1)
        for (stage in range(settings.art_stages)) {
            for (name, part in settings.art_parts, count()) {
                let pack = self.pack_after(settings.art_packs[stage], part)
                for (view in range(2)) {
                    p.animations.add("s{stage + 1}{name}{view + 1}").fill(Anim(pack = pack, id = 1, offset = view))
                }
            }
        }
    }

    function stage_1_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_1_carpenter"))
        script.sequences.add(from = int2(-403, -207), to = int2(-403, -207), anim = "carpenter_work", frames = 100)
    }

    function stage_2_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_2_carpenter"))
        script.sequences.add(from = int2(-258, -142), to = int2(-258, -142), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-258, -142), to = int2(-258, -142), anim = "carpenter_work_2", frames = 50)
        script.sequences.add(from = int2(-258, -142), to = int2(-238, -133), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-238, -133), to = int2(-238, -133), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-238, -133), to = int2(-238, -133), anim = "carpenter_work_2", frames = 50)
        script.sequences.add(from = int2(-238, -133), to = int2(-221, -144), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-221, -144), to = int2(-221, -144), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-221, -144), to = int2(-221, -144), anim = "carpenter_work_2", frames = 50)
        script.sequences.add(from = int2(-221, -144), to = int2(-197, -169), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-197, -169), to = int2(-197, -169), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-197, -169), to = int2(-197, -169), anim = "carpenter_work_2", frames = 50)
        script.sequences.add(from = int2(-197, -169), to = int2(-175, -191), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-175, -191), to = int2(-175, -191), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-175, -191), to = int2(-175, -191), anim = "carpenter_work_2", frames = 50)
    }

    function stage_3_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_3_carpenter"))
        script.sequences.add(from = int2(-81, -96), to = int2(-81, -96), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-81, -96), to = int2(-81, -96), anim = "carpenter_work_2", frames = 50)
        script.sequences.add(from = int2(-81, -96), to = int2(-57, -90), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-57, -90), to = int2(-57, -90), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-57, -90), to = int2(-57, -90), anim = "carpenter_work_2", frames = 50)
        script.sequences.add(from = int2(-57, -90), to = int2(-42, -95), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-42, -95), to = int2(-42, -95), anim = "carpenter_work", frames = 50)
        script.sequences.add(from = int2(-42, -95), to = int2(-42, -95), anim = "carpenter_work_2", frames = 50)
    }

    function stage_4_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_4_stonemason"))
        script.sequences.add(from = int2(-403, -207), to = int2(-403, -299), anim = "stonemason_walk", frames = 100, back = [int2(0, 0)])
        script.sequences.add(from = int2(-403, -299), to = int2(-388, -310), anim = "stonemason_walk", frames = 30, back = [int2(0, 1)])
        script.sequences.add(from = int2(-388, -310), to = int2(-386, -337), anim = "stonemason_walk", frames = 40, back = [int2(1, 1)])
        script.sequences.add(from = int2(-386, -337), to = int2(-363, -352), anim = "stonemason_walk", frames = 30, back = [int2(2, 1)])
        script.sequences.add(from = int2(-363, -352), to = int2(-363, -352), anim = "stonemason_work", frames = 100, next = [int2(4, 0), int2(5, 0), int2(4, 0), int2(3, 1)])
        script.sequences.add(from = int2(-363, -352), to = int2(-342, -338), anim = "stonemason_walk", frames = 50, next = [int2(5, 1), int2(6, 0), int2(5, 1)], back = [int2(4, 0)])
        script.sequences.add(from = int2(-342, -338), to = int2(-349, -227), anim = "stonemason_slide_down", frames = 8)
        script.sequences.add(from = int2(-349, -227), to = int2(-349, -227), anim = "stonemason_slide_down_end", frames = 200)
    }

    function stages_4_5_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stages_4_5_stonemason"))
        script.sequences.add(from = int2(-250, -138), to = int2(-249, -228), anim = "stonemason_walk", frames = 100, back = [int2(7, 0)])
        script.sequences.add(from = int2(-249, -228), to = int2(-237, -235), anim = "stonemason_walk", frames = 40, back = [int2(0, 1)])
        script.sequences.add(from = int2(-237, -235), to = int2(-230, -250), anim = "stonemason_walk", frames = 40, back = [int2(1, 1)])
        script.sequences.add(from = int2(-230, -250), to = int2(-213, -266), anim = "stonemason_walk", frames = 40, back = [int2(2, 1)])
        script.sequences.add(from = int2(-213, -266), to = int2(-213, -277), anim = "stonemason_walk", frames = 40, back = [int2(3, 1)])
        script.sequences.add(from = int2(-213, -277), to = int2(-204, -300), anim = "stonemason_walk", frames = 40, back = [int2(4, 1)])
        script.sequences.add(from = int2(-204, -300), to = int2(-175, -283), anim = "stonemason_work", frames = 200, next = [int2(6, 1), int2(5, 1), int2(6, 1), int2(6, 1)], back = [int2(6, 0)])
        script.sequences.add(from = int2(-250, -138), to = int2(-250, -138), anim = "stonemason_block", frames = 100, stop = true)
    }

    function stages_4_to_6_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stages_4_to_6_stonemason"))
        script.sequences.add(from = int2(-71, -93), to = int2(-69, -126), anim = "stonemason_walk", frames = 100, next = [int2(1, 0), int2(5, 1)], back = [int2(6, 0)])
        script.sequences.add(from = int2(-69, -126), to = int2(-64, -142), anim = "stonemason_walk", frames = 100, back = [int2(0, 0)])
        script.sequences.add(from = int2(-64, -142), to = int2(-64, -142), anim = "stonemason_work", frames = 100, next = [int2(3, 0), int2(1, 1)])
        script.sequences.add(from = int2(-64, -142), to = int2(-41, -129), anim = "stonemason_walk", frames = 100)
        script.sequences.add(from = int2(-41, -129), to = int2(-41, -129), anim = "stonemason_work", frames = 100, next = [int2(3, 1), int2(5, 0), int2(3, 1), int2(3, 1)])
        script.sequences.add(from = int2(-41, -129), to = int2(-69, -126), anim = "stonemason_walk", frames = 100, next = [int2(0, 1)], back = [int2(4, 0)])
        script.sequences.add(from = int2(-71, -93), to = int2(-71, -93), anim = "stonemason_block", frames = 100)
    }

    function stage_7_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_7_carpenter"))
        script.sequences.add(from = int2(-482, -263), to = int2(-482, -263), anim = "carpenter_work", frames = 50, next = [int2(1, 0), int2(11, 1)])
        script.sequences.add(from = int2(-482, -263), to = int2(-448, -244), anim = "carpenter_walk", frames = 50, back = [int2(0, 0)])
        script.sequences.add(from = int2(-448, -244), to = int2(-448, -244), anim = "carpenter_work", frames = 50, next = [int2(1, 1), int2(3, 0), int2(12, 0)])
        script.sequences.add(from = int2(-448, -244), to = int2(-411, -239), anim = "carpenter_walk", frames = 50, back = [int2(2, 0)])
        script.sequences.add(from = int2(-411, -239), to = int2(-411, -239), anim = "carpenter_work", frames = 50, next = [int2(3, 1), int2(5, 0)])
        script.sequences.add(from = int2(-411, -239), to = int2(-388, -253), anim = "carpenter_walk", frames = 50, back = [int2(4, 0)])
        script.sequences.add(from = int2(-388, -253), to = int2(-388, -253), anim = "carpenter_work_2", frames = 50, next = [int2(5, 1), int2(7, 0)])
        script.sequences.add(from = int2(-388, -253), to = int2(-425, -270), anim = "carpenter_walk", frames = 50, back = [int2(6, 0)])
        script.sequences.add(from = int2(-425, -270), to = int2(-425, -270), anim = "carpenter_work_2", frames = 50, next = [int2(7, 1), int2(9, 0), int2(12, 1)])
        script.sequences.add(from = int2(-425, -270), to = int2(-453, -289), anim = "carpenter_walk", frames = 50, back = [int2(8, 0)])
        script.sequences.add(from = int2(-453, -289), to = int2(-453, -289), anim = "carpenter_work_2", frames = 50, next = [int2(9, 1), int2(11, 0)])
        script.sequences.add(from = int2(-453, -289), to = int2(-482, -263), anim = "carpenter_walk", frames = 50, next = [int2(0, 0)], back = [int2(10, 0)])
        script.sequences.add(from = int2(-448, -244), to = int2(-425, -270), anim = "carpenter_walk", frames = 50, next = [int2(8, 0)], back = [int2(2, 0)])
    }

    function stages_5_7_8_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stages_5_7_8_stonemason"))
        script.sequences.add(from = int2(-250, -138), to = int2(-249, -228), anim = "stonemason_walk", frames = 100)
        script.sequences.add(from = int2(-249, -228), to = int2(-237, -235), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-237, -235), to = int2(-230, -250), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-230, -250), to = int2(-213, -266), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-213, -266), to = int2(-213, -277), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-213, -277), to = int2(-204, -300), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-204, -300), to = int2(-221, -296), anim = "stonemason_walk", frames = 70, next = [int2(11, 0)])
        script.sequences.add(from = int2(-221, -296), to = int2(-199, -319), anim = "stonemason_walk", frames = 70, next = [int2(12, 0)], back = [int2(11, 0)])
        script.sequences.add(from = int2(-199, -319), to = int2(-141, -355), anim = "stonemason_walk", frames = 70, next = [int2(13, 0)], back = [int2(12, 0)])
        script.sequences.add(from = int2(-141, -355), to = int2(-112, -373), anim = "stonemason_walk", frames = 70, next = [int2(14, 0)], back = [int2(13, 0)])
        script.sequences.add(from = int2(-112, -373), to = int2(-115, -413), anim = "stonemason_walk", frames = 70, next = [int2(15, 0)])
        script.sequences.add(from = int2(-221, -296), to = int2(-221, -296), anim = "stonemason_work", frames = 70, next = [int2(7, 0)])
        script.sequences.add(from = int2(-199, -319), to = int2(-199, -319), anim = "stonemason_work", frames = 70, next = [int2(7, 1), int2(8, 0)])
        script.sequences.add(from = int2(-141, -355), to = int2(-141, -355), anim = "stonemason_work", frames = 70, next = [int2(8, 1), int2(9, 0)])
        script.sequences.add(from = int2(-112, -373), to = int2(-112, -373), anim = "stonemason_work", frames = 70, next = [int2(9, 1), int2(10, 0)])
        script.sequences.add(from = int2(-115, -413), to = int2(-115, -413), anim = "stonemason_work", frames = 70, next = [int2(10, 1)])
    }

    function stages_7_to_9_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stages_7_to_9_stonemason", entry = [int2(0, 0), int2(7, 0)]))
        script.sequences.add(from = int2(5, -65), to = int2(5, -65), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(5, -65), to = int2(-42, -101), anim = "stonemason_walk", frames = 35)
        script.sequences.add(from = int2(-42, -101), to = int2(-42, -101), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-42, -101), to = int2(-126, -141), anim = "stonemason_walk", frames = 60)
        script.sequences.add(from = int2(-126, -141), to = int2(-126, -141), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-126, -141), to = int2(5, -65), anim = "stonemason_walk", frames = 60)
        script.sequences.add(from = int2(5, -65), to = int2(65, -100), anim = "stonemason_walk", frames = 50, back = [int2(0, 0)])
        script.sequences.add(from = int2(65, -100), to = int2(65, -100), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(65, -100), to = int2(-7, -145), anim = "stonemason_walk", frames = 35)
        script.sequences.add(from = int2(-7, -145), to = int2(-7, -145), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-7, -145), to = int2(-74, -194), anim = "stonemason_walk", frames = 60)
        script.sequences.add(from = int2(-74, -194), to = int2(-74, -194), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-74, -194), to = int2(65, -100), anim = "stonemason_walk", frames = 60, next = [int2(13, 0)])
    }

    function stage_10_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_10_stonemason"))
        script.sequences.add(from = int2(-363, -200), to = int2(-363, -200), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-363, -200), to = int2(-342, -230), anim = "stonemason_walk", frames = 25)
        script.sequences.add(from = int2(-342, -230), to = int2(-342, -230), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-342, -230), to = int2(-388, -253), anim = "stonemason_walk", frames = 30)
        script.sequences.add(from = int2(-388, -253), to = int2(-390, -306), anim = "stonemason_walk", frames = 50, back = [int2(10, 0)])
        script.sequences.add(from = int2(-390, -306), to = int2(-390, -306), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-390, -306), to = int2(-415, -333), anim = "stonemason_walk", frames = 25, back = [int2(4, 1), int2(15, 0), int2(4, 1)])
        script.sequences.add(from = int2(-415, -333), to = int2(-415, -333), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-415, -333), to = int2(-420, -359), anim = "stonemason_walk", frames = 25, back = [int2(6, 1)])
        script.sequences.add(from = int2(-420, -359), to = int2(-420, -359), anim = "stonemason_work", frames = 35, next = [int2(8, 1)])
        script.sequences.add(from = int2(-388, -253), to = int2(-411, -239), anim = "stonemason_walk", frames = 25)
        script.sequences.add(from = int2(-411, -239), to = int2(-411, -239), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-411, -239), to = int2(-497, -271), anim = "stonemason_walk", frames = 50)
        script.sequences.add(from = int2(-497, -271), to = int2(-497, -271), anim = "stonemason_work", frames = 35)
        script.sequences.add(from = int2(-497, -271), to = int2(-363, -200), anim = "stonemason_walk", frames = 70, next = [int2(0, 0)])
        script.sequences.add(from = int2(-390, -306), to = int2(-388, -253), anim = "stonemason_slide_down", frames = 8)
        script.sequences.add(from = int2(-388, -253), to = int2(-388, -253), anim = "stonemason_slide_down_end", frames = 50)
    }

    function stage_11_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_11_stonemason", unmirrored = true))
        script.sequences.add(from = int2(-260, -179), to = int2(-260, -179), anim = "stonemason_work", frames = 40)
        script.sequences.add(from = int2(-260, -179), to = int2(-201, -151), anim = "stonemason_walk", frames = 50)
        script.sequences.add(from = int2(-201, -151), to = int2(-201, -151), anim = "stonemason_work", frames = 40)
        script.sequences.add(from = int2(-201, -151), to = int2(-133, -189), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-133, -189), to = int2(-127, -242), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-127, -242), to = int2(-127, -242), anim = "stonemason_work", frames = 40)
        script.sequences.add(from = int2(-127, -242), to = int2(-155, -291), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-155, -291), to = int2(-155, -291), anim = "stonemason_work", frames = 40)
        script.sequences.add(from = int2(-155, -291), to = int2(-180, -282), anim = "stonemason_walk", frames = 20, next = [int2(9, 0), int2(19, 0), int2(9, 0), int2(9, 0)])
        script.sequences.add(from = int2(-180, -282), to = int2(-180, -282), anim = "stonemason_work", frames = 40, next = [int2(10, 0), int2(19, 0), int2(10, 0)])
        script.sequences.add(from = int2(-180, -282), to = int2(-155, -291), anim = "stonemason_walk", frames = 20)
        script.sequences.add(from = int2(-155, -291), to = int2(-138, -383), anim = "stonemason_walk", frames = 60, next = [int2(12, 0), int2(17, 0), int2(12, 0)])
        script.sequences.add(from = int2(-138, -383), to = int2(-138, -383), anim = "stonemason_work", frames = 40, next = [int2(13, 0), int2(17, 0), int2(13, 0)])
        script.sequences.add(from = int2(-138, -383), to = int2(-88, -326), anim = "stonemason_walk", frames = 30, next = [int2(14, 0), int2(15, 0), int2(14, 0), int2(14, 0)])
        script.sequences.add(from = int2(-88, -326), to = int2(-88, -326), anim = "stonemason_work", frames = 40)
        script.sequences.add(from = int2(-88, -326), to = int2(-84, -202), anim = "stonemason_slide_down", frames = 8)
        script.sequences.add(from = int2(-84, -202), to = int2(-84, -202), anim = "stonemason_slide_down_end", frames = 60, next = [int2(0, 0)])
        script.sequences.add(from = int2(-138, -383), to = int2(-133, -189), anim = "stonemason_slide_down", frames = 8)
        script.sequences.add(from = int2(-133, -189), to = int2(-133, -189), anim = "stonemason_slide_down_end", frames = 60, next = [int2(0, 0)])
        script.sequences.add(from = int2(-180, -282), to = int2(-201, -151), anim = "stonemason_slide_down", frames = 8)
        script.sequences.add(from = int2(-201, -151), to = int2(-201, -151), anim = "stonemason_slide_down_end", frames = 60)
    }

    function stage_12_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_12_stonemason", entry = [int2(4, 0)]))
        script.sequences.add(from = int2(5, -65), to = int2(5, -65), anim = "stonemason_work", frames = 50, next = [int2(5, 0)])
        script.sequences.add(from = int2(-42, -101), to = int2(5, -65), anim = "stonemason_walk", frames = 30, next = [int2(0, 0)])
        script.sequences.add(from = int2(-42, -101), to = int2(-42, -101), anim = "stonemason_work", frames = 50, next = [int2(1, 0)])
        script.sequences.add(from = int2(-126, -141), to = int2(-42, -101), anim = "stonemason_walk", frames = 40, next = [int2(2, 0)])
        script.sequences.add(from = int2(-126, -141), to = int2(-126, -141), anim = "stonemason_work", frames = 50, next = [int2(3, 0)])
        script.sequences.add(from = int2(5, -65), to = int2(65, -100), anim = "stonemason_walk", frames = 30)
        script.sequences.add(from = int2(65, -100), to = int2(65, -100), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(65, -100), to = int2(-33, -160), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-33, -160), to = int2(-33, -160), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-33, -160), to = int2(-74, -194), anim = "stonemason_walk", frames = 35)
        script.sequences.add(from = int2(-74, -194), to = int2(-74, -194), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-74, -194), to = int2(-126, -141), anim = "stonemason_walk", frames = 35, next = [int2(4, 0)])
    }

    function stage_13_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_13_stonemason"))
        script.sequences.add(from = int2(-501, -260), to = int2(-501, -260), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-501, -260), to = int2(-463, -241), anim = "stonemason_walk", frames = 30)
        script.sequences.add(from = int2(-463, -241), to = int2(-463, -241), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-463, -241), to = int2(-416, -221), anim = "stonemason_walk", frames = 30)
        script.sequences.add(from = int2(-416, -221), to = int2(-416, -221), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-416, -221), to = int2(-373, -265), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(-373, -265), to = int2(-373, -265), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-373, -265), to = int2(-460, -303), anim = "stonemason_walk", frames = 50)
        script.sequences.add(from = int2(-460, -303), to = int2(-436, -325), anim = "stonemason_walk", frames = 20)
    }

    function stage_14_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_14_carpenter"))
        script.sequences.add(from = int2(-194, -104), to = int2(-191, -270), anim = "carpenter_walk", frames = 80)
        script.sequences.add(from = int2(-191, -270), to = int2(-161, -266), anim = "carpenter_walk", frames = 10)
        script.sequences.add(from = int2(-161, -266), to = int2(-161, -266), anim = "carpenter_work_2", frames = 40)
        script.sequences.add(from = int2(-161, -266), to = int2(-161, -266), anim = "carpenter_work", frames = 40)
        script.sequences.add(from = int2(-161, -266), to = int2(-178, -274), anim = "carpenter_walk", frames = 10)
        script.sequences.add(from = int2(-178, -274), to = int2(-178, -274), anim = "carpenter_work", frames = 40)
        script.sequences.add(from = int2(-178, -274), to = int2(-178, -274), anim = "carpenter_work_2", frames = 40)
        script.sequences.add(from = int2(-178, -274), to = int2(-191, -270), anim = "carpenter_walk", frames = 15)
        script.sequences.add(from = int2(-84, -174), to = int2(-84, -174), anim = "carpenter_work_2", frames = 40)
        script.sequences.add(from = int2(-84, -174), to = int2(-84, -174), anim = "carpenter_work", frames = 40)
        script.sequences.add(from = int2(-84, -174), to = int2(-48, -219), anim = "carpenter_walk", frames = 40)
        script.sequences.add(from = int2(-48, -219), to = int2(-57, -271), anim = "carpenter_walk", frames = 50)
        script.sequences.add(from = int2(-57, -271), to = int2(-71, -266), anim = "carpenter_walk", frames = 15, next = [int2(14, 0)])
        script.sequences.add(from = int2(-71, -266), to = int2(-71, -266), anim = "carpenter_work", frames = 40, stop = true)
        script.sequences.add(from = int2(-71, -266), to = int2(-71, -266), anim = "carpenter_work_2", frames = 40)
    }

    function stage_15_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sphinx().anim_scripts.add("stage_15_stonemason"))
        script.sequences.add(from = int2(-157, -91), to = int2(-157, -91), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-157, -91), to = int2(-88, -59), anim = "stonemason_walk", frames = 50)
        script.sequences.add(from = int2(-88, -59), to = int2(-88, -59), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(-88, -59), to = int2(-7, -76), anim = "stonemason_walk", frames = 50)
        script.sequences.add(from = int2(-7, -76), to = int2(24, -110), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(24, -110), to = int2(24, -110), anim = "stonemason_work", frames = 50)
        script.sequences.add(from = int2(24, -110), to = int2(16, -141), anim = "stonemason_walk", frames = 40)
        script.sequences.add(from = int2(16, -141), to = int2(3, -150), anim = "stonemason_walk", frames = 10)
        script.sequences.add(from = int2(3, -150), to = int2(3, -150), anim = "stonemason_work", frames = 80)
        script.sequences.add(from = int2(3, -150), to = int2(48, -172), anim = "stonemason_walk", frames = 30)
    }
}
