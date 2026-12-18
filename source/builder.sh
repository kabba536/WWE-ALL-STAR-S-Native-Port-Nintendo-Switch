#!/bin/bash
# wwenx builder stage - runs INSIDE the Clang 20 image (silkeh/clang:20), called by source/build_in_docker.sh.
# /src  = Docker volume (build tree, Linux file system)   /host = repository + game/, update/, saida/
# Produces in /src/wwenx: applied patch, app/generated (game code), out/renut_image.bin, out/host_tools,
# out/deko3d_tools, out/renut_shader_dump, out/deko3d_shaders and app/out/renut_switch (+ app/out/pc/renut_gpu).
set -euo pipefail

SRC=${WWENX_SRC:-/src/wwenx}
HOST=${WWENX_HOST:-/host}
GAME=${GAME_DIR:-/host/game}
UPDATE=${UPDATE_DIR:-/host/update}
RUNTIME=${RUNTIME_SHADERS_DIR:-/host/runtime_shaders}
JOBS=${JOBS:-4}
LOGS=$HOST/saida/logs
SHADERS=${WWENX_SHADERS:-/src/wwenx-shaders}
TOOLS=${WWENX_TOOLS:-/src/wwenx-tools}
BASE_URL=https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base.git
BASE_COMMIT=f4ee8fea0aa1c6d7e7c41fb24e23538a18c8b05f
SPIRV_CROSS_URL=https://github.com/KhronosGroup/SPIRV-Cross.git
SPIRV_CROSS_COMMIT=b8bd9d53398efe5207b6eff552444453c53149f8
DXC_URL=${DXC_URL:-https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.8.2505.1/linux_dxc_2025_07_14.x86_64.tar.gz}

mkdir -p "$LOGS" "$HOST/saida"
step() { echo; echo "=================== $* ==================="; }
export CC=clang CXX=clang++

step "0/7 host tools needed by the builder"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >> "$LOGS/apt.log" 2>&1 || { tail -20 "$LOGS/apt.log"; exit 1; }
apt-get install -y -qq --no-install-recommends git curl ca-certificates make ninja-build pkg-config \
  libx11-xcb-dev libwayland-dev zstd python3-numpy python3-xxhash \
  >> "$LOGS/apt.log" 2>&1 || { tail -20 "$LOGS/apt.log"; exit 1; }
python3 -c 'import numpy, xxhash' 2>/dev/null || { echo "numpy/xxhash missing after apt install"; exit 1; }
clang++ --version | head -1; cmake --version | head -1; ninja --version; python3 --version

step "1/7 source: renut_nx_ultimate_base $BASE_COMMIT + source/wwenx-switch.patch"
if [ ! -d "$SRC/.git" ]; then
  mkdir -p "$SRC"
  git -C "$SRC" init -q
  git -C "$SRC" remote add origin "$BASE_URL" 2>/dev/null || true
  git -C "$SRC" fetch -q --depth 1 origin "$BASE_COMMIT" || { echo "could not fetch $BASE_URL $BASE_COMMIT"; exit 1; }
  git -C "$SRC" checkout -q FETCH_HEAD || exit 1
fi
if git -C "$SRC" apply --reverse --check "$HOST/source/wwenx-switch.patch" 2>/dev/null; then
  echo "wwenx patch already applied"
else
  git -C "$SRC" apply --whitespace=nowarn "$HOST/source/wwenx-switch.patch" || { echo "wwenx patch did not apply"; exit 1; }
fi
grep -q wwenx_target_info_from_packet "$SRC/app/src/renut_engine/gpu/render/draw.cpp" || { echo "patch check failed"; exit 1; }
GAME_XEX=$(find "$GAME" -maxdepth 1 -type f -iname 'default.xex' | head -1)
UPDATE_XEXP=$(find "$UPDATE" -maxdepth 1 -type f -iname 'default.xexp' | head -1)
[ -n "$GAME_XEX" ] || { echo "missing default.xex in $GAME"; exit 1; }
[ -n "$UPDATE_XEXP" ] || { echo "missing default.xexp in $UPDATE"; exit 1; }
rm -rf "$SRC/app/assets"; mkdir -p "$SRC/app/assets"
cp -f "$GAME_XEX" "$SRC/app/assets/default.xex"
cp -f "$UPDATE_XEXP" "$SRC/app/assets/default.xexp"
want_xex=521c2325d89470ff490efee257885a465360ffb64f9db2491eda6af7ab3a6892
want_xexp=a6a4570439c1a26114199b829461e772a077638d11add2b6faeff31acb1ced6a
got_xex=$(sha256sum "$SRC/app/assets/default.xex" | cut -d' ' -f1)
got_xexp=$(sha256sum "$SRC/app/assets/default.xexp" | cut -d' ' -f1)
echo "default.xex  sha256 $got_xex"
echo "default.xexp sha256 $got_xexp"
[ "$got_xex" = "$want_xex" ] || { echo "error: default.xex is not the supported WWE All Stars base v5 dump (expected $want_xex)"; exit 1; }
[ "$got_xexp" = "$want_xexp" ] || { echo "error: default.xexp is not the supported WWE All Stars Title Update 2 (expected $want_xexp)"; exit 1; }
mkdir -p "$SRC/out"

