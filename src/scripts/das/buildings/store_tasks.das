module store_tasks

require building_base public
require building_config public
require building_data public
require stores public
require ../figures/walker_actions.das public

enum StoreJob {
    nothing
    getting
    emptying
    getting_more
    delivering
    arming_police
}

struct StoreTask {
    job : StoreJob
    resource : Resource
    amount : int
    station_id : int
}

struct TaskConfig {
    cart_capacity : int = 400
}

let task_settings = TaskConfig()

function goods_job(ordered, lacking : int) : StoreJob {
    return lacking > ordered / 2 ? StoreJob.getting_more : StoreJob.getting
}

function has_store_cart(b : Building; slot : BuildingSlot) : bool {
    return b.get_figure(slot).figure_type == FigureType.storageyard_cart
}

function load_store_cart(var cart : Figure; var store : Building; task : StoreTask) {
    if (task.job == StoreJob.getting || task.job == StoreJob.getting_more) {
        cart.collecting_item = task.resource
        cart.collecting_item_max = min(task.amount, fetch_load(task.resource))
        return
    }
    let amount = min(task.amount, task_settings.cart_capacity)
    cart.set_load(task.resource, amount)
    store.take_stock(task.resource, amount)
}

function send_store_cart(var store : Building; slot : BuildingSlot; road : Tile; task : StoreTask) : Figure? {
    var cart = figure_create(FigureType.storageyard_cart, road, DIR_BOTTOM_LEFT)
    if (int(cart.id) == 0) {
        return null
    }
    cart.advance_action(int(WarehouseCartAction.created))
    store.fill_slot(slot, *cart)
    cart.set_home(store)
    load_store_cart(*cart, store, task)
    return cart
}
