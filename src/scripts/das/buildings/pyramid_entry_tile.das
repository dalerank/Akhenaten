module pyramid_entry_tile

require building_base
require building_config

[building(type=pyramid_entry_tile)]
struct PyramidEntryTile : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            fire_proof = true
            damage_proof = true

            flags { no_road_access = true; non_deletable = true }

            animations {
                Anim preview { pack = Pack.general; id = 228 }
                Anim base { pack = Pack.general; id = 228 }
            }
        }
    }
}
