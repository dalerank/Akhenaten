module goods_overlays

require house_access

struct FoodOverlay : OverlayBase {
    function food_types() : int {
        return o.building.house_model().food_types.get()
    }

    function food_percentage() : int {
        var stocks = 0
        for (slot in range(4)) {
            stocks += o.building.house_food(slot)
        }
        return calc_percentage(stocks, o.house.population)
    }

    function building_tooltip() {
        let house = o.house
        if (house == null || house.population <= 0) {
            return
        }
        if (self.food_types() == 0) {
            o.tooltip = "#food_stocks_not_provided"
            return
        }
        let percentage = self.food_percentage()
        let level = percentage <= 0 ? "none" : percentage < 100 ? "low" : percentage <= 200 ? "medium" : "high"
        o.tooltip = "#food_stocks_{level}"
    }
}

[overlay(type=bazaar_access)]
struct BazaarAccessOverlay : FoodOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_bazaar_access"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.market_buyer, FigureType.market_trader))
        p.show_buildings(fixed_array(BuildingType.bazaar, BuildingType.roadblock, BuildingType.granary))
    }

    function column_height() : int {
        let house = o.house
        return house != null && house.population > 0 ? min(house.bazaar_access / 10, 8) : COLUMN_NONE
    }
}

[overlay(type=food_stocks)]
struct FoodStocksOverlay : FoodOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_food_stocks"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.market_trader, FigureType.market_buyer))
        p.show_buildings(fixed_array(BuildingType.bazaar, BuildingType.fishing_wharf, BuildingType.granary,
            BuildingType.food_mill, BuildingType.roadblock))
    }

    function show_figure() : bool {
        let f = o.figure
        if (!f.valid) {
            return false
        }
        if (f.figure_type == FigureType.cart_pusher || f.figure_type == FigureType.storageyard_cart) {
            return int(f.resource) >= int(Resource.grain) && int(f.resource) <= int(Resource.gamemeat)
        }
        return (f.figure_type == FigureType.market_buyer || f.figure_type == FigureType.market_trader
            || f.figure_type == FigureType.delivery_boy || f.figure_type == FigureType.fishing_boat)
    }

    function column_height() : int {
        if (o.house == null || self.food_types() == 0) {
            return COLUMN_NONE
        }
        let percentage = self.food_percentage()
        return percentage <= 0 ? 10 : percentage < 100 ? 5 : percentage <= 200 ? 1 : COLUMN_NONE
    }
}

struct GoodsOverlay : OverlayBase {
    function goods() : string {
        return ""
    }

    function stock() : int {
        return 0
    }

    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_{self.goods()}"
        p.columns(ColumnType.positive)
    }

    function building_tooltip() {
        let house = o.house
        if (house == null || o.building.is_vacant_lot || house.population <= 0) {
            return
        }
        let amount = self.stock()
        let level = amount <= 0 ? "none" : amount <= 30 ? "low" : amount <= 70 ? "medium" : "high"
        o.tooltip = "#{self.goods()}_stocks_{level}"
    }

    function column_height() : int {
        let house = o.house
        let amount = house != null && house.population > 0 ? self.stock() : 0
        return amount > 0 ? min(amount / 10, 10) : COLUMN_NONE
    }
}

struct FoodGoodsOverlay : GoodsOverlay {
    function food() : Resource {
        return Resource.none
    }

    function stock() : int {
        for (slot in range(4)) {
            if (allowed_food(slot) == self.food()) {
                return o.building.house_food(slot)
            }
        }
        return 0
    }
}

[overlay(type=grain)]
struct GrainOverlay : FoodGoodsOverlay {
    function goods() : string {
        return "grain"
    }

    function food() : Resource {
        return Resource.grain
    }
}

[overlay(type=chickpeas)]
struct ChickpeasOverlay : FoodGoodsOverlay {
    function goods() : string {
        return "chickpeas"
    }

    function food() : Resource {
        return Resource.chickpeas
    }
}

[overlay(type=pomegranates)]
struct PomegranatesOverlay : FoodGoodsOverlay {
    function goods() : string {
        return "pomegranates"
    }

    function food() : Resource {
        return Resource.pomegranates
    }
}

[overlay(type=figs)]
struct FigsOverlay : FoodGoodsOverlay {
    function goods() : string {
        return "figs"
    }

    function food() : Resource {
        return Resource.figs
    }
}

[overlay(type=meat)]
struct MeatOverlay : FoodGoodsOverlay {
    function goods() : string {
        return "meat"
    }

    function food() : Resource {
        return Resource.meat
    }
}

[overlay(type=game)]
struct GameOverlay : FoodGoodsOverlay {
    function goods() : string {
        return "game"
    }

    function food() : Resource {
        return Resource.gamemeat
    }
}

[overlay(type=pottery)]
struct PotteryOverlay : GoodsOverlay {
    function goods() : string {
        return "pottery"
    }

    function stock() : int {
        return o.building.house_good(0)
    }
}

[overlay(type=jewelry)]
struct JewelryOverlay : GoodsOverlay {
    function goods() : string {
        return "jewelry"
    }

    function stock() : int {
        return o.building.house_good(1)
    }
}

[overlay(type=linen)]
struct LinenOverlay : GoodsOverlay {
    function goods() : string {
        return "linen"
    }

    function stock() : int {
        return o.building.house_good(2)
    }
}

[overlay(type=brewery)]
struct BreweryOverlay : GoodsOverlay {
    function goods() : string {
        return "beer"
    }

    function stock() : int {
        return o.building.house_good(3)
    }
}
