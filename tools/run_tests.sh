#!/usr/bin/env bash
set -euo pipefail
GODOT="${GODOT:-/tmp/godot/Godot_v4.7.2-stable_linux.x86_64}"
cd "$(dirname "$0")/.."
python3 tools/test_meshy_pipeline.py
"$GODOT" --headless --path . --import --quit
"$GODOT" --headless --path . -s res://tests/run_tests.gd
"$GODOT" --headless --path . -s res://tests/smoke_view.gd
"$GODOT" --headless --path . -s res://tests/spirit_world_view.gd
