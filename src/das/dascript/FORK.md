# The Akhenaten fork of daScript

A fork of daScript (https://github.com/GaijinEntertainment/daScript, BSD-3, `LICENSE`). It started at tag v0.6.5, commit
5b58f7c5ee3488b83c569a8a379e145479b56db1; the last upstream version merged into it is tag v0.6.6-RC1, commit
3d46a124b93e80cc6b0f375266dcb3143904f24f. It is the script language of the game Akhenaten
(https://github.com/dalerank/Akhenaten).

The branch `akhenaten` is the fork; `upstream` is the original repository. The fork changes the language on purpose, so
a newer upstream is merged as a reviewed merge (`git merge <upstream tag>`), never taken over blindly. After such a
merge delete the `options gen2` lines from the new `daslib/*.das` files and from `modules/dasUnitTest/unit_test.das`;
`daslib/try_exits.das` is one of the files the JIT is pinned to, so set `LLVM_JIT_EMITTER_HASH` in
`modules/dasLLVM/daslib/llvm_jit_run.das` to the value that `tests-cpp-small` prints.

Upstream has fixed three of the points below in its own way after v0.6.6-RC1; at the next merge take its version and
drop ours: `if (x == 0)` (f4ff1c15bd), the `daslib` modules that opt out of `no_global_variables` (7933a06a3d),
`system()` on iOS (496149d7b7).

Two fixes of upstream that are newer than v0.6.6-RC1 are already here as cherry-picks: strings of a module cache record
read after they were freed (714593550a), and the `finally` of a loop body that ran before the body did (aefe5d0d26). Their
tests are written for the helpers of v0.6.6-RC1; at the next merge take the upstream files.

The game builds `include/`, `src/`, `daslib/` and the fmt, fast_float and uriparser sources from its own folder
`src/das/dascript`. The two are kept the same: commit a change on either side, then run the game's
`cmake/SyncDaScript.cmake`.

## Building it alone

The build is upstream's own (`skills/internal/build_and_debug.md`). The compiler without the optional modules:

```
cmake -B build -DDAS_HV_DISABLED=ON -DDAS_GLFW_DISABLED=ON -DDAS_IMGUI_DISABLED=ON -DDAS_VULKAN_DISABLED=ON -DDAS_AUDIO_DISABLED=ON -DDAS_STDDLG_DISABLED=ON -DDAS_MESHOPTIMIZER_DISABLED=ON -DDAS_STBIMAGE_DISABLED=ON -DDAS_CLIPBOARD_DISABLED=ON -DDAS_PUGIXML_DISABLED=ON -DDAS_TREE_SITTER_DISABLED=ON -DDAS_TERMINAL_DISABLED=ON -DDAS_CUDA_DISABLED=ON -DDAS_TUTORIAL_DISABLED=ON -DDAS_AOT_EXAMPLES_DISABLED=ON
cmake --build build --config Release --target daslang
bin/Release/daslang dastest/dastest.das -- --test tests/language
```

The C++ tests are the target `tests-cpp-small`; it needs the terminal module, so configure without
`-DDAS_TERMINAL_DISABLED=ON` for it.

Upstream's CMake starts one MSVC compiler per core; the environment variable `_CL_=/MP4` limits it to four.

The parser `.cpp`/`.hpp` files are generated from the grammar by bison/flex and committed; without bison and flex the
build uses the committed ones. After a grammar change, regenerate them and commit both
(`bison -d -o ds2_parser.cpp ds2_parser.ypp`, bison 3.8.2, on an LF copy of the grammar; `%expect 0` turns any conflict
into an error).

## What differs from upstream

Syntax:

- Only the second-generation syntax is left: the old parser (`ds_parser`, `ds_lexer`), the `version_2_syntax` /
  `gen2_make_syntax` policies, `options print_c_style`, `daslib/rst_comment.das` (old syntax) with its gate
  `daslib/REVIEW.das`, the converter `utils/gen1-to-gen2` and the tests of the old syntax are removed. The reference
  generator `doc/reflections/das2rst.das` needs `rst_comment` and does not run here.
  `options gen2` is an unknown option for the library; the programs of this repository (`daslang`, `daslang-live`,
  `tests-cpp`) register it, so that upstream's own scripts and tests still load. A text given to `compile` has
  no modules to look it up in and must not name it.
- `function name(...)` defines a function, the same as `def name(...)`. `def` and `|>` stay for `daslib/`.
- Data blocks, for windows and other nested tables. `target` is any variable with a method or function
  `add(name, record)`:

  ```
  ui {
      pos = (10, 20)
      InnerPanel panel {
          size = (27, 6)
          Text "line_{i}" { text = "a"; wrap = px(21) }
      }
  }
  ```

  is `ui.pos = int2(10, 20)`, `ui.add("panel", InnerPanel(size = int2(27, 6)))` and
  `ui.add("line_{i}", Text(text = "a", wrap = px(21), parent = "panel"))`. A nested element gets the name of the outer one
  in its field `parent`, unless it sets that field. The fields of an element go before its children. A field value
  `(a, b)` of two to four values is `int2` .. `int4`, or `float2` .. `float4` when any of the values is a float. Other
  statements (`for`, `if`, `let`, calls) work inside as usual; `name = value` directly in a block or an element is always a
  field, never a variable.

  When `add` takes an enumeration as its first argument, the name of an element is a value of it: with
  `add(var t : HullTable; id : HullId; row : HullRow)`, a method or a function (also a C++ one),
  `HullRow small_sol { hold = 70 }` is `add(HullId.small_sol, HullRow(hold = 70))`. A name the enumeration does not have
  and a name in quotes are compile errors. A field `parent` of an enumeration type gets the outer name as its value too.
  An `add` that takes a string for the same record wins, the name then stays a string.

  A block inside a block is the field (or the property) of that name of the outer target. A method call directly in a
  block sees the names of the target like in `with`, so rows of a table are calls:

  ```
  p {
      building_size = 5
      meta { text_id = 178 }
      sun_temple {
          spots.add(stage = 0, tile = (3, 4))
      }
  }
  ```

  is `p.building_size = 5`, `p.meta.text_id = 178`, `p.sun_temple.spots.add(stage = 0, tile = int2(3, 4))`. The
  named arguments of such a call take `(a, b)` like fields.
- `require <root>/<folder>/<file>` keeps the folders under a file-system root (`addFsRoot`,
  `FsFileAccess::getModuleInfo`): with the root `game`, `require game/city/kingdom` is `city/kingdom.das` under it.

Type inference:

- A module constant (C++ `addConstant`) is narrowed to a smaller integer like a literal (`tryPromoteConstInt`), with
  the same range check: `x = MAX_FIGURES` into an `int16` field.
- `with` takes an engine (handled) type or a pointer to one; its fields come from the annotation (`hasMatchingWith`).
- A struct method with the name of an inherited method overrides it without `override` (`parser_impl.cpp`, as
  `override` does); a second method of that name in the same struct is still an error.
- `x.name = value` on a type with no `name` field or named setter calls a generic
  `operator . (var x; name : string; value)` with the field name as a string (`tryProperty`, like the generic read):
  `animations.work = Anim(...)`.
- A method call on a pointer to an engine type dereferences it (`InferTypes::visit(ExprInvoke*)`): `f.set_tile(t)`, not
  `(*f).set_tile(t)`, with the usual script error on null.
- `x.f(...)` never turns `f` into a property (`makeInvokeMethod`): on a type with a generic `operator .` the call
  `w.element("x")` finds the function `element`, not the element named so.
- `if (x == 0)` and `if (x != 0)` call an operator that was written for the two types, in das or in C++
  (`matchEquNequZero`). Upstream takes its short form for numbers there: for a distinct type, a string, an enumeration or a
  vector it has no node, and the whole `if` was left out without an error.

Host interface:

- `FileAccess::autoRequireIn(fileName, isDep)` says which files get the auto-required modules; upstream applied them to
  the entry file only, which is still the default.
- The lint pass lets a generated constant of a struct type hold null pointers (`isRecordPattern` in `ast_lint.cpp`), so a
  host macro can copy a prepared record instead of running the struct initializers on every call.
- `daslib/ast`, `daslib/quote`, `daslib/rtti` and `daslib/json` opt out of `no_global_variables` / `no_global_heap`, so a host can set
  these policies for every compile.

Network:

- `Server::init(port, host)`, `Server.init` of `daslib/network` and `server_init` listen on 127.0.0.1 unless `host` names
  another IPv4 address; upstream listens on every address. `"0.0.0.0"` is every address, as before. The debugger
  (`daslib/debug`) takes the address from `--das-debug-host`: it has no password, so a debugger on another machine has
  to be let in by name. `probe_local_port` sees a server on 127.0.0.1 on Windows too.
- `Server.disconnect` of `daslib/network` (`server_disconnect`) drops the client, so that a server can end a connection
  itself, as HTTP needs it. A client that does not read is dropped after ten seconds; upstream waits for it forever.
  The listening socket has the longest queue the system allows, and `SO_REUSEADDR` on every system but Windows.

Platforms:

- `builtin_system` in `module_builtin_fio.cpp` reports an error on iOS, where `system()` is unavailable.
