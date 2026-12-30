# Third-party components

| Component | Use | License |
|---|---|---|
| [SDLPoP](https://github.com/NagyD/SDLPoP) by NagyD and contributors | The game engine, built from source with `patches/sdlpop-webos.patch` | GPL-3.0 |
| Nuked OPL3 (`src/opl3.c`, part of SDLPoP) | Music synthesis | GPL-2.0-or-later |
| stb_vorbis (`src/stb_vorbis.c`, part of SDLPoP) | OGG music decoding | Public domain / MIT |
| [SDL-webOS](https://github.com/webosbrew/SDL-webOS) 2.30.12 | Window, input, audio; shipped in `lib/` | zlib |
| [SDL_image](https://github.com/libsdl-org/SDL_image) 2.8 | PNG loading and saving, linked statically | zlib |
| stb_image (part of SDL_image) | PNG decoding | Public domain / MIT |
| [SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB) | Community gamepad list, fetched at a pinned commit and shipped as `gamecontrollerdb.txt` | zlib |
| `compat/` (from the author's webOS game ports, e.g. [sm64coopdx-webos](https://github.com/tolgakurtuluss/sm64coopdx-webos)) | Build-time firmware load check | Apache-2.0 |
| [webOS CLI](https://github.com/webos-tools/cli) | Build-time packaging only | Apache-2.0 |
| [Zig](https://ziglang.org) | Build-time cross compiler only | MIT |

**The game data is not part of this repository or its releases.** Prince of Persia's levels,
graphics and sounds remain the property of their rights holders. You supply them yourself
(see the README).
