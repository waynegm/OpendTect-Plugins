# mba (https://github.com/ddemidov/mba, v0.3) is a vendored, header-only
# library: plugins/wm_include/mba/mba.hpp, already on the global SYSTEM
# include path.

SET(OD_MODULE_DEPS uiODMain uiWGMHelp)

SET(OD_IS_PLUGIN yes)
SET(OD_MODULE_SOURCES
    wmgridder2d.cc
    ltpsgridder2d.cc
    mbagridder2d.cc
    idwgridder2d.cc
    nrngridder2d.cc
    itergridder2d.cc
    uigrid2d3dhorizonmainwin.cc
    uigrid2d3dhorizonpi.cc
    uiinputgrp.cc
    uigridgrp.cc )

# NDEBUG only for non-Debug configs: keeps assertions alive in Debug builds
# (mba uses assert() internally).
add_compile_definitions( $<$<NOT:$<CONFIG:Debug>>:NDEBUG> )

SET( OD_PLUGIN_ALO_EXEC ${OD_MAIN_EXEC} )
OD_INIT_MODULE()
