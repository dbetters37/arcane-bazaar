#!/usr/bin/env bash
set -euo pipefail
GODOT="${GODOT:-/tmp/godot/Godot_v4.7.2-stable_linux.x86_64}"
cd "$(dirname "$0")/.."
exec "$GODOT" --path . --resolution 1280x720
