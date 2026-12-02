cmake_minimum_required(VERSION 3.22)
project(vibecodegram_server_cpp VERSION 0.1.0 LANGUAGES C CXX)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Boost 1.74 REQUIRED)
find_package(PostgreSQL REQUIRED)
find_package(Threads REQUIRED)

add_subdirectory(../shared/c shared-c)

add_executable(vibecodegram-api src/main.cpp)
target_link_libraries(vibecodegram-api PRIVATE
    vg_validation
    PostgreSQL::PostgreSQL
    Threads::Threads
)
target_compile_definitions(vibecodegram-api PRIVATE BOOST_ERROR_CODE_HEADER_ONLY)
target_compile_options(vibecodegram-api PRIVATE
    -Wall -Wextra -Wpedantic -Wconversion -Wshadow
)

include(CTest)
if(BUILD_TESTING)
    add_executable(vg_validation_test tests/validation_test.c)
    target_link_libraries(vg_validation_test PRIVATE vg_validation)
    add_test(NAME username_validation COMMAND vg_validation_test)
endif()

install(TARGETS vibecodegram-api RUNTIME DESTINATION bin)
