#!/bin/sh
# Installs all 12 MSLM OS Plymouth themes and sets the default (black unless given).
# Usage: sudo ./install.sh [theme]     e.g. sudo ./install.sh green-gold
set -e
T="${1:-black}"
HERE="$(cd "$(dirname "$0")" && pwd)"
for d in "$HERE"/mslm-*; do cp -r "$d" /usr/share/plymouth/themes/; done
plymouth-set-default-theme -R "mslm-$T"
