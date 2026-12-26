module elements

struct Margin {
    left : int = -99999
    top : int = -99999
    right : int = -99999
    bottom : int = -99999
    centerx : int = -99999
    centery : int = -99999
}

struct TextMargin {
    left : int
    top : int
    right : int
    bottom : int
}

struct Element {
    kind : string
    parent : string
    debug_tag : int
    pos : int2
    size : int2
    margin : Margin = Margin()
    enabled : bool = true
    fill_width : bool
    fill_height : bool
    default_font : Font = Font.invalid
    ondraw_event : string
}

struct Dummy : Element {
    override kind = "text"
}

struct InnerPanel : Element {
    override kind = "inner_panel"
}

struct OuterPanel : Element {
    override kind = "outer_panel"
}

struct Border : Element {
    override kind = "border"
    border : int
    color_mask : uint
}

struct ImageElement : Element {
    pack : Pack
    id : int
    offset : int
}

struct Image : ImageElement {
    override kind = "image"
    path : string
    fit : bool
    isometric : bool
    centering : int2 = int2(-1001)
    tooltip : string
}

struct Background : ImageElement {
    override kind = "background"
    path : string
    scale : float = 1.
    fit : bool = true
}

struct ImageQueue : ImageElement {
    override kind = "image_queue"
    fit : bool
    upscale : bool
    coalesce : bool = true
    fade_ms : int = 280
}

struct ImageButton : ImageElement {
    override kind = "image_button"
    path : string
    scale : float = 1.
    tooltip : string
    composite : bool
    border : int
    offset_focused : int = 1
    offset_pressed : int = 2
    offset_disabled : int = 3
    icon_texture : string
    dimmed : bool
    param1 : int
    param2 : int
    onclick_event : string
    onrclick_event : string
    onhover_event : string
    onunhover_event : string
}

struct OkButton : ImageButton {
    override size = int2(39, 26)
    override pack = Pack.general
    override id = 96
}

struct CancelButton : OkButton {
    override offset = 4
}

struct HelpButton : ImageButton {
    override margin = Margin(left = 14, bottom = -40)
    override size = int2(27, 27)
    override pack = Pack.general
    override id = 134
    override onclick_event = "help"
}

struct CloseButton : ImageButton {
    override margin = Margin(right = -40, bottom = -40)
    override size = int2(27, 27)
    override pack = Pack.general
    override id = 134
    override offset = 4
    override onclick_event = "go_back"
}

struct NextButton : ImageButton {
    override size = int2(27, 27)
    override pack = Pack.general
    override id = 90
}

struct AdvisorButton : ImageButton {
    override pack = Pack.general
    override id = 106
    override offset = 12
}

struct TextElement : Element {
    text : string
    textfn : string
    ondraw : string
    font : Font = Font.invalid
    font_link : Font = Font.normal_yellow
    font_hover : Font = Font.invalid
    body : int2
    color_mask : uint
    wrap : int
    clip_area : bool
    shadow : uint
    text_margin : TextMargin = TextMargin()
    align : string
    multiline : bool
    rich : bool
    scroll : bool = true
    tooltip : string
}

struct Text : TextElement {
    override kind = "text"
}

struct TextCenter : Text {
    override align = "center"
}

struct Label : TextElement {
    override kind = "label"
    override font = Font.normal_white_on_dark
}

struct Header : Label {
    override font = Font.large_black_on_light
}

struct Multiline : Label {
    override multiline = true
}

struct ButtonElement : TextElement {
    override font = Font.normal_black_on_light
    mode : string
    border : int = 1
    hbody : bool = true
    split : bool
    param1 : int
    param2 : int
    onclick_event : string
    onrclick_event : string
    onhover_event : string
    onunhover_event : string
}

struct Button : ButtonElement {
    override kind = "generic_button"
}

struct Link : Button {
    override hbody = false
    override border = 0
    override font_hover = Font.normal_yellow
}

struct LargeButton : ButtonElement {
    override kind = "large_button"
    override font = Font.invalid
}

struct Checkbox : ButtonElement {
    override kind = "checkbox"
    override size = int2(23, 23)
    checked : bool
    checked_text : string = "x"
    unchecked_text : string
    checkedfn : string
}

struct ArrowUp : Element {
    override kind = "arrow_button"
    tiny : bool
    down : bool
    allow_repeat : bool = true
    param1 : int
    param2 : int
    onclick_event : string
    onhover_event : string
    onunhover_event : string
}

struct ArrowDown : ArrowUp {
    override down = true
}

struct ResourceIcon : Element {
    override kind = "resource_icon"
    resource : Resource
    prop : string
}

struct Scrollbar : Element {
    override kind = "scrollbar"
}

struct Input : Element {
    override kind = "input"
    font : Font = Font.normal_white_on_dark
    multiline : bool
    max_length : int = 31
    allow_punctuation : int = 1
    oninput : string
    oninput_event : string
    onaccept_event : string
}

struct ScrollableList : Element {
    override kind = "scrollable_list"
    files_dir : string
    file_ext : string
    use_file_finder : bool
    view_items : int = 10
    buttons_size_x : int = -1
    buttons_size_y : int = 16
    buttons_margin_x : int = 2
    buttons_margin_y : int = 10
    text_padding_x : int = 6
    text_padding_y : int
    text_max_width : int = -1
    text_centered : bool
    scrollbar_margin_x : int
    scrollbar_margin_top : int
    scrollbar_margin_bottom : int
    scrollbar_dot_padding : int
    thin_scrollbar : bool
    draw_scrollbar_always : bool
    draw_paneling : bool = true
    font_asleep : Font = Font.normal_black_on_dark
    font_focus : Font = Font.normal_yellow
    font_selected : Font = Font.normal_white_on_dark
    onclick_event : string
    onrclick_event : string
    ondoubleclick_event : string
    onrender_item : string
}
