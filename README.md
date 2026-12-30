# Prince of Persia (SDLPoP) for LG webOS TVs

An unofficial webOS port of [SDLPoP](https://github.com/NagyD/SDLPoP), the open-source Prince of Persia
built from the disassembly of the 1989 DOS game. It runs natively on the TV, needs no PC while playing,
and plays with a gamepad or the TV remote.

![Title screen on an LG webOS TV](docs/screenshots/title.png)

| | |
|---|---|
| ![Dungeon](docs/screenshots/dungeon.png) | ![Sword fight with a guard](docs/screenshots/guard.png) |

**No game data is included.** You bring your own copy of the game files (see [Game data](#game-data)).

## Supported hardware

| TV | Status |
|---|---|
| LG 50UN73006LA, webOS 5 (5.6.2), rooted | Working |
| Other LG webOS TVs | The build loads on webOS 1.2 to 11 in a firmware library check; not play-tested |

The game is tiny: the app is about 1 MB and uses a few tens of MB of memory.

## Installation

1. Download `com.tk.sdlpop_<version>_arm.ipk` from the [latest release](../../releases/latest).
2. Install it with webOS Dev Manager, the Homebrew Channel, or the webOS CLI:
   ```bash
   ares-install --device tv com.tk.sdlpop_<version>_arm.ipk
   ```
3. Start **Prince of Persia (SDLPoP)** from the TV's app list.

Developer Mode is enough; root is not required.

## Game data

The app needs the data of the original DOS game (about 1,000 small files, under 1 MB of content).

1. On a computer, make a folder named `SDLPoP` at the top of a USB stick.
2. Put the game data in it, in either form:
   - the `data` folder of an SDLPoP release, or
   - the `.DAT` files of the original DOS game (`PRINCE.DAT`, `KID.DAT`, `LEVELS.DAT`, `VDUNGEON.DAT`, ...).
3. Plug the stick into the TV and start the app. The files are copied once, and the game starts.

Folders named `PoP`, `PoP1`, `Prince` or `Prince of Persia`, or the top of the stick, work too.
Upper and lower case in file names don't matter. Until the data is found, the app shows this help screen
and checks the stick every 2 seconds:

![Help screen](docs/screenshots/help-screen.png)

## Controls

| Action | Remote | Gamepad |
|---|---|---|
| Run, jump, climb, crouch | Arrows | D-pad or left stick |
| Action (pick up, strike, careful step) | Red | X or triggers |
| Jump left / right | Green / Yellow | Up + left / right |
| Quicksave | Blue | Pause menu |
| Pause menu (quickload, settings, quit) | Back | Start |

A gamepad is the easiest way to play. The app carries the community gamepad list
([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)), so DualSense, DualShock, Xbox, Switch Pro,
Logitech and hundreds of other USB and Bluetooth pads are recognised. A pad that isn't in the list gets a common
generic layout. To add your own mappings, put a `gamecontrollerdb.txt` in `.SDLPoP/`. The TV remote is not taken
as a gamepad, and the log names every pad, how it was recognised and the first 40 buttons pressed.

Keyboard keys from the SDLPoP README work too, and can be changed in **Settings > Controls**.

## Files on the TV

Everything lives in the app's home folder, in `.SDLPoP/`:

| File | What it is |
|---|---|
| `data/`, `*.DAT` | The copied game data |
| `SDLPoP.ini` | Settings, copied once from the app; edit freely |
| `QUICKSAVE.SAV`, `PRINCE.SAV`, `PRINCE.HOF` | Saves and hall of fame |
| `replays/`, `screenshots/`, `mods/` | SDLPoP's own folders |
| `sdlpop-webos.log` | Log of the last start (`sdlpop-webos.previous.log`: the one before) |

If the screen stays black or the app closes, the log says why. If the bundled SDL can't open the display,
the app starts again on the TV's own SDL and remembers that choice in a file named `use-tv-sdl`
(delete it to try the bundled SDL again).

## Building

```bash
scripts/build.sh
```

The script fetches pinned versions of Zig (used as the ARM cross compiler), SDL-webOS, SDL_image and SDLPoP,
applies [`patches/sdlpop-webos.patch`](patches/sdlpop-webos.patch) and writes the `.ipk` to `dist/`.
It needs git, curl, cmake, make, Python 3, Node.js and an ARM-capable strip (llvm-strip or arm-linux-gnueabi-strip). GitHub Actions builds every push; raising the version
in `webos/appinfo.json` on `main` publishes a release, with notes from [CHANGELOG.md](CHANGELOG.md).

The patch adds `src/webos.c` and `src/webos.h` (paths, log, USB import, help screen, SDL fallback, remote keys)
and small hooks in `main.c` and `seg009.c`.

## License

The port's own files and SDLPoP are under the GNU General Public License v3.0 ([LICENSE](LICENSE)).
Other components are listed in [THIRD_PARTY.md](THIRD_PARTY.md).

Prince of Persia is a trademark of its owner. This project is not affiliated with or endorsed by the rights
holders of Prince of Persia or by LG. Thanks to NagyD and the SDLPoP contributors, and to the webosbrew
community for SDL-webOS.
