#include "input/touch.h"

#include "core/script_native.h"

vec2i __touch_earliest_current() {
    return touch_input().earliest()->current_point;
}
ANK_FUNCTION(__touch_earliest_current)

int __touch_earliest_has_started() {
    return touch_input().earliest()->has_started;
}
ANK_FUNCTION(__touch_earliest_has_started)

int __touch_earliest_has_ended() {
    return touch_input().earliest()->has_ended;
}
ANK_FUNCTION(__touch_earliest_has_ended)

int __touch_earliest_was_click() {
    return touch_input().earliest()->was_click();
}
ANK_FUNCTION(__touch_earliest_was_click)
