#!/bin/bash
# Builds SDLPoP for LG webOS TVs (32-bit ARM, softfp) and packs the .ipk.
# No game data is downloaded or packed.
#
# Needs: git, curl, cmake, make, python3 (with venv), node/npm, readelf.
# Everything else (Zig, patchelf, ares-package, SDL-webOS, SDL2_image, SDLPoP)
# is fetched into work/.
#
# Offline override for local builds: SDL_WEBOS_LIB=/path/to/libSDL2-2.0.so.0
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$ROOT/work}
DIST=${DIST:-$ROOT/dist}

# ---- pinned versions ------------------------------------------------------
SDLPOP_REPO=https://github.com/NagyD/SDLPoP
SDLPOP_REF=aa2a17b55aaa89d52fa8ad8bf632fc2cc41ed818
SDL_IMAGE_REPO=https://github.com/libsdl-org/SDL_image
SDL_IMAGE_REF=ceb43e7ab3b9f8b50527d1b3a7f66e7ea2891186
# webosbrew's SDL-webOS (the SDL that Moonlight TV ships), bundled in the app
SDL_WEBOS_REPO=https://github.com/webosbrew/SDL-webOS
SDL_WEBOS_TAG=release-2.30.12-webos.6
SDL_WEBOS_URL=$SDL_WEBOS_REPO/releases/download/$SDL_WEBOS_TAG/SDL2-2.30.12-webos.tar.gz
SDL_WEBOS_SHA256=63dc9ea268bdf64801fce5e0c19585ee6aaf79f0b08486c853c47f922385c698
# community gamepad list (mdqinc/SDL_GameControllerDB), packed next to the program
GCDB_REV=ad9777100860e892d4970b7061e0efddd08f9f8a
GCDB_SHA256=c1f20cc2d80da42dcd056aaa95b4f1f1faa40eee7bb1bc8584b9633919b913b8
GCDB_LICENSE_SHA256=97f35b302b361680ec1e891e95d2d52097bb95abff361434916d99dc1305f127
ZIG_VERSION=0.17.1
ARES_VERSION=3.2.6
# ---------------------------------------------------------------------------

SYSROOT=$WORK/sysroot
TC=$WORK/tc
mkdir -p "$WORK/src" "$SYSROOT/include/SDL2" "$SYSROOT/lib" "$TC" "$DIST"

fetch() { # repo ref dir
  if [ ! -d "$3/.git" ]; then
    git init -q "$3" && git -C "$3" remote add origin "$1"
  fi
  git -C "$3" fetch -q --depth 1 origin "$2" && git -C "$3" checkout -q -f FETCH_HEAD
}

echo "==> tools (Zig $ZIG_VERSION, patchelf, ares-package $ARES_VERSION)"
if [ ! -x "$WORK/venv/bin/python" ]; then
  python3 -m venv "$WORK/venv"
  "$WORK/venv/bin/pip" install -q "ziglang==$ZIG_VERSION" patchelf
fi
if [ ! -x "$WORK/ares/node_modules/.bin/ares-package" ]; then
  mkdir -p "$WORK/ares" && (cd "$WORK/ares" && npm install -q --no-audit --no-fund "@webos-tools/cli@$ARES_VERSION" >/dev/null)
fi
# webOS userland is softfp ARMv7; glibc 2.17 target keeps symbol versions old
for t in cc c++; do
  cat > "$TC/zig-$t" <<EOF
#!/bin/sh
exec "$WORK/venv/bin/python" -m ziglang $t -target arm-linux-gnueabi.2.17 -mcpu=cortex_a9 -mfloat-abi=softfp -mfpu=neon -fno-sanitize=all "\$@"
EOF
done
for t in ar ranlib; do printf '#!/bin/sh\nexec "%s/venv/bin/python" -m ziglang %s "$@"\n' "$WORK" "$t" > "$TC/zig-$t"; done
chmod +x "$TC"/zig-*
cat > "$TC/toolchain.cmake" <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)
set(CMAKE_C_COMPILER $TC/zig-cc)
set(CMAKE_CXX_COMPILER $TC/zig-c++)
set(CMAKE_AR $TC/zig-ar)
set(CMAKE_RANLIB $TC/zig-ranlib)
set(CMAKE_FIND_ROOT_PATH $SYSROOT)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
EOF

echo "==> SDL-webOS ($SDL_WEBOS_TAG)"
if [ ! -f "$SYSROOT/lib/libSDL2-2.0.so.0" ]; then
  if [ -n "${SDL_WEBOS_LIB:-}" ]; then
    cp -L "$SDL_WEBOS_LIB" "$SYSROOT/lib/libSDL2-2.0.so.0"
  else
    curl -fsSL -o "$WORK/sdl-webos.tar.gz" "$SDL_WEBOS_URL"
    echo "$SDL_WEBOS_SHA256  $WORK/sdl-webos.tar.gz" | sha256sum -c -
    rm -rf "$WORK/sdl-webos-bin" && mkdir -p "$WORK/sdl-webos-bin"
    tar xzf "$WORK/sdl-webos.tar.gz" -C "$WORK/sdl-webos-bin"
    cp -L "$(find "$WORK/sdl-webos-bin" -name 'libSDL2-2.0.so.0' | head -1)" "$SYSROOT/lib/libSDL2-2.0.so.0"
  fi
