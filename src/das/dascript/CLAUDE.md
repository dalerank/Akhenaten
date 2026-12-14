# daScript (forked)

Vendored from daScript (https://github.com/GaijinEntertainment/daScript), tag v0.6.5,
commit 5b58f7c5ee3488b83c569a8a379e145479b56db1, BSD-3 (`LICENSE`).
This is a fork we edit (syntax changes of our own): do not sync it blindly with upstream.

Kept: `include/`, the compiled `src/` folders (ast, builtin, hal, misc, parser with its
`.ypp`/`.lpp` grammar and the pre-generated parser), `3rdparty/fmt` headers, `3rdparty/uriparser`
sources, `daslib/` (the modules listed in `DAS_EMBEDDED_DASLIB` in `cmake/BuildDaScript.cmake` are embedded
into the exe and served from memory under the virtual root `das_embedded`; add a module there when a script needs it).
Left out: upstream CMake, tests, examples, tutorials, doc, utils (AOT), modules, tools, web,
benchmarks, `src/misc/alloc_tracker_overrides.cpp`, `src/misc/aot_stub.cpp`, `.md` notes.

Built only with `-DOPTION_ENABLE_DAS=ON`, as the static library `dascript` from
`cmake/BuildDaScript.cmake` with its own flags; our glue is `src/das/*.cpp` (non-recursive glob).
`.clang-format` here disables formatting; `tools/check_layers.cpp` skips this folder.
The parser `.cpp`/`.hpp` files are generated from the grammar by bison/flex, which the build does not run:
after a grammar change, regenerate them and commit both.
