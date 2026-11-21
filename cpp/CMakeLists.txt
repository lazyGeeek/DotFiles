cmake_minimum_required(VERSION 3.27)

set(CMAKE_POLICY_DEFAULT_CMP0077 NEW)
set(CMAKE_POLICY_DEFAULT_CMP0135 NEW)

# Fail before compiler detection when the selected build tool is unavailable.
if(CMAKE_GENERATOR MATCHES "^Ninja")
    find_program(CMAKE_MAKE_PROGRAM NAMES ninja ninja-build REQUIRED
        DOC "Ninja is required by the selected generator; install Ninja or choose another generator")
endif()

if(NOT DEFINED CMAKE_CXX_COMPILER)
    find_program(CMAKE_CXX_COMPILER NAMES clang++ REQUIRED
        DOC "Clang C++ compiler; install Clang and add clang++ to PATH")
endif()

project(Project LANGUAGES CXX)

if(NOT CMAKE_CXX_COMPILER_ID MATCHES "^(Clang|AppleClang)$")
    message(FATAL_ERROR "This project requires Clang, but ${CMAKE_CXX_COMPILER_ID} was selected (${CMAKE_CXX_COMPILER}). Configure a fresh build directory with -DCMAKE_CXX_COMPILER=clang++.")
endif()

if(NOT CMAKE_CONFIGURATION_TYPES AND NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()
set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS Debug Release)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

if(CMAKE_BUILD_TYPE STREQUAL "Debug" OR "Debug" IN_LIST CMAKE_CONFIGURATION_TYPES)
    find_program(CLANG_TIDY_EXECUTABLE NAMES clang-tidy
        clang-tidy-22 clang-tidy-21 clang-tidy-20 clang-tidy-19 clang-tidy-18)
    if(NOT CLANG_TIDY_EXECUTABLE OR NOT EXISTS "${CLANG_TIDY_EXECUTABLE}")
        message(FATAL_ERROR "clang-tidy is required for Debug builds but was not found. Install clang-tidy and add it to PATH, or set CLANG_TIDY_EXECUTABLE to its full path.")
    endif()
    execute_process(COMMAND "${CLANG_TIDY_EXECUTABLE}" --version
        RESULT_VARIABLE CLANG_TIDY_RESULT OUTPUT_QUIET ERROR_QUIET)
    if(NOT CLANG_TIDY_RESULT EQUAL 0)
        message(FATAL_ERROR "clang-tidy could not run: ${CLANG_TIDY_EXECUTABLE}. Check the executable and its runtime dependencies.")
    endif()
    # Generator expressions in CXX_CLANG_TIDY require CMake 3.27 or newer.
    set(CMAKE_CXX_CLANG_TIDY "$<$<CONFIG:Debug>:${CLANG_TIDY_EXECUTABLE};--warnings-as-errors=*>")
endif()

set(DEBUG_INSTRUMENTATION_FLAGS
    -fsanitize=address,undefined
    -fno-omit-frame-pointer
    -fno-sanitize-recover=all
    --coverage)

# Probe the compiler AND linker, so missing sanitizer/coverage runtimes fail at configure time.
if(CMAKE_BUILD_TYPE STREQUAL "Debug" OR "Debug" IN_LIST CMAKE_CONFIGURATION_TYPES)
    if(MSVC)
        message(FATAL_ERROR "Debug builds require Clang with ASan, UBSan and --coverage support. Install a supported Clang toolchain with the required runtimes.")
    endif()
    include(CheckCXXSourceCompiles)
    include(CMakePushCheckState)
    cmake_push_check_state(RESET)
    string(JOIN " " CMAKE_REQUIRED_FLAGS ${DEBUG_INSTRUMENTATION_FLAGS})
    set(CMAKE_REQUIRED_LINK_OPTIONS ${DEBUG_INSTRUMENTATION_FLAGS})
    unset(PROJECT_INSTRUMENTATION_SUPPORTED CACHE)
    check_cxx_source_compiles("int main() { return 0; }" PROJECT_INSTRUMENTATION_SUPPORTED)
    cmake_pop_check_state()
    if(NOT PROJECT_INSTRUMENTATION_SUPPORTED)
        message(FATAL_ERROR "The compiler could not compile and link with ${DEBUG_INSTRUMENTATION_FLAGS}. Install the matching sanitizer/coverage runtimes for ${CMAKE_CXX_COMPILER}. ASan, UBSan and coverage are required for Debug builds. See the CMake configure log for the compiler error.")
    endif()
