#!/bin/bash
# =============================================================
# FILE: add_to_menu.sh
#
# DESCRIPTION:
# Adds FighterVex to the menu of Linux.
#
# BRIEF:
# Writes one small file into the home folder, so the game starts with a click
# and shows the FV icon in the menu and in the bar. Run it again after moving
# the folder.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 26, 2026
# UPDATE DATE: December 26, 2026
# =============================================================

# Stop at the first error
set -euo pipefail

# Folder of the game
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# File that the menu reads
ENTRY="$HOME/.local/share/applications/FighterVex.desktop"

# Write the entry
mkdir -p "$(dirname "$ENTRY")"
cat > "$ENTRY" <<END
[Desktop Entry]
Type=Application
Name=FighterVex
Comment=Classic shooter
Exec="$ROOT/FighterVex"
Path=$ROOT
Icon=$ROOT/assets/icon.png
Terminal=false
Categories=Game;ActionGame;
StartupWMClass=FighterVex
END

# Tell the result
echo "Added to the menu: FighterVex"
