cmake_minimum_required(VERSION 3.20)

if (NOT DAS_REPO)
    message(FATAL_ERROR "usage: cmake -DDAS_REPO=<folder of our daScript repository> -P cmake/SyncDaScript.cmake")
endif()

find_package(Git 2.25 REQUIRED)

set(DAS_FOLDER src/das/dascript)
set(DAS_FORK_FILES
    LICENSE FORK.md
    include
    src/ast src/builtin src/hal src/misc src/parser src/runtime src/simulate
    3rdparty/fast_float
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
get_filename_component(DAS_REPO "${DAS_REPO}" ABSOLUTE)
if (NOT IS_DIRECTORY "${DAS_REPO}")
    message(FATAL_ERROR "no folder ${DAS_REPO}")
endif()

git(${ROOT} changes status --short --untracked-files=all -- ${DAS_FOLDER})
if (changes)
    message(FATAL_ERROR "${DAS_FOLDER} has uncommitted changes, commit or drop these first:\n${changes}")
endif()
git(${DAS_REPO} changes status --short --untracked-files=no)
if (changes)
    message(FATAL_ERROR "${DAS_REPO} has uncommitted changes, commit or drop these first:\n${changes}")
endif()

file(STRINGS "${ROOT}/${DAS_FOLDER}/REVISION" SYNCED LIMIT_COUNT 1)
git(${DAS_REPO} BRANCH symbolic-ref --short HEAD)
execute_process(
    COMMAND ${GIT_EXECUTABLE} merge-base --is-ancestor ${SYNCED} HEAD
    WORKING_DIRECTORY ${DAS_REPO}
    RESULT_VARIABLE result
    ERROR_QUIET
)
if (NOT result EQUAL 0)
    message(FATAL_ERROR "the branch ${BRANCH} of ${DAS_REPO} does not contain ${SYNCED}, the last synced commit")
endif()

git(${ROOT} WORK rev-parse --git-path dascript-sync)
get_filename_component(WORK "${WORK}" ABSOLUTE BASE_DIR "${ROOT}")
file(REMOVE_RECURSE "${WORK}")
file(MAKE_DIRECTORY "${WORK}")

git(${ROOT} LAST_SYNC log -1 --format=%H -- ${DAS_FOLDER}/REVISION)
set(GAME_EDITS ${LAST_SYNC} HEAD -- ${DAS_FOLDER} ${DAS_LOCAL_FILES} ":(exclude)${DAS_FOLDER}/REVISION")
git(${ROOT} edited diff --name-only --no-renames ${GAME_EDITS})
if (edited)
    string(REPLACE "\n" ";" edited "${edited}")
    set(ENV{GIT_INDEX_FILE} "${WORK}/index")
    git(${DAS_REPO} ignored read-tree ${SYNCED})
    foreach (file IN LISTS edited)
        string(REPLACE "${DAS_FOLDER}/" "" das_file "${file}")
        git(${ROOT} in_game ls-tree HEAD -- ${file})
        if (NOT in_game)
            git(${DAS_REPO} ignored update-index --force-remove ${das_file})
            continue()
        endif()
        execute_process(
            COMMAND ${GIT_EXECUTABLE} -C "${ROOT}" cat-file blob "HEAD:${file}"
            COMMAND ${GIT_EXECUTABLE} -C "${DAS_REPO}" hash-object -w --stdin
            RESULTS_VARIABLE results
            OUTPUT_VARIABLE blob
            OUTPUT_STRIP_TRAILING_WHITESPACE
        )
        if (NOT results STREQUAL "0;0")
            message(FATAL_ERROR "cannot copy ${file} to ${DAS_REPO}")
        endif()
        git(${DAS_REPO} mode ls-files --stage -- ${das_file})
        string(SUBSTRING "${mode}100644" 0 6 mode)
        git(${DAS_REPO} ignored update-index --add --cacheinfo ${mode},${blob},${das_file})
    endforeach()
    git(${DAS_REPO} TREE write-tree)
    unset(ENV{GIT_INDEX_FILE})

    git(${ROOT} subjects log --reverse --no-merges "--format=- %s" ${LAST_SYNC}..HEAD -- ${DAS_FOLDER} ${DAS_LOCAL_FILES})
    git(${ROOT} date log -1 --format=%cI ${LAST_SYNC}..HEAD -- ${DAS_FOLDER} ${DAS_LOCAL_FILES})
    file(WRITE "${WORK}/message" "Changes made in Akhenaten\n\n${subjects}\n")
    set(ENV{GIT_AUTHOR_DATE} "${date}")
    set(ENV{GIT_COMMITTER_DATE} "${date}")
    git(${DAS_REPO} COMMIT commit-tree ${TREE} -p ${SYNCED} -F "${WORK}/message")
    unset(ENV{GIT_AUTHOR_DATE})
    unset(ENV{GIT_COMMITTER_DATE})
    execute_process(
        COMMAND ${GIT_EXECUTABLE} merge -q --no-edit ${COMMIT}
        WORKING_DIRECTORY ${DAS_REPO}
        RESULT_VARIABLE result
        OUTPUT_VARIABLE output
        ERROR_VARIABLE output
    )
    if (NOT result EQUAL 0)
        message(FATAL_ERROR
            "the edits of ${DAS_FOLDER} conflict with ${DAS_REPO}: resolve the merge there, commit it and run this again\n"
            "${output}")
    endif()
    list(JOIN edited "\n" edited)
    message(STATUS "taken from ${DAS_FOLDER} into the branch ${BRANCH} of ${DAS_REPO}:\n${edited}")
endif()

set(WORK_FOLDER "${WORK}/tree/${DAS_FOLDER}")
file(MAKE_DIRECTORY "${WORK_FOLDER}")

git(${WORK} ignored init -q)
git(${WORK} ignored config core.autocrlf false)
git(${WORK} ignored config core.safecrlf false)
git(${WORK} ignored config core.fileMode false)
git(${WORK} ignored config core.longpaths true)
file(WRITE "${WORK}/.git/info/attributes" "* text=auto eol=lf\n")

git(${WORK} ignored -c protocol.version=2 fetch -q --depth=1 --no-tags "${DAS_REPO}" HEAD)
git(${WORK} REVISION rev-parse "FETCH_HEAD^{commit}")
git(${WORK_FOLDER} ignored "--git-dir=${WORK}/.git" "--work-tree=${WORK_FOLDER}"
    checkout -q ${REVISION} -- ${DAS_FORK_FILES})
file(WRITE "${WORK_FOLDER}/REVISION" "${REVISION}\n")

set(IN_TREE "--git-dir=${WORK}/.git" "--work-tree=${WORK}/tree")
git(${WORK}/tree ignored ${IN_TREE} read-tree --empty)
git(${WORK}/tree ignored ${IN_TREE} add -A -f .)
git(${WORK}/tree TREE ${IN_TREE} write-tree)
git(${WORK} COMMIT -c user.name=dascript -c user.email=dascript commit-tree ${TREE} -m ${REVISION})
git(${WORK} ignored update-ref refs/heads/dascript-sync ${COMMIT})

git(${ROOT} ignored -c gc.auto=0 fetch -q --no-tags "${WORK}" refs/heads/dascript-sync)
git(${ROOT} ignored restore --source=${COMMIT} --staged --worktree -- ${DAS_FOLDER} ${DAS_LOCAL_FILES})
file(REMOVE_RECURSE "${WORK}")

git(${ROOT} changes status --short -- ${DAS_FOLDER})
if (changes)
    message(STATUS "${DAS_FOLDER} is at ${REVISION}, staged and ready to commit:\n${changes}")
else()
    message(STATUS "${DAS_FOLDER} is already at ${REVISION}")
endif()
