log_info("akhenaten: ui storage yard orders window started")

var __storage_yard_orders_yard = null

function storage_yard_orders_ensure_yard() {
    if (!__storage_yard_orders_yard) {
        __storage_yard_orders_yard = city.get_storage_yard(city.object_info.bid)
    }
    return __storage_yard_orders_yard
}

function storage_yard_order_instruction(storage, resource) {
    var state = storage.resource_state(resource)

    function amount_label(amount, loc_full_id) {
        return (amount == 3200) ? __loc(99, loc_full_id) : String(amount)
    }

    var max_accept = storage.resource_max_accept(resource)
    var max_get = storage.resource_max_get(resource)
    switch (state) {
    case STORAGE_STATE_ACCEPT:  return { text: __loc(99, 18) + " " + amount_label(max_accept, 28), font: FONT_NORMAL_WHITE_ON_DARK }
    case STORAGE_STATE_REFUSE:  return { text: __loc(99, 8), font: FONT_NORMAL_BLACK_ON_DARK }
    case STORAGE_STATE_GET:     return { text: __loc(99, 19) + " " + amount_label(max_get, 31), font: FONT_NORMAL_YELLOW }
    case STORAGE_STATE_EMPTY:   return { text: __loc(99, 21), font: FONT_NORMAL_BLACK_ON_DARK }
    default:                    return { text: "unknown_storage", font: FONT_NORMAL_BLACK_ON_DARK }
    }
}

function storage_yard_orders_empty_all_text() {
    var yard = storage_yard_orders_ensure_yard()
    if (!yard) {
        return __loc(99, 4)
    }
    return yard.is_empty_all() ? __loc(99, 5) : __loc(99, 4)
}

[es=(storage_yard_orders_window, click_item)]
function storage_yard_orders_list_on_click_item(p) {
    var yard = storage_yard_orders_ensure_yard()
    if (!yard) {
        return
    }
    emit event_player_storage_cycle_state{ bid: yard.id, resource: p.user_data }
}

function storage_yard_orders_list_on_render_item(p) {
    var resId = p.user_data
    var storage = storage_yard_orders_ensure_yard()
    if (resId == RESOURCE_NONE || !storage) {
        return
    }

    ui.resource_icon([p.x + 25, p.y + 2], resId)
    ui.label_ex(__loc(23, resId), [p.x + 65, p.y], FONT_NORMAL_WHITE_ON_DARK, UiFlags_AlignYCentered, 150)

    var state = storage.resource_state(resId)
    if (state == STORAGE_STATE_ACCEPT || state == STORAGE_STATE_GET) {
        if (ui.arw_button([p.x + 340, p.y + 2], false, true, false)) {
            emit event_player_storage_change_state{ bid: storage.id, resource: resId, increase: false }
        }

        if (ui.arw_button([p.x + 360, p.y + 2], true, true, false)) {
            emit event_player_storage_change_state{ bid: storage.id, resource: resId, increase: true }
        }
    }

    var instr = storage_yard_order_instruction(storage, resId)
    ui.label_ex(instr.text, [p.x + 180, p.y], instr.font, UiFlags_AlignYCentered, 220)
    ui.resource_icon([p.x + 25 + px(23), p.y + 2], resId)

    if (p.hover) {
        ui.border({x: p.x + 4, y: p.y - 2}, {x: p.sizex - 8, y: p.sizey + 2}, COLOR_TOOLTIP_BORDER)
    }
}

[es=modal_window]
storage_yard_orders_window {
    pos: [(sw(0) - px(29)) / 2, (sh(0) - px(17)) / 2]
    draw_underlying: true
    allow_rmb_goback: true

    ui {
        background   : outer_panel({size[29, 17]}),
        title        : text({pos[0, 12], size[px(28), 0], text:{group:99, id:3}, font : FONT_LARGE_BLACK_ON_LIGHT, align:"center"})
        goods_list   : scrollable_list({
            pos[16, 42]
            size[27, 11]
            view_items: 8
            buttons_size_y: 20
            buttons_margin_x: 0
            buttons_margin_y: 5
            text_padding_x: 0
            text_padding_y: 0
            draw_scrollbar_always: false
            draw_paneling: true
            onrender_item: storage_yard_orders_list_on_render_item
            onclick_event: "click_item"
        })
        empty_all    : button({pos[80, -1]
                               size[300, 24]
                               margin{bottom:-64}
                               textfn: storage_yard_orders_empty_all_text
                              })

        accept_none  : button({pos[80, -1]
                               size[300, 24]
                               margin{bottom:-38}
                               text:{group:99, id:7}
                              })

        button_help   : help_button({})
        button_close  : close_button({})
    }
}


[es=(storage_yard_orders_window, empty_all)]
function storage_yard_orders_window_empty_all(window) {
    var yard = storage_yard_orders_ensure_yard()
    if (yard) {
        emit event_player_storage_toggle_empty_all{ bid: yard.id }
    }
}

[es=(storage_yard_orders_window, accept_none)]
function storage_yard_orders_window_accept_none(window) {
    var yard = storage_yard_orders_ensure_yard()
    if (yard) {
        emit event_player_storage_accept_none{ bid: yard.id }
    }
}

[es=(storage_yard_orders_window, init)]
function storage_yard_orders_window_init(window) {
    __storage_yard_orders_yard = city.get_storage_yard(city.object_info.bid)

    window.goods_list.clear()
    for (var name in city.resources.available) {
        var resId = city.resources.available[name]
        window.goods_list.add_item(name, resId)
    }

    var base = {
        panel_blocks: {x: 29, y: 18},
        list_blocks: {x: 27, y: 11},
        view_items: 8,
        info_panel_blocks_y: 21
    }

    var itemsCount = window.goods_list.items_count
    var blocksPerItem = base.list_blocks.y / base.view_items
    var screenBlocksY = Math.floor((sh(0) - px(2)) / 16)
    var maxPanelBlocksY = Math.max(base.panel_blocks.y, screenBlocksY)
    var maxListBlocksY = base.list_blocks.y + (maxPanelBlocksY - base.panel_blocks.y)
    var maxViewItems = Math.max(1, Math.floor(maxListBlocksY / blocksPerItem))
    var targetViewItems = Math.max(1, Math.min(itemsCount, maxViewItems))
    var targetListBlocksY = Math.max(base.list_blocks.y, Math.ceil(targetViewItems * blocksPerItem))
    var targetPanelBlocksY = base.panel_blocks.y + (targetListBlocksY - base.list_blocks.y)

    window.goods_list.view_items = targetViewItems
    window.goods_list.size = [base.list_blocks.x, targetListBlocksY]
    window.background.size = [px(base.panel_blocks.x), px(targetPanelBlocksY)]

    var offsetx = city.object_info.offset.x
    var offsety = city.object_info.offset.y + px(base.info_panel_blocks_y - targetPanelBlocksY)
    ui.set_window_pos("storage_yard_orders_window", {x: offsetx, y: offsety})
}