step "2/7 DXC (Microsoft DirectX Shader Compiler, Linux x64 release)"
DXCDIR=$SRC/app/thirdparty/reblue-XenosRecomp/thirdparty/dxc-bin
DXC_BIN=$DXCDIR/bin/x64/dxc-linux
DXC_LIB=$DXCDIR/lib/x64/libdxcompiler.so
mkdir -p "$(dirname "$DXC_BIN")" "$(dirname "$DXC_LIB")"
if [ ! -x "$DXC_BIN" ] || [ ! -f "$DXC_LIB" ]; then
  rm -rf /tmp/dxc; mkdir -p /tmp/dxc
  curl -fsSL -o /tmp/dxc.tar.gz "$DXC_URL" || { echo "DXC download failed: $DXC_URL"; exit 1; }
  tar -xzf /tmp/dxc.tar.gz -C /tmp/dxc
  b=$(find /tmp/dxc -type f -name dxc | head -1)
  l=$(find /tmp/dxc -type f -name 'libdxcompiler.so*' | head -1)
  [ -n "$b" ] && [ -n "$l" ] || { echo "unexpected DXC archive layout"; find /tmp/dxc -maxdepth 3; exit 1; }
  cp -f "$b" "$DXC_BIN"; cp -f "$l" "$DXC_LIB"; chmod +x "$DXC_BIN"
fi
LD_LIBRARY_PATH=$(dirname "$DXC_LIB") "$DXC_BIN" --version 2>&1 | head -2 || true

step "3/7 host code generator (rexglue from the base SDK, preset linux-amd64)"
cd "$SRC/sdk"
RG=$(find "$SRC/sdk/out" -name rexglue -type f -perm -u+x 2>/dev/null | head -1 || true)
if [ -z "$RG" ]; then
  cmake --preset linux-amd64 -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DREXGLUE_BUILD_TESTS=OFF > "$LOGS/host_cfg.log" 2>&1 || { tail -30 "$LOGS/host_cfg.log"; exit 1; }
  cmake --build out/build/linux-amd64 --config Release --target rexglue -j "$JOBS" > "$LOGS/host_build.log" 2>&1 || {
    grep -m20 -E "error:|Error " "$LOGS/host_build.log"; exit 1; }
  RG=$(find "$SRC/sdk/out" -name rexglue -type f -perm -u+x | head -1)
fi
echo "rexglue: $RG"; [ -x "$RG" ] || { echo "rexglue not built"; exit 1; }

step "4/7 host shader tools (XenosRecomp, SPIRV-Cross, uam, zstd)"
mkdir -p "$TOOLS" "$SRC/out/host_tools" "$SRC/out/deko3d_tools/spirv-cross-build" "$SRC/out/deko3d_tools/uam-build"

if [ ! -x "$TOOLS/xr/XenosRecomp/XenosRecomp" ]; then
  rm -rf "$TOOLS/xr-src" "$TOOLS/xr"
  cp -r "$SRC/app/thirdparty/reblue-XenosRecomp" "$TOOLS/xr-src"
  cmake -S "$TOOLS/xr-src" -B "$TOOLS/xr" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ \
    -DXENOS_RECOMP_RENUT=ON -DXENOS_RECOMP_DXIL=OFF > "$LOGS/xr_cfg.log" 2>&1 || { tail -30 "$LOGS/xr_cfg.log"; exit 1; }
  ninja -C "$TOOLS/xr" XenosRecomp > "$LOGS/xr_build.log" 2>&1 || { grep -m20 -E "error" "$LOGS/xr_build.log"; exit 1; }
