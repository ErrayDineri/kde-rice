"""Compose raw captures into README images: trim black edges, round corners, shadow, NeoGlass backdrop."""
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import os
ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/wallpapers/neoglass-2560x1600.png")

def trim_black(im):
    rgb = im.convert("RGB")
    mask = rgb.point(lambda v: 255 if v > 3 else 0).convert("L")
    return im.crop(mask.getbbox() or (0, 0) + im.size)

def frame(im, maxw=1600, pad=90, radius=22):
    im = trim_black(im).convert("RGBA")
    if im.width > maxw - 2 * pad:
        k = (maxw - 2 * pad) / im.width; im = im.resize((int(im.width * k), int(im.height * k)), Image.LANCZOS)
    W, H = im.width + 2 * pad, im.height + 2 * pad
    art = Image.open(ART).convert("RGB")
    k = max(W / art.width, H / art.height); art = art.resize((int(art.width * k) + 1, int(art.height * k) + 1))
    bg = art.crop((0, 0, W, H)).filter(ImageFilter.GaussianBlur(4)).convert("RGBA")
    sh = Image.new("RGBA", (W, H)); ImageDraw.Draw(sh).rounded_rectangle((pad, pad + 16, pad + im.width, pad + im.height + 16), radius, fill=(0, 0, 0, 160))
    bg = Image.alpha_composite(bg, sh.filter(ImageFilter.GaussianBlur(26)))
    m = Image.new("L", im.size, 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width - 1, im.height - 1), radius, fill=255)
    im.putalpha(ImageChops.multiply(im.split()[3], m)); bg.alpha_composite(im, (pad, pad))
    return bg.convert("RGB")

def screen(im, maxw=1600, radius=18):  # full-screen previews (login, boot): just round + scale
    im = im.convert("RGB"); k = maxw / im.width; im = im.resize((maxw, int(im.height * k)), Image.LANCZOS)
    m = Image.new("L", im.size, 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width - 1, im.height - 1), radius, fill=255)
    out = Image.new("RGBA", im.size); out.paste(im, (0, 0), m); return out

if __name__ == "__main__":
    kind, src, dst = sys.argv[1:4]
    im = Image.open(src)
    (frame(im) if kind == "window" else screen(im)).save(dst, optimize=True)
