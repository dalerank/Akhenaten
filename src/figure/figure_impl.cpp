#include "figure/figure_impl.h"
#include "city/coverage.h"
#include "city/city_religion.h"
#include "city/city_labor.h"
#include "grid/figure.h"

#include "figure/figure.h"
#include "figuretype/figure_cartpusher.h"
#include "game/game_config.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "city/map.h"
#include "city/city_population.h"
#include "city/city_recorded_paths.h"
#include "city/city_resource.h"
#include "figure/figure_names.h"
#include "figure/cart_images.h"
#include "core/animkeys.h"
#include "game/localization.h"
#include "graphics/elements/ui.h"
#include "grid/grid.h"
#include "grid/orientation.h"
#include "grid/building.h"
#include "grid/terrain.h"
#include "grid/bridge.h"
#include "building/building.h"
#include "core/object_property.h"
#include "core/profiler.h"
#include "das/das_vm.h"
#include "scenario/invasion_auto_resolve.h"
#include "core/script_struct.h"

const vec2i shadow_offset{0, 10};

void figure_impl::setup_phrase() {
    if (figure_phrase_is_og(base.type)) {
        figure_phrase_determine(base);
        figure_phrase_apply(base);
        return;
    }
    base.phrase_key = "waiting_for_phrase";
    base.phrase_sound = {};
    das_vm().figure_call(DAS_FIGURE_SETUP_PHRASE, base);
}

void figure_impl::acquire(e_figure_type e, figure &f) {
    static_assert(sizeof(figure_impl) <= sizeof(figure::ptr_buffer_t));

    using namespace figures;
    for (auto static_ctor = FigureCtorIterator::tail; static_ctor; static_ctor = static_ctor->next) {
        auto impl = static_ctor->func(e, f);
        if (impl) {
            return;
        }
    }

    assert(false && "Cant find building type in config");
    f.acquire_impl<figure_impl>();
}

void figure_impl::on_create() {
    assert(base.tile.x() < GRID_LENGTH && base.tile.y() < GRID_LENGTH);
    if (current_params().record_path) {
        recorded_paths().figure_acquire(base);
    }
}

void figure_impl::before_poof() {
    recorded_paths().figure_release(base);
}

void figure_impl::on_post_load() {
    on_change_terrain(0, base.terrain_type);

    if (base.name.len() < 4) {
        base.name = figure_name_get(base.type, base.id);
    }
}

void figure_impl::set_cart_offset(int direction) const {
    const auto& offsets = current_params().docker_cart ? cart_offsets.docker_cart : cart_offsets.cartpusher_cart;
    base.cart_offset = offsets.at(direction);
}

void figure_impl::set_sled_offset(int direction) {
    base.cart_offset = cart_offsets.cartpusher_sled.at(direction);
}

int figure_impl::cart_load_offset() const {
    const int amount = base.resource_amount_full;
    if (amount <= 200 || current_params().docker_cart) {
        return 0;
    }
    return amount > 400 ? 16 : 8;
}

void figure_impl::cart_image_update() {
    if (!base.use_cart) {
        return;
    }

    OZZY_PROFILER_FUNCTION();
    const bool sled = resource_is_big_cart(base.resource_id);
    const bool loaded = base.resource_amount_full > 0;
    const e_resource shown = loaded ? base.resource_id : RESOURCE_NONE;

    base.cart_image_id = sled ? resource2sled(shown).tid() : resource2cart(shown).tid();
    if (!base.cart_image_id) {
        return;
    }

    const int facing = base.direction < 8 ? base.direction : base.previous_tile_direction;
    const int dir = base.figure_image_normalize_direction(facing);
    base.cart_image_id += dir;
    if (sled) {
        set_sled_offset(dir);
        return;
    }

    if (loaded) {
        base.cart_image_id += cart_load_offset();
    }
    set_cart_offset(dir);
}

