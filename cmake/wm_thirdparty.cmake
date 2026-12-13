# wm_thirdparty.cmake
#
# Locate the third-party geo libraries for plugins that need them and prepare
# them for OpendTect's runtime-lib staging. Include from a plugin CMakeLists
# before OD_INIT_MODULE(); it consumes EXTERNALS_INSTALL_DIR (set by the
# top-level CMakeLists) and provides:
#   WM_TIFF_LIB    : imported target to link for TIFF
#   WM_GEOTIFF_LIB : imported target to link for GeoTIFF
#
# libtiff and libgeotiff are built statically in externals/: a plugin installed
# in OD_USER_PLUGIN_DIR cannot resolve DLL dependencies that sit next to it,
# because that directory is not on the Windows DLL search path.
# Everything is optional where possible and prefers the externals/ builds
# (codec-free libtiff/libgeotiff, gpkg_io) over conda/system equivalents.

# SQLite3 -- gpkg_io's exported targets depend on it transitively.
find_package( SQLite3 QUIET GLOBAL )
if ( NOT TARGET SQLite::SQLite3 )
    set( SQLite3_ROOT "" CACHE PATH "Sqlite directory" )
    find_package( SQLite3 QUIET REQUIRED )
endif()
if ( TARGET SQLite::SQLite3 AND UNIX AND NOT APPLE )
    # FindSQLite3 leaves IMPORTED_SONAME unset, so OD's runtime-lib staging can't
    # resolve sqlite3's .so.0. Its soname is stable across Linux distros and conda.
    set_target_properties( SQLite::SQLite3 PROPERTIES IMPORTED_SONAME "libsqlite3.so.0" )
endif()

find_package( TIFF QUIET GLOBAL )
if ( NOT TARGET TIFF::tiff AND NOT TARGET TIFF::TIFF )
    set( TIFF_ROOT "" CACHE PATH "Tiff directory" )
    find_package( TIFF REQUIRED GLOBAL )
endif()

# libgeotiff's exported config references TIFF::tiff, which is only defined by
# libtiff's own config (i.e. the build from externals/). Create it when only
# FindTIFF's TIFF::TIFF is available.
if ( TARGET TIFF::TIFF AND NOT TARGET TIFF::tiff )
    add_library(TIFF::tiff INTERFACE IMPORTED GLOBAL)
    target_link_libraries(TIFF::tiff INTERFACE TIFF::TIFF)
endif()

# Link the real imported library (not an interface alias) so OpendTect can
# stage its soname into the plugin directory.  Static builds are simply linked
# in, so there is nothing to stage.
get_target_property( _tiff_type TIFF::tiff TYPE )
if ( _tiff_type STREQUAL "SHARED_LIBRARY" OR _tiff_type STREQUAL "UNKNOWN_LIBRARY"
     OR _tiff_type STREQUAL "STATIC_LIBRARY" )
    set( WM_TIFF_LIB TIFF::tiff )
elseif ( TARGET TIFF::TIFF )
    set( WM_TIFF_LIB TIFF::TIFF )
else()
    set( WM_TIFF_LIB TIFF::tiff )
endif()

find_package( GeoTIFF QUIET GLOBAL )
if ( NOT GeoTIFF_FOUND )
    # The external geotiff installs its config to share/cmake/GeoTIFF on Unix
    # and cmake/ on Windows.
    find_package( GeoTIFF QUIET GLOBAL PATHS
        "${EXTERNALS_INSTALL_DIR}/share/cmake/GeoTIFF"
        "${EXTERNALS_INSTALL_DIR}/cmake" )
endif()
if ( NOT GeoTIFF_FOUND )
    set( GeoTIFF_ROOT "" CACHE PATH "GeoTIFF directory" )
    find_package( GeoTIFF REQUIRED )
endif()

# GeoTIFF's config exports GeoTIFF_SHARED_LIBRARIES only for a shared build;
# a static build sets GeoTIFF_LIBRARIES (and pulls in PROJ) instead.
if ( GeoTIFF_LIBRARIES )
    set( WM_GEOTIFF_LIB ${GeoTIFF_LIBRARIES} )
elseif ( TARGET GeoTIFF::GeoTIFF )
    set( WM_GEOTIFF_LIB GeoTIFF::GeoTIFF )
endif()
find_package( gpkg QUIET GLOBAL )
if ( NOT TARGET gpkgio::gpkg_ext )
    set( gpkg_ROOT "" CACHE PATH "gpkg directory" )
    find_package( gpkg REQUIRED GLOBAL )
endif()
find_package( gpkgio QUIET GLOBAL )
if ( NOT TARGET gpkgio::gpkgio )
    set( gpkgio_ROOT "" CACHE PATH "gpkg directory" )
    find_package( gpkgio REQUIRED GLOBAL )
endif()
