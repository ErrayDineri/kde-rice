#!/usr/bin/env python3
"""Build the NeoGlass GRUB theme (minimal, colors from the Samurai wallpaper) into ~/projects/kde-rice/boot/grub/neoglass.

Resolution-safe: every position is a percentage, fonts are small fixed pixel sizes
(GRUB can't scale fonts), and the menu box is tall enough for ~8 entries even at 1024x768.
Also writes the shared background to ~/projects/kde-rice/boot/background.png (used by SDDM too).
"""
import os, shutil, subprocess
import numpy as np
from PIL import Image, ImageDraw

HOME = os.path.expanduser("~")
ROOT = f"{HOME}/projects/kde-rice/boot"
OUT = f"{ROOT}/grub/neoglass"
shutil.rmtree(OUT, ignore_errors=True)
os.makedirs(OUT)

BG = (14, 14, 17)            # #0e0e11
TEXT, DIM, ACC = "#f2eef6", "#a49cb8", "#e0468a"

# ---------- background: the desktop wallpaper, heavily blurred + darkened (colors, no detail) ----------
from PIL import ImageFilter, ImageEnhance
WALL = f"{HOME}/projects/kde-rice/assets/wallpapers/samurai-two-swords.jpg"
wp = Image.open(WALL).convert("RGB")
tw, th = 2560, 1600                                   # crop to 16:10, centered
sc = max(tw / wp.width, th / wp.height)
wp = wp.resize((round(wp.width * sc), round(wp.height * sc)), Image.LANCZOS)
l, t = (wp.width - tw) // 2, (wp.height - th) // 2
wp = wp.crop((l, t, l + tw, t + th)).filter(ImageFilter.GaussianBlur(70))
wp = ImageEnhance.Brightness(wp).enhance(0.38)
wp = ImageEnhance.Color(wp).enhance(1.15)
arr = np.asarray(wp, np.float32) + np.random.default_rng(7).normal(0, 1.4, (th, tw, 1))
Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(f"{ROOT}/background.png", optimize=True)
Image.open(f"{ROOT}/background.png").resize((1920, 1200), Image.LANCZOS).save(f"{OUT}/background.png", optimize=True)
import shutil; shutil.copyfile(f"{ROOT}/background.png", f"{ROOT}/sddm/neoglass/background.png")  # SDDM uses the same

# ---------- selection pill (9-slice) ----------
def rounded(size, radius, fill, outline, width=2):
    s = 4
    w, h = size
    im = Image.new("RGBA", (w * s, h * s), (0, 0, 0, 0))
    ImageDraw.Draw(im).rounded_rectangle([0, 0, w * s - 1, h * s - 1], radius * s, fill=fill,
                                         outline=outline, width=width * s)
    return im.resize(size, Image.LANCZOS)

def nine_slice(img, prefix, b):
    w, h = img.size
    boxes = {"nw": (0, 0, b, b), "n": (b, 0, w - b, b), "ne": (w - b, 0, w, b),
             "w": (0, b, b, h - b), "c": (b, b, w - b, h - b), "e": (w - b, b, w, h - b),
             "sw": (0, h - b, b, h), "s": (b, h - b, w - b, h), "se": (w - b, h - b, w, h)}
    for k, box in boxes.items():
        img.crop(box).save(f"{OUT}/{prefix}_{k}.png")

# GRUB draws the selection's border slices OUTSIDE the item box, so keep them thin (6px)
# and leave item_spacing larger than 2x that so the pill never touches a neighbour.
nine_slice(rounded((24, 24), 6, (224, 70, 138, 46), (224, 70, 138, 170), 1), "select", 6)
# countdown bar: 1px slices so GRUB can't pad it out; total height = theme height
nine_slice(Image.new("RGBA", (8, 4), (255, 255, 255, 40)), "bar", 1)
nine_slice(Image.new("RGBA", (8, 4), (224, 70, 138, 255)), "hl", 1)

# ---------- fonts (pixel sizes) ----------
FONT = "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf"
for size in (28, 17):
    subprocess.run(["grub-mkfont", "-s", str(size), "-o", f"{OUT}/neoglass_{size}.pf2", FONT], check=True)

# ---------- theme.txt ----------
theme = f'''# NeoGlass GRUB theme — minimal, Samurai wallpaper colors, magenta selection
title-text: ""
desktop-image: "background.png"
desktop-color: "#0e0e11"
terminal-font: "Noto Sans Regular 17"
terminal-left: "10%"
terminal-top: "10%"
terminal-width: "80%"
terminal-height: "80%"
terminal-border: "0"

+ label {{
    left = 12%
    top = 26%
    width = 40%
    height = 24
    text = "B O O T"
    font = "Noto Sans Regular 17"
    color = "{DIM}"
}}

+ boot_menu {{
    left = 11%
    top = 26%+36
    width = 36%
    height = 50%
    item_font = "Noto Sans Regular 28"
    selected_item_font = "Noto Sans Regular 28"
    item_color = "{DIM}"
    selected_item_color = "{TEXT}"
    selected_item_pixmap_style = "select_*.png"
    icon_width = 0
    icon_height = 0
    item_icon_space = 0
    item_height = 44
    item_padding = 14
    item_spacing = 20
    scrollbar = false
}}

+ label {{
    id = "__timeout__"
    left = 12%
    top = 84%
    width = 30%
    height = 24
    text = "Kubuntu in %d s"
    font = "Noto Sans Regular 17"
    color = "{DIM}"
}}

+ progress_bar {{
    id = "__timeout__"
    left = 12%
    top = 84%+30
    width = 14%
    height = 4
    bar_style = "bar_*.png"
    highlight_style = "hl_*.png"
}}

+ label {{
    left = 0
    top = 100%-44
    width = 88%
    height = 24
    align = "right"
    text = "up/down  select     enter  boot     e  edit     c  console"
    font = "Noto Sans Regular 17"
    color = "#7d7590"
}}
'''
open(f"{OUT}/theme.txt", "w").write(theme)
print("built", OUT)