void figure_impl::on_attacked(figure *attacker) {
    if (base.state != FIGURE_STATE_ALIVE) {
        return;
    }

    if (action_state(FIGURE_ACTION_149_CORPSE)) {
        return;
    }

    kill();
}

void figure_impl::on_change_terrain(int old, int current) {
    const bool is_water
      = (!!(current & TERRAIN_WATER) || (!!(current & TERRAIN_DEEPWATER) && !(current & TERRAIN_SHORE)))
        && !(current & (TERRAIN_BUILDING | TERRAIN_ROAD));

    const bool is_swim_animaion = base.animctx.key == animkeys().swim;
    const bool is_walk_animaion = base.animctx.key == animkeys().walk;
    const bool is_moving_animation = is_swim_animaion || is_walk_animaion;

    if (!is_moving_animation) {
        return;
    }

    if (is_water && is_walk_animaion) {
        image_set_animation(animkeys().swim);
    } else if (!is_water && is_swim_animaion) {
        image_set_animation(animkeys().walk);
    }
}

e_minimap_figure_color figure_impl::minimap_color() const {
    return figure_static_params::get(base.type).minimap_color;
}

void figure_impl::figure_dying_action() {
    base.figure_combat_handle_corpse();
}

void figure_impl::figure_roaming_action() {
    switch (action_state()) {
    case FIGURE_ACTION_149_CORPSE:
        break;

    case ACTION_125_ROAMER_ROAMING:
        base.do_roam();
        break;

    case ACTION_126_ROAMER_RETURNING:
        if (base.do_returnhome()) {
            building *h = home();
            if (h && h->params().flags.keeps_visitor_paths) {
                building *main = h->main();
                if (main) {
                    recorded_paths().handoff_to_building(base, main->id);
                }
            }
        }
        break;
    }
}

figure_sound_t figure_impl::get_sound_reaction(xstring key) const {
    return params().sounds[key];
}

sound_key figure_impl::default_phrase_key() const {
    e_god_mood god_mood = city_gods().least_mood();

    if (city_resource().food_supply_months <= 0) {
        return "def_no_food_in_city";
    }

    const int unemployment_pct = city_labor().unemployment_percentage;
    if (unemployment_pct >= 17) {
        return "def_too_much_unemployments";
    }

    if (city_labor().workers_needed >= 10) {
        return "def_need_more_workers";
    }

    if (city_avg_coverage().average_entertainment == 0) {
        return "def_low_entertainment";
    }

    if (god_mood == GOD_MOOD_VERY_ANGRY) {
        return "def_gods_very_angry";
    }

    if (city_avg_coverage().average_entertainment <= 10) {
        return "def_little_entertainment";
    }

    if (god_mood == GOD_MOOD_ANGRY) {
        return "def_gods_angry";
    }

    if (city_avg_coverage().average_entertainment <= 20) {
        return "def_need_entertainment";
    }

    if (city_resource().food_supply_months >= 4 && unemployment_pct <= 5 && city_avg_coverage().average_health > 0
        && city_avg_coverage().average_education > 0) {
        if (city_population().current < 500) {
            return "def_city_not_bad";
        }

        return "def_city_may_be_better";
    }

    if (unemployment_pct >= 10) {
        return "def_city_need_some_workers";
    }

    return "def_city_is_good";
}

bool figure_impl::can_move_by_water() const {
    if (current_params().can_move_by_water) {
        return can_cross_ferry() ? can_move_by_ferry_water() : map_terrain_is(tile(), TERRAIN_DEEPWATER);
    }
    return (base.allow_move_type == EMOVE_WATER || base.allow_move_type == EMOVE_DEEPWATER || base.allow_move_type == EMOVE_AMPHIBIAN);
}

bool figure_impl::can_cross_ferry() const {
    return current_params().can_cross_ferry;
}

bool figure_impl::boards_ferry() const {
    return current_params().boards_ferry;
}

short figure_impl::ferry_wait_action() const {
    const int action = current_params().ferry_wait_action;
    return (short)(action ? action : ACTION_7_CARTPUSHER_WAIT_FOR_FERRY);
}

