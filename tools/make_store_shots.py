#!/usr/bin/env python3
"""Compose App Store screenshots for Echoes: Still Here.
Usage: python3 tools/make_store_shots.py <shots-tall> <shots-ipad> <out_dir>
"""
import os
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "assets", "fonts")
SANS_BOLD = os.path.join(FONTS, "Lato-Bold.ttf")
SANS_SEMI = os.path.join(FONTS, "Lato-Semibold.ttf")
SANS = os.path.join(FONTS, "Lato-Regular.ttf")

INK = (58, 51, 53)
MUTED = (125, 111, 108)
ROSE = (201, 133, 141)
SAGE = (126, 154, 124)
GOLD = (213, 162, 79)
IVORY = (247, 243, 233)
SMALL_CAPS = "E C H O E S   :   S T I L L   H E R E"
FOOTER = "36 small memories  ·  108 stars  ·  Offline  ·  No ads  ·  No in-app purchases  ·  No accounts"

SHOTS = [
    ("04_level1_start.png", "She keeps losing\nthe end of the day.", ROSE),
    ("06_level1_two_anchors.png", "Anchor one small thing\nat a time.", SAGE),
    ("11_level6_four_anchors.png", "Read the clue.\nThread the order.", ROSE),
    ("08_level2_wrong_tap.png", "No timer. No fail.\nOnly gentle slips.", SAGE),
    ("13_garden_progress.png", "Thirty-six memories.\nOne thread.", ROSE),
    ("21_ending_warm.png", "Tie the day back to\nthe person you were.", SAGE),
]


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.load_default()


