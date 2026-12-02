add_library(vg_validation STATIC vg_validation.c)
target_include_directories(vg_validation PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
target_compile_features(vg_validation PUBLIC c_std_17)
target_compile_options(vg_validation PRIVATE -Wall -Wextra -Wpedantic)
