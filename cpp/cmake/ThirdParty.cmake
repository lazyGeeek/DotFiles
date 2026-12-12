# Uses the libraries prepared by thirdparty/build_dependencies.py:
#   thirdparty/include  headers
#   thirdparty/libs     libraries to link
#   thirdparty/bins     shared libraries, copied next to the built binaries

function(link_thirdparty target)
    set(root "${CMAKE_SOURCE_DIR}/thirdparty")

    target_include_directories(${target} SYSTEM PUBLIC "${root}/include")

    file(GLOB_RECURSE libraries CONFIGURE_DEPENDS
        "${root}/libs/*.lib" "${root}/libs/*.a" "${root}/libs/*.dylib"
        "${root}/libs/*.so" "${root}/libs/*.so.*")
    target_link_libraries(${target} PUBLIC ${libraries})

    file(GLOB_RECURSE runtime_files CONFIGURE_DEPENDS
        "${root}/bins/*.dll" "${root}/bins/*.pdb" "${root}/bins/*.dylib"
        "${root}/bins/*.so" "${root}/bins/*.so.*")
    foreach(file IN LISTS runtime_files)
        # On Unix, shared libraries are linked directly. Windows uses .lib files.
        if(UNIX)
            target_link_libraries(${target} PUBLIC "${file}")
        endif()
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "${file}" "$<TARGET_FILE_DIR:${target}>"
            VERBATIM)
    endforeach()
endfunction()
