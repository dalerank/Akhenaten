#pragma once

// Internal load machinery used by GamestateIO and dump tests — not the game-facing facade.

class GamestateLoadDetail {
public:
    // Matches ChunkSerializer::read_file version callback.
    static const int read_file_version(const char* filename, int offset);

    static void pre_load();
    static bool reset_and_apply_read_file();
    static void post_load();
    static void upgrade_older_save();

    /** Load a .map as a campaign mission without post_load / start. */
    static bool load_mission_map_raw(int scenario_id, const char *map_path);
};
