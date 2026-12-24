#!/usr/bin/env bash
# Rebuild every image in the app from code (Git Bash).
#   tools/build_assets.sh [RENDER_DIR]     default: ./renders (not committed)
# Four Blender jobs share the GPU. Expect about an hour for everything.
set -e
cd "$(dirname "$0")/.."
OUT="${1:-renders}"
BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 4.5/blender.exe}"
mkdir -p "$OUT"
job() { "$BLENDER" -b --factory-startup -P "$1" -- "$OUT" --only "$2" "${@:3}" > "$OUT/$2.log" 2>&1; }
C=tools/blender/render_creatures.py P=tools/blender/render_props.py
wave() { for p in "$@"; do wait "$p"; done; }
if [ -z "$ONLY_NEW" ]; then
  job $C chillu & a=$!; job $C theepori & b=$!; job $C biri & c=$!; job $P coin,house,map,ribbon,egg,island,cloud1,cloud2 & d=$!
  wave $a $b $c $d
fi
job $C chaya,thenga,chakram & a=$!
job $C autto,kavar,minnu & b=$!
job $C loopy,thulasi,popo & c=$!
job $C aana,nidhi,mystery & d=$!
wave $a $b $c $d
job $C blob,star --clips idle,eat & a=$!
job $C cube,drop --clips idle,eat & b=$!
wave $a $b
python tools/pack_atlases.py "$OUT"
