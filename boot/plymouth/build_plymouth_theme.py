#!/usr/bin/env python3
"""Build the NeoGlass Plymouth splash into ~/projects/kde-rice/boot/plymouth/neoglass."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

HOME = os.path.expanduser("~")
OUT = f"{HOME}/projects/kde-rice/boot/plymouth/neoglass"
os.makedirs(OUT, exist_ok=True)

bg = Image.open(f"{HOME}/projects/kde-rice/assets/wallpapers/neoglass-2560x1600.png").convert("RGB")
ImageEnhance.Brightness(bg).enhance(0.55).save(f"{OUT}/background.png", optimize=True)

def dot(color, r=10, glow=10):
    s = (r + glow) * 2
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    g = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(g).ellipse([glow - 2, glow - 2, s - glow + 2, s - glow + 2], fill=color + (150,))
    g = g.filter(ImageFilter.GaussianBlur(glow / 2))
    im = Image.alpha_composite(im, g)
    ImageDraw.Draw(im).ellipse([glow, glow, s - glow, s - glow], fill=color + (255,))
    return im

# 12 dots blending cyan -> violet around the ring
cy, vi = (0, 229, 255), (139, 92, 246)
for i in range(12):
    t = i / 11
    c = tuple(int(cy[k] + (vi[k] - cy[k]) * t) for k in range(3))
    dot(c).save(f"{OUT}/dot{i}.png")

# password box (frosted pill) + bullet
box = Image.new("RGBA", (520 * 4, 72 * 4), (0, 0, 0, 0))
ImageDraw.Draw(box).rounded_rectangle([0, 0, box.width - 1, box.height - 1], 36 * 4,
                                      fill=(18, 22, 30, 210), outline=(0, 229, 255, 200), width=8)
box.resize((520, 72), Image.LANCZOS).save(f"{OUT}/entry.png")
b = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
ImageDraw.Draw(b).ellipse([8, 8, 56, 56], fill=(226, 240, 250, 255))
b.resize((16, 16), Image.LANCZOS).save(f"{OUT}/bullet.png")

open(f"{OUT}/neoglass.plymouth", "w").write("""[Plymouth Theme]
Name=NeoGlass
Description=Graphite glass splash with a cyan/violet orbit
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/neoglass
ScriptFile=/usr/share/plymouth/themes/neoglass/neoglass.script
""")

open(f"{OUT}/neoglass.script", "w").write(r'''# NeoGlass Plymouth splash
W = Window.GetWidth(); H = Window.GetHeight();
Window.SetBackgroundTopColor(0.04, 0.05, 0.07);
Window.SetBackgroundBottomColor(0.04, 0.05, 0.07);

bg_img = Image("background.png");
bg = Sprite(bg_img.Scale(W, H));
bg.SetZ(-100);

N = 12;
R = Math.Int(Math.Min(W, H) * 0.045);
cx = W / 2; cy = H / 2;
for (i = 0; i < N; i++) {
    dots[i] = Sprite(Image("dot" + i + ".png"));
    dots[i].SetZ(10);
}
t = 0;

fun refresh() {
    t++;
    for (i = 0; i < N; i++) {
        a = (i / N) * 2 * Math.Pi + t * 0.045;
        d = dots[i];
        d.SetX(cx + Math.Cos(a) * R - d.GetImage().GetWidth() / 2);
        d.SetY(cy + Math.Sin(a) * R - d.GetImage().GetHeight() / 2);
        o = (i + 1) / N;
        d.SetOpacity(0.25 + 0.75 * o * global.dot_alpha);
    }
}
global.dot_alpha = 1;
Plymouth.SetRefreshFunction(refresh);

# ---------- password prompt (e.g. encrypted disk) ----------
entry_img = Image("entry.png");
bullet_img = Image("bullet.png");
entry = Sprite(entry_img);
entry.SetPosition(cx - entry_img.GetWidth() / 2, cy + R * 3, 20);
entry.SetOpacity(0);
prompt_sprite = Sprite();
bullets = [];

fun display_password(prompt, count) {
    global.dot_alpha = 0.3;
    entry.SetOpacity(1);
    p = Image.Text(prompt, 0.56, 0.64, 0.72);
    prompt_sprite.SetImage(p);
    prompt_sprite.SetPosition(cx - p.GetWidth() / 2, cy + R * 3 - p.GetHeight() - 14, 20);
    prompt_sprite.SetOpacity(1);
    for (i = 0; bullets[i]; i++) bullets[i].SetOpacity(0);
    for (i = 0; i < count && i < 24; i++) {
        if (!bullets[i]) bullets[i] = Sprite(bullet_img);
        bullets[i].SetPosition(cx - entry_img.GetWidth() / 2 + 30 + i * 20,
                               cy + R * 3 + (entry_img.GetHeight() - 16) / 2, 21);
        bullets[i].SetOpacity(1);
    }
}

fun display_normal() {
    global.dot_alpha = 1;
    entry.SetOpacity(0);
    prompt_sprite.SetOpacity(0);
    for (i = 0; bullets[i]; i++) bullets[i].SetOpacity(0);
}

Plymouth.SetDisplayPasswordFunction(display_password);
Plymouth.SetDisplayNormalFunction(display_normal);

# ---------- boot messages (quiet, bottom) ----------
msg_sprite = Sprite();
fun show_message(text) {
    m = Image.Text(text, 0.56, 0.64, 0.72);
    msg_sprite.SetImage(m);
    msg_sprite.SetPosition(cx - m.GetWidth() / 2, H * 0.9, 20);
}
Plymouth.SetMessageFunction(show_message);
''')
print("built", OUT)