fi
cp -f "$TOOLS/xr/XenosRecomp/XenosRecomp" "$SRC/out/host_tools/"
cp -f "$DXC_LIB" "$SRC/out/host_tools/libdxcompiler.so"
echo "XenosRecomp ok"

if [ ! -x "$TOOLS/sc/spirv-cross" ]; then
  if [ ! -d "$TOOLS/sc-src/.git" ]; then
    rm -rf "$TOOLS/sc-src"
    git clone -q "$SPIRV_CROSS_URL" "$TOOLS/sc-src"
    git -C "$TOOLS/sc-src" checkout -q "$SPIRV_CROSS_COMMIT"
  fi
  cmake -S "$TOOLS/sc-src" -B "$TOOLS/sc" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ \
    -DSPIRV_CROSS_ENABLE_TESTS=OFF -DSPIRV_CROSS_SHARED=OFF -DSPIRV_CROSS_ENABLE_C_API=OFF \
    > "$LOGS/sc_cfg.log" 2>&1 || { tail -30 "$LOGS/sc_cfg.log"; exit 1; }
  ninja -C "$TOOLS/sc" spirv-cross > "$LOGS/sc_build.log" 2>&1 || { grep -m20 error "$LOGS/sc_build.log"; exit 1; }
fi
cp -f "$TOOLS/sc/spirv-cross" "$SRC/out/deko3d_tools/spirv-cross-build/"
echo "spirv-cross ok"

if [ ! -x "$TOOLS/uam/uam" ]; then
  rm -rf "$TOOLS/uam-src" "$TOOLS/uam"
  cp -r "$SRC/app/thirdparty/uam" "$TOOLS/uam-src"
  cmake -S "$TOOLS/uam-src" -B "$TOOLS/uam" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ > "$LOGS/uam_cfg.log" 2>&1 || { tail -30 "$LOGS/uam_cfg.log"; exit 1; }
  ninja -C "$TOOLS/uam" uam_tool > "$LOGS/uam_build.log" 2>&1 || { grep -m20 error "$LOGS/uam_build.log"; exit 1; }
fi
cp -f "$TOOLS/uam/uam" "$SRC/out/deko3d_tools/uam-build/"
"$SRC/out/deko3d_tools/uam-build/uam" --version 2>&1 | head -1 || true

if [ ! -x "$SRC/out/host_tools/zstd" ]; then
  rm -rf "$TOOLS/zstd"; cp -r "$SRC/app/thirdparty/reblue-XenosRecomp/thirdparty/zstd" "$TOOLS/zstd"
  make -C "$TOOLS/zstd/programs" -j "$JOBS" CC=clang zstd-release > "$LOGS/zstd_build.log" 2>&1 \
    || make -C "$TOOLS/zstd/programs" -j "$JOBS" CC=clang zstd >> "$LOGS/zstd_build.log" 2>&1 \
    || { tail -20 "$LOGS/zstd_build.log"; exit 1; }
  cp -f "$TOOLS/zstd/programs/zstd" "$SRC/out/host_tools/zstd"
fi
"$SRC/out/host_tools/zstd" --version 2>&1 | head -1

step "5/7 code generation: WWE All Stars base v5 + Title Update 2 -> app/generated"
cd "$SRC/app"
if [ -f generated/rexglue.cmake ] && [ -f generated/sources.cmake ] && [ -z "${RECODEGEN:-}" ]; then
  echo "app/generated already present (RECODEGEN=1 to run the generator again)"
else
  mkdir -p "$SRC/out"
  set +e
  REXSDK_DIR="$SRC/sdk" REXGLUE_DUMP_IMAGE="$SRC/out/renut_image.bin" \
    "$RG" -f codegen renut_manifest.toml > "$LOGS/codegen.log" 2>&1
  rc=$?
  set -e
  echo "codegen rc=$rc"; tail -12 "$LOGS/codegen.log"
  [ $rc -eq 0 ] || exit $rc
  echo "unresolved=$(grep -c Unresolved "$LOGS/codegen.log" || true) notcode=$(grep -c 'not in any code' "$LOGS/codegen.log" || true) errors=$(grep -ci error "$LOGS/codegen.log" || true)"
  du -sh generated; echo "generated cpp files: $(ls generated/*.cpp 2>/dev/null | wc -l)"
  ls -la "$SRC/out/renut_image.bin"
fi

step "6/7 shader dump from the UE3 packages (your own game + update)"
cd "$SRC"
rm -rf out/renut_shader_dump
python3 tools/wwe_package_shaders.py --game "$GAME" --update "$UPDATE" --out out/renut_shader_dump --jobs "$JOBS" \
  > "$LOGS/shaders_dump.log" 2>&1 || { tail -20 "$LOGS/shaders_dump.log"; exit 1; }
