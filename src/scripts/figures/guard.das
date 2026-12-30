module guard

require service_walker public

struct GuardWalker : ServiceWalker {
    function guard_phrase(prefix : string) : string {
        var keys : array<string>
        if (city().invading_enemies > 0) {
            keys.push("{prefix}_enemy_is_fierce")
            keys.push("{prefix}_ready_approaching_enemy")
            return keys.pick("")
        }
        let sentiment = city().sentiment
        keys.push("{prefix}_no_enemies_sighted")
        keys.push("{prefix}_no_trouble_defeating_army")
        keys.add_if(city().health < 30, "{prefix}_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "{prefix}_no_food_in_city")
        keys.add_if(need_workers(), "{prefix}_need_workers")
        keys.add_if(gods_are_angry(), "{prefix}_gods_are_angry")
        keys.add_if(low_reputation(), "{prefix}_city_is_bad")
        keys.add_if(high_unemployment(), "{prefix}_much_unemployment")
        keys.add_if(low_entertainment(), "{prefix}_low_entertainment")
        if (sentiment > 90) {
            keys.push("{prefix}_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("{prefix}_city_is_good")
        }
        return keys.pick("")
    }
}
