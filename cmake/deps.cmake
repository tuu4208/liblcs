# Project Dependences Configuration

# Backup and set build type to release
set(CMAKE_BUILD_TYPE_BAK ${CMAKE_BUILD_TYPE})
set(CMAKE_BUILD_TYPE Release)

# Include subdirectories
include_directories(${DEPS_PATHS})

set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} ${CMAKE_CURRENT_SOURCE_DIR}/cmake)

# Find CUDA
set(CUDA_STATIC OFF CACHE BOOL "Using CUDA static linking library")
find_package(CUDA REQUIRED)
include_directories(${CUDA_INCLUDE_DIRS})

# Find python & pybind11
find_package(Python COMPONENTS Interpreter Development REQUIRED)
find_package(pybind11 CONFIG REQUIRED)
include_directories(${Python_INCLUDE_DIRS})

# Add subdirectory
foreach(DEPS_PATH ${DEPS_PATHS})
	add_subdirectory(${DEPS_PATH})
endforeach()

# Restore origin build type
set(CMAKE_BUILD_TYPE ${CMAKE_BUILD_TYPE_BAK})

