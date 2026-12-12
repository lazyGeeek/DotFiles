cmake_minimum_required(VERSION 3.27)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

# Must run before project(), which is where CMake detects the compiler.
include(CheckTools)
check_build_tools()

project(Project LANGUAGES CXX)

check_compiler()

# ---- Options -----------------------------------------------------------------
# Normally set by the presets in CMakePresets.json.

option(BUILD_TESTING "Build the unit tests" OFF)
option(ENABLE_ASAN "Build with ASan and UBSan" OFF)
option(ENABLE_TSAN "Build with TSan" OFF)
option(ENABLE_COVERAGE "Build with coverage instrumentation" OFF)

if(NOT CMAKE_CONFIGURATION_TYPES AND NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()

# ---- Global settings ---------------------------------------------------------

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_WINDOWS_EXPORT_ALL_SYMBOLS ON)

include(OutputDirectories)
include(ProjectOptions)
include(ThirdParty)

# ---- Targets -----------------------------------------------------------------

file(GLOB_RECURSE PROJECT_SOURCES CONFIGURE_DEPENDS "src/*.cpp")
file(GLOB_RECURSE PROJECT_HEADERS CONFIGURE_DEPENDS
    "include/*.hpp" "include/*.h" "include/*.inl")
list(REMOVE_ITEM PROJECT_SOURCES "${CMAKE_CURRENT_SOURCE_DIR}/src/main.cpp")
if(NOT PROJECT_SOURCES)
    message(FATAL_ERROR "Add at least one .cpp file to src/ besides main.cpp.")
endif()

# All code except main() is in a library, so the application and the unit tests
# can both link to it. Replace SHARED with STATIC to build a shared library.
# add_library(ProjectLib SHARED ${PROJECT_SOURCES} ${PROJECT_HEADERS})
target_include_directories(ProjectLib PUBLIC "include")
set_project_options(ProjectLib)
link_thirdparty(ProjectLib)

add_executable(Project "src/main.cpp")
target_link_libraries(Project PRIVATE ProjectLib)
set_project_options(Project)

source_group(TREE "${CMAKE_CURRENT_SOURCE_DIR}"
    FILES ${PROJECT_SOURCES} ${PROJECT_HEADERS})

# ---- Tests -------------------------------------------------------------------

if(BUILD_TESTING)
    enable_testing()
    add_subdirectory(tests)
endif()
