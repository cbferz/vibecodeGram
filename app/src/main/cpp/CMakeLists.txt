cmake_minimum_required(VERSION 3.22.1)
project(vibecodegram_native LANGUAGES C CXX)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(vg_validation STATIC
    ../../../../shared/c/vg_validation.c
)
target_include_directories(vg_validation PUBLIC
    ../../../../shared/c
)

add_library(vibecodegram_native SHARED
    native_engine.cpp
    native_core.cpp
)
target_link_libraries(vibecodegram_native PRIVATE vg_validation)
target_compile_options(vibecodegram_native PRIVATE -Wall -Wextra -Wpedantic)
