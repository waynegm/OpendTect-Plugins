cmake_minimum_required(VERSION 3.12)
project(external-geotiff)
include(ExternalProject)

add_cmake_args()
list(APPEND CMAKE_ARGS
    "-DBUILD_SHARED_LIBS:option=ON"
    "-DTIFF_DIR:path=${EXTERNALS_INSTALL_DIR}/lib/cmake/tiff"
    "-DWITH_UTILITIES:BOOL=OFF"
    "-DCMAKE_FIND_USE_CMAKE_SYSTEM_PATH=OFF"
    # Look for libtiff (and proj) next to this library first, so the staged
    # codec-free libtiff wins over conda's/system's one at runtime.
    "-DCMAKE_INSTALL_RPATH=$ORIGIN"
    )

ExternalProject_Add(
     geotiff
     URL		https://github.com/OSGeo/libgeotiff/releases/download/1.7.4/libgeotiff-1.7.4.zip
     PREFIX		geotiff
     DEPENDS		libtiff
     LIST_SEPARATOR	|
     CMAKE_ARGS		"${CMAKE_ARGS}"
     DOWNLOAD_EXTRACT_TIMESTAMP	false
 )
