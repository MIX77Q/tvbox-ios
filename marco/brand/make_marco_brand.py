"""Generate VBoxTV brand assets for the MarcoMovie-based iOS rebuild.

Outputs (into marco/brand/):
  icon-1024.png               opaque 1024x1024 app icon (copied from the v3.1.0 TVBox icon)
  logo-mark.png               1254x1254 transparent V film-ribbon + play mark
  brand-horizontal-dark.png   1872x422 light wordmark for dark backgrounds
  brand-horizontal-light.png  1872x422 dark wordmark for light backgrounds

Purely programmatic (Pillow) — same pearl V geometry as the v3.1.0 icon,
expressed in the icon's 1024-space and scaled by a single factor k.
"""
import math
import os
import shutil

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
ICON_SRC = os.path.join(ROOT, "ios", "TVBox", "Resources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png")

# Geometry in the 1024-icon coordinate space.
LEFT_TOP = (258, 286)
RIGHT_TOP = (766, 286)
VERTEX = (512, 748)
ARM_R = 66
TRI = [(478, 398), (478, 528), (584, 463)]


def sc(v, k):
    return v * k


def vgrad(size, stops, horizontal=False):
    w, h = size
    img = Image.new("RGBA", (1, h) if not horizontal else (w, 1))
    px = img.load()
    span = h if not horizontal else w
    for i in range(span):
        t = i / max(1, span - 1)
        for j in range(len(stops) - 1):
            p0, c0 = stops[j]
            p1, c1 = stops[j + 1]
            if p0 <= t <= p1:
                kk = (t - p0) / max(1e-6, p1 - p0)
                col = tuple(int(round(c0[m] + (c1[m] - c0[m]) * kk)) for m in range(4))
                break
        else:
            col = stops[-1][1]
        px[0, i] = col
    return img.resize(size, Image.BILINEAR)


def capsule_mask(p0, p1, radius, size):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.line([p0, p1], fill=255, width=int(radius * 2))
    for p in (p0, p1):
        d.ellipse([p[0] - radius, p[1] - radius, p[0] + radius, p[1] + radius], fill=255)
    return mask


def rounded_rect_mask(center, w, h, angle, radius, size):
    tmp = Image.new("L", (int(w) + 8, int(h) + 8), 0)
    ImageDraw.Draw(tmp).rounded_rectangle([4, 4, w + 3, h + 3], radius=radius, fill=255)
    tmp = tmp.rotate(angle, resample=Image.BICUBIC, expand=True)
    mask = Image.new("L", size, 0)
    mask.paste(tmp, (int(center[0] - tmp.width / 2), int(center[1] - tmp.height / 2)))
    return mask


def composite_mask(canvas, mask, fill_layer):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    layer.paste(fill_layer, (0, 0), mask)
    canvas.alpha_composite(layer)