short figure_impl::ferry_ride_action() const {
    const int action = current_params().ferry_ride_action;
    return (short)(action ? action : ACTION_6_CARTPUSHER_ON_FERRY);
}

short figure_impl::ferry_reroute_action() const {
    return (short)current_params().ferry_reroute_action;
}

bool figure_impl::sets_own_height() const {
    const int action = current_params().own_height_action;
    return action != 0 && action_state() == action;
}

bool figure_impl::can_move_by_ferry_water() const {
    // Boarding walkers wait for the boat; they must not swim the ferry lane.
    if (!can_cross_ferry() || boards_ferry()) {
        return false;
    }

    const int off = tile().grid_offset();
    return map_terrain_is(off, TERRAIN_FERRY_ROUTE)
        || map_terrain_is_near_ferry_route(off, 1)
        || base.routing_path_id > 0;
}

void figure_impl::drop_route_if_heading_into_non_ferry_water() {
    if (!can_cross_ferry() || direction() > DIR_FIGURE_NONE) {
        return;
    }

    const int next = tile().grid_offset() + map_grid_direction_delta(direction());
    if (!map_terrain_is(next, TERRAIN_WATER) || map_is_bridge(next)) {
        return;
    }

    // Boarding walkers never walk the ferry lane; drop so movement can board at the landing.
    if (boards_ferry()) {
        if (map_terrain_is(next, TERRAIN_FERRY_ROUTE) || map_terrain_is_near_ferry_route(next, 1)) {
            const int bid = map_building_at(next);
            if (!(bid && building_get(bid)->type == BUILDING_FERRY)) {
                route_remove();
            }
        }
        return;
    }

    if (map_terrain_is(next, TERRAIN_FERRY_ROUTE) || map_terrain_is_near_ferry_route(next, 1)) {
        return;
    }

    route_remove();
}

void figure_impl::start_animation() {
    image_set_animation(animkeys().walk);
}

void figure_impl::main_image_update() {
    OZZY_PROFILER_FUNCTION();
    if (params().image_directions) {
        directed_image_update();
    } else if (base.state == FIGURE_STATE_DYING) {
        base.main_image_id = base.animctx.start_frame() + base.animctx.current_frame();
    } else {
        base.main_image_id = base.animctx.start_frame() + base.figure_image_direction() + 8 * base.animctx.current_frame();
    }
}

void figure_impl::directed_image_update() {
    const auto& p = params();
    const int directions = p.image_directions;
    const int frame = (base.direction - directions / 8 * map_view_orientation() + directions) % directions;
    base.main_image_id = anim(base.animctx.key).first_img() + p.image_offset + frame;

    if (!p.image_shadow) {
        return;
    }

    const bool tower = base.animctx.key == animkeys().tower;
    const int shadow = anim(tower ? animkeys().tower_shadow : animkeys().shadow).first_img();
    if (shadow) {
        base.cart_image_id = shadow + frame;
    }
}

void figure_impl::kill() {
    base.kill();
}

int figure_impl::max_hit_points() const {
    return base.max_damage();
}

void figure_impl::acquire_attack() {
}

void figure_impl::advance_action(int action, tile2i t) {
    advance_action(action);
    base.destination_tile = t;
}

void figure_impl::draw_main_sprite(painter &ctx, vec2i pixel, int highlight) {
    const vec2i pos = map_figure_draw_state(base.id).main_pos;
    const image_t* image = image_get(base.main_image_id);
    if (params().image_shadow && base.cart_image_id && image) {
        base.draw_part(ctx, base.cart_image_id, pos - image->animation.sprite_offset + shadow_offset);
    }
    base.draw_main_sprite(ctx, pos, highlight);
}

void figure_impl::poof() {
    base.poof();
}

void figure_impl::set_destination(building *b, tile2i t) {
    base.set_destination(b);
    base.destination_tile = t;
}

