#!/usr/bin/env bash

set -e

if ! command -v ya >/dev/null 2>&1; then
	exit 0
fi

YAZI_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/yazi"

if [ ! -f "$YAZI_CONFIG_DIR/package.toml" ]; then
	exit 0
fi

ya pkg install >/dev/null
