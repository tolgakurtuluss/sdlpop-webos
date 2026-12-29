# Changelog

## 0.1.0
- First public release. Same code as the 0.0.1 test build that runs on an LG webOS 5 TV.
- Game data copied once from a USB stick (folder `SDLPoP`, `PoP`, `PoP1`, `Prince` or `Prince of Persia`,
  or the top of the stick); accepts an SDLPoP `data` folder or the original DOS `.DAT` files.
- Help screen while no game data is found; the stick is checked every 2 seconds.
- Settings, saves, replays, screenshots and a log in the app's home folder (`.SDLPoP`).
- Remote: Back opens the pause menu, Red is action, Green and Yellow jump left and right, Blue quicksaves.
- Bundled SDL-webOS 2.30.12, with an automatic restart on the TV's own SDL (webOS 5 and later) if it
  can't open the display.
