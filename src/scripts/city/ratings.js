log_info("akhenaten: city_ratings.js loaded")

city.rating = {
    __property_getter: __city_get_rating_property
    @culture {}
    @prosperity {}
    @prosperity_max {}
    @monument {}
    @culture_explanation {}
    @kingdom { get: __city_rating_kingdom }
}
