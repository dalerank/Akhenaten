#pragma once

#include "core/bstring.h"

// Reloads the das files and texts of a script folder when they change on disk.
void script_watcher_start(pcstr folder);

int script_watcher_wait(pcstr folder);
