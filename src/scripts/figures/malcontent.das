module malcontent

require service_walker public

struct MalcontentWalker : ServiceWalker {
    function complaint(prefix : string) : string {
        if (mood_is(LowMoodReason.high_taxes)) {
            return "{prefix}_tax_too_high"
        } elif (mood_is(LowMoodReason.low_wages)) {
            return "{prefix}_wages_too_low"
        } elif (mood_is(LowMoodReason.no_jobs)) {
            return "{prefix}_no_jobs"
        } elif (mood_is(LowMoodReason.no_food)) {
            return "{prefix}_no_food_in_city"
        }
        return ""
    }

    function add_gossip(var keys : array<string>; prefix : string) {
        let sentiment = city().sentiment
        keys.add_if(no_army(), "{prefix}_city_have_no_army")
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
    }
}
