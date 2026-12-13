#pragma once

#include "core/image_desc.h"
#include "core/image_groups.h"

int image_id_resource_icon(int resource);
int image_id_from_group(int collection, int group);
int image_id_from_group(int collection, int group, int offset);

image_desc image_desc_from_name(const xstring& name);
