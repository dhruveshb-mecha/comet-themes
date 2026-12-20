#!/usr/bin/env python3
"""Draw an original arc-reactor / HUD wallpaper for the 1080x1240 Comet screen."""
import math, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1080, 1240
OUT = sys.argv[1] if len(sys.argv) > 1 else "arc-wallpaper.png"
CX, CY = W // 2, 690
RED, GOLD, CYAN = (200, 16, 46), (242, 183, 5), (92, 225, 255)

def font(size):
    import subprocess
    try:
        path = subprocess.run(["fc-match", "-f", "%{file}", "JetBrains Mono:bold"],
                              capture_output=True, text=True).stdout.strip()
        f = ImageFont.truetype(path, size)
        try: f.set_variation_by_name("Bold")
        except Exception: pass
        return f
    except Exception:
        return ImageFont.load_default(size)

# --- background: dark gunmetal with a deep red vignette
bg = Image.new("RGB", (W, H), (11, 13, 18))
px = bg.load()
for y in range(H):
    for x in range(W):
        d = math.hypot(x - CX, (y - CY) * 0.9) / 900
        r = int(11 + 70 * min(1, d) ** 2)
        px[x, y] = (r, 8 + int(6 * (1 - d)), 14 + int(10 * (1 - d)))

# --- hex grid (gold, faint)
grid = Image.new("RGBA", (W, H), (0, 0, 0, 0))
g = ImageDraw.Draw(grid)
s = 34
for row in range(-1, int(H / (s * 1.5)) + 2):
    for col in range(-1, int(W / (s * math.sqrt(3))) + 2):
        hx = col * s * math.sqrt(3) + (row % 2) * s * math.sqrt(3) / 2
        hy = row * s * 1.5
        dist = math.hypot(hx - CX, hy - CY)
        a = int(max(0, 60 - dist / 14))
        if a <= 4: continue
        pts = [(hx + s * 0.92 * math.cos(math.radians(60 * k + 30)),
                hy + s * 0.92 * math.sin(math.radians(60 * k + 30))) for k in range(6)]
        g.polygon(pts, outline=GOLD + (a,))
bg.paste(grid, (0, 0), grid)

# --- glow layer
glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
for r, a in ((330, 40), (250, 70), (170, 120), (110, 200)):
    gd.ellipse((CX - r, CY - r, CX + r, CY + r), fill=CYAN + (a,))
glow = glow.filter(ImageFilter.GaussianBlur(70))
bg.paste(glow, (0, 0), glow)

# --- reactor body
rx = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(rx)
def ring(r, w, col):
    d.ellipse((CX - r, CY - r, CX + r, CY + r), outline=col, width=w)

ring(250, 14, (70, 74, 86, 255))          # outer steel ring
ring(236, 3, GOLD + (220,))
ring(262, 2, RED + (200,))
# copper coil segments
for k in range(10):
    a0 = k * 36 + 4
    d.arc((CX - 222, CY - 222, CX + 222, CY + 222), a0, a0 + 28, fill=(184, 92, 40, 255), width=42)
    d.arc((CX - 222, CY - 222, CX + 222, CY + 222), a0 + 2, a0 + 26, fill=(232, 140, 70, 255), width=8)
ring(176, 10, (60, 64, 76, 255))
ring(160, 4, CYAN + (255,))
# inner spokes
for k in range(10):
    ang = math.radians(k * 36 + 18)
    x1, y1 = CX + 100 * math.cos(ang), CY + 100 * math.sin(ang)
    x2, y2 = CX + 168 * math.cos(ang), CY + 168 * math.sin(ang)
    d.line((x1, y1, x2, y2), fill=(150, 160, 175, 255), width=6)
# core
for r, col in ((100, (40, 140, 180, 255)), (84, (120, 230, 255, 255)), (60, (210, 250, 255, 255)), (34, (255, 255, 255, 255))):
    d.ellipse((CX - r, CY - r, CX + r, CY + r), fill=col)
ring(100, 5, (200, 210, 220, 255))
bg.paste(rx, (0, 0), rx)

core = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ImageDraw.Draw(core).ellipse((CX - 120, CY - 120, CX + 120, CY + 120), fill=(180, 245, 255, 160))
core = core.filter(ImageFilter.GaussianBlur(30))
bg.paste(core, (0, 0), core)

# --- HUD arcs and tick marks
hud = Image.new("RGBA", (W, H), (0, 0, 0, 0))
h = ImageDraw.Draw(hud)
for r, a0, a1, col, w in ((320, 200, 340, GOLD, 3), (345, 20, 160, RED, 3), (372, 250, 290, CYAN, 6),
                          (372, 70, 110, CYAN, 6), (400, 150, 210, GOLD, 2), (400, -30, 30, GOLD, 2)):
    h.arc((CX - r, CY - r, CX + r, CY + r), a0, a1, fill=col + (230,), width=w)
for k in range(0, 360, 5):
    ang = math.radians(k)
    r1 = 288 if k % 30 else 278
    h.line((CX + r1 * math.cos(ang), CY + r1 * math.sin(ang),
            CX + 300 * math.cos(ang), CY + 300 * math.sin(ang)), fill=CYAN + (150 if k % 30 else 255,), width=2)

# corner brackets
for (x, y, dx, dy) in ((40, 110, 1, 1), (W - 40, 110, -1, 1), (40, H - 40, 1, -1), (W - 40, H - 40, -1, -1)):
    h.line((x, y, x + 90 * dx, y), fill=GOLD + (220,), width=4)
    h.line((x, y, x, y + 90 * dy), fill=GOLD + (220,), width=4)

f1, f2, f3 = font(26), font(20), font(54)
h.text((CX, 210), "COMET // MK-1080", font=f3, fill=GOLD + (255,), anchor="mm")
h.text((CX, 262), "ARC POWER CORE  •  STATUS: STABLE", font=f2, fill=CYAN + (230,), anchor="mm")
lines_l = ["PWR OUTPUT ... 3.2 GJ/s", "CORE TEMP .... 41.7 C", "SHIELDS ...... 100%", "THRUST ....... STANDBY"]
for i, t in enumerate(lines_l):
    h.text((60, 1015 + i * 30), t, font=f2, fill=CYAN + (200,))
lines_r = ["HYPRLAND  0.57", "FEDORA  45", "i.MX 8M PLUS", "GC7000  ETNAVIV"]
for i, t in enumerate(lines_r):
    h.text((W - 60, 1015 + i * 30), t, font=f2, fill=GOLD + (210,), anchor="ra")
# small scale bar
for i in range(24):
    h.rectangle((60 + i * 18, 985, 60 + i * 18 + 10, 995), fill=(RED if i > 17 else CYAN) + (200,))
h.text((CX, H - 52), "SWIPE ↑ APPS   •   ↓ KEYBOARD   •   ← CLOSE", font=f1, fill=(242, 230, 201, 200), anchor="mm")

hud_glow = hud.filter(ImageFilter.GaussianBlur(6))
bg.paste(hud_glow, (0, 0), hud_glow)
bg.paste(hud, (0, 0), hud)

bg.save(OUT)
print("wrote", OUT)
