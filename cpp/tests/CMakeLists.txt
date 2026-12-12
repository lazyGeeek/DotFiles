include(FetchContent)
include(GoogleTest)

# Uses an installed GoogleTest if there is one, otherwise downloads it.
set(INSTALL_GTEST OFF)
set(gtest_force_shared_crt ON) # Use the same MSVC runtime as the project.
FetchContent_Declare(googletest
    URL https://github.com/google/googletest/releases/download/v1.17.0/googletest-1.17.0.tar.gz
    URL_HASH SHA256=65fab701d9829d38cb77c14acdc431d2108bfdbf8979e40eb8ae567edf10b27c
    DOWNLOAD_EXTRACT_TIMESTAMP OFF
    SYSTEM
    FIND_PACKAGE_ARGS NAMES GTest)
FetchContent_MakeAvailable(googletest)

file(GLOB_RECURSE TEST_SOURCES CONFIGURE_DEPENDS "*.cpp")

add_executable(project_tests ${TEST_SOURCES})
target_link_libraries(project_tests PRIVATE ProjectLib GTest::gtest_main)
set_project_options(project_tests)

gtest_discover_tests(project_tests)
