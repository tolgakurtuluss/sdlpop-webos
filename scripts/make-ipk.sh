#!/bin/bash
# Packs the webOS build of SDLPoP as an .ipk (called by build.sh). No game data goes in.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
: "${SRC:?}" "${B:?}" "${SYSROOT:?}" "${WORK:?}" "${DIST:?}"
APPID=$(python3 -c 'import json;print(json.load(open("'"$ROOT"'/webos/appinfo.json"))["id"])')
VER=$(python3 -c 'import json;print(json.load(open("'"$ROOT"'/webos/appinfo.json"))["version"])')
STAGE=$(mktemp -d); trap 'rm -rf "$STAGE"' EXIT
A=$STAGE/$APPID; mkdir -p "$A/lib" "$A/licenses"

STRIP=""
for s in llvm-strip llvm-strip-20 llvm-strip-19 llvm-strip-18 arm-linux-gnueabi-strip; do
  if command -v "$s" >/dev/null; then STRIP=$s; break; fi
done
[ -n "$STRIP" ] || { echo "ERROR: no ARM-capable strip (install llvm or binutils-arm-linux-gnueabi)" >&2; exit 1; }
"$STRIP" -o "$A/prince" "$B/prince"
chmod 755 "$A/prince"
cp -L "$SYSROOT/lib/libSDL2-2.0.so.0" "$A/lib/"; chmod 755 "$A/lib/libSDL2-2.0.so.0"
cp "$ROOT/webos/appinfo.json" "$ROOT/webos/icon.png" "$ROOT/webos/largeIcon.png" "$ROOT/webos/README-TV.txt" "$A/"
cp "$SRC/SDLPoP.ini" "$A/SDLPoP.ini"
cp "$WORK/gamecontrollerdb/gamecontrollerdb.txt" "$A/gamecontrollerdb.txt"

L=$A/licenses
cp "$ROOT/LICENSE" "$L/LICENSE-SDLPoP-and-port-GPL-3.0.txt"
head -25 "$SRC/src/opl3.c" > "$L/LICENSE-opl3.txt"
grep -m1 -B2 -A3 "public domain" "$SRC/src/stb_vorbis.c" > "$L/LICENSE-stb_vorbis.txt"
if [ -f "$WORK/src/sdl-webos/LICENSE.txt" ]; then cp "$WORK/src/sdl-webos/LICENSE.txt" "$L/LICENSE-SDL2.txt"
else printf 'SDL2 (SDL-webOS 2.30.12): zlib License, https://github.com/webosbrew/SDL-webOS\n' > "$L/LICENSE-SDL2.txt"; fi
cp "$WORK/src/SDL_image/LICENSE.txt" "$L/LICENSE-SDL2_image.txt"
sed -n '/^This software is available under 2 licenses/,/^\*\//p' "$WORK/src/SDL_image/src/stb_image.h" > "$L/LICENSE-stb_image.txt"
cp "$WORK/gamecontrollerdb/LICENSE" "$L/LICENSE-SDL_GameControllerDB.txt"
cp "$ROOT/THIRD_PARTY.md" "$L/THIRD_PARTY.md"
for f in "$L"/*; do [ -s "$f" ] || { echo "empty $f" >&2; exit 1; }; done

# no game data in the package
if find "$A" -iname '*.dat' -o -iname 'res*.png' -o -iname 'res*.bin' -o -iname '*.pal' | grep -q .; then
  echo "ERROR: game data in package" >&2; exit 1
fi

mkdir -p "$DIST"; rm -f "$DIST/${APPID}_${VER}_arm.ipk"
"$WORK/ares/node_modules/.bin/ares-package" --no-minify -o "$DIST" "$A"
ls -la "$DIST"
