
# Locate the SQLite3/TIFF/GeoTIFF/gpkg_io stack (externals/ builds preferred,
# conda/system as fallback). libtiff/libgeotiff are static; gpkg is loaded at
# runtime by uiGeopackageExport itself (see uigeopackageexportpi.cc).
include( "${CMAKE_SOURCE_DIR}/cmake/wm_thirdparty.cmake" )

list( APPEND OD_MODULE_EXTERNAL_LIBS
    ${WM_TIFF_LIB}
    ${WM_GEOTIFF_LIB}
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

# On Windows OpendTect stages the runtime DLLs of the module next to it. With
# libgeotiff linked statically that now includes conda's proj_9.dll, which must
# not be shipped: OpendTect already has a proj_9.dll next to its executables,
# and a second, differently built copy could shadow (or overwrite) that one.
# The only PROJ symbol the plugin needs, proj_context_destroy, exists in it.
if ( WIN32 AND TARGET PROJ::proj )
    add_custom_command( TARGET uiGeopackageExport POST_BUILD
	COMMAND ${CMAKE_COMMAND} -E rm -f
		"$<TARGET_FILE_DIR:uiGeopackageExport>/$<TARGET_FILE_NAME:PROJ::proj>"
	COMMENT "Removing staged PROJ runtime DLL (OpendTect ships its own)" )
endif()
