# libopenmpt 0.8.10 (release sources, vendored)
#
# NOTE: Upstream OpenMPT does not ship CMake build files (they use plain
# Makefiles and MSVC solutions). The source list below mirrors their
# build/make/Makefile targets COMMON_CXX_SOURCES / SOUNDLIB_CXX_SOURCES /
# LIBOPENMPT_CXX_SOURCES. This file was recreated locally because the
# original one was accidentally excluded from the repository by the
# top-level .gitignore rule `*.txt`.

file(GLOB LIBOPENMPT_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/all/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/base/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/logging/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/random/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/fileformat_base/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/soundbase/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/src/openmpt/soundfile_data/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/common/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/soundlib/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/soundlib/plugins/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/soundlib/plugins/dmo/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/sounddsp/*.cpp"
    "${CMAKE_CURRENT_SOURCE_DIR}/libopenmpt/*.cpp"
)

add_library(libopenmpt STATIC ${LIBOPENMPT_SOURCES})

target_compile_definitions(libopenmpt PRIVATE
    LIBOPENMPT_BUILD
    # decode Vorbis-compressed samples inside MO3 files (zuma.mo3);
    # ogg/vorbis targets are built by the top-level CMakeLists
    MPT_WITH_VORBIS
    MPT_WITH_VORBISFILE
)

set_target_properties(libopenmpt PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    CXX_EXTENSIONS OFF
)

target_include_directories(libopenmpt
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}"
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
        "${CMAKE_CURRENT_SOURCE_DIR}/common"
        "${PROJECT_SOURCE_DIR}/thirdparty/vorbis/include"
        "${PROJECT_SOURCE_DIR}/thirdparty/ogg/include"
    PUBLIC
        # the game does `#include <libopenmpt/libopenmpt.h>`
        "${CMAKE_CURRENT_SOURCE_DIR}"
)

target_link_libraries(libopenmpt
    PUBLIC vorbisfile vorbis ogg
)
