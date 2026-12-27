function(akhenaten_build_dependency name)
    file(SHA256 "${${name}_BUILD_SCRIPT}" script)
    get_property(previous GLOBAL PROPERTY AKHENATEN_DEPENDENCY_KEY)
    string(SHA256 key "${previous};${script};${${name}_BUILD_CMAKE_ARGS};${CMAKE_GENERATOR};${CMAKE_C_COMPILER};${CMAKE_C_COMPILER_VERSION}")
    set_property(GLOBAL PROPERTY AKHENATEN_DEPENDENCY_KEY "${key}")

    set(stamp "${${name}_INSTALL_DIR}/built.txt")
    set(built "")
    if(EXISTS "${stamp}")
        file(READ "${stamp}" built)
    endif()
    if(built STREQUAL key)
        message(STATUS "${name}: already built, delete ${${name}_INSTALL_DIR} to build it again")
        return()
    endif()

    set(environment "")
    if(MSVC)
        set(environment ${CMAKE_COMMAND} -E env "CL=/MP $ENV{CL}")
    endif()

    file(REMOVE "${stamp}")
    execute_process(
        COMMAND ${environment} ${CMAKE_COMMAND} ${${name}_BUILD_CMAKE_ARGS} -P ${${name}_BUILD_SCRIPT}
        WORKING_DIRECTORY ${${name}_BUILD_BASE_DIR}
        RESULT_VARIABLE result
    )
    if(result EQUAL 0)
        file(WRITE "${stamp}" "${key}")
    endif()
endfunction()
