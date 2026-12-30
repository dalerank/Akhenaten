module statues

require statue

let small_looks = fixed_array(
    StatueLook(pack = Pack.general, id = 61),
    StatueLook(pack = Pack.general, id = 61, offset = 4),
    StatueLook(pack = Pack.expansion, id = 37),
    StatueLook(pack = Pack.expansion, id = 37, offset = 4),
    StatueLook(pack = Pack.temple_ra, id = 1, offset = 27)
)

let medium_looks = fixed_array(
    StatueLook(pack = Pack.general, id = 8),
    StatueLook(pack = Pack.general, id = 8, offset = 4),
    StatueLook(pack = Pack.expansion, id = 36),
    StatueLook(pack = Pack.expansion, id = 36, offset = 4)
)

let large_looks = fixed_array(
    StatueLook(pack = Pack.general, id = 7),
    StatueLook(pack = Pack.general, id = 7, offset = 4),
    StatueLook(pack = Pack.expansion, id = 35),
    StatueLook(pack = Pack.expansion, id = 35, offset = 4)
)

[building(type=small_statue)]
struct SmallStatue : Statue {
    function looks_count() : int {
        return length(small_looks)
    }

    function look(index : int) : StatueLook {
        return small_looks[index]
    }

    function config(var p : building_static_params) {
        self.statue_config(p)
        p {
            building_size = 1
            cost = (3, 10, 12, 14, 18)

            desirability { value = 3; step = 1; step_size = -1; radius = 3 }
        }
    }
}

[building(type=medium_statue)]
struct MediumStatue : Statue {
    function looks_count() : int {
        return length(medium_looks)
    }

    function look(index : int) : StatueLook {
        return medium_looks[index]
    }

    function config(var p : building_static_params) {
        self.statue_config(p)
        p {
            building_size = 2
            cost = (12, 48, 60, 72, 90)

            desirability { value = 10; step = 1; step_size = -2; radius = 4 }
        }
    }
}

[building(type=large_statue)]
struct LargeStatue : Statue {
    function looks_count() : int {
        return length(large_looks)
    }

    function look(index : int) : StatueLook {
        return large_looks[index]
    }

    function config(var p : building_static_params) {
        self.statue_config(p)
        p {
            building_size = 3
            cost = (30, 45, 60, 90, 150)

            desirability { value = 14; step = 2; step_size = -2; radius = 5 }
        }
    }
}
