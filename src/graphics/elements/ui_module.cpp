#include "graphics/elements/ui.h"

#include "graphics/imagepak_holder.h"
#include "graphics/no_resource_ui.h"
#include "graphics/elements/button.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/background.h"
#include "core/app_module.h"

void (*button_border_draw)(vec2i, vec2i, bool) = ui::textured::button_border_draw;
void (*graphics_draw_background)(painter&, int, float, vec2i, bool) = &ui::textured::graphics_draw_background;
void (*large_label_draw)(vec2i, int, int) = ui::textured::large_label_draw;

void ANK_REGISTER_APPLICATION_MODULE(ui_module_init) {
    button_border_draw
      = images().options().no_resource ? ui::no_resource::button_border_fill : ui::textured::button_border_draw;
    graphics_draw_background = images().options().no_resource ? ui::no_resource::graphics_draw_background
                                                              : ui::textured::graphics_draw_background;
    large_label_draw
      = images().options().no_resource ? ui::no_resource::large_label_fill : ui::textured::large_label_draw;
}