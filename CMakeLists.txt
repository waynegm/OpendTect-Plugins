#_______________________Pmake___________________________________________________
#
#	Makefile : 	WMPlugins — OpendTect plugin suite
#_______________________________________________________________________________


cmake_minimum_required (VERSION 3.20)
project(OpendTect_Plugins VERSION 2026.2)

if ( POLICY CMP0144 )
    cmake_policy( SET CMP0144 NEW )
endif()

if ( POLICY CMP0177 )
    cmake_policy( SET CMP0177 NEW )
endif()

#-- Externals super-build -------------------------------------------------------
# The `externals` presets in CMakePresets.json configure only the externals/
# dependencies: CMake presets always use this file's directory as the source
# tree, so the super-build is entered through this flag rather than a -S point.
option( OD_EXTERNALS_ONLY "Configure only the externals/ super-build" OFF )
if ( OD_EXTERNALS_ONLY )
    add_subdirectory( externals )
    return()
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED True)

set ( OD_SUBSYSTEM "waynegm_plugin" )
set ( OpendTect_DIR "" CACHE PATH "OpendTect directory" )
configure_file(wmplugins_version.h.in wmplugins_version.h)
file (WRITE "${CMAKE_SOURCE_DIR}/VERSION.txt" ${CMAKE_PROJECT_VERSION})

set(EXTERNALS_INSTALL_DIR "${CMAKE_BINARY_DIR}/externals-install" CACHE PATH "External dependencies install prefix")
# Put our own external builds in front of $CONDA_PREFIX so the codec-free
# libtiff/libgeotiff built in externals/ win over conda's (and the system's).
list(PREPEND CMAKE_PREFIX_PATH "${EXTERNALS_INSTALL_DIR}")
foreach(_pfx IN LISTS CMAKE_PREFIX_PATH)
    if(EXISTS "${_pfx}/include")
        include_directories(SYSTEM "${_pfx}/include")
    endif()
endforeach()
include_directories(SYSTEM plugins/wm_include "${PROJECT_BINARY_DIR}")

#Find OpendTect
list(APPEND CMAKE_MODULE_PATH "${OpendTect_DIR}/CMakeModules")
find_package( OpendTect )
get_filename_component( OpendTect_DIR "${OpendTect_DIR}" REALPATH )

#Setup the modules
set ( PLUGINS uiWGMHelp
	    EigenTools
            uiWMTools
            uiGeopackageExport
            uiGrid2D3DHorizon
            Mistie uiMistie
            AVOPolarAttrib uiAVOPolarAttrib
            RSpecAttrib uiRSpecAttrib
            MLVFilterAttrib  uiMLVFilterAttrib
            AVOAttrib uiAVOAttrib
            ExternalAttrib uiExternalAttrib
            GradientAttrib uiGradientAttrib
            LocalAttrib uiLocalAttrib
            EFDAttrib uiEFDAttrib )
OD_ADD_MODULES( plugins ${PLUGINS} )

OD_WRITE_ALOFILES( ${CMAKE_CURRENT_BINARY_DIR} )

# OD's own macros install the module libraries; these rules add the docs,
# version info and the ExternalAttrib python scripts. Destinations are
# relative to CMAKE_INSTALL_PREFIX so `cmake --install --prefix` still works.
install(FILES LICENSE.txt DESTINATION . RENAME wmplugin_LICENSE.txt)
install(FILES CHANGES.MD DESTINATION doc/ReleaseInfo RENAME RELEASE.wmplugins.txt)
if( ${OD_PLFSUBDIR} STREQUAL "win64" )
    install(FILES VERSION.txt DESTINATION relinfo RENAME ver.wmplugins_win64.txt)
    install(DIRECTORY ${OpendTect_Plugins_BINARY_DIR}/bin/${OD_PLFSUBDIR} DESTINATION bin/ )
elseif( ${OD_PLFSUBDIR} STREQUAL "lux64" )
    install(FILES VERSION.txt DESTINATION relinfo RENAME ver.wmplugins_lux64.txt)
endif()
install(DIRECTORY ${CMAKE_SOURCE_DIR}/bin/python DESTINATION bin/ PATTERN "__pycache__" EXCLUDE)
