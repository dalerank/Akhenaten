#pragma once

#include "core/svector.h"
#include "figure/figure_type.h"
#include "widget/figure_snapshot.h"

class figure_info_thumbnails {
public:
    vec2i image_offset = {-32, -48};

    void clear();
    void prepare_thumbnail(int index, figure_id id);
    // Puts the normal city frame back after the per-figure captures.
    void finish();
    int texture(int index) const;

private:
    static constexpr int MAX_THUMBNAILS = 7;
    static constexpr int THUMBNAIL_SIZE = 48;

    svector<figure_snapshot, MAX_THUMBNAILS> figure_images_;
};

figure_info_thumbnails& figure_thumbnails();
