#!/bin/bash
# =============================================================
# FILE: build.sh
#
# DESCRIPTION:
# Build FighterVex for Linux x64 from the assembler files in src.
#
# BRIEF:
# NASM assembles every file in src, and gcc links everything with
# our own raylib. gcc compiles nothing.
# Run tools/build_raylib.sh once before the first build.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 26, 2026
# UPDATE DATE: December 26, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Folder of the object files
BUILD="build/engine"

# Libraries of Linux that raylib needs
LIBRARIES=(-lGL -lX11 -lm -lpthread -ldl -lrt)

# Assemble one file, more options of NASM may follow its name
build_source() {
    local file="$1"
    shift
    nasm -f elf64 -Werror -Isrc/ -I./ "$@" "$file" -o "$BUILD/$(basename "$file" .asm).o"
}

# Assemble the engine, names.inc leads each call of raylib and C over the bridge
build_engine() {
    local file
    for file in src/*.asm; do
        case "$file" in
            src/bridge.asm | src/start.asm) build_source "$file" ;;
            *) build_source "$file" -Psrc/names.inc ;;
        esac
    done
}

# Empty folder for the object files
cd "$(dirname "$0")"
mkdir -p "$BUILD"
rm -f "$BUILD"/*.o

# Build
build_engine
gcc -s -no-pie -z noexecstack -o FighterVex "$BUILD"/*.o -Llib -lraylib "${LIBRARIES[@]}"
echo "Built: FighterVex"
