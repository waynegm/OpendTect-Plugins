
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
# stage its soname into the plugin directory.
get_target_property( _tiff_type TIFF::tiff TYPE )
if ( _tiff_type STREQUAL "SHARED_LIBRARY" OR _tiff_type STREQUAL "UNKNOWN_LIBRARY" )
    set( _tiff_lib TIFF::tiff )
elseif ( TARGET TIFF::TIFF )
    set( _tiff_lib TIFF::TIFF )
else()
    set( _tiff_lib TIFF::tiff )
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

list( APPEND OD_MODULE_EXTERNAL_LIBS
    ${_tiff_lib}
#    SQLite::SQLite3
    ${GeoTIFF_SHARED_LIBRARIES}
    gpkgio::gpkg_ext
    gpkgio::gpkgio
)

SET(OD_MODULE_DEPS uiODMain uiWGMHelp CRS)

SET(OD_IS_PLUGIN yes)
SET(OD_MODULE_SOURCES
    uigeotiffexportmainwin.cc
    uigeotiffwriter.cc
    uigeopackageexportmainwin.cc
    uigeopackageexportpi.cc
    uigeopackagewriter.cc
    uisurveygrp.cc
    ui2dlinesgrp.cc
    uirandomlinesgrp.cc
    uiwellsgrp.cc
    uipolylinesgrp.cc
    uihorizongrp.cc
)

SET( OD_PLUGIN_ALO_EXEC ${OD_MAIN_EXEC} )
OD_INIT_MODULE()
