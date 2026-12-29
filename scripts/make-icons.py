# Plain icons for the webOS launcher (no art from the game).
from PIL import Image, ImageDraw, ImageFont
def icon(size, path):
    s = size * 4
    img = Image.new("RGBA", (s, s), (20, 16, 40, 255))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([s*0.06, s*0.06, s*0.94, s*0.94], radius=s*0.12, outline=(200, 150, 70, 255), width=int(s*0.035))
    # torch: stick and flame
    d.rectangle([s*0.47, s*0.50, s*0.53, s*0.80], fill=(140, 100, 60, 255))
    d.polygon([(s*0.50, s*0.16), (s*0.62, s*0.40), (s*0.56, s*0.52), (s*0.44, s*0.52), (s*0.38, s*0.40)], fill=(240, 150, 40, 255))
    d.polygon([(s*0.50, s*0.28), (s*0.56, s*0.42), (s*0.50, s*0.50), (s*0.44, s*0.42)], fill=(255, 230, 120, 255))
    f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf", int(s*0.15))
    d.text((s*0.5, s*0.88), "PoP", font=f, fill=(232, 190, 90, 255), anchor="mb")
    img.resize((size, size), Image.LANCZOS).save(path)
icon(80, "webos/icon.png"); icon(130, "webos/largeIcon.png")
