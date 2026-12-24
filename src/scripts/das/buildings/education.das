module education

require service public

struct PapyrusSchool : ServiceBuilding {
    function walker_cost(costs, ptah_oracle_pct : int[5]) : int {
        let cost = by_difficulty(costs)
        if (temple_complex_has_oracle(BuildingType.temple_complex_ptah)) {
            return cost * by_difficulty(ptah_oracle_pct) / 100
        }
        return cost
    }

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.papyrus)) {
            b.store_resource(Resource.papyrus, amount)
        }
    }
}
