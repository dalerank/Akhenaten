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

Built on every platform (the Android gradle project includes it too),
as the static library `dascript` from `cmake/BuildDaScript.cmake` with its own flags; our glue is
`src/das/*.cpp` (non-recursive glob).
Platform notes: `module_builtin_ast_serialize.cpp` is the only file with C++ exceptions (`/EHsc`, `-fexceptions`;
on emscripten `-fignore-exceptions` too, so the ASYNCIFY web build gets no exception-catching code and a
serializer error aborts); emscripten also defines `_EMSCRIPTEN_VER` (upstream's wasm switch: binds 32-bit
`unsigned long`) and `_GNU_SOURCE` (`ACCESSPERMS` under `--std=c++17`); armeabi-v7a uses the scalar vecmath
(`_TARGET_SIMD_SCALAR`, the NEON path is aarch64-only); iOS and Android build without the das crash handler
(`DAS_USE_BASE_CRASH_HANDLER=0`; Android API 21 has no `backtrace`). Our only source patch for a platform:
`builtin_system` in `module_builtin_fio.cpp` reports an error on iOS, where `system()` is unavailable.
`.clang-format` here disables formatting; `tools/check_layers.cpp` skips this folder.
Only the second-generation syntax is left: the old parser (`ds_parser`, `ds_lexer`), `options gen2`, the
`version_2_syntax` / `gen2_make_syntax` policies, `options print_c_style` and `daslib/rst_comment.das`
(old syntax) are removed. When taking a newer upstream, delete the `options gen2` lines from its `.das` files.
Our syntax change: `function name(...)` defines a function, the same as `def name(...)`. Our own
`.das` files use `function` and dot calls (`ids.push(id)`, not `ids |> push(id)`); `def` and `|>` stay for `daslib/`.
Auto-required modules: `FileAccess::autoRequireIn(fileName, isDep)` (upstream applied them to the entry file only)
lets our `das_file_access` add `akhenaten`, `math` and `strings` to the entry file and every `das_scripts/` file,
so they need no `require` for them; `daslib/` files do not get them.
`require <root>/<folder>/<file>` keeps the folders under a file-system root (`addFsRoot`, `FsFileAccess::getModuleInfo`):
`require game/city/kingdom` is `das_scripts/city/kingdom.das`.
`[console_command]` on a top-level function of a `das_scripts/` file (host annotation, `src/das/das_module_console.cpp`)
makes it an in-game console command named after the function: `function add_grain(var args : ConsoleArgs)` or no
parameters; `args.int(default)`, `args.text(default)`, `args.rest()` read the console tokens. The commands live in
`src/scripts/das/console_commands.das`.
A module constant (C++ `addConstant`) is narrowed to a smaller integer like a literal (`tryPromoteConstInt`), with
the same range check: `x = MAX_FIGURES` into an `int16` field.
`with` takes an engine (handled) type or a pointer to one; its fields come from the annotation (`hasMatchingWith`).
A struct method with the name of an inherited method overrides it without `override` (`parser_impl.cpp`, as
`override` does); a second method of that name in the same struct is still an error.
`x.name = value` on a type with no `name` field or named setter calls a generic `operator . (var x; name : string;
value)` with the field name as a string (`tryProperty`, like the generic read): `animations.work = Anim(...)`.
The hook wrapper of `[figure]` / `[building]` / `[overlay]` copies a generated constant record (`Lion`pattern`) instead
of running the struct initializers on every call; the lint pass lets such a generated constant hold null pointers
(`isRecordPattern` in `ast_lint.cpp`).
A method call on a pointer to an engine type dereferences it (`InferTypes::visit(ExprInvoke*)`): `f.set_tile(t)`, not
`(*f).set_tile(t)`, with the usual script error on null.
`x.f(...)` never turns `f` into a property (`makeInvokeMethod`): on a type with a generic `operator .` the call
`w.element("x")` finds the function `element`, not the element named so.
Our `daslib/` edits: `ast`, `quote` and `rtti` opt out of `no_global_variables` / `no_global_heap`, which the host sets
for every compile and forbids our own files to change.
The parser `.cpp`/`.hpp` files are generated from the grammar by bison/flex, which the build does not run:
after a grammar change, regenerate them and commit both (`bison -d -o ds2_parser.cpp ds2_parser.ypp`, bison 3.8.2,
on an LF copy of the grammar; `%expect 0` turns any conflict into an error).
