get_filename_component(DAS_SOURCE_ROOT "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
set(DAS_ROOT "${DAS_SOURCE_ROOT}/src/das/dascript")

file(GLOB DAS_LIB_FILES
    ${DAS_ROOT}/src/ast/*.cpp
    ${DAS_ROOT}/src/builtin/*.cpp
    ${DAS_ROOT}/src/hal/*.cpp
    ${DAS_ROOT}/src/misc/*.cpp
    ${DAS_ROOT}/src/parser/*.cpp
    ${DAS_ROOT}/src/runtime/*.cpp
    ${DAS_ROOT}/src/simulate/*.cpp
    ${DAS_ROOT}/3rdparty/uriparser/src/*.c
)

set(DAS_GENERATED_INCLUDE_DIR "${CMAKE_BINARY_DIR}/dascript_include")
foreach(inc external_resolve external_need external_declare external_pull)
    if (NOT EXISTS "${DAS_GENERATED_INCLUDE_DIR}/modules/${inc}.inc")
        file(WRITE "${DAS_GENERATED_INCLUDE_DIR}/modules/${inc}.inc" "")
    endif()
endforeach()

add_library(dascript STATIC ${DAS_LIB_FILES})
set_target_properties(dascript PROPERTIES LINKER_LANGUAGE CXX)
target_compile_features(dascript PUBLIC cxx_std_17)
target_include_directories(dascript
    PUBLIC
        ${DAS_ROOT}/include
        ${DAS_GENERATED_INCLUDE_DIR}
    PRIVATE
        ${DAS_ROOT}/3rdparty/fmt/include
        ${DAS_ROOT}/3rdparty/fast_float/include
        ${DAS_ROOT}/3rdparty/uriparser/include
)
target_compile_definitions(dascript
    PUBLIC
        DAS_ENABLE_DYN_INCLUDES=1
        URIPARSER_BUILD_CHAR
        URI_STATIC_BUILD
        $<$<NOT:$<CONFIG:Debug>>:DAS_NO_ASSERTIONS>
        $<$<NOT:$<CONFIG:Debug>>:DAS_FUSION=2>
)
find_package(Threads REQUIRED)
target_link_libraries(dascript PUBLIC Threads::Threads)

if (WIN32)
    target_compile_definitions(dascript PUBLIC DAS_ENABLE_EXCEPTIONS=1)
    target_link_libraries(dascript PUBLIC dbghelp ws2_32 mswsock advapi32 rpcrt4)
endif()

if (IOS OR ANDROID)
    target_compile_definitions(dascript PUBLIC DAS_USE_BASE_CRASH_HANDLER=0)
endif()

if (ANDROID_ABI STREQUAL "armeabi-v7a")
    target_compile_definitions(dascript PUBLIC _TARGET_SIMD_SCALAR=1)
endif()

if (MSVC)
    target_compile_definitions(dascript PUBLIC _CRT_SECURE_NO_WARNINGS ITS_PLATFORM_WIN32=1)
    target_compile_options(dascript PRIVATE /bigobj /W0)
    set_target_properties(dascript PROPERTIES MSVC_DEBUG_INFORMATION_FORMAT "$<$<CONFIG:Debug>:ProgramDatabase>")
    set_source_files_properties(${DAS_ROOT}/src/builtin/module_builtin_ast_serialize.cpp PROPERTIES COMPILE_FLAGS "/EHsc")
elseif (EMSCRIPTEN)
    target_compile_definitions(dascript PUBLIC _EMSCRIPTEN_VER PRIVATE _GNU_SOURCE)
    target_compile_options(dascript PRIVATE -w -fno-strict-aliasing -fwrapv)
    set_source_files_properties(${DAS_ROOT}/src/builtin/module_builtin_ast_serialize.cpp PROPERTIES COMPILE_FLAGS "-fexceptions -fignore-exceptions")
    target_link_options(dascript INTERFACE -sDISABLE_EXCEPTION_THROWING=0)
else()
    target_compile_options(dascript PRIVATE -w -fno-strict-aliasing -fwrapv)
    set_source_files_properties(${DAS_ROOT}/src/builtin/module_builtin_ast_serialize.cpp PROPERTIES COMPILE_FLAGS "-fexceptions")
    if (UNIX AND NOT APPLE)
        target_link_libraries(dascript PUBLIC ${CMAKE_DL_LIBS})
    endif()
endif()

file(GLOB DAS_GLUE_FILES ${DAS_SOURCE_ROOT}/src/das/*.cpp ${DAS_SOURCE_ROOT}/src/das/test/*.cpp)

set(DAS_EMBEDDED_DASLIB
    algorithm apply archive array_boost ast ast_boost builtin contracts jobque_boost macro_boost quote rtti
    strings_boost templates templates_boost
)
if (NOT (ANDROID OR IOS OR EMSCRIPTEN OR VITA OR NINTENDO_SWITCH))
    list(APPEND DAS_EMBEDDED_DASLIB
        apply_in_context cmp constant_expression dap debug debug_eval debugger defer enum_trait fio json json_boost
        match match_solver math_bits network option result static_let typemacro_boost utf8_utils
    )
endif()
list(TRANSFORM DAS_EMBEDDED_DASLIB PREPEND "${DAS_ROOT}/daslib/")
list(TRANSFORM DAS_EMBEDDED_DASLIB APPEND ".das")
cmrc_add_resource_library(
    das_daslib
    ALIAS akhenaten::das_daslib
    NAMESPACE akhenaten_das
    WHENCE ${DAS_ROOT}
    ${DAS_EMBEDDED_DASLIB}
)

set(DAS_GAME_SCRIPTS_FOLDER ${DAS_SOURCE_ROOT}/src/scripts)
file(GLOB_RECURSE DAS_GAME_SCRIPTS CONFIGURE_DEPENDS "${DAS_GAME_SCRIPTS_FOLDER}/*.das")
cmrc_add_resource_library(
    das_game_scripts
    ALIAS akhenaten::das_game_scripts
    NAMESPACE akhenaten_das_scripts
    WHENCE ${DAS_GAME_SCRIPTS_FOLDER}
    ${DAS_GAME_SCRIPTS}
)