endif()

string(TOLOWER "${CMAKE_SYSTEM_NAME}" OS)
string(TOLOWER "${CMAKE_SYSTEM_PROCESSOR}" ARCH)
set(BIN_ROOT "${CMAKE_SOURCE_DIR}/bin/${ARCH}/${OS}")
# Generator expressions work for both single- and multi-configuration generators.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${BIN_ROOT}/$<CONFIG>")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${BIN_ROOT}/$<CONFIG>")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${BIN_ROOT}/$<CONFIG>")
set(CMAKE_WINDOWS_EXPORT_ALL_SYMBOLS ON)

file(GLOB_RECURSE PROJECT_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp")
file(GLOB_RECURSE PROJECT_HEADERS CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/include/*.hpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/include/*.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/include/*.inl")

add_executable(Project ${PROJECT_SOURCES} ${PROJECT_HEADERS})
# To build a shared library instead, replace add_executable with:
# add_library(Project SHARED ${PROJECT_SOURCES} ${PROJECT_HEADERS})
target_compile_features(Project PRIVATE cxx_std_23)
target_include_directories(Project PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_include_directories(Project SYSTEM PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/include")

if(MSVC)
    # Windows warning level (uncomment to enable):
    # target_compile_options(Project PRIVATE /W4)
    target_compile_options(Project PRIVATE /WX)
else()
    target_compile_options(Project PRIVATE -Wall -Wextra -Wconversion -Wshadow -Werror)
endif()
foreach(flag IN LISTS DEBUG_INSTRUMENTATION_FLAGS)
    target_compile_options(Project PRIVATE "$<$<CONFIG:Debug>:${flag}>")
    target_link_options(Project PRIVATE "$<$<CONFIG:Debug>:${flag}>")
endforeach()

file(GLOB_RECURSE THIRD_PARTY_LIBRARIES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libs/*.lib"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libs/*.a"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libs/*.dylib"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libs/*.so"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libs/*.so.*")
file(GLOB_RECURSE THIRD_PARTY_RUNTIME_FILES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/bins/*.dll"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/bins/*.pdb"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/bins/*.so"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/bins/*.so.*"
    "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/bins/*.dylib")
foreach(library IN LISTS THIRD_PARTY_LIBRARIES)
    target_link_libraries(Project PRIVATE "${library}")
endforeach()
foreach(runtime IN LISTS THIRD_PARTY_RUNTIME_FILES)
    if(UNIX AND runtime MATCHES "\\.(so(\\.[0-9.]+)?|dylib)$")
        target_link_libraries(Project PRIVATE "${runtime}")
    endif()
    add_custom_command(TARGET Project POST_BUILD
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${runtime}" "$<TARGET_FILE_DIR:Project>"
        VERBATIM)
endforeach()

source_group(TREE "${CMAKE_CURRENT_SOURCE_DIR}" FILES ${PROJECT_SOURCES} ${PROJECT_HEADERS})

option(BUILD_TESTING "Build tests from the tests directory" OFF)
if(BUILD_TESTING)
    if(NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/CMakeLists.txt")
        message(FATAL_ERROR "BUILD_TESTING is ON, but tests/CMakeLists.txt does not exist. Add a test project or set BUILD_TESTING=OFF.")
    endif()
    enable_testing()
    add_subdirectory(tests)
endif()

