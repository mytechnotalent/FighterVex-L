#!/bin/bash
# =============================================================
# FILE: build_raylib.sh
#
# DESCRIPTION:
# Build lib/libraylib.a with OpenGL 3.3 from vendor/raylib.
#
# BRIEF:
# Compiles the modules of raylib with gcc and packs them into one
# library for Linux. Needed once, before the first build.sh.
# Ubuntu needs these packages first: nasm gcc libx11-dev
# libxrandr-dev libxi-dev libxcursor-dev libxinerama-dev libgl-dev
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 26, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Folders of the raylib source, the object files and the library
cd "$(dirname "$0")/.."
SOURCE="vendor/raylib/src"
BUILD="build/raylib"
LIBRARY="lib/libraylib.a"

# Modules of raylib that make up the library
MODULES=(rcore rshapes rtextures rtext rmodels raudio rglfw)

# Compiler options: OpenGL 3.3, and the picture and sound formats of WAD files
OPTIONS=(-c -O2 -std=gnu99 -w -D_GLFW_X11 -DPLATFORM_DESKTOP -DPLATFORM_DESKTOP_GLFW
    -DGRAPHICS_API_OPENGL_33 -DSUPPORT_FILEFORMAT_JPG=1
    -DSUPPORT_FILEFORMAT_TGA=1 -DSUPPORT_FILEFORMAT_FLAC=1
    "-I$SOURCE" "-I$SOURCE/external/glfw/include")

# Empty folder for the object files
mkdir -p "$BUILD" "$(dirname "$LIBRARY")"
rm -f "$BUILD"/*.o "$LIBRARY"

# Compile all modules at the same time, one for each processor
printf '%s\n' "${MODULES[@]}" |
    xargs -P "$(nproc)" -I{} gcc "${OPTIONS[@]}" "$SOURCE/{}.c" -o "$BUILD/{}.o"

# Pack the library
ar rcs "$LIBRARY" "$BUILD"/*.o
echo "Built: $LIBRARY (OpenGL 3.3)"