metainfo figure_impl::get_info() const {
    return params().meta;
}

void figure_impl::update_animation() {
    xstring animkey;
    if (!base.animctx.key) {
        animkey = animkeys().walk;
    }

    if (action_state() == FIGURE_ACTION_149_CORPSE) {
        animkey = animkeys().death;
    }

    if (!!animkey) {
        image_set_animation(animkey);
    }
}

static const fproperty fproperties[] = {
  {tags().text, xstring("*"),
    [](figure& b, const xstring& name) {
        int id = atoi(name.c_str());
        const auto& m = figure_static_params::get(b.type).meta;
        return bvariant(ui::str(m.text_id, id));
    }},

  {tags().figure, tags().name,
    [](figure& f, const xstring&) { return bvariant(figure_name_generator().shown_name(f)); }},
  {tags().figure, tags().class_name,
    [](figure& f, const xstring&) {
        bstring64 clname("#", f.dcast()->info_type_name());
        return bvariant(localization().text_from_key(clname));
    }},
  {tags().figure, tags().city_name,
    [](figure& f, const xstring&) { return bvariant(f.dcast()->empire_city().name()); }},
  {tags().figure, tags().action_tip,
    [](figure& f, const xstring&) { return bvariant(localization().text_from_key(f.action_tip().c_str())); }},
  {tags().figure, tags().home, [](figure& f, const xstring&) { return bvariant(ui::str(41, f.home()->type)); }},
  {tags().figure, tags().cls, [](figure& f, const xstring&) { return bvariant(f.params().name); }},
};

bvariant figure_impl::get_property(const xstring &domain, const xstring &name) const {
    static const xstring wildname("*");
    for (const auto &prop : fproperties) {
        if (prop.domain != domain) {
            continue;
        }

        if (prop.name == name || prop.name == wildname) {
            return prop.handler(base, name);
        }
    }

    return bvariant();
}

figure_impl *figures::create(e_figure_type e, figure &f) {
    for (FigureCtorIterator *s = FigureCtorIterator::tail; s; s = s->next) {
        auto impl = s->func(e, f);
        if (impl) {
            return impl;
        }
    }

    assert(false);
    return f.acquire_impl<figure_impl>();
}

building *figure_impl::home() {
    return base.home();
}

e_figure_type figure_impl::type() const {
    return base.type;
}

int figure_impl::id() {
    return base.id;
}

short figure_impl::action_state() const {
    return base.action_state;
}

uint8_t figure_impl::direction() const {
    return base.direction;
}

const building *figure_impl::home() const {
    return base.home();
}

const animation_t &figure_impl::anim(const xstring &anim_key) const {
    return anim()[anim_key];
}

animation_context &figure_impl::animation() {
    return base.animctx;
}

const animation_context &figure_impl::animation() const {
    return base.animctx;
}

void figure_impl::advance_action(int action) {
    int saved_action = action;
    base.advance_action(action);
    on_action_changed(saved_action);
}

bool figure_impl::do_returnhome(e_terrain_usage terrainchoice, short next_action) {
    return base.do_returnhome(terrainchoice, next_action);
}

bool figure_impl::do_gotobuilding(building *dest, bool stop_at_road, e_terrain_usage terrainchoice, short NEXT_ACTION, short FAIL_ACTION) {
    return base.do_gotobuilding(dest, stop_at_road, terrainchoice, NEXT_ACTION, FAIL_ACTION);
}

bool figure_impl::do_enterbuilding(bool invisible, building *b, short next_action, short fail_action) {
    return base.do_enterbuilding(invisible, b, next_action, fail_action);
}

bool figure_impl::do_exitbuilding(bool invisible, short next_action, short fail_action) {
    return base.do_exitbuilding(invisible, next_action, fail_action);
}

bool figure_impl::do_roam(int terrainchoice, short next_action) {
    return base.do_roam(terrainchoice, next_action);
}

