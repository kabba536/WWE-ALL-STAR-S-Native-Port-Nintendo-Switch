#!/bin/bash
# wwenx Switch stage - runs INSIDE ghcr.io/autorunhq/switch-dev:latest, called by source/build_in_docker.sh.
# /src/wwenx holds the builder stage's output (app/generated, app/out/renut_switch, dxc-bin); /host = repository.
# Configures and builds app/out/switch/renut.nro with devkitA64 and copies it to /host/saida/wwenx.nro.
set -o pipefail

SRC=${WWENX_SRC:-/src/wwenx}
HOST=${WWENX_HOST:-/host}
BD=$SRC/app/out/switch
OUT=$HOST/saida
JOBS=${JOBS:-6}
mkdir -p "$OUT/logs"
export DEVKITPRO=/opt/devkitpro

for f in "$SRC/app/generated/rexglue.cmake" "$SRC/app/generated/sources.cmake" \
         "$SRC/app/out/renut_switch/deko3d_glsl.bin" "$SRC/app/out/renut_switch/shader_cache_switch.cpp" \
         "$SRC/app/thirdparty/reblue-XenosRecomp/thirdparty/dxc-bin/bin/x64/dxc-linux" \
         "$SRC/out/deko3d_tools/spirv-cross-build/spirv-cross" "$SRC/out/deko3d_tools/uam-build/uam"; do
  [ -e "$f" ] || { echo "missing $f: run source/builder.sh first"; exit 1; }
done

cmake -S "$SRC/app" -B "$BD" -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_TOOLCHAIN_FILE="$SRC/tools/switch/cmake/switch-devkitA64.cmake" \
  -DREXSDK_DIR="$SRC/sdk" \
  -DBANJO_DEKO3D_SPIRV_CROSS="$SRC/out/deko3d_tools/spirv-cross-build/spirv-cross" \
  -DBANJO_DEKO3D_UAM="$SRC/out/deko3d_tools/uam-build/uam" \
  -DBANJO_GLSLANG_VALIDATOR=/usr/bin/glslangValidator \
  -DPYTHON_EXECUTABLE=/usr/bin/python3 -DPython3_EXECUTABLE=/usr/bin/python3 \
  > "$OUT/logs/switch_cfg.log" 2>&1
rc=$?; echo "configure rc=$rc"; tail -15 "$OUT/logs/switch_cfg.log"
[ $rc -eq 0 ] || exit $rc

cmake --build "$BD" -j "$JOBS" -- -k 0 > "$OUT/logs/switch_build.log" 2>&1
rc=$?; echo "build rc=$rc"
grep -E "error:|undefined reference" "$OUT/logs/switch_build.log" | sort | uniq -c | sort -rn | head -40
[ $rc -eq 0 ] || exit $rc

if [ -f "$BD/renut.nro" ]; then
  cp -f "$BD/renut.nro" "$OUT/wwenx.nro"
  # unstripped ELF (if the build kept it): turns NRO addresses in logs into function names
  for e in "$BD/renut.elf" "$BD/renut"; do
    if [ -f "$e" ]; then cp -f "$e" "$OUT/wwenx.elf"; break; fi
  done
  sha256sum "$OUT/wwenx.nro"
  ls -la "$OUT/wwenx.nro"
  echo "SWITCH_OK"
else
  echo "error: renut.nro was not produced"; exit 1
fi
