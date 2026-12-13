cmake_minimum_required(VERSION 3.15)
project(external-libtiff)
include(ExternalProject)

add_cmake_args()
list(APPEND CMAKE_ARGS
    "-DBUILD_SHARED_LIBS:option=ON"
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
     PREFIX		libtiff
     LIST_SEPARATOR	|
     CMAKE_ARGS		"${CMAKE_ARGS}"
     DOWNLOAD_EXTRACT_TIMESTAMP	false
)