def background(size):
    w, h = size
    img = Image.new("RGB", size, IVORY)
    px = img.load()
    top = (249, 246, 238)
    bot = (240, 232, 221)
    for y in range(h):
        t = y / max(1, h - 1)
        row = tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = row
    # Large soft rose/sage glows, echoing the in-game flower and memory beads.
    glow = Image.new("RGB", size, (0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([int(w * 0.58), -int(h * 0.10), int(w * 1.25), int(h * 0.27)], fill=(18, 30, 18))
    gd.ellipse([-int(w * 0.32), int(h * 0.68), int(w * 0.52), int(h * 1.14)], fill=(30, 14, 14))
    gd.ellipse([int(w * 0.12), int(h * 0.34), int(w * 0.72), int(h * 0.54)], fill=(10, 8, 6))
    glow = glow.filter(ImageFilter.GaussianBlur(max(60, w // 6)))
    r, g, b = img.split()
    gr, gg, gb = glow.split()
    base = Image.merge("RGB", (ImageChops.add(r, gr), ImageChops.add(g, gg), ImageChops.add(b, gb)))
    d = ImageDraw.Draw(base)
    # A sparse scatter of tiny petals / beads in the margins.
    for i in range(34):
        x = int((i * 197.3 + 43) % (w + 60)) - 30
        y = int((i * 353.7 + 90) % (h + 80)) - 40
        r0 = max(2, int(w * 0.0017)) + (i % 3)
        col = (216, 184, 160) if i % 3 == 0 else ((213, 179, 183) if i % 3 == 1 else (185, 201, 179))
        d.ellipse([x - r0, y - r0, x + r0, y + r0], fill=col)
    # A faint flowing thread near the top and bottom, like the game's thread.
    for off, col in [(0, (221, 208, 194))]:
        pts = []
        for k in range(40):
            x = int(-20 + (w + 40) * k / 39)
            y = int(h * 0.023 + (h * 0.018) * (0.5 - 0.5 * (k / 39)) + off)
            pts.append((x, y))
        d.line(pts, fill=col, width=max(2, w // 550))
    return base


def rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def draw_centered(draw, text, y, fnt, fill, width, line_gap=14):
    bbox = draw.multiline_textbbox((0, 0), text, font=fnt, align="center", spacing=line_gap)
    draw.multiline_text(((width - (bbox[2] - bbox[0])) // 2 - bbox[0], y),
                        text, font=fnt, fill=fill, align="center", spacing=line_gap)
    return y + (bbox[3] - bbox[1])


def fit_head(draw, text, size, max_w, gap, max_h):
    while size > 40:
        fnt = font(SANS_BOLD, size)
        widest = max(draw.textlength(line, font=fnt) for line in text.split("\n"))
        bbox = draw.multiline_textbbox((0, 0), text, font=fnt, align="center", spacing=gap)
        if widest <= max_w and (bbox[3] - bbox[1]) <= max_h:
            return fnt, size
        size -= 2
    return font(SANS_BOLD, size), size


def draw_mini_rose(draw, cx, cy, r, accent):
    # Tiny four-petal mark flanking the kicker.
    for a in range(4):
        ang = a * 1.5708 + 0.4
        import math
        px = cx + math.cos(ang) * r * 0.62
        py = cy + math.sin(ang) * r * 0.62
        rr = r * 0.64
        draw.ellipse([px - rr, py - rr, px + rr, py + rr], fill=accent)
    draw.ellipse([cx - r * 0.28, cy - r * 0.28, cx + r * 0.28, cy + r * 0.28], fill=(255, 247, 235))


def compose(shot_path, caption, accent, canvas_size, layout):
    w, h = canvas_size
    img = background((w, h))
    draw = ImageDraw.Draw(img)

    # Small caps kicker with a tiny rose on either side.
    small_font = font(SANS_BOLD, layout["kicker"])
    sw = draw.textlength(SMALL_CAPS, font=small_font)
    sx = (w - sw) / 2
    ky = layout["kicker_y"]
    draw.text((sx, ky), SMALL_CAPS, font=small_font, fill=accent)
    draw_mini_rose(draw, sx - layout["kicker"] * 1.45, ky + layout["kicker"] * 0.55, layout["kicker"] * 0.55, accent)
    draw_mini_rose(draw, sx + sw + layout["kicker"] * 1.45, ky + layout["kicker"] * 0.55, layout["kicker"] * 0.55, accent)

    # Headline.
    head_font, _ = fit_head(draw, caption, layout["head"], w - 150, layout["head_gap"], layout["head_max_h"])
    used_h = draw_centered(draw, caption, layout["head_y"], head_font, INK, w, line_gap=layout["head_gap"])

    # Small dusty rule under the headline.
    rule_y = layout["head_y"] + used_h + layout["rule_gap"]
    rw = layout["head"] * 0.55
    draw.rounded_rectangle([w / 2 - rw, rule_y, w / 2 + rw, rule_y + max(4, layout["border"])], radius=max(2, int(layout["border"] / 2)), fill=accent)

    # Screenshot with soft paper shadow and a thin accent frame.
    shot = Image.open(shot_path).convert("RGB")
    sh = layout["shot_h"]
    sw2 = round(shot.width * sh / shot.height)
    if sw2 > layout["shot_max_w"]:
        sw2 = layout["shot_max_w"]
        sh = round(shot.height * sw2 / shot.width)
    shot = shot.resize((sw2, sh), Image.LANCZOS)
    x = (w - sw2) // 2
    y = layout["shot_y"]
    radius = layout["radius"]

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([x - 16, y + 30, x + sw2 + 16, y + sh + 46], radius=radius + 16, fill=(88, 66, 58, 105))
    shadow = shadow.filter(ImageFilter.GaussianBlur(max(18, layout["head"] // 3)))
    img = Image.alpha_composite(img.convert("RGBA"), shadow).convert("RGB")

    img.paste(shot, (x, y), rounded_mask((sw2, sh), radius))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([x - 4, y - 4, x + sw2 + 3, y + sh + 3], radius=radius + 4,
                           outline=accent, width=max(4, layout["border"]))

    # Three little memory beads along the lower edge of the frame.
    for i, col in enumerate([ROSE, SAGE, GOLD]):
        bx = x + sw2 * 0.5 + (i - 1) * layout["kicker"] * 1.6
        by = y + sh + layout["border"] * 2.8
        br = max(4, layout["kicker"] * 0.26)
        draw.ellipse([bx - br - 2, by - br - 2, bx + br + 2, by + br + 2], fill=(255, 252, 245))
        draw.ellipse([bx - br, by - br, bx + br, by + br], fill=col)

    # Footer.
    foot_font = font(SANS_SEMI, layout["foot"])
    fw = draw.textlength(FOOTER, font=foot_font)
    draw.text(((w - fw) / 2, layout["foot_y"]), FOOTER, font=foot_font, fill=MUTED)
    return img


def main():
    if len(sys.argv) < 4:
        print("usage: make_store_shots.py <shots-tall> <shots-ipad> <out>")
        sys.exit(2)
    src, src_ipad, out = sys.argv[1], sys.argv[2], sys.argv[3]
    os.makedirs(out, exist_ok=True)
    iphone_layout = dict(kicker=24, kicker_y=48, head=80, head_y=108, head_gap=14,
                         head_max_h=236, rule_gap=22, shot_y=398, shot_h=2190,
                         shot_max_w=1120, radius=46, border=6, foot=24, foot_y=2792)
    ipad_layout = dict(kicker=34, kicker_y=58, head=108, head_y=138, head_gap=18,
                       head_max_h=250, rule_gap=26, shot_y=458, shot_h=1890,
                       shot_max_w=1560, radius=52, border=8, foot=30, foot_y=2670)
    for i, (name, caption, accent) in enumerate(SHOTS, 1):
        ip = compose(os.path.join(src, name), caption, accent, (1320, 2868), iphone_layout)
        ip.save(os.path.join(out, "iphone-%02d.png" % i), optimize=True)
        pd = compose(os.path.join(src_ipad, name), caption, accent, (2064, 2752), ipad_layout)
        pd.save(os.path.join(out, "ipad-%02d.png" % i), optimize=True)
        print("wrote", i, name, ip.size, pd.size)


if __name__ == "__main__":
    main()