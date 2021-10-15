cmake_minimum_required(VERSION 2.8)

# Set variables
set(PROJECT_NAME lcs)
set(PROJECT_LANGUAGE C CXX CUDA)
set(PROJECT_HEADERS ${CMAKE_CURRENT_SOURCE_DIR}/lcs.h)
set(PROJECT_DEPS pybind11::module ${CUDA_LIBS})
set(PYBIND11_MODULE_NAME py${PROJECT_NAME})
set(CMAKE_PYLIB_PREFIX_PATH /usr/local/lib CACHE STRING "Installation for python shared library directory")
set(CMAKE_PYMOD_PREFIX_PATH ${Python_SITELIB} CACHE STRING "Installation for python dist package directory")

# Compile setting
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -Wall -fPIC")
set(CMAKE_C_FLAGS_RELEASE "-O3")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -fPIC -std=c++11")
set(CMAKE_CXX_FLAGS_RELEASE "-O3")

# Set default build option
if(NOT CMAKE_BUILD_TYPE)
	set(CMAKE_BUILD_TYPE Release)
endif()

if(NOT BUILD_SHARED_LIBS)
	set(BUILD_SHARED_LIBS OFF)
endif()

# Set project
project(${PROJECT_NAME} ${PROJECT_LANGUAGE})

# Add definition
if(CMAKE_BUILD_TYPE MATCHES Debug)
	add_definitions(-DDEBUG)
endif()

# Include directory
include_directories(${CMAKE_CURRENT_SOURCE_DIR})

# Set file list
file(GLOB PROJECT_SRCS
	${CMAKE_CURRENT_SOURCE_DIR}/*.c
	${CMAKE_CURRENT_SOURCE_DIR}/*.cpp
	${CMAKE_CURRENT_SOURCE_DIR}/*.cu
	)

# Set pybind11 module list
file(GLOB PYBIND11_MODULE_SRCS
	${CMAKE_CURRENT_SOURCE_DIR}/*.cxx
	)

# Build library
add_library(${PROJECT_NAME} ${PROJECT_SRCS})
set_target_properties(${PROJECT_NAME}
	PROPERTIES
	OUTPUT_NAME ${PROJECT_NAME}
	PREFIX "lib"
	)

target_link_libraries(${PROJECT_NAME} ${PROJECT_DEPS})
if(${BUILD_SHARED_LIBS})
	target_link_libraries(${PROJECT_NAME} ${PROJECT_DEPS})
endif()

# Build pybind11 module
set(PROJECT_DEPS ${PROJECT_NAME} ${PROJECT_DEPS})
pybind11_add_module(${PYBIND11_MODULE_NAME} ${PYBIND11_MODULE_SRCS})
target_link_libraries(${PYBIND11_MODULE_NAME} PRIVATE ${PROJECT_NAME})

# Install
install(TARGETS ${PROJECT_NAME}
	RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}/bin"
	ARCHIVE DESTINATION "${CMAKE_INSTALL_PREFIX}/lib"
	LIBRARY DESTINATION "${CMAKE_INSTALL_PREFIX}/lib"
	PUBLIC_HEADER DESTINATION "${CMAKE_INSTALL_PREFIX}/include"
	)
install(FILES ${PROJECT_HEADERS}
	DESTINATION "${CMAKE_INSTALL_PREFIX}/include"
	)

install(TARGETS ${PYBIND11_MODULE_NAME} DESTINATION "${CMAKE_INSTALL_PREFIX}/lib")

# Install library to system for python module
install(TARGETS ${PROJECT_NAME}
	ARCHIVE DESTINATION "${CMAKE_PYLIB_PREFIX_PATH}"
	LIBRARY DESTINATION "${CMAKE_PYLIB_PREFIX_PATH}"
	)
install(TARGETS ${PYBIND11_MODULE_NAME} DESTINATION "${CMAKE_PYMOD_PREFIX_PATH}")
