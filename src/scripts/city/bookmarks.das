module bookmarks

require engine_natives
require saved_state

let MAX_BOOKMARKS = 4

struct Bookmark {
    grid_offset : int = -1
    reserved : int = -1
}

struct Bookmarks {
    places : Bookmark[MAX_BOOKMARKS] = fixed_array(Bookmark(), Bookmark(), Bookmark(), Bookmark())
}

[on_load]
function load_bookmarks() {
    add_saved_state("bookmarks", type<Bookmarks>)
}

function bookmarks() : Bookmarks? {
    return saved_state("bookmarks", type<Bookmarks>)
}

function set_bookmark(index : int; tile : int2) {
    if (index >= 0 && index < MAX_BOOKMARKS) {
        let place = Tile(tile.x, tile.y)
        bookmarks().places[index].grid_offset = place.valid ? place.grid_offset : -1
    }
}

function bookmarked_tile(index : int) : int2 {
    return map_tile_at_grid_offset(index >= 0 && index < MAX_BOOKMARKS ? bookmarks().places[index].grid_offset : -1)
}
