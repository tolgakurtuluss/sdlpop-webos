# Changelog

## 0.1.1
- DualSense and other gamepads: the TV's SDL already recognised the DualSense, but it never loaded the community controller list, because the list's lines are marked for Linux and SDL on the TV calls its platform "webOS". The package now carries the community list ([SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB)) and the game loads it: Xbox, DualShock, DualSense, Switch Pro, Logitech and hundreds of other USB and Bluetooth pads.
- A pad that isn't in the list gets a common generic layout, so it still plays. A `gamecontrollerdb.txt` of your own in `.SDLPoP/` is loaded too.
- The TV remote and the TV's virtual pads are not taken as gamepads: at start the game picks the first real pad.
- `sdlpop-webos.log` names every pad, how it was recognised (known pad, generic layout or not used) and the first 40 gamepad buttons pressed.
- Not tried on the TV yet with real pads.

## 0.1.0
- First public release. Same code as the 0.0.1 test build that runs on an LG webOS 5 TV.
- Game data copied once from a USB stick (folder `SDLPoP`, `PoP`, `PoP1`, `Prince` or `Prince of Persia`,
  or the top of the stick); accepts an SDLPoP `data` folder or the original DOS `.DAT` files.
- Help screen while no game data is found; the stick is checked every 2 seconds.
- Settings, saves, replays, screenshots and a log in the app's home folder (`.SDLPoP`).
- Remote: Back opens the pause menu, Red is action, Green and Yellow jump left and right, Blue quicksaves.
- Bundled SDL-webOS 2.30.12, with an automatic restart on the TV's own SDL (webOS 5 and later) if it
  can't open the display.
