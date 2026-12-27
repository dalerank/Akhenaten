module plan_rows

function road(var plan : reference_row_t_list_512; month : int; name : string; from, to : int2; min_funds : int = 0) {
    plan.add(month = month, name = name, action = "road", x = from.x, y = from.y, x2 = to.x, y2 = to.y,
        min_funds = min_funds)
}

function lots(var plan : reference_row_t_list_512; month : int; name : string; at, size : int2; min_funds : int = 0;
        reserve : string = "") {
    plan.add(month = month, name = name, action = "lots", building = BuildingType.house_crude_hut, x = at.x, y = at.y,
        w = size.x, h = size.y, min_funds = min_funds, reserve = reserve)
}

function build(var plan : reference_row_t_list_512; month : int; name : string; building : BuildingType; at : int2;
        min_funds : int = 0; pop : int = 0; reserve : string = "") {
    plan.add(month = month, name = name, action = "build", building = building, x = at.x, y = at.y,
        pop = pop, min_funds = min_funds, reserve = reserve)
}

function clear(var plan : reference_row_t_list_512; month : int; name : string; at, size : int2; pop : int = 0) {
    plan.add(month = month, name = name, action = "clear", x = at.x, y = at.y, w = size.x, h = size.y, pop = pop)
}

function yard_only(var plan : reference_row_t_list_512; month : int; name, yard : string; resource : Resource;
        pop : int = 0) {
    plan.add(month = month, name = name, action = "yard_only", pop = pop, resource = resource, yard = yard)
}

function storage_get(var plan : reference_row_t_list_512; month : int; name, yard : string; resource : Resource) {
    plan.add(month = month, name = name, action = "storage_get", resource = resource, yard = yard)
}

function open_trade(var plan : reference_row_t_list_512; month : int; name : string; city : int; min_funds : int = 0;
        pop : int = 0) {
    plan.add(month = month, name = name, action = "open_trade", pop = pop, min_funds = min_funds, city = city)
}

function import(var plan : reference_row_t_list_512; month : int; name : string; resource : Resource; amount : int;
        min_funds : int = 0; pop : int = 0) {
    plan.add(month = month, name = name, action = "import", pop = pop, min_funds = min_funds,
        resource = resource, amount = amount)
}

function export(var plan : reference_row_t_list_512; month : int; name : string; resource : Resource; amount : int;
        pop : int = 0) {
    plan.add(month = month, name = name, action = "export", pop = pop, resource = resource, amount = amount)
}

function set_tax(var plan : reference_row_t_list_512; month : int; name : string; value : int) {
    plan.add(month = month, name = name, action = "set_tax", value = value)
}

function set_salary(var plan : reference_row_t_list_512; month : int; name : string; value : int) {
    plan.add(month = month, name = name, action = "set_salary", value = value)
}