def draw_ribbon_mark(canvas, ox, oy, k, dark_variant=False):
    """Draw the pearl/steel V film ribbon + azure play mark onto `canvas` (RGBA).

    ox, oy place icon-space (0, 0); k maps icon-space pixels to canvas pixels.
    """
    size = canvas.size
    P = lambda p: (ox + p[0] * k, oy + p[1] * k)

    left_top, right_top, vertex = P(LEFT_TOP), P(RIGHT_TOP), P(VERTEX)
    arm_r = sc(ARM_R, k)

    v_mask = Image.new("L", size, 0)
    v_mask.paste(255, (0, 0), capsule_mask(left_top, vertex, arm_r, size))
    v_mask.paste(255, (0, 0), capsule_mask(right_top, vertex, arm_r, size))

    shadow = v_mask.filter(ImageFilter.GaussianBlur(max(1, sc(26, k) / 1.3)))
    shadow_layer = Image.new("RGBA", size, (0, 0, 0, 0))
    shadow_layer.paste(Image.new("RGBA", size, (0, 0, 0, 150)), (0, int(sc(20, k) / 1.3)), shadow)
    canvas.alpha_composite(shadow_layer)

    play_mask = Image.new("L", size, 0)
    pd = ImageDraw.Draw(play_mask)
    tri = [P(p) for p in TRI]
    pd.polygon(tri, fill=255)
    pd.line(tri + [tri[0]], fill=255, width=max(2, int(sc(18, k))), joint="curve")
    play_glow = play_mask.filter(ImageFilter.GaussianBlur(max(1, sc(40, k) / 1.3)))
    canvas.paste(Image.new("RGBA", size, (64, 142, 255, 185)), (0, 0), play_glow)

    if dark_variant:
        fill = vgrad(size, [
            (0.00, (255, 255, 255, 255)),
            (0.30, (232, 236, 244, 255)),
            (0.55, (176, 184, 200, 255)),
            (0.78, (118, 126, 144, 255)),
            (1.00, (72, 80, 98, 255)),
        ])
    else:
        fill = vgrad(size, [
            (0.00, (255, 255, 255, 255)),
            (0.30, (236, 240, 248, 255)),
            (0.55, (196, 203, 217, 255)),
            (0.78, (146, 155, 173, 255)),
            (1.00, (104, 112, 130, 255)),
        ])
    composite_mask(canvas, v_mask, fill)

    for (p0, p1, sign) in ((left_top, vertex, -1), (right_top, vertex, 1)):
        dx = p1[0] - p0[0]
        dy = p1[1] - p0[1]
        length = math.hypot(dx, dy)
        nx, ny = -dy / length, dx / length
        dark_mask = capsule_mask(
            (p0[0] + nx * arm_r * 0.62 * sign, p0[1] + ny * arm_r * 0.62 * sign),
            (p1[0] + nx * arm_r * 0.62 * sign, p1[1] + ny * arm_r * 0.62 * sign),
            arm_r * 0.62, size,
        )
        dark_mask = Image.composite(dark_mask, Image.new("L", size, 0), v_mask).filter(ImageFilter.GaussianBlur(max(1, sc(12, k))))
        dl = Image.new("RGBA", size, (0, 0, 0, 0))
        dl.paste(Image.new("RGBA", size, (10, 14, 24, 110)), (0, 0), dark_mask)
        canvas.alpha_composite(dl)
        hi_mask = capsule_mask(
            (p0[0] - nx * arm_r * 0.42 * sign, p0[1] - ny * arm_r * 0.42 * sign),
            (p1[0] - nx * arm_r * 0.42 * sign, p1[1] - ny * arm_r * 0.42 * sign),
            arm_r * 0.24, size,
        )
        hi_mask = Image.composite(hi_mask, Image.new("L", size, 0), v_mask).filter(ImageFilter.GaussianBlur(max(1, sc(9, k))))
        canvas.paste(Image.new("RGBA", size, (255, 255, 255, 235)), (0, 0), hi_mask)

    left_angle = math.degrees(math.atan2(vertex[1] - left_top[1], vertex[0] - left_top[0]))
    perp = left_angle - 90
    for t in (0.14, 0.31, 0.48, 0.65):
        cx = left_top[0] + (vertex[0] - left_top[0]) * t
        cy = left_top[1] + (vertex[1] - left_top[1]) * t
        hole = rounded_rect_mask((cx, cy), sc(40, k), sc(56, k), perp, sc(11, k), size)
        hole = Image.composite(hole, Image.new("L", size, 0), v_mask)
        ring = hole.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(max(1, sc(3, k))))
        canvas.paste(Image.new("RGBA", size, (255, 255, 255, 70)), (0, 0), ring)
        canvas.paste(Image.new("RGBA", size, (12, 16, 26, 255)), (0, 0), hole)

    right_angle = math.degrees(math.atan2(vertex[1] - right_top[1], vertex[0] - right_top[0]))
    perp_r = right_angle + 90
    for t in (0.20, 0.40, 0.60):
        cx = right_top[0] + (vertex[0] - right_top[0]) * t
        cy = right_top[1] + (vertex[1] - right_top[1]) * t
        hole = rounded_rect_mask((cx, cy), sc(34, k), sc(48, k), perp_r, sc(10, k), size)
        hole = Image.composite(hole, Image.new("L", size, 0), v_mask)
        canvas.paste(Image.new("RGBA", size, (20, 26, 40, 255)), (0, 0), hole)

    play_fill = vgrad(size, [
        (0.36, (158, 214, 255, 255)),
        (0.43, (86, 166, 255, 255)),
        (0.50, (36, 118, 255, 255)),
        (0.56, (18, 84, 224, 255)),
    ])
    composite_mask(canvas, play_mask, play_fill)


def make_logo_mark():
    base = 1254
    k = base / 1024.0 * 4  # supersample x4
    canvas = Image.new("RGBA", (int(base * 4), int(base * 4)), (0, 0, 0, 0))
    draw_ribbon_mark(canvas, 0, 0, k)
    out = canvas.resize((base, base), Image.LANCZOS)
    path = os.path.join(HERE, "logo-mark.png")
    out.save(path, "PNG", optimize=True)
    print("wrote", path, os.path.getsize(path))


def make_lockup(dark_bg: bool):
    w, h = 1872, 422
    n = 4
    canvas = Image.new("RGBA", (w * n, h * n), (0, 0, 0, 0))

    # V ribbon: icon-space span (286..748 = 462px) maps to 0.66 of the lockup height
    k = 0.66 * (h * n) / 462.0
    ox = 64 * n - LEFT_TOP[0] * k
    oy = (h * n - 462 * k) / 2 - LEFT_TOP[1] * k
    draw_ribbon_mark(canvas, ox, oy, k, dark_variant=not dark_bg)

    text = "VBoxTV"
    font = ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf", int(h * n * 0.52))
    d = ImageDraw.Draw(canvas)
    tx = int(64 * n + 508 * k + 150 * n / 4)
    ty = (h * n - h * n * 0.52) // 2 - int(h * n * 0.06)
    fill = (245, 246, 250, 255) if dark_bg else (18, 19, 22, 255)
    d.text((tx, ty), text, font=font, fill=fill)

    out = canvas.resize((w, h), Image.LANCZOS)
    name = "brand-horizontal-dark.png" if dark_bg else "brand-horizontal-light.png"
    path = os.path.join(HERE, name)
    out.save(path, "PNG", optimize=True)
    print("wrote", path, os.path.getsize(path))


def main():
    os.makedirs(HERE, exist_ok=True)
    icon_dst = os.path.join(HERE, "icon-1024.png")
    shutil.copyfile(ICON_SRC, icon_dst)
    print("wrote", icon_dst, os.path.getsize(icon_dst))
    make_logo_mark()
    make_lockup(dark_bg=True)
    make_lockup(dark_bg=False)


if __name__ == "__main__":
    main()
