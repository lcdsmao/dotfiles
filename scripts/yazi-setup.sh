#!/usr/bin/env bash

set -e

if ! command -v ya >/dev/null 2>&1; then
	exit 0
fi

YAZI_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/yazi"
YAZI_PLUGIN_DIR="$YAZI_CONFIG_DIR/plugins"
CLIPBOARD_PLUGIN="$YAZI_PLUGIN_DIR/clipboard.yazi"
RENAMED_CLIPBOARD_PLUGIN="$YAZI_PLUGIN_DIR/clipboard-sync.yazi"

if [ ! -f "$YAZI_CONFIG_DIR/package.toml" ]; then
	exit 0
fi

if [ ! -d "$CLIPBOARD_PLUGIN" ] && [ ! -d "$RENAMED_CLIPBOARD_PLUGIN" ]; then
	ya pkg install >/dev/null
fi

if [ -d "$CLIPBOARD_PLUGIN" ]; then
	if [ -e "$RENAMED_CLIPBOARD_PLUGIN" ]; then
		echo "Both clipboard.yazi and clipboard-sync.yazi exist; leaving them unchanged." >&2
		exit 1
	fi

	mv "$CLIPBOARD_PLUGIN" "$RENAMED_CLIPBOARD_PLUGIN"
fi

if [ ! -d "$RENAMED_CLIPBOARD_PLUGIN" ]; then
	echo "Could not find the XYenon/clipboard Yazi plugin after installation." >&2
	exit 1
fi
