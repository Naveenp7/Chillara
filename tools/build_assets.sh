#!/usr/bin/env bash
# Rebuild every image in the app from code (Git Bash).
#   tools/build_assets.sh [RENDER_DIR]     default: ./renders (not committed)
set -e
cd "$(dirname "$0")/.."
OUT="${1:-renders}"
BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 4.5/blender.exe}"
mkdir -p "$OUT"
job() { "$BLENDER" -b --factory-startup -P "$1" -- "$OUT" --only "$2" > "$OUT/$2.log" 2>&1; }
pids=()
for c in chillu theepori biri; do job tools/blender/render_creatures.py "$c" & pids+=($!); done
job tools/blender/render_props.py coin,house,map,ribbon,egg,island,cloud1,cloud2 & pids+=($!)
for p in "${pids[@]}"; do wait "$p"; done
python tools/pack_atlases.py "$OUT"
