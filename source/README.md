# Building wwenx from source

This folder holds everything needed to build the wwenx runtime package (`wwenx.nro`) from source, plus the patch that turns the public [renut_nx_ultimate_base](https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base) tree into the WWE All Stars port.

No copyrighted game files are distributed here. The build reads your own legally dumped copy of WWE All Stars for Xbox 360 and its Title Update 2 and never uploads or commits them.

## Files

| File | Purpose |
|---|---|
| `wwenx-switch.patch` | The port against `renut_nx_ultimate_base` commit `f4ee8fea0aa1c6d7e7c41fb24e23538a18c8b05f`: renderer integration, packet-driven colour-target fix, game hooks, custom menu, boot screen, build configuration and tools. |
| `build_in_docker.sh` | Runs both stages with Docker from the repository root (WSL2 or Linux). |
| `builder.sh` | Stage 1 (host tools image): source tree, patch, code generation, shader tools, shader dump and translation. |
| `switch.sh` | Stage 2 (switch-dev image): CMake/Ninja build with devkitA64 that links `wwenx.nro`. |

## Requirements

- A PC with Docker running under **WSL2** (Windows) or Linux, x86-64.
- About 20 GB of free disk space for the Docker volume and images.
- Internet access: the script pulls two public Docker images and fetches the pinned recompilation base, SPIRV-Cross source and Microsoft DXC.
  - `silkeh/clang:20` — host tools (Clang 20, CMake, Ninja, Python 3 with numpy and xxhash).
  - `ghcr.io/autorunhq/switch-dev:latest` — devkitPro toolchain used by the original Switch build (devkitA64, libnx, switch-ffmpeg).
- Your own legally extracted **WWE All Stars (Xbox 360)** disc and **Title Update 2**.
- No network services, emulators or consoles are needed: the build is a normal cross-compilation.

## Inputs

Put your own dumped files inside the repository in folders that are already ignored by `.gitignore`:

```text
game/
  default.xex            (or Default.xex)
  Game/ ...              (the rest of the extracted disc)
update/
  default.xexp
  Engine.xxx
  Game.xxx
  UI_*.xxx
  Coalesced.*
  PatchTOC.txt
runtime_shaders/         (optional, see below)
  vs_*.bin
  ps_*.bin
```

- `game/` is your extracted disc. Code generation reads `default.xex`, and the shader dump reads the UE3 packages (`.xxx`) from `game/` and `update/`.
- `update/` is Title Update 2 (`tu00000005_00000000`). The patch is applied during code generation from `default.xexp`.
- `runtime_shaders/` holds the **five shaders the game compiles at run time** (they are not stored in any `.xxx` package, so they cannot be extracted from the disc):

  ```text
  ps_133cf57390d27da0.bin
  ps_51df8a21d8d0282e.bin
  ps_679f686b621b1c60.bin
  vs_2fdf9e2ed515f98e.bin
  vs_f8eef827ef514af3.bin
  ```

  They are captured on a real console by reNut's shader capture during a run. The official `wwenx.nro` embeds them (2,024 shaders in total: 2,019 from the packages + 5 runtime). Without this folder the build still succeeds, but only packages the 2,019 shaders from disc and update, and effects that need the 5 runtime shaders will not draw correctly. Use only captures from your own game session.

You can keep the folders elsewhere with `GAME_DIR`, `UPDATE_DIR` and `RUNTIME_SHADERS_DIR`.

## Build

From the repository root (WSL2 or Linux):

```bash
bash source/build_in_docker.sh
```

The first run pulls the images and downloads the pinned sources; later runs reuse the Docker volume `wwenx-src` (base tree, built host tools, generated game code, shader dumps) and only rebuild what changed.

If you already have a volume from v0.1.0, use a new one for v1.0.0 (for example `VOLUME=wwenx-src-1.0.0`): the patch applies to the clean base only.

Useful environment variables:

| Variable | Default | Meaning |
|---|---|---|
| `JOBS` | `4` | Parallel jobs for host tools, code generation, shader passes and the Switch link. Set it to your CPU thread count. |
| `VOLUME` | `wwenx-src` | Docker volume holding the persistent build tree. |
| `GAME_DIR`, `UPDATE_DIR`, `RUNTIME_SHADERS_DIR` | `./game`, `./update`, `./runtime_shaders` | Where your own inputs live. |
| `BUILDER_IMAGE` | `silkeh/clang:20` | Host tools image (must provide Clang 18 or newer). |
| `SWITCH_IMAGE` | `ghcr.io/autorunhq/switch-dev:latest` | devkitPro image for the final link. |
| `RECODEGEN` | empty | Set to `1` to re-run code generation even if `app/generated` already exists. |

