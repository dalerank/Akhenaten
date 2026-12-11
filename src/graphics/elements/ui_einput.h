#pragma once

#include "graphics/elements/ui.h"
#include "widget/input_box.h"

namespace ui {

    struct einput : public element {
        input_box _box;
        bstring<8192> _buffer;
        bstring<8192> _last_buffer;
        bool _started = false;
        int _allow_punctuation = 1;
        bool _multiline = false;

        void stop_input();
        bool handle_accept();

        virtual void draw(UiFlags flags) override;
        virtual void load(archive elem, element* parent, items& elems) override;
        virtual pcstr get_value() const override;
        virtual void set_value(pcstr utf8) override;
        static const xstring skind() { return "UITextInput"; }
        virtual xstring kind() const override { return einput::skind(); }
        virtual einput* dcast_einput() override { return this; }
    };

} // namespace ui
