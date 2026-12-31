# IO Subsystem

Chunk-based save/load and localization strings.

## Key Files

| File | Purpose |
|------|---------|
| `chunk_serializer.h` | `ChunkSerializer` / `g_chunk_io` — schema, serialize / read_file + apply_file |
| `chunk_container.h` | `svx` — sectioned `.svx` container + shared prefixed zip codec |
| `io_buffer.h` | Typed bind/read/write into chunk buffers; optional defaulters |
| `gamestate/boilerplate.h` | `GamestateIO` facade, `save_data_version()` |
| `gamestate/boilerplate_detail.h` | `GamestateLoadDetail` — pre/post load, version probe, raw map load |
| `gamestate/save_versions.h` | `latest_save_version` changelog |
| `gamestate/file_schemas.h` | Format schema entry points (`file_schema`, builders) |
| `gamestate/file_schema_*.cpp` | Per-format `push_chunk` lists (map / svx) |
| `gamestate/chunks.h` | Chunk types with no other owner (junk, bizarre fields, schema slots) |
| `io.h` | Low-level file reads (`io_read_file_into_buffer`, sg3/sgx counts) |
| `gamefiles/lang.h` | Localization string management |

## Save/Load Layers

```
GamestateIO::write_savegame / load_savegame / write_map / write_family_marker / …
        ↓
ChunkSerializer (g_chunk_io)  — push_chunk schema, fill buffers, apply state
        ↓
  .svx  → svx sectioned container (by name, CRC, defaulters)
  .map  → positional stream (unchanged Pharaoh layout)
  .sav  → read by io/og_save, never written as a city save
```

`write_family_marker` writes a tiny positional `.sav` stub (`family_index`) so `Save/<player>/` exists when starting a dynasty — not a city save (no Ironwill / last_save).

### Versions (do not conflate)

- `save_data_version()` / `latest_save_version` — **what** is inside chunks; picks the chunks of the schema; binds do not get it.
- `svx::CONTAINER_REV` / `svx_container_version()` — **how** `.svx` is laid out on disk; only the container cares.

Current and oldest accepted save data versions: `latest_save_version` and `min_save_version` in `gamestate/save_versions.h`.

### ChunkSerializer

```cpp
g_chunk_io.push_chunk<buildings_chunk>(size, compressed);
g_chunk_io.serialize(path, 0, FILE_FORMAT_SAVE_FILE_EXT, save_data_version(), file_schema);
g_chunk_io.read_file(reader, 0, format, GamestateLoadDetail::read_file_version, file_schema);
GamestateLoadDetail::reset_and_apply_read_file(); // pre_load() + g_chunk_io.apply_file()
```

- Loading is two steps. `read_file` scans the file, reads and checks every payload (sizes, CRC, decompression)
  and refuses a file that lacks a required chunk, touching only the chunk cache. Only after it succeeds does
  the loader reset the city (`pre_load`) and `apply_file` load the game state from the cache, so a bad file
  leaves the running city or the menu as they were.

- Schema is built by `file_schema` in `gamestate/file_schemas.cpp`, with per-format
  lists in `file_schema_map.cpp`, `file_schema_svx.cpp`; the family marker list is in `file_schemas.cpp`.
- Writes go through `<path>.tmp` then rename (atomic when `offset == 0`).
- `file_chunk_t::resize()` is the **only** place a chunk buffer may be reallocated (re-hooks `io_buffer`).

### `.svx` container (`class svx`)

Self-describing sections: file header + per-section header/payload/epilog. Lookup by **name**; order in the file does not matter. Apply order still follows the schema.

| Event | Policy |
|-------|--------|
| Missing section + `iob->has_default()` | apply defaulter, log |
| Missing section, no defaulter | **refuse load** (required chunk) |
| Bad CRC / truncated / broken epilog | **refuse load** |
| Unknown section in file | warn, skip |

Positional `.svx` (no magic) predates `min_save_version` and is refused.

Shared payload layout: every piece is `[u32 prefix][body]`; the prefix is `svx::PAYLOAD_UNCOMPRESSED` (raw body) or the PKWare-imploded byte count. Writers always store raw; readers still explode compressed pieces from older saves (`svx::decompress_prefixed`).

Chunk names are on-disk keys: max `svx::NAME_LEN` (32), no silent truncation.

### io_buffer

Typed bind/read/write over a chunk buffer. `io_chunk_of<T>` adapts a chunk type to it: it registers one object per type the schemas use, calls `T::bind_data` and makes the chunk optional when `T::load_defaults` exists.

## Adding a New Save Chunk

1. In `<module>_chunks.h` next to the module that owns the state, declare `struct short_name_chunk { static constexpr const char* name = "short_name"; static void bind_data(io_buffer* iob); };`, adding `static void load_defaults()` for a chunk older files may lack. Define them in the module's .cpp. A chunk that only holds a grid derives `grid_chunk<short_name_chunk, e_grid_id::short_name>` (or `optional_grid_chunk` to clear it when older files lack it; the id and its data type are a line in `AK_GRID_LIST`, `grid/grid.h`) and the module uses `grids().get(e_grid_id::short_name)`.
2. Include that `_chunks.h` in the schema and call `push_chunk<short_name_chunk>(size, compressed)` in `file_schema_svx.cpp` for `FILE_FORMAT_SAVE_FILE_EXT` (name ≤ 32 chars).
3. Bump `latest_save_version` only if existing field layout/meaning changes — or when gating the new chunk with `if (file_version > N)` until the version cascade is cleaned up.
4. Do not rename existing chunk names without an alias plan — names are part of the `.svx` format.

State that only das uses needs no C++: a struct of numbers, `[on_load] function load_x() { add_saved_state("section", type<X>) }`
and `saved_state("section", type<X>)` to reach it from the game or the windows (`scripts/city/saved_state.das`, example
`scripts/city/bookmarks.das`). The engine owns the bytes: a script reload keeps them, a new session and a save without the
section set them to the initial values of the struct. The place of the section in the file follows its name.

## Changing a Chunk Layout

Bind code never branches on the save version. To change the fields of an existing chunk, bump `latest_save_version`,
give the chunk `static constexpr int layout_version = <that version>;` and `static void load_layout(io_buffer* iob, int file_version)`,
and freeze the previous layout in its `_chunks.cpp` as `<chunk>_layout<V>`: `load(iob)` reads the old bytes exactly,
`upgrade()` moves them to the current state. `io_chunk_of` calls `load_layout` when the file is older than
`layout_version`; `bind_data` reads and writes only the latest layout. Example: `city/city_finance_chunks.cpp`.

## Mods

Not part of `io/`. The mod system lives in `src/content/mods.{h,cpp}` (mounting, script/sound
lookup, enabled list); see the header for the conflict rule and lookup order.

## Localization

`io/gamefiles/lang.h` — ID-based lookup. User-visible strings go through localization, not hardcoded C++.

## Grid Serialization

```cpp
grid.save(buffer);
grid.load(buffer);
```

## Invariants

- Game code goes through `GamestateIO` / `g_chunk_io`, not ad-hoc save writes
- Compression is per-chunk via the shared prefixed codec — do not invent a second zip framing
- Schema apply order matters even for sectioned files (binds may depend on earlier chunks)
- Corrupt/truncated `.svx` must fail the whole load; missing optional sections use defaulters only
