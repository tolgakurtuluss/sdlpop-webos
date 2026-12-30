Prince of Persia (SDLPoP) for LG webOS TVs - unofficial port

SDLPoP is an open-source port of Prince of Persia, based on the disassembly
of the DOS version (https://github.com/NagyD/SDLPoP, GPL-3.0).

This app holds no game data. Bring your own:
  1. Make a folder named SDLPoP at the top of a USB stick.
  2. Put the game data in it: the "data" folder of an SDLPoP release,
     or the .DAT files of the original DOS game (PRINCE.DAT, KID.DAT, LEVELS.DAT, ...).
  3. Plug the stick into the TV and start the app. The files are copied once
     and the game starts. Folders named PoP, Prince or "Prince of Persia" work too.

Where things are on the TV (the app's own home folder, <HOME>/.SDLPoP):
  data/ and *.DAT       copied game data
  SDLPoP.ini            settings (copied once from the app, edit freely)
  sdlpop-webos.log      log of this start (sdlpop-webos.previous.log: the one before)
  QUICKSAVE.SAV, PRINCE.SAV, PRINCE.HOF, replays/, screenshots/

Remote: arrows move, Red = action (Shift), Green = jump left, Yellow = jump right,
Blue = quicksave, Back = pause menu (quickload, settings, quit).
A gamepad is easier: D-pad moves, X or the triggers = action, Start = menu.
DualSense, DualShock, Xbox, Switch Pro, Logitech and hundreds of other USB and
Bluetooth pads are recognised from the community list packed with the app
(gamecontrollerdb.txt). A pad that isn't in the list gets a generic layout.
Your own gamecontrollerdb.txt in .SDLPoP is loaded too. The log names each pad.

If the screen stays black or the app closes, send sdlpop-webos.log.
If the bundled SDL can't open the display, the app starts again on the TV's own
SDL and remembers it (file use-tv-sdl; delete it to try the bundled one again).
