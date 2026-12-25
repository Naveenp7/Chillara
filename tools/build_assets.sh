#!/usr/bin/env bash
# Rebuild every image in the app from code (Git Bash).
#   tools/build_assets.sh [RENDER_DIR]     default: ./renders (not committed)
# Expect an hour or two for everything. RESUME=1 keeps finished frames.
set -e
cd "$(dirname "$0")/.."
OUT="${1:-renders}"
BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 4.5/blender.exe}"
mkdir -p "$OUT"
# Lowest priority and one job at a time, so the laptop stays usable.
job() { nice -n 19 "$BLENDER" -b -t 4 --factory-startup -P "$1" -- "$OUT" --only "$2" "${@:3}" > "$OUT/$2.log" 2>&1; }
C=tools/blender/render_creatures.py P=tools/blender/render_props.py
if [ -z "$ONLY_NEW" ]; then
  for c in chillu theepori biri; do job $C $c; done
  job $P coin,house,map,ribbon,egg,cloud1,cloud2
fi
for c in chaya thenga chakram autto kavar minnu loopy thulasi popo aana nidhi mystery; do job $C $c; done
for c in blob star cube drop; do job $C $c --clips idle,eat; done
job $P island
job $P isle_palm,isle_hut,isle_flower,sailer,sail,tag,diary
job tools/blender/render_extras.py scooter,car,item,kite,lantern,pot,boat,umbrella,football,pinwheel,mushroom,bench,xstar,xtree,pookalam,kani,crescent,cake,hat_party,hat_straw,hat_crown,hat_beanie,hat_bow
python tools/pack_atlases.py "$OUT"
