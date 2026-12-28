module venue_search

require math

struct VenueSearch {
    network : int
    building_id : int
    distance : int = 10000

    function reaches(venue : Building) : bool {
        return int(venue.distance_from_entry) != 0 && int(venue.road_network_id) == network && venue.is_main
    }

    function consider(venue : Building; venue_distance : int) {
        let id = int(venue.id)
        if (venue_distance < distance || (venue_distance == distance && id < building_id)) {
            distance = venue_distance
            building_id = id
        }
    }
}

function walk_length(from : Tile; venue : Building) : int {
    return int(sqrt(float(from.distance_sq(venue.tile))))
}

function show_days_left(venue : Building; performer : FigureType) : int {
    let show = venue.entertainment()
    if (performer == FigureType.juggler) {
        return int(show.juggler_visited)
    }
    return int(performer == FigureType.musician ? show.musician_visited : show.dancer_visited)
}

function find_venue(from : Tile; performer : FigureType; types : BuildingType[]) : int {
    var search = VenueSearch(network = from.road_network)
    for (venue_type in types) {
        if (venue_type == BuildingType.none) {
            continue
        }
        each_building(venue_type, $(var venue : Building) {
            if (search.reaches(venue) && venue.num_workers > 0) {
                search.consider(venue, show_days_left(venue, performer) + walk_length(from, venue))
            }
        })
    }
    return search.building_id
}

function find_closest_venue(from : Tile; types : BuildingType[]) : int {
    var search = VenueSearch(network = from.road_network)
    for (venue_type in types) {
        if (venue_type == BuildingType.none) {
            continue
        }
        each_building(venue_type, $(var venue : Building) {
            if (search.reaches(venue)) {
                search.consider(venue, from.distance_to(venue.tile))
            }
        })
    }
    return search.building_id
}
