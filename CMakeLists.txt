cmake_minimum_required(VERSION 3.25)
project(SkyMP-MagicLauncher VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(MAGICLAUNCHER_BUILD_TESTS "Build unit tests" ON)

add_library(magiclauncher_core STATIC
  src/core/Version.cpp
)
target_include_directories(magiclauncher_core PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_compile_definitions(magiclauncher_core PUBLIC
  MAGICLAUNCHER_VERSION="${PROJECT_VERSION}"
)

add_executable(magiclauncher
  src/app/main.cpp
)
target_link_libraries(magiclauncher PRIVATE magiclauncher_core)

# Stage Release/RelWithDebInfo outputs for Inno Setup (optional convenience target).
add_custom_target(stage_installer_payload
  COMMAND ${CMAKE_COMMAND} -E make_directory "${CMAKE_SOURCE_DIR}/installer/payload"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          "$<TARGET_FILE:magiclauncher>"
          "${CMAKE_SOURCE_DIR}/installer/payload/"
  DEPENDS magiclauncher
  COMMENT "Staging magiclauncher.exe into installer/payload for Inno Setup"
)

install(TARGETS magiclauncher RUNTIME DESTINATION bin)
