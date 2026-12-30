# daScript (our modified version)

daScript v0.6.6-RC1 with our changes. The sources belong to the game and are the same as in our full daScript repository, which
has the history, upstream's tests and the merges of newer versions. Edit them on either side, commit, then sync:

```
cmake -DDAS_REPO=<folder of our daScript repository> -P cmake/SyncDaScript.cmake
```

The script commits the edits made here since the last sync to the branch checked out there (merging when that branch has
new commits too), then takes the result back and leaves it staged: commit it alone, `REVISION` names the synced commit and
its last change marks the last sync. It refuses to run over uncommitted changes on either side. Which files are synced is its
`DAS_FORK_FILES`; `.clang-format` (it disables formatting) and this file are not part of daScript. The build never runs the
script and needs no network.
What differs from upstream daScript (syntax, inference, host interface), and how to regenerate the parser: `FORK.md`; add a
new difference there.

## How Akhenaten builds and uses it

Built on every platform (the Android gradle project includes it too),
as the static library `dascript` from `cmake/BuildDaScript.cmake` with its own flags; our glue is
`src/das/*.cpp` (non-recursive glob). `tools/check_layers.cpp` skips this folder.
The `daslib/` modules listed in `DAS_EMBEDDED_DASLIB` in `cmake/BuildDaScript.cmake` are embedded
into the exe and served from memory under the virtual root `das_embedded`; add a module there when a script needs it.
Platform notes: `module_builtin_ast_serialize.cpp` is the only file with C++ exceptions (`/EHsc`, `-fexceptions`;
on emscripten `-fignore-exceptions` too, so the ASYNCIFY web build gets no exception-catching code and a
serializer error aborts); emscripten also defines `_EMSCRIPTEN_VER` (upstream's wasm switch: binds 32-bit
`unsigned long`) and `_GNU_SOURCE` (`ACCESSPERMS` under `--std=c++17`); armeabi-v7a uses the scalar vecmath
(`_TARGET_SIMD_SCALAR`, the NEON path is aarch64-only); iOS and Android build without the das crash handler
(`DAS_USE_BASE_CRASH_HANDLER=0`; Android API 21 has no `backtrace`).
Our own `.das` files use `function` and dot calls (`ids.push(id)`, not `ids |> push(id)`).
Our `das_file_access` (`autoRequireIn`) adds `akhenaten`, `math` and `strings` to the entry file and every `das_scripts/`
file, so they need no `require` for them; `daslib/` files do not get them.
`require game/city/kingdom` is `das_scripts/city/kingdom.das`.
`[console_command]` on a top-level function of a `das_scripts/` file (host annotation, `src/das/das_module_console.cpp`)
makes it an in-game console command named after the function: `function add_grain(var args : ConsoleArgs)` or no
parameters; `args.int(default)`, `args.text(default)`, `args.rest()` read the console tokens. The commands live in
`src/scripts/console_commands.das`.
The hook wrapper of `[figure]` / `[building]` / `[overlay]` copies a generated constant record (`Lion`pattern`) instead
of running the struct initializers on every call.
The host sets `no_global_variables` / `no_global_heap` for every compile; only `daslib/ast`, `quote` and `rtti` opt out,
our own files may not.