tail -2 "$LOGS/shaders_dump.log"
if [ -d "$RUNTIME" ] && ls "$RUNTIME"/*.bin >/dev/null 2>&1; then
  n=$(ls "$RUNTIME"/*.bin | wc -l); cp -f "$RUNTIME"/*.bin out/renut_shader_dump/
  echo "runtime shaders added: $n"
else
  echo "NOTE: no runtime shaders in $RUNTIME (the 5 shaders the game compiles at run time are not on the disc)."
  echo "      Run the port once and copy its captured vs_*.bin / ps_*.bin into runtime_shaders/ for a complete package."
fi
echo "containers in dump: $(ls out/renut_shader_dump/*.bin | wc -l)"

step "7/7 shader translation: XenosRecomp (HLSL, early alpha, SPIR-V) -> SPIRV-Cross/uam -> deko3d GLSL package"
export LD_LIBRARY_PATH="$SRC/out/host_tools" PATH="$SRC/out/host_tools:$PATH"
T=$SRC/out/host_tools
rm -rf "$SHADERS"; mkdir -p "$SHADERS/early_alpha_hlsl" "$SHADERS/spirv"

BANJO_HLSL_DUMP_ONLY=1 "$T/XenosRecomp" "$SRC/out/renut_shader_dump" "$SHADERS/early_alpha_pass1.cpp" \
  "$SRC/app/thirdparty/reblue-XenosRecomp/XenosRecomp/shader_common.h" "$SHADERS/early_alpha_hlsl" \
  > "$LOGS/shaders_pass1.log" 2>&1 || { tail -20 "$LOGS/shaders_pass1.log"; exit 1; }
echo "pass1 rc=0 hlsl=$(ls "$SHADERS/early_alpha_hlsl" | wc -l)"

python3 tools/renut_early_alpha.py "$SHADERS/early_alpha_hlsl" --jobs "$JOBS" > "$LOGS/early_alpha.log" 2>&1 \
  || { tail -20 "$LOGS/early_alpha.log"; exit 1; }
tail -2 "$LOGS/early_alpha.log"

BANJO_HLSL_OVERRIDE="$SHADERS/early_alpha_hlsl" BANJO_DEKO3D_SPIRV_DIR="$SHADERS/spirv" \
  "$T/XenosRecomp" out/renut_shader_dump "$SHADERS/shader_cache_deko3d.cpp" \
  app/thirdparty/reblue-XenosRecomp/XenosRecomp/shader_common.h > "$LOGS/shaders_pass2.log" 2>&1 \
  || { tail -20 "$LOGS/shaders_pass2.log"; exit 1; }
echo "pass2 rc=0 spirv=$(ls "$SHADERS/spirv" | wc -l)"
mkdir -p app/out/pc/renut_gpu
cp -f "$SHADERS/shader_cache_deko3d.cpp" app/out/pc/renut_gpu/shader_cache.cpp

python3 tools/deko3d_shaders.py --spirv "$SHADERS/spirv" --out "$SHADERS" --jobs "$JOBS" \
  > "$LOGS/shaders_deko3d.log" 2>&1 || { tail -30 "$LOGS/shaders_deko3d.log"; exit 1; }
tail -4 "$LOGS/shaders_deko3d.log"

python3 tools/deko3d_glsl_opt.py --in "$SHADERS/glsl" --out "$SHADERS/glsl_opt" > "$LOGS/shaders_opt.log" 2>&1 \
  || { tail -20 "$LOGS/shaders_opt.log"; exit 1; }
tail -1 "$LOGS/shaders_opt.log"

rm -rf app/out/renut_switch
python3 tools/deko3d_shader_package.py --glsl "$SHADERS/glsl_opt" --out app/out/renut_switch \
  > "$LOGS/shaders_pkg.log" 2>&1 || { tail -20 "$LOGS/shaders_pkg.log"; exit 1; }
tail -1 "$LOGS/shaders_pkg.log"

python3 tools/renut_switch_shader_cache.py --pc app/out/pc > "$LOGS/shaders_cache.log" 2>&1 \
  || { tail -20 "$LOGS/shaders_cache.log"; exit 1; }
tail -1 "$LOGS/shaders_cache.log"
ls -la app/out/renut_switch

echo; echo "BUILDER_OK"
