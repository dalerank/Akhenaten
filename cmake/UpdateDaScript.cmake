cmake_minimum_required(VERSION 3.20)

if (NOT DAS_REPO OR NOT DAS_REF)
    message(FATAL_ERROR
        "usage: cmake -DDAS_REPO=<path or URL of the daScript fork> -DDAS_REF=<branch, tag or full commit hash> "
        "-P cmake/UpdateDaScript.cmake")
endif()

find_package(Git 2.25 REQUIRED)

set(DAS_FOLDER src/das/dascript)
set(DAS_FORK_FILES
    LICENSE FORK.md
    include
    src/ast src/builtin src/hal src/misc src/parser src/runtime src/simulate
    3rdparty/fmt/LICENSE 3rdparty/fmt/include
    3rdparty/uriparser/COPYING 3rdparty/uriparser/include 3rdparty/uriparser/src
    daslib
    ":(exclude)include/*.md"
    ":(exclude)src/*.md"
    ":(exclude)src/*.das"
    ":(exclude)src/misc/alloc_tracker_overrides.cpp"
    ":(exclude)src/misc/aot_stub.cpp"
    ":(exclude)3rdparty/uriparser/src/*.in"
    ":(exclude)daslib/*.md"
    ":(exclude)daslib/*.LICENSE"
    ":(exclude)daslib/.lint_config"
)
set(DAS_LOCAL_FILES
    ":(exclude)${DAS_FOLDER}/CLAUDE.md"
    ":(exclude)${DAS_FOLDER}/.clang-format"
)

function(git folder output_variable)
    execute_process(
        COMMAND ${GIT_EXECUTABLE} ${ARGN}
        WORKING_DIRECTORY ${folder}
        RESULT_VARIABLE result
        OUTPUT_VARIABLE output
        ERROR_VARIABLE error
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    if (NOT result EQUAL 0)
        list(JOIN ARGN " " command)
        message(FATAL_ERROR "git ${command}\n${error}")
    endif()
    set(${output_variable} "${output}" PARENT_SCOPE)
endfunction()

get_filename_component(ROOT "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
get_filename_component(DAS_REPO_FOLDER "${DAS_REPO}" ABSOLUTE)
if (IS_DIRECTORY "${DAS_REPO_FOLDER}")
    set(DAS_REPO "${DAS_REPO_FOLDER}")
endif()

git(${ROOT} changes status --short --untracked-files=all -- ${DAS_FOLDER})
if (changes)
    message(FATAL_ERROR
        "${DAS_FOLDER} has uncommitted changes, nothing was updated. "
        "Edits belong in the fork repository; commit or drop these first:\n${changes}")
endif()

git(${ROOT} WORK rev-parse --git-path dascript-update)
get_filename_component(WORK "${WORK}" ABSOLUTE BASE_DIR "${ROOT}")
file(REMOVE_RECURSE "${WORK}")
set(WORK_FOLDER "${WORK}/tree/${DAS_FOLDER}")
file(MAKE_DIRECTORY "${WORK_FOLDER}")

git(${WORK} ignored init -q)
git(${WORK} ignored config core.autocrlf false)
git(${WORK} ignored config core.safecrlf false)
git(${WORK} ignored config core.fileMode false)
git(${WORK} ignored config core.longpaths true)
file(WRITE "${WORK}/.git/info/attributes" "* text=auto eol=lf\n")

git(${WORK} ignored -c protocol.version=2 fetch -q --depth=1 --no-tags "${DAS_REPO}" "${DAS_REF}")
git(${WORK} REVISION rev-parse "FETCH_HEAD^{commit}")
git(${WORK_FOLDER} ignored "--git-dir=${WORK}/.git" "--work-tree=${WORK_FOLDER}"
    checkout -q ${REVISION} -- ${DAS_FORK_FILES})
file(WRITE "${WORK_FOLDER}/REVISION" "${REVISION}\n")

set(IN_TREE "--git-dir=${WORK}/.git" "--work-tree=${WORK}/tree")
git(${WORK}/tree ignored ${IN_TREE} read-tree --empty)
git(${WORK}/tree ignored ${IN_TREE} add -A -f .)
git(${WORK}/tree TREE ${IN_TREE} write-tree)
git(${WORK} COMMIT -c user.name=dascript -c user.email=dascript commit-tree ${TREE} -m ${REVISION})
git(${WORK} ignored update-ref refs/heads/dascript-update ${COMMIT})

git(${ROOT} ignored -c gc.auto=0 fetch -q --no-tags "${WORK}" refs/heads/dascript-update)
git(${ROOT} ignored restore --source=${COMMIT} --staged --worktree -- ${DAS_FOLDER} ${DAS_LOCAL_FILES})
file(REMOVE_RECURSE "${WORK}")

git(${ROOT} changes status --short -- ${DAS_FOLDER})
if (changes)
    message(STATUS "${DAS_FOLDER} is at ${REVISION}, staged and ready to commit:\n${changes}")
else()
    message(STATUS "${DAS_FOLDER} is already at ${REVISION}")
endif()
