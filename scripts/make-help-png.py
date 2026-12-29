# Draws the help screen shown on the TV while there is no game data yet.
import sys
from PIL import Image, ImageDraw, ImageFont
W, H = 1280, 720
img = Image.new("RGB", (W, H), (12, 10, 24))
d = ImageDraw.Draw(img)
F = "/usr/share/fonts/truetype/dejavu/"
title = ImageFont.truetype(F + "DejaVuSerif-Bold.ttf", 46)
head = ImageFont.truetype(F + "DejaVuSans-Bold.ttf", 28)
body = ImageFont.truetype(F + "DejaVuSans.ttf", 25)
small = ImageFont.truetype(F + "DejaVuSans.ttf", 22)
gold, white, grey = (232, 190, 90), (235, 235, 235), (160, 160, 175)
d.rectangle([40, 40, W - 40, H - 40], outline=(90, 70, 40), width=3)
d.text((W // 2, 100), "Prince of Persia  (SDLPoP)", font=title, fill=gold, anchor="mm")
d.text((W // 2, 165), "The game data isn't on this TV yet.", font=head, fill=white, anchor="mm")
lines = [
    "1.  On a computer, make a folder named  SDLPoP  at the top of a USB stick.",
    "2.  Put the game data in it: the  data  folder of an SDLPoP release,",
    "     or the .DAT files of the original DOS game (PRINCE.DAT, KID.DAT, LEVELS.DAT ...).",
    "3.  Plug the stick into the TV. The files are copied and the game starts by itself.",
]
y = 230
for l in lines:
    d.text((100, y), l, font=body, fill=white); y += 46
y += 20
d.text((100, y), "Remote in the game", font=head, fill=gold); y += 44
for l in [
    "Arrows: run, jump, climb, crouch      Red: action (pick up, strike, careful step)",
    "Green / Yellow: jump left / right      Blue: quicksave      Back: pause menu",
    "A gamepad is easier: D-pad moves, X or triggers = action, Start = menu.",
]:
    d.text((100, y), l, font=small, fill=grey); y += 36
d.text((W // 2, H - 80), "Press Back to leave.   The game data is not part of this app.", font=small, fill=grey, anchor="mm")
img.save(sys.argv[1], optimize=True)