fi
ln -sf libSDL2-2.0.so.0 "$SYSROOT/lib/libSDL2.so"
# headers come from the same tag, with an SDL_config.h made by its CMake
if [ ! -f "$SYSROOT/include/SDL2/SDL_config.h" ]; then
  fetch "$SDL_WEBOS_REPO" "refs/tags/$SDL_WEBOS_TAG" "$WORK/src/sdl-webos"
  cmake -S "$WORK/src/sdl-webos" -B "$WORK/build/sdlcfg" -DCMAKE_TOOLCHAIN_FILE="$TC/toolchain.cmake" \
    -DSDL_STATIC=OFF -DSDL_TEST=OFF >/dev/null
  cp "$WORK/src/sdl-webos/include/"*.h "$SYSROOT/include/SDL2/"
  cp "$(find "$WORK/build/sdlcfg" -path '*include-config*' -name SDL_config.h | head -1)" "$SYSROOT/include/SDL2/SDL_config.h"
  cp "$(find "$WORK/build/sdlcfg" -name SDL_revision.h | head -1)" "$SYSROOT/include/SDL2/" || true
fi

echo "==> SDL2_image (static, PNG only)"
if [ ! -f "$SYSROOT/lib/libSDL2_image.a" ]; then
  fetch "$SDL_IMAGE_REPO" "$SDL_IMAGE_REF" "$WORK/src/SDL_image"
  # stb_image's NEON path crashes the clang ARM backend, so plain C
  cmake -S "$WORK/src/SDL_image" -B "$WORK/build/sdlimage" -DCMAKE_TOOLCHAIN_FILE="$TC/toolchain.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_FLAGS="-DSTBI_NO_SIMD" -DBUILD_SHARED_LIBS=OFF \
    -DSDL2IMAGE_SAMPLES=OFF -DSDL2IMAGE_TESTS=OFF -DSDL2IMAGE_VENDORED=OFF -DSDL2IMAGE_DEPS_SHARED=OFF \
    -DSDL2IMAGE_BACKEND_STB=ON -DSDL2IMAGE_PNG=ON -DSDL2IMAGE_PNG_SAVE=ON \
    -DSDL2IMAGE_AVIF=OFF -DSDL2IMAGE_BMP=OFF -DSDL2IMAGE_GIF=OFF -DSDL2IMAGE_JPG=OFF -DSDL2IMAGE_JXL=OFF \
    -DSDL2IMAGE_LBM=OFF -DSDL2IMAGE_PCX=OFF -DSDL2IMAGE_PNM=OFF -DSDL2IMAGE_QOI=OFF -DSDL2IMAGE_SVG=OFF \
    -DSDL2IMAGE_TGA=OFF -DSDL2IMAGE_TIF=OFF -DSDL2IMAGE_WEBP=OFF -DSDL2IMAGE_XCF=OFF -DSDL2IMAGE_XPM=OFF \
    -DSDL2IMAGE_XV=OFF -DSDL2_INCLUDE_DIR="$SYSROOT/include/SDL2" -DSDL2_LIBRARY="$SYSROOT/lib/libSDL2.so" \
    -DSDL2_DIR=/nonexistent -DCMAKE_INSTALL_PREFIX="$SYSROOT" >/dev/null
  make -C "$WORK/build/sdlimage" -j"$(nproc)" install >/dev/null
fi

echo "==> gamepad list (SDL_GameControllerDB $GCDB_REV)"
mkdir -p "$WORK/gamecontrollerdb"
for f in gamecontrollerdb.txt:$GCDB_SHA256 LICENSE:$GCDB_LICENSE_SHA256; do
  name=${f%%:*}; sum=${f##*:}
  if ! echo "$sum  $WORK/gamecontrollerdb/$name" | sha256sum -c --status - 2>/dev/null; then
    curl -fsSL -o "$WORK/gamecontrollerdb/$name" "https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/$GCDB_REV/$name"
    echo "$sum  $WORK/gamecontrollerdb/$name" | sha256sum -c -
  fi
done

echo "==> SDLPoP ($SDLPOP_REF) + patches/sdlpop-webos.patch"
SRC=$WORK/src/SDLPoP
fetch "$SDLPOP_REPO" "$SDLPOP_REF" "$SRC"
git -C "$SRC" clean -qfdx
git -C "$SRC" apply "$ROOT/patches/sdlpop-webos.patch"
python3 "$ROOT/scripts/embed.py" "$ROOT/webos/help.png" webos_help_png "$SRC/src/webos_help_png.h"

VER=$(python3 -c 'import json;print(json.load(open("'"$ROOT"'/webos/appinfo.json"))["version"])')
B=$WORK/build/sdlpop; mkdir -p "$B"
OBJS=()
for f in main data seg000 seg001 seg002 seg003 seg004 seg005 seg006 seg007 seg008 seg009 seqtbl \
         replay options lighting screenshot menu midi opl3 stb_vorbis webos webos_pads; do
  "$TC/zig-cc" -std=gnu99 -O2 -g -Wall -Wno-unused -D_GNU_SOURCE=1 -DWEBOS_TV -DWEBOS_PORT_VERSION="\"$VER\"" \
    -I"$SYSROOT/include/SDL2" -I"$SYSROOT/include" -c "$SRC/src/$f.c" -o "$B/$f.o"
  OBJS+=("$B/$f.o")
done
"$TC/zig-cc" -o "$B/prince" "${OBJS[@]}" "$SYSROOT/lib/libSDL2_image.a" -L"$SYSROOT/lib" -lSDL2 -lm \
  -Wl,--allow-shlib-undefined
# DT_RPATH (not RUNPATH): it wins over the LD_LIBRARY_PATH webOS sets, so the bundled SDL loads first
"$WORK/venv/bin/patchelf" --force-rpath --set-rpath '$ORIGIN/lib' "$B/prince"
readelf -d "$B/prince" | grep -E "NEEDED|RPATH"

echo "==> package"
SRC="$SRC" B="$B" SYSROOT="$SYSROOT" WORK="$WORK" DIST="$DIST" "$ROOT/scripts/make-ipk.sh"
