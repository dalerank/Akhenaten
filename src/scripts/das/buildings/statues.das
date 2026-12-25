module statues

require statue

[building(type=small_statue)]
struct SmallStatue : Statue {
    function config(var p : building_static_params) {
        self.statue_config(p)
        p.statue_variant(Pack.general, 61, 0)
        p.statue_variant(Pack.general, 61, 4)
        p.statue_variant(Pack.expansion, 37, 0)
        p.statue_variant(Pack.expansion, 37, 4)
        p.statue_variant(Pack.temple_ra, 1, 27)
        with (p) {
            building_size = 1
            cost.set(3, 10, 12, 14, 18)
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(3)
        }
    }
}

[building(type=medium_statue)]
struct MediumStatue : Statue {
    function config(var p : building_static_params) {
        self.statue_config(p)
        p.statue_variant(Pack.general, 8, 0)
        p.statue_variant(Pack.general, 8, 4)
        p.statue_variant(Pack.expansion, 36, 0)
        p.statue_variant(Pack.expansion, 36, 4)
        with (p) {
            building_size = 2
            cost.set(12, 48, 60, 72, 90)
            desirability.value.set(10)
            desirability.step.set(1)
            desirability.step_size.set(-2)
            desirability.radius.set(4)
        }
    }
}

[building(type=large_statue)]
struct LargeStatue : Statue {
    function config(var p : building_static_params) {
        self.statue_config(p)
        p.statue_variant(Pack.general, 7, 0)
        p.statue_variant(Pack.general, 7, 4)
        p.statue_variant(Pack.expansion, 35, 0)
        p.statue_variant(Pack.expansion, 35, 4)
        with (p) {
            building_size = 3
            cost.set(30, 45, 60, 90, 150)
            desirability.value.set(14)
            desirability.step.set(2)
            desirability.step_size.set(-2)
            desirability.radius.set(5)
        }
    }
}