bool figure_impl::do_goto(tile2i dest, int terrainchoice, short next_action, short fail_action) {
    return base.do_goto(dest, terrainchoice, next_action, fail_action);
}

bool figure_impl::is_follower_runaway() const {
    return action_state() == FIGURE_ACTION_132_FOLLOWER_RUNAWAY;
}

void figure_impl::start_follower_runaway() {
    if (is_follower_runaway()) {
        return;
    }

    if (!game_features::gameplay_change_follower_runaway.to_bool()) {
        // OG (FIG_VAN_FOLLOWER / delivery boy): die with the leader, no flee-to-exit.
        poof();
        return;
    }

    begin_runaway();
}

void figure_impl::begin_runaway() {
    base.leading_figure_id = 0;
    route_remove();
    base.destination_tile = city_map().exit_point;
    if (!base.destination_tile.valid()) {
        base.destination_tile = city_map().closest_exit_tile_within_radius();
    }
    base.routing_try_reroute_counter = 0;
    advance_action(FIGURE_ACTION_132_FOLLOWER_RUNAWAY);
}

void figure_impl::do_follower_runaway_tick() {
    if (do_goto(base.destination_tile, TERRAIN_USAGE_ANY)) {
        poof();
        return;
    }

    if (direction() == DIR_FIGURE_CAN_NOT_REACH) {
        base.routing_try_reroute_counter++;
        if (base.routing_try_reroute_counter > 20) {
            poof();
            return;
        }
        route_remove();
        base.destination_tile = city_map().closest_exit_tile_within_radius();
        if (!base.destination_tile.valid()) {
            base.destination_tile = city_map().exit_point;
        }
        base.direction = DIR_0_TOP_RIGHT;
        advance_action(FIGURE_ACTION_132_FOLLOWER_RUNAWAY);
    }
}

tile2i figure_impl::tile() const {
    return base.tile;
}

int figure_impl::tilex() const {
    return base.tile.x();
}

int figure_impl::tiley() const {
    return base.tile.y();
}

building *figure_impl::destination() const {
    return base.destination();
}

void figure_impl::route_remove() {
    base.route_remove();
}

void figure_impl::image_set_animation(const animation_t &anim) {
    base.image_set_animation(anim);
}

void figure_impl::image_set_animation(const xstring &anim_key) {
    image_set_animation(anim(anim_key));
}

void figure_impl::follow_ticks(int num_ticks) {
    base.follow_ticks(num_ticks);
}

bool figure_impl::has_destination(int _id) {
    return base.has_destination(_id);
}

void figure_impl::set_destination(building_id _id) {
    base.set_destination(_id);
}

void figure_impl::set_destination(building *b) {
    base.set_destination(b);
}

void figure_impl::set_home(int _id) {
    base.set_home(_id);
}

void figure_impl::set_home(building *b) {
    base.set_home(b);
}

void figure_impl::set_direction_to(building *b) {
    base.set_direction_to(b);
}

bool figure_impl::is_alive() const {
    return base.is_alive();
}

e_permission figure_impl::get_permission() const {
    return current_params().permission;
}

bool figure_impl::is_destination(const building *b) const {
    return base.destination_building_id > 0 && base.destination_building_id == (b ? b->id : 0);
}

void figure_impl::apply_damage(int hit_dmg, figure_id attaker_id) {
    if (invasion_auto_resolve_figure_immune(&base)) {
        return;
    }
    if (attaker_id > 0) {
        figure *attacker = figure_get(attaker_id);
        if (attacker && invasion_auto_resolve_figure_immune(attacker)) {
            return;
        }
    }
    base.damage += hit_dmg;
}

const figure_impl::static_params &figure_impl::current_params() const {
    return (const static_params &)figure_static_params::get(type());
}

figure_impl::static_params &figure_impl::current_params() {
    return (static_params &)figure_static_params::get(type());
}

const figure_impl::static_params &figure_impl::params() const {
    return (const static_params &)figure_static_params::get(type());
}
