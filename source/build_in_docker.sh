#!/bin/bash
# wwenx - builds wwenx.nro with Docker (run on WSL/Linux from this repository, e.g.:
#
#   bash source/build_in_docker.sh
#
# Inputs (your own legally dumped game files, never committed - .gitignore already skips them):
#   game/             extracted WWE All Stars Xbox 360 disc (default.xex / Default.xex + Game/ ...)
#   update/           WWE All Stars Title Update 2 (default.xexp + Engine.xxx, Game.xxx, UI_*.xxx, ...)
#   runtime_shaders/  optional: the five shaders the game creates at run time, captured as vs_*.bin / ps_*.bin
#                     by reNut's shader capture on a run (without them those 5 draws have no shader)
#
# Environment:
#   GAME_DIR, UPDATE_DIR, RUNTIME_SHADERS_DIR  host folders (default: ./game, ./update, ./runtime_shaders)
#   JOBS      parallel build jobs (default 4)
#   VOLUME    Docker volume holding the build tree, /src inside the containers (default wwenx-src)
#   BUILDER_IMAGE  host-tools image with Clang >= 18 (default silkeh/clang:20)
#   SWITCH_IMAGE   NRO image with devkitPro/devkitA64 (default ghcr.io/autorunhq/switch-dev:latest)
#   RECODEGEN=1  run the code generator again even if generated/ exists
#
# Outputs: saida/wwenx.nro (and saida/wwenx.elf when the build keeps it), saida/logs/*.log
#
# The build has two stages sharing the /src volume:
#   1. source/builder.sh  (Clang 20 image): base tree + patch, host rexglue code generator, host shader tools
#      (XenosRecomp, SPIRV-Cross, uam, zstd), code generation from your default.xex + default.xexp, shader dump
#      from your game packages, early-alpha pass, deko3d GLSL package.
#   2. source/switch.sh   (switch-dev image): CMake/Ninja build with devkitA64 -> wwenx.nro.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
GAME_DIR=${GAME_DIR:-$ROOT/game}
UPDATE_DIR=${UPDATE_DIR:-$ROOT/update}
RUNTIME_SHADERS_DIR=${RUNTIME_SHADERS_DIR:-$ROOT/runtime_shaders}
[ -d "$GAME_DIR" ] && GAME_DIR=$(cd "$GAME_DIR" && pwd)
[ -d "$UPDATE_DIR" ] && UPDATE_DIR=$(cd "$UPDATE_DIR" && pwd)
[ -d "$RUNTIME_SHADERS_DIR" ] && RUNTIME_SHADERS_DIR=$(cd "$RUNTIME_SHADERS_DIR" && pwd)
JOBS=${JOBS:-4}
VOLUME=${VOLUME:-wwenx-src}
BUILDER_IMAGE=${BUILDER_IMAGE:-silkeh/clang:20}
SWITCH_IMAGE=${SWITCH_IMAGE:-ghcr.io/autorunhq/switch-dev:latest}

command -v docker >/dev/null || { echo "docker not found: run this script on WSL/Linux with Docker"; exit 1; }
for f in "$ROOT/source/wwenx-switch.patch" "$ROOT/source/builder.sh" "$ROOT/source/switch.sh"; do
  [ -f "$f" ] || { echo "missing $f"; exit 1; }
done
[ -f "$GAME_DIR/default.xex" ] || [ -f "$GAME_DIR/Default.xex" ] || {
  echo "missing $GAME_DIR/default.xex (put your extracted WWE All Stars disc in game/ or set GAME_DIR)"; exit 1; }
[ -f "$UPDATE_DIR/default.xexp" ] || {
  echo "missing $UPDATE_DIR/default.xexp (put Title Update 2 in update/ or set UPDATE_DIR)"; exit 1; }

mkdir -p "$ROOT/saida/logs"
docker volume create "$VOLUME" >/dev/null

# The repository is mounted at /host; the game folders are bind-mounted at /host/game and /host/update
# (already there when they are the default folders inside the repository).
MOUNTS=(-v "$VOLUME":/src -v "$ROOT":/host)
[ "$GAME_DIR" = "$ROOT/game" ] || MOUNTS+=(-v "$GAME_DIR":/host/game:ro)
[ "$UPDATE_DIR" = "$ROOT/update" ] || MOUNTS+=(-v "$UPDATE_DIR":/host/update:ro)
ENVARGS=(-e JOBS="$JOBS" -e RECODEGEN="${RECODEGEN:-}")
if [ -d "$RUNTIME_SHADERS_DIR" ]; then
  [ "$RUNTIME_SHADERS_DIR" = "$ROOT/runtime_shaders" ] || MOUNTS+=(-v "$RUNTIME_SHADERS_DIR":/host/runtime_shaders:ro)
  ENVARGS+=(-e RUNTIME_SHADERS_DIR=/host/runtime_shaders)
fi

echo "=== wwenx builder stage ($BUILDER_IMAGE) ==="
docker run --rm "${MOUNTS[@]}" "${ENVARGS[@]}" "$BUILDER_IMAGE" bash /host/source/builder.sh

echo
echo "=== wwenx Switch stage ($SWITCH_IMAGE) ==="
docker run --rm "${MOUNTS[@]}" "${ENVARGS[@]}" "$SWITCH_IMAGE" bash /host/source/switch.sh

echo
ls -la "$ROOT/saida/wwenx.nro"
