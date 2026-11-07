#!/usr/bin/env python3
"""Draw icon.png (512x512): a cowboy hat and a sheriff's star against a setting sun."""
import math
import os

from PIL import Image, ImageDraw

S = 1024
img = Image.new("RGB", (S, S))
d = ImageDraw.Draw(img)
for y in range(S):
    k = y / S
    top, bot = (58, 26, 74), (255, 150, 70)
    d.line([(0, y), (S, y)], fill=tuple(int(a + (b - a) * k) for a, b in zip(top, bot)))
d.ellipse([262, 330, 762, 830], fill=(255, 205, 110))
d.rectangle([0, 760, S, S], fill=(90, 40, 30))
d.polygon([(0, 760), (180, 690), (330, 760)], fill=(110, 50, 36))
d.polygon([(600, 760), (820, 670), (S, 760)], fill=(110, 50, 36))
# hat
d.ellipse([170, 470, 854, 640], fill=(70, 42, 28))
d.ellipse([180, 465, 844, 620], fill=(122, 78, 48))
d.rounded_rectangle([330, 300, 694, 560], 90, fill=(122, 78, 48))
d.polygon([(450, 300), (512, 350), (574, 300)], fill=(95, 58, 36))
d.rectangle([330, 500, 694, 545], fill=(45, 28, 20))
# star
cx, cy = 512, 820
pts = []
for i in range(10):
    a = -math.pi / 2 + i * math.pi / 5
    r = 130 if i % 2 == 0 else 58
    pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
d.polygon(pts, fill=(255, 209, 102), outline=(150, 100, 20))
d.ellipse([cx - 26, cy - 26, cx + 26, cy + 26], fill=(200, 140, 30))
img.resize((512, 512), Image.LANCZOS).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "icon.png"))
