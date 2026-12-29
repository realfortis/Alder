# SPDX-License-Identifier: GPL-3.0-or-later
"""Draw the Alder activity indicator animation from geometry. Requires Pillow."""
from math import cos, pi, sin
from pathlib import Path
from PIL import Image, ImageDraw

frames = []
for frame in range(48):
    phase = 2 * pi * frame / 48
    image = Image.new("RGB", (1200, 480), "#102833")
    draw = ImageDraw.Draw(image)
    spread = round(110 * (1 - cos(phase)))
    left = 392 - spread
    right = 1200 - left
    draw.rounded_rectangle((left, 116, right, 364), 120, "#040b10")
    draw.ellipse((left+56, 176, left+184, 304), outline="#315254", width=12)
    draw.arc((left+56, 176, left+184, 304), -90+frame*7.5, 138+frame*7.5, "#ffc870", width=12)
    for i in range(7 + spread // 12):
        y = int(13 + 44 * (0.5 + 0.5 * sin(2*phase + i*0.85)))
        x = right - 80 - i*23
        draw.rounded_rectangle((x-7, 240-y, x+7, 240+y), 7, "#6be0c1")
    frames.append(image.resize((600, 240), Image.Resampling.LANCZOS))
frames[0].save(Path(__file__).parent / "Resources/Gifs/highlights-notch.gif",
               save_all=True, append_images=frames[1:], duration=70, loop=0)
