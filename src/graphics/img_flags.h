#pragma once

#include <cstdint>

enum ImgFlag_ {
    ImgFlag_None = 0,
    ImgFlag_Alpha = (1 << 1),
    ImgFlag_Grayscale = (1 << 2),
    ImgFlag_Mirrored = (1 << 3),
    ImgFlag_InternalOffset = (1 << 4),
    ImgFlag_Debug = (1 << 5),
    ImgFlag_Linear = (1 << 6),
};

using ImgFlags = uint32_t;