## Output

```text
saida/
  wwenx.nro              the final runtime (if the build kept the ELF: wwenx.elf beside it)
  logs/                  one log per stage (apt.log, host_*.log, codegen.log, shaders_*.log, switch_*.log)
```

To assemble the release package, put these files together:

```text
switch/wwenx/wwenx.nro                      <- saida/wwenx.nro
switch/wwenx/wwenx.toml                     <- app/katamari_switch.toml
switch/wwenx/LEIA-ME.txt                    <- dist/switch/wwenx/LEIA-ME.txt
switch/wwenx/CREDITOS.txt                   <- dist/switch/wwenx/CREDITOS.txt
```

## What the build does

**Stage 1 — `builder.sh` (Clang 20 image)**

1. Clones `renut_nx_ultimate_base` at commit `f4ee8fea0aa1c6d7e7c41fb24e23538a18c8b05f` into the Docker volume and applies `wwenx-switch.patch`.
2. Copies your `default.xex` and `default.xexp` into `app/assets/`.
3. Downloads the Microsoft DirectX Shader Compiler Linux release (`dxc-linux` and `libdxcompiler.so`) into XenosRecomp's `dxc-bin` folder. DXC is a build tool only; it is not included in the repository or the NRO.
4. Builds the host code generator (`rexglue`) from the base's SDK preset `linux-amd64` with Clang 20.
5. Builds the host shader tools: reNut's XenosRecomp (`XENOS_RECOMP_RENUT=ON`, `XENOS_RECOMP_DXIL=OFF`), SPIRV-Cross (pinned commit `b8bd9d53398efe5207b6eff552444453c53149f8`), the patched `uam` and the `zstd` command-line tool.
6. Runs `rexglue -f codegen` on `app/renut_manifest.toml`: statically recompiles the PowerPC executable with Title Update 2 into C++ under `app/generated/` and dumps `out/renut_image.bin`.
7. Runs the shader chain:
   - `tools/wwe_package_shaders.py` extracts the UE3 shader containers from your `.xxx` packages into `out/renut_shader_dump/` (2,019 on the retail USA disc + TU2), then adds any `runtime_shaders/*.bin`.
   - XenosRecomp pass 1 dumps HLSL (`BANJO_HLSL_DUMP_ONLY=1`), `tools/renut_early_alpha.py` fixes early-alpha test forms in place, then XenosRecomp pass 2 emits deko3d SPIR-V.
   - `tools/deko3d_shaders.py` runs SPIRV-Cross and uam to produce DKSH/GLSL, `tools/deko3d_glsl_opt.py` applies the GLSL optimisation passes, `tools/deko3d_shader_package.py` builds `deko3d_glsl.bin`, and `tools/renut_switch_shader_cache.py` builds `shader_cache_switch.cpp` and `spirv_cache.zst`.

**Stage 2 — `switch.sh` (switch-dev image)**

Configures and builds `app` with CMake and Ninja using the devkitA64 toolchain, linking the rexglue runtime, the renut renderer against deko3d, the generated game code and the embedded shader package into `renut.nro`, then copies it to `saida/wwenx.nro`.

A first full build is slow (tens of minutes for tools, code generation and shaders; the generated game code is the largest compile). Incremental runs reuse the volume.

## Notes and limitations

- The port targets the USA Xbox 360 disc with title ID `54510866` and Title Update 2 (`tu00000005_00000000`). The code generator checks `default.xex` (`521c2325…a6892`) and applies `default.xexp` (`a6a45704…ed6a`); other dumps are not supported.
- The script downloads two Docker images and the sources listed above. Every other input comes from your own game files or from this repository.
- The build does not package a release ZIP, does not include game data, and does not bypass any console checks. Installing an NRO on a console requires your own SD card setup and custom firmware.
- `app/katamari_switch.toml` is the default configuration template. The player file `wwenx.toml` in the release is a copy of it.
- Version and title strings come from the patch and the base's NACP step.

## License

wwenx is distributed under the GNU General Public License v3. See the repository root [LICENSE](../LICENSE). The patch is provided against the upstream base and remains under the licences of the projects it derives from; see the credits in the main [README](../README.md).
