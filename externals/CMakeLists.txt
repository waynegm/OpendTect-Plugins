cmake_minimum_required(VERSION 3.15)
project(dependencies)

set(EXTERNALS_INSTALL_DIR "${CMAKE_BINARY_DIR}/externals-install" CACHE PATH "External dependencies install prefix")

macro( add_cmake_args )

    # Sub-builds must search the already-built externals before the conda env
    # (conda's proj-config does find_dependency(TIFF), which would otherwise
    # pick up the system libtiff).  '|' avoids splitting the CMAKE_ARGS list;
    # each ExternalProject converts it back via LIST_SEPARATOR.
    set( _externals_prefix "${EXTERNALS_INSTALL_DIR}|${CMAKE_PREFIX_PATH}" )

    list( APPEND CMAKE_ARGS
	"-DCMAKE_INSTALL_PREFIX:PATH=${EXTERNALS_INSTALL_DIR}"
	"-DCMAKE_PREFIX_PATH:PATH=${_externals_prefix}"
	"-DCMAKE_INSTALL_INCLUDEDIR:PATH=${EXTERNALS_INSTALL_DIR}/include"
	"-DCMAKE_TOOLCHAIN_FILE:PATH=${CMAKE_TOOLCHAIN_FILE}"
	"-DCMAKE_C_COMPILER=${CMAKE_C_COMPILER}"
	"-DCMAKE_CXX_COMPILER=${CMAKE_CXX_COMPILER}"
	"-DCMAKE_MAKE_PROGRAM=${CMAKE_MAKE_PROGRAM}"
    )

    if ( DEFINED CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES )
	list( APPEND CMAKE_ARGS "-DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}" )
    endif()

endmacro(add_cmake_args)

add_subdirectory(libtiff)
add_subdirectory(geotiff)
add_subdirectory(gpkgio)


