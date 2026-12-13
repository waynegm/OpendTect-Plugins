cmake_minimum_required(VERSION 3.15)
project(dependencies)
include(ExternalProject)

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
	"-DCMAKE_TOOLCHAIN_FILE:PATH=${CMAKE_TOOLCHAIN_FILE}"
	"-DCMAKE_C_COMPILER=${CMAKE_C_COMPILER}"
	"-DCMAKE_CXX_COMPILER=${CMAKE_CXX_COMPILER}"
	"-DCMAKE_MAKE_PROGRAM=${CMAKE_MAKE_PROGRAM}"
    )

    if ( DEFINED CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES )
	list( APPEND CMAKE_ARGS "-DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}" )
    endif()

endmacro(add_cmake_args)

#-- codec-free libtiff ---------------------------------------------------------
# Static: the plugin directory of a user install is not on the Windows DLL
# search path, so any *.dll dependency shipped next to the plugin cannot be
# resolved at load time.  Linking these in removes the load-time dependency.
set( CMAKE_ARGS "" )
add_cmake_args()
list(APPEND CMAKE_ARGS
    "-DBUILD_SHARED_LIBS:option=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE:bool=ON"
    "-Dtiff-tools:option=OFF"
    "-Dtiff-tests:option=OFF"
    "-Dtiff-contrib:option=OFF"
    "-Dtiff-docs:option=OFF"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-Dzlib=OFF"
    "-Dlibdeflate=OFF"
    "-Dpixarlog=OFF"
    "-Djpeg=OFF"
    "-Dold-jpeg=OFF"
    "-Djpeg12=OFF"
    "-Djbig=OFF"
    "-Dlerc=OFF"
    "-Dlzma=OFF"
    "-Dzstd=OFF"
    "-Dwebp=OFF"
    )

ExternalProject_Add(
     libtiff
     URL		https://gitlab.com/libtiff/libtiff/-/archive/v4.7.2/libtiff-v4.7.2.zip
     URL_HASH		SHA256=8be052b0b1cd57d48a9d24a89025654bd974fac2777efa7304a35c4a3b95db2a
     PREFIX		libtiff
     LIST_SEPARATOR	|
     CMAKE_ARGS		"${CMAKE_ARGS}"
     DOWNLOAD_EXTRACT_TIMESTAMP	false
)

#-- libgeotiff -----------------------------------------------------------------
set( CMAKE_ARGS "" )
add_cmake_args()
list(APPEND CMAKE_ARGS
    "-DBUILD_SHARED_LIBS:option=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE:bool=ON"
    "-DTIFF_DIR:path=${EXTERNALS_INSTALL_DIR}/lib/cmake/tiff"
    "-DWITH_UTILITIES:BOOL=OFF"
    "-DCMAKE_FIND_USE_CMAKE_SYSTEM_PATH=OFF"
    )

ExternalProject_Add(
     geotiff
     URL		https://github.com/OSGeo/libgeotiff/releases/download/1.7.4/libgeotiff-1.7.4.zip
     URL_HASH		SHA256=3728357b3ab79a72d6471148f3a2046a9f2109b8366c0bfc6f08127d18a52ff8
     PREFIX		geotiff
     DEPENDS		libtiff
     LIST_SEPARATOR	|
     CMAKE_ARGS		"${CMAKE_ARGS}"
     DOWNLOAD_EXTRACT_TIMESTAMP	false
)

#-- gpkg_io --------------------------------------------------------------------
set( CMAKE_ARGS "" )
add_cmake_args()
list(APPEND CMAKE_ARGS
    "-DBUILD_TESTING:option=OFF"
    )

# GIT_TAG is pinned: gpkg_io has no release tags, so without a pin every clean
# rebuild would track its default branch.
ExternalProject_Add(
     gpkgio
     GIT_REPOSITORY	https://github.com/waynegm/gpkg_io.git
     GIT_TAG		ecb5b1654c5f87d161f21f7f963df68d6cad5d40
     GIT_SHALLOW	TRUE
     PREFIX		gpkgio
     LIST_SEPARATOR	|
     CMAKE_ARGS		"${CMAKE_ARGS}"
)
