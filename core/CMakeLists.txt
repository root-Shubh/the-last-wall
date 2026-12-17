cmake_minimum_required(VERSION 3.16)
project(tlw_core LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# The portable rules library: no engine dependencies. Unreal wraps it in a module (SVTLW-108).
add_library(tlw_core STATIC src/big_num.cpp src/damage.cpp src/economy.cpp src/godot_random.cpp)
target_include_directories(tlw_core PUBLIC include)
if(MSVC)
  target_compile_options(tlw_core PRIVATE /W4)
else()
  target_compile_options(tlw_core PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()

enable_testing()
foreach(name test_big_num test_damage test_economy)
  add_executable(${name} tests/${name}.cpp)
  target_link_libraries(${name} PRIVATE tlw_core)
  add_test(NAME ${name} COMMAND ${name})
endforeach()
target_compile_definitions(test_economy PRIVATE
  TLW_PARITY_TABLE="${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures/economy_parity.csv")
