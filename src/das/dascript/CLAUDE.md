# daScript (a copy of our fork)

Do not edit the files here. This folder is a copy taken from the repository of our daScript fork, at the commit in
`REVISION`: change the fork there, commit, then update the copy from it and commit the result here:

```
cmake -DDAS_REPO=<path or URL of the fork> -DDAS_REF=<branch, tag or full commit hash> -P cmake/UpdateDaScript.cmake
```

The script takes committed files only, refuses to run over uncommitted changes in this folder, and leaves the update
staged. Which files are copied is its `DAS_FORK_FILES`. Only this file and `.clang-format` (it disables formatting) belong
to Akhenaten. The build never runs the script and needs no network.
What the fork changes against upstream daScript (syntax, inference, host interface), and how to regenerate its parser:
`FORK.md`, which comes with the copy.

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
`src/scripts/das/console_commands.das`.
The hook wrapper of `[figure]` / `[building]` / `[overlay]` copies a generated constant record (`Lion`pattern`) instead
of running the struct initializers on every call.
The host sets `no_global_variables` / `no_global_heap` for every compile; only `daslib/ast`, `quote` and `rtti` opt out,
our own files may not.
