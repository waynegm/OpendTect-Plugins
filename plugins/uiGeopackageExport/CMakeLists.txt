
# Locate the SQLite3/TIFF/GeoTIFF/gpkg_io stack (externals/ builds preferred,
# conda/system as fallback) and stage their runtime libs with the plugin.
include( "${CMAKE_SOURCE_DIR}/cmake/wm_thirdparty.cmake" )

list( APPEND OD_MODULE_EXTERNAL_LIBS
    ${WM_TIFF_LIB}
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
