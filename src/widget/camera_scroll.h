#pragma once

struct touch_t;

void camera_scroll_update();
void camera_scroll_touch(const touch_t* t, bool placing, bool capture_input);
