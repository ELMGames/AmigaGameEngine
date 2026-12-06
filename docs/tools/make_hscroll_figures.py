#!/usr/bin/env python3
"""Figures for docs/HARDWARE_SCROLL_GUIDE.md.

Every picture is drawn from Meadow Run's real data: the exported level maps,
the tile sheet and mask, the palette, and the Copper sky formula in
games/meadow_run/main.asm. The scroll values come from the same formulas as
HsSetCamera in engine/graphics/hscroll.asm:

    delay      = (-CameraX) & 15
    first word = ((CameraX + 15) >> 4) - 1

Run from the repository root:   python docs/tools/make_hscroll_figures.py
Writes PNGs to docs/images/hscroll/.
"""
import os
import struct
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GAME = os.path.join(ROOT, "games", "meadow_run")
OUT = os.path.join(ROOT, "docs", "images", "hscroll")
os.makedirs(OUT, exist_ok=True)

# --- Constants, as in hscroll_variables.i and main.asm -----------------------
MAP_COLS, MAP_ROWS = 128, 14
VIEW_W, VIEW_H = 320, 216          # display window (DIWSTRT $2C81, DIWSTOP $04C1)
FETCH_WORDS = 21                   # DDFSTRT $30 .. DDFSTOP $D0
ROW_WORDS = 23                     # HS_ROW_BYTES = 46
SHEET_COLS, SHEET_ROW_BYTES, PLANES = 11, 22, 4
SKY_BANDS = 27

# --- Fonts and colours ---------------------------------------------------------
FONTDIR = "C:/Windows/Fonts"
def font(name, size):
    try:
        return ImageFont.truetype(os.path.join(FONTDIR, name), size)
    except OSError:
        return ImageFont.load_default()
F = {s: font("calibri.ttf", s) for s in range(16, 42, 2)}
FB = {s: font("calibrib.ttf", s) for s in range(16, 42, 2)}
FM = {s: font("consola.ttf", s) for s in range(14, 32, 2)}
FMB = {s: font("consolab.ttf", s) for s in range(14, 32, 2)}

INK = (34, 34, 40)
GREY = (120, 124, 130)
LIGHT = (225, 229, 234)
PAPER = (255, 255, 255)
BLUE = (31, 78, 140)
ORANGE = (214, 98, 20)
GREEN = (47, 140, 60)
RED = (200, 40, 40)
PURPLE = (120, 60, 160)
SHADE = (0, 0, 0, 120)


def rgb12(w):
    return (((w >> 8) & 15) * 17, ((w >> 4) & 15) * 17, (w & 15) * 17)


# --- Load the real data -------------------------------------------------------
def load_palette():
    d = open(os.path.join(GAME, "assets/graphics/tiles/meadow_tiles.pal"), "rb").read()
    return [struct.unpack(">H", d[i:i + 2])[0] for i in range(0, 32, 2)]


def load_map(name):
    d = open(os.path.join(GAME, f"assets/levels/Level_01/Level_01-{name}.map"), "rb").read()
    w, h = struct.unpack(">II", d[:8])
    cells = struct.unpack(f">{w*h}H", d[8:8 + 2 * w * h])
    return w, h, cells


SHEET = open(os.path.join(GAME, "assets/graphics/tiles/meadow_tiles_176x96.raw"), "rb").read()
MASK = open(os.path.join(GAME, "assets/graphics/tiles/meadow_tiles_176x96.msk"), "rb").read()
PAL = load_palette()


def tile_word(sheet, tile, line, plane):
    row, col = divmod(tile, SHEET_COLS)
    off = ((row * 16 + line) * PLANES + plane) * SHEET_ROW_BYTES + col * 2
    return (sheet[off] << 8) | sheet[off + 1]


def tile_pixels(tile, line):
    """16 colour indices and 16 mask bits of one line of a tile."""
    words = [tile_word(SHEET, tile, line, p) for p in range(PLANES)]
    mword = tile_word(MASK, tile, line, 0)
    idx = []
    for x in range(16):
        b = 15 - x
        idx.append(sum(((words[p] >> b) & 1) << p for p in range(PLANES)))
    mask = [(mword >> (15 - x)) & 1 for x in range(16)]
    return idx, mask, words


def sky_colour(screen_line):
    i = min(screen_line // 8, SKY_BANDS - 1)
    return (((i * 9 // 26) << 8) | ((2 + i * 10 // 26) << 4) | (6 + i * 9 // 26))


def render_level():
    """Colour indices of the whole level, composed as HsDrawCell does:
    background copied, platforms then foreground cookie-cut."""
    W, H = MAP_COLS * 16, MAP_ROWS * 16
    idx = [bytearray(W) for _ in range(H)]
    for name, cookie in (("background", False), ("platform", True), ("foreground", True)):
        w, h, cells = load_map(name)
        for r in range(h):
            for c in range(w):
                t = cells[r * w + c]
                if t == 0:
                    continue
                for ly in range(16):
                    pix, mask, _ = tile_pixels(t, ly)
                    row = idx[r * 16 + ly]
                    for x in range(16):
                        if not cookie or mask[x]:
                            row[c * 16 + x] = pix[x]
    return idx


LEVEL = render_level()
LW, LH = MAP_COLS * 16, MAP_ROWS * 16


def colour_at(i, screen_line):
    return rgb12(sky_colour(screen_line)) if i == 0 else rgb12(PAL[i])


def world_image(x0, width, y0=0, height=VIEW_H):
    """World pixels x0..x0+width-1, lines y0.. (the sky uses screen lines)."""
    im = Image.new("RGB", (width, height))
    px = im.load()
    for y in range(height):
        row = LEVEL[y0 + y]
        for x in range(width):
            wx = x0 + x
            i = row[wx] if 0 <= wx < LW else 0
            px[x, y] = colour_at(i, y0 + y)
    return im


def big(im, s):
    return im.resize((im.width * s, im.height * s), Image.NEAREST)


def first_word(cx):
    return ((cx + 15) >> 4) - 1


def delay(cx):
    return (-cx) & 15


def canvas(w, h):
    im = Image.new("RGB", (w, h), PAPER)
    return im, ImageDraw.Draw(im)


def ctext(d, xy, s, f, fill=INK, anchor="mm"):
    d.text(xy, s, font=f, fill=fill, anchor=anchor)


def arrow(d, x0, y0, x1, y1, fill=INK, width=3, head=12):
    d.line((x0, y0, x1, y1), fill=fill, width=width)
    import math
    a = math.atan2(y1 - y0, x1 - x0)
    for s in (-0.45, 0.45):
        d.line((x1, y1, x1 - head * math.cos(a + s), y1 - head * math.sin(a + s)), fill=fill, width=width)


def bracket(d, x0, x1, y, label, f, fill=INK, up=True):
    t = -10 if up else 10
    d.line((x0, y, x1, y), fill=fill, width=2)
    d.line((x0, y, x0, y - t), fill=fill, width=2)
    d.line((x1, y, x1, y - t), fill=fill, width=2)
    ctext(d, ((x0 + x1) / 2, y + (-18 if up else 18)), label, f, fill)


def shade(im, box):
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(ov).rectangle(box, fill=SHADE)
    im.paste(Image.alpha_composite(im.convert("RGBA"), ov).convert("RGB"))


def save(im, name):
    im.save(os.path.join(OUT, name), optimize=True)
    print("wrote", name, im.size)


# =============================================================================
# 1. The whole level, with screens and camera windows
# =============================================================================
def fig_level_overview():
    s = 1
    lvl = world_image(0, LW, 0, LH)
    pad_l, pad_t = 40, 110
    im, d = canvas(LW + 2 * pad_l, LH + pad_t + 120)
    im.paste(lvl, (pad_l, pad_t))
    # screen widths
    for k in range(7):
        x = pad_l + k * VIEW_W
        if k * VIEW_W > LW:
            break
        d.line((x, pad_t - 40, x, pad_t + LH), fill=GREY, width=2)
        if (k + 1) * VIEW_W <= LW:
            ctext(d, (x + VIEW_W / 2, pad_t - 22), f"screen {k+1}", F[26], GREY)
    ctext(d, (pad_l + 6 * VIEW_W + (LW - 6 * VIEW_W) / 2, pad_t - 22), "0.4", F[26], GREY)
    ctext(d, (pad_l + LW / 2, 30), "Level 1: 128 tile columns = 2,048 pixels = 128 words wide, 14 rows = 224 lines high (6.4 screens)",
          FB[30], INK)
    # camera windows
    for cx, col, lab in ((0, BLUE, "CameraX = 0"), (864, GREEN, "CameraX = 864"), (1728, ORANGE, "CameraX = 1728 (HsMaxCameraX)")):
        x = pad_l + cx
        d.rectangle((x, pad_t, x + VIEW_W - 1, pad_t + VIEW_H - 1), outline=col, width=5)
        ctext(d, (x + VIEW_W / 2, pad_t + LH + 30), lab, FB[26], col)
    # column ruler
    for c in range(0, MAP_COLS + 1, 8):
        x = pad_l + c * 16
        d.line((x, pad_t + LH, x, pad_t + LH + 10), fill=INK, width=2)
    ctext(d, (pad_l + LW / 2, pad_t + LH + 80),
          "The 320 x 216 display window is a camera that slides along the level. HsMaxCameraX = 128 x 16 - 320 = 1728.",
          F[26], INK)
    save(im, "level_overview.png")


# =============================================================================
# 2. One screen: 320 pixels = 20 words
# =============================================================================
def fig_screen_words():
    s = 4
    view = big(world_image(0, VIEW_W, 0, VIEW_H), s)
    pad_l, pad_t = 30, 120
    im, d = canvas(view.width + 2 * pad_l, view.height + pad_t + 110)
    im.paste(view, (pad_l, pad_t))
    for w in range(21):
        x = pad_l + w * 16 * s
        d.line((x, pad_t - 30, x, pad_t + view.height), fill=(255, 255, 255) if 0 < w < 20 else INK, width=2)
        if w < 20:
            ctext(d, (x + 8 * s, pad_t - 18), str(w), F[24], INK)
    ctext(d, (pad_l + view.width / 2, 30),
          "One screen at CameraX = 0: 320 pixels across = 20 words of 16 pixels", FB[34], INK)
    ctext(d, (pad_l + view.width / 2, 72),
          "In each of the 4 bitplanes a line is 20 words = 40 bytes; all four planes of a line are 160 bytes",
          F[26], GREY)
    bracket(d, pad_l, pad_l + view.width, pad_t + view.height + 40, "320 pixels = 20 x 16", FB[26], BLUE, up=False)
    save(im, "screen_words.png")


# =============================================================================
# 3. One word of the picture: 16 pixels, 4 bitplanes
# =============================================================================
def fig_one_word():
    # a grass-topped ground tile line, from the real sheet
    w_, h_, cells = load_map("platform")
    best = None                          # the most colourful fully opaque line
    for t in sorted(set(cells) - {0}):
        for ln in range(16):
            pix, mask, _ = tile_pixels(t, ln)
            if all(mask):
                score = len(set(pix))
                if best is None or score > best[0]:
                    best = (score, t, ln)
    _, tile, line = best
    pix, mask, words = tile_pixels(tile, line)
    cw = 92
    pad_l, pad_t = 260, 120
    im, d = canvas(pad_l + 16 * cw + 300, pad_t + 520)
    ctext(d, (im.width / 2, 36), f"One word of the picture: 16 pixels of tile {tile}, line {line}, from the real tile sheet",
          FB[30], INK)
    # pixels
    y = pad_t
    ctext(d, (pad_l - 20, y + 35), "pixels", FB[26], INK, "rm")
    for x in range(16):
        d.rectangle((pad_l + x * cw, y, pad_l + (x + 1) * cw - 4, y + 70), fill=rgb12(PAL[pix[x]]), outline=INK)
    y += 100
    ctext(d, (pad_l - 20, y + 25), "colour index", FB[26], INK, "rm")
    for x in range(16):
        ctext(d, (pad_l + x * cw + cw / 2 - 2, y + 25), str(pix[x]), FM[26], INK)
    y += 70
    for p in range(PLANES):
        ctext(d, (pad_l - 20, y + 25), f"plane {p}", FB[26], (BLUE, GREEN, ORANGE, PURPLE)[p], "rm")
        for x in range(16):
            bit = (words[p] >> (15 - x)) & 1
            d.rectangle((pad_l + x * cw, y, pad_l + (x + 1) * cw - 4, y + 50),
                        fill=(LIGHT if not bit else (210, 225, 245)), outline=GREY)
            ctext(d, (pad_l + x * cw + cw / 2 - 2, y + 25), str(bit), FMB[26], INK)
        ctext(d, (pad_l + 16 * cw + 20, y + 25), f"= ${words[p]:04X}", FM[26], INK, "lm")
        y += 66
    ctext(d, (im.width / 2, y + 30),
          "Colour index = plane0 + 2 x plane1 + 4 x plane2 + 8 x plane3. Agnus fetches one 16-bit word per plane; "
          "Denise shifts out one bit of each per pixel.", F[24] if 24 in F else F[22], INK)
    save(im, "one_word.png")


# =============================================================================
# 4. Fetching 21 words for a 320-pixel window
# =============================================================================
def strip(x0, width, y0=120, h=96):
    return world_image(x0, width, y0, h)


def fig_fetch_window():
    s = 4
    cx = 0
    fw = first_word(cx)
    st = big(strip(16 * fw, FETCH_WORDS * 16), s)
    pad_l, pad_t = 30, 170
    im, d = canvas(st.width + 2 * pad_l, st.height + pad_t + 190)
    im.paste(st, (pad_l, pad_t))
    win_x = pad_l + (16 - delay(cx)) * s
    shade(im, (pad_l, pad_t, win_x - 1, pad_t + st.height))
    d = ImageDraw.Draw(im)
    for w in range(FETCH_WORDS + 1):
        x = pad_l + w * 16 * s
        d.line((x, pad_t - 40, x, pad_t), fill=INK, width=2)
        if w < FETCH_WORDS:
            ctext(d, (x + 8 * s, pad_t - 22), str(fw + w), F[22], INK)
    ctext(d, (pad_l - 4, pad_t - 60), "world word:", F[22], GREY, "lm")
    d.rectangle((win_x, pad_t - 2, win_x + VIEW_W * s - 1, pad_t + st.height + 2), outline=BLUE, width=5)
    ctext(d, (im.width / 2, 36), "DDFSTRT = $30 fetches 21 words per plane-row: one more than the 20 the window shows",
          FB[34], INK)
    ctext(d, (im.width / 2, 80), "CameraX = 0: first fetched word = -1, delay = 0. Word -1 lies left of the window and is never seen.",
          F[26], GREY)
    bracket(d, pad_l, pad_l + FETCH_WORDS * 16 * s, pad_t + st.height + 40,
            "fetched: 21 words = 336 pixels = 42 bytes (DDFSTRT $30 to DDFSTOP $D0)", FB[26], INK, up=False)
    bracket(d, win_x, win_x + VIEW_W * s, pad_t + st.height + 120,
            "display window: 320 pixels (DIWSTRT $2C81, DIWSTOP $04C1)", FB[26], BLUE, up=False)
    save(im, "fetch_window.png")


# =============================================================================
# 5. BPLCON1
# =============================================================================
def fig_bplcon1():
    cw, ch = 104, 80
    pad_l, pad_t = 60, 130
    im, d = canvas(pad_l * 2 + 16 * cw, 470)
    ctext(d, (im.width / 2, 36), "BPLCON1 ($DFF102): two 4-bit delays, 0 to 15 lo-res pixels", FB[34], INK)
    fields = {**{b: ("unused", LIGHT) for b in range(8, 16)},
              **{b: (f"PF2H{b-4}", (220, 236, 222)) for b in range(4, 8)},
              **{b: (f"PF1H{b}", (214, 228, 248)) for b in range(0, 4)}}
    for i, b in enumerate(range(15, -1, -1)):
        x = pad_l + i * cw
        lab, col = fields[b]
        d.rectangle((x, pad_t, x + cw - 4, pad_t + ch), fill=col, outline=INK)
        ctext(d, (x + cw / 2 - 2, pad_t - 18), str(b), F[22], GREY)
        ctext(d, (x + cw / 2 - 2, pad_t + ch / 2), lab, F[22], INK)
    ctext(d, (pad_l + 2 * cw, pad_t + ch + 40), "bits 15-8: unused (0)", F[24] if 24 in F else F[22], GREY)
    ctext(d, (pad_l + 10 * cw, pad_t + ch + 40), "even planes 1, 3", FB[26], GREEN)
    ctext(d, (pad_l + 14 * cw, pad_t + ch + 40), "odd planes 0, 2", FB[26], BLUE)
    y = pad_t + ch + 100
    for cx in (17, 24, 31, 32):
        dl = delay(cx)
        v = dl | (dl << 4)
        ctext(d, (pad_l, y), f"CameraX = {cx:<4} delay = (-{cx}) & 15 = {dl:<3} BPLCON1 = ${v:04X}", FM[26], INK, "lm")
        y += 40
    save(im, "bplcon1.png")


# =============================================================================
# 6. Fine scroll: same pointer, delay 15 .. 0
# =============================================================================
def fig_fine_delay():
    s = 3
    cams = (17, 20, 24, 28, 31, 32)
    fw = first_word(cams[0])
    stream = big(strip(16 * fw, FETCH_WORDS * 16, 120, 64), s)
    pad_l, pad_t, gap = 200, 150, 60
    panel_h = stream.height
    win_left = pad_l + 16 * s           # where the window opens on screen
    im, d = canvas(pad_l + (FETCH_WORDS * 16 + 16) * s + 40, pad_t + len(cams) * (panel_h + gap) + 80)
    ctext(d, (im.width / 2, 36), "Fine scroll: the pointers stay on world word 1; only the BPLCON1 delay changes",
          FB[34], INK)
    ctext(d, (im.width / 2, 80),
          "Each step right lowers the delay by 1, so Denise outputs the same fetched pixels 1 pixel further left",
          F[26], GREY)
    y = pad_t
    for cx in cams:
        dl = delay(cx)
        x0 = pad_l + dl * s             # fetched data starts here: shifted right by the delay
        im.paste(stream, (x0, y))
        shade(im, (pad_l, y, win_left - 1, y + panel_h))
        shade(im, (win_left + VIEW_W * s, y, im.width, y + panel_h))
        d = ImageDraw.Draw(im)
        d.rectangle((win_left, y - 2, win_left + VIEW_W * s - 1, y + panel_h + 2), outline=BLUE, width=4)
        for w in range(FETCH_WORDS + 1):
            x = x0 + w * 16 * s
            d.line((x, y - 14, x, y), fill=ORANGE, width=2)
        ctext(d, (20, y + panel_h / 2 - 18), f"CameraX {cx}", FB[26], INK, "lm")
        ctext(d, (20, y + panel_h / 2 + 18), f"delay {dl}", FM[22], ORANGE, "lm")
        y += panel_h + gap
    ctext(d, (im.width / 2, y + 10),
          "Blue frame: the display window (fixed). Orange ticks: the fetched words, pushed right by the delay. "
          "Shaded: fetched but outside the window.", F[22], INK)
    save(im, "fine_delay.png")


# =============================================================================
# 7. The 16-pixel jump: pointer moves, delay goes back to 15
# =============================================================================
def fig_coarse_step(direction):
    s = 3
    cams = (30, 31, 32, 33, 34) if direction > 0 else (34, 33, 32, 31, 30)
    w_show = 320                       # the whole window
    pad_l, pad_t, gap = 250, 170, 70
    view_h = 64
    im, d = canvas(pad_l + w_show * s + 60, pad_t + len(cams) * (view_h * s // 1 + gap) + 60)
    title = ("Scrolling right: CameraX 30 -> 34, one pixel per step" if direction > 0 else
             "Scrolling left: CameraX 34 -> 30, one pixel per step")
    ctext(d, (im.width / 2, 36), title, FB[34], INK)
    ctext(d, (im.width / 2, 80),
          ("Between 32 and 33 the pointers move on one word (+2 bytes) and the delay jumps from 0 back to 15"
           if direction > 0 else
           "Between 33 and 32 the pointers move back one word (-2 bytes) and the delay jumps from 15 to 0"),
          F[26], GREY)
    y = pad_t
    prev_fw = None
    for cx in cams:
        fw, dl = first_word(cx), delay(cx)
        view = big(world_image(cx, w_show, 120, view_h), s)
        im.paste(view, (pad_l, y))
        d = ImageDraw.Draw(im)
        d.rectangle((pad_l, y, pad_l + view.width - 1, y + view.height - 1), outline=BLUE, width=3)
        # world word boundaries seen through the window
        for w in range(cx // 16, (cx + w_show) // 16 + 2):
            x = pad_l + (w * 16 - cx) * s
            if pad_l <= x <= pad_l + view.width:
                d.line((x, y - 16, x, y + view.height), fill=ORANGE, width=2)
                ctext(d, (x + 6, y - 26), str(w), F[18], ORANGE, "lm")
        moved = prev_fw is not None and fw != prev_fw
        col = RED if moved else INK
        ctext(d, (20, y + 30), f"CameraX {cx}", FB[26], INK, "lm")
        ctext(d, (20, y + 70), f"first word {fw}", FM[22], col, "lm")
        ctext(d, (20, y + 105), f"delay {dl}", FM[22], col, "lm")
        if moved:
            ctext(d, (20, y + 140), "pointers moved", FB[22], RED, "lm")
        prev_fw = fw
        y += view.height + gap
    save(im, "coarse_step_right.png" if direction > 0 else "coarse_step_left.png")


# =============================================================================
# 8. One scanline in memory
# =============================================================================
def fig_scanline():
    ww = 38                            # one word box
    pad_l, pad_t = 60, 140
    row_w = 2 * ROW_WORDS * ww
    im, d = canvas(pad_l * 2 + row_w, 900)
    ctext(d, (im.width / 2, 36), "One scanline of HsDisplayBuf: 184 bytes = 4 plane-rows of 23 words (46 bytes)",
          FB[34], INK)
    ctext(d, (im.width / 2, 80), "CameraX = 0 (first word -1): each pointer fetches 21 words, then the modulo skips 142 bytes",
          F[26], GREY)
    cols = (BLUE, GREEN, ORANGE, PURPLE)
    for p in range(4):
        y = pad_t + 60 + (p // 2) * 260
        x0 = pad_l + (p % 2) * ROW_WORDS * ww
        for i in range(ROW_WORDS):
            x = x0 + i * ww
            fetched = 1 <= i <= 21
            fill = tuple(int(c * 0.25 + 255 * 0.75) for c in cols[p]) if fetched else LIGHT
            d.rectangle((x, y, x + ww - 3, y + 56), fill=fill, outline=GREY)
            w = i - 2
            if i in (0, 1, 2, 21, 22) or w % 5 == 0:
                ctext(d, (x + ww / 2 - 1, y + 28), str(w), F[18], INK)
        ctext(d, (x0 + ROW_WORDS * ww / 2, y - 24), f"plane {p}: bytes {p*46} .. {p*46+45} of the line", FB[24], cols[p])
        arrow(d, x0 + ww * 1.5, y + 120, x0 + ww * 1.5, y + 62, cols[p], 3)
        ctext(d, (x0 + ww * 1.5, y + 140), f"BPL{p+1}PT = line + {p*46+2}", FM[20], cols[p])
        bracket(d, x0 + ww, x0 + 22 * ww - 3, y + 80, "fetched: 21 words (42 bytes)", F[20], cols[p], up=False)
    y = pad_t + 60 + 2 * 260 - 40
    for k, line in enumerate((
            "Numbers are world words. Word -2 (left) and word 20 (right) are the spare columns: drawn, not fetched.",
            "Word -1 is fetched but hidden left of the window; words 0 .. 19 are the 320 pixels shown.",
            "Address of world word w, plane p, line y:  HsDisplayBuf + y x 184 + p x 46 + 2 x (w + 2)",
            "Modulo (BPL1MOD, BPL2MOD):  184 - 42 = 142 bytes, so each pointer lands on the same word of the next line")):
        ctext(d, (pad_l, y + k * 40), line, FMB[22] if k >= 2 else F[24], INK, "lm")
    save(im, "scanline_memory.png")


# =============================================================================
# 9. Aliasing: word w of plane p = word w - 23 of plane p + 1
# =============================================================================
def hue(k, n=23):
    import colorsys
    r, g, b = colorsys.hsv_to_rgb((k % n) / n, 0.45, 0.97)
    return int(r * 255), int(g * 255), int(b * 255)


def fig_aliasing():
    cols = 72
    cw = 26
    pad_l, pad_t = 200, 150
    im, d = canvas(pad_l + cols * cw + 60, 700)
    ctext(d, (im.width / 2, 36), "Why 23 words per plane-row: the ever-advancing pointer reuses memory every 23 columns",
          FB[32] if 32 in FB else FB[30], INK)
    ctext(d, (im.width / 2, 80),
          "Colour = the memory slot (w + 2) mod 23 within a plane-row. Columns 23 apart share a slot, in the next plane's row.",
          F[24] if 24 in F else F[22], GREY)
    y = pad_t + 60
    ctext(d, (20, y + 20), "world column", FB[22], INK, "lm")
    for w in range(cols):
        x = pad_l + w * cw
        d.rectangle((x, y, x + cw - 2, y + 40), fill=hue(w + 2), outline=GREY)
        if w % 4 == 0:
            ctext(d, (x + cw / 2, y - 14), str(w), F[18], INK)
    # two camera positions
    for k, (cx, col) in enumerate(((160, BLUE), (560, ORANGE))):
        fw = first_word(cx)
        lo, hi = fw - 1, fw + 21
        yy = y + 90 + k * 150
        x0, x1 = pad_l + lo * cw, pad_l + (hi + 1) * cw
        d.rectangle((x0, yy, x1, yy + 40), outline=col, width=4)
        ctext(d, ((x0 + x1) / 2, yy + 20), f"CameraX {cx}: columns {lo} .. {hi} drawn (23), {fw} .. {fw+20} fetched (21)",
              FB[22], col)
        fx0, fx1 = pad_l + fw * cw, pad_l + (fw + 21) * cw
        d.line((fx0, yy + 60, fx1, yy + 60), fill=col, width=6)
        ctext(d, (20, yy + 20), "kept drawn", FB[22], col, "lm")
        ctext(d, (20, yy + 60), "fetched", F[22], col, "lm")
    yy = y + 400
    ctext(d, (pad_l, yy), "Inside any window of 23 columns every colour appears once: no two drawn columns share memory.",
          F[24] if 24 in F else F[22], INK, "lm")
    ctext(d, (pad_l, yy + 40), "With only 21 words per plane-row, the spare columns at each end would sit on top of fetched ones.",
          F[24] if 24 in F else F[22], INK, "lm")
    save(im, "aliasing.png")


# =============================================================================
# 10. Scrolling right and left by one column: the recycled memory
# =============================================================================
def fig_column_recycle():
    s = 3
    pad_l, pad_t, gap = 40, 150, 150
    span0, span1 = 112, 560              # world pixels shown
    w_px = span1 - span0
    im, d = canvas(pad_l * 2 + w_px * s, pad_t + 3 * (100 * s // 1 + gap))
    ctext(d, (im.width / 2, 36), "Scrolling by a whole column, right and then back left", FB[34], INK)
    ctext(d, (im.width / 2, 80), "Green: the column drawn as it comes into range. Red: the column that has just left the range at the other end.",
          F[24] if 24 in F else F[22], GREY)
    y = pad_t
    states = ((160, None, None, "CameraX 160: first word 9, columns 8 .. 30 drawn"),
              (176, 31, 8, "Right to CameraX 176: column 31 is drawn on the right; column 8 has left on the left"),
              (160, 8, 31, "Back left to CameraX 160: column 8 is drawn again on the left; column 31 has left"))
    for cx, new, old, label in states:
        strip_im = big(world_image(span0, w_px, 104, 100), s)
        im.paste(strip_im, (pad_l, y))
        d = ImageDraw.Draw(im)
        fw = first_word(cx)
        lo, hi = fw - 1, fw + 21
        def X(wx):
            return pad_l + (wx - span0) * s
        # shade columns not drawn
        shade(im, (pad_l, y, X(lo * 16) - 1, y + strip_im.height))
        shade(im, (X((hi + 1) * 16), y, im.width, y + strip_im.height))
        d = ImageDraw.Draw(im)
        d.rectangle((X(cx), y - 3, X(cx + VIEW_W) - 1, y + strip_im.height + 3), outline=BLUE, width=4)
        if new is not None:
            d.rectangle((X(new * 16), y, X(new * 16 + 16) - 1, y + strip_im.height), outline=GREEN, width=5)
            d.rectangle((X(old * 16), y, X(old * 16 + 16) - 1, y + strip_im.height), outline=RED, width=5)
            pass
        ctext(d, (pad_l, y - 20), label, FB[24] if 24 in FB else FB[22], INK, "lm")
        y += strip_im.height + gap
    ctext(d, (im.width / 2, y - 60), "Blue frame: the display window. Shaded: columns not kept drawn.", F[22], INK)
    save(im, "column_recycle.png")


# =============================================================================
# 11. The frame: when the scroll registers change
# =============================================================================
def fig_frame_timing():
    sc = 2.2                             # pixels per raster line
    pad_t = 110
    x0, x1 = 560, 860
    im, d = canvas(1700, int(pad_t + 313 * sc + 60))
    ctext(d, (im.width / 2, 36), "One PAL frame: the scroll is patched before line 27 and loaded by the Copper there",
          FB[32], INK)
    def Y(line):
        return pad_t + line * sc
    d.rectangle((x0, Y(0), x1, Y(312)), outline=GREY, width=2)
    d.rectangle((x0, Y(0), x1, Y(25)), fill=LIGHT)
    d.rectangle((x0, Y(44), x1, Y(260)), fill=(214, 228, 248), outline=BLUE, width=3)
    ctext(d, ((x0 + x1) / 2, Y(140)), "display window", FB[28], BLUE)
    ctext(d, ((x0 + x1) / 2, Y(165)), "lines 44 .. 259", FB[28], BLUE)
    d.line((x0, Y(27), x1 + 30, Y(27)), fill=RED, width=4)
    ctext(d, (x1 + 40, Y(27)), "line 27: Copper WAIT $1B07, then MOVEs to BPLCON1 and BPL1PT .. BPL4PT", FB[22], RED, "lm")
    ctext(d, (x1 + 40, Y(46)), "line 44: the window opens with this frame's scroll", F[22], BLUE, "lm")
    ctext(d, (x1 + 40, Y(3)), "line 0: VBlank interrupt; MainLoop runs GameStatusRun", F[22], INK, "lm")
    # CPU work, left of the timeline
    bx0, bx1 = 60, 480
    d.rectangle((bx0, Y(2), bx1, Y(18)), fill=(220, 236, 222), outline=GREEN, width=2)
    ctext(d, ((bx0 + bx1) / 2, Y(10)), "CPU: PlayerLogic, then CameraFollow", FB[20], INK)
    arrow(d, bx1, Y(14), x0 + 30, Y(27) - 4, GREEN, 3)
    ctext(d, (bx0, Y(28)), "HsSetCamera writes the new values into", F[20], GREEN, "lm")
    ctext(d, (bx0, Y(38)), "the Copper words HsCopperScroll+2 and", F[20], GREEN, "lm")
    ctext(d, (bx0, Y(48)), "HsCopperPlanes, a few lines into the frame", F[20], GREEN, "lm")
    ctext(d, ((x0 + x1) / 2, Y(288)), "bottom border", F[20], GREY)
    ctext(d, (x0 - 10, Y(0)), "0", F[18], GREY, "rm")
    ctext(d, (x0 - 10, Y(312)), "312", F[18], GREY, "rm")
    save(im, "frame_timing.png")


# =============================================================================
# 12. Buffer sizes
# =============================================================================
def fig_buffer_size():
    pad_l, pad_t = 420, 130
    scale = 1000 / 524288
    im, d = canvas(1600, 520)
    ctext(d, (im.width / 2, 36), "Chip RAM for the two screen buffers of a 2,048-pixel level", FB[34], INK)
    rows = (("Level-wide buffers (2 x 229,376)", 458752, RED),
            ("Ever-advancing pointer (2 x 41,488)", 82976, GREEN),
            ("All of an A500's Chip RAM", 524288, GREY))
    y = pad_t
    for lab, v, col in rows:
        ctext(d, (pad_l - 20, y + 30), lab, FB[24] if 24 in FB else FB[22], INK, "rm")
        d.rectangle((pad_l, y, pad_l + v * scale, y + 60), fill=col)
        ctext(d, (pad_l + v * scale + 15, y + 30), f"{v:,} bytes", FM[22], INK, "lm")
        y += 110
    ctext(d, (im.width / 2, y + 10), "Each ever-advancing buffer = 224 x 184 + 2 x 128 + 16 = 41,488 bytes (HS_BUF_SIZE)",
          FM[22], INK)
    save(im, "buffer_size.png")


# =============================================================================
# 14. The whole buffer as one train of 896 windows
# =============================================================================
def fig_train():
    LINE = 4 * 46                         # 184 bytes per line
    LINES = MAP_ROWS * 16                 # 224 lines
    BUF = LINES * LINE + 2 * MAP_COLS + 16  # 41,488 = HS_BUF_SIZE
    px = 2                                # pixels per byte
    r1 = (0, 2 * LINE + 216)              # start of the buffer: lines 0 and 1, plus travel
    r2 = (BUF - 456, BUF)                 # end of the buffer: line 223 and the spare
    gap = 110
    pad_l, pad_t = 40, 190
    row_h, row_gap = 62, 200
    x_r2 = pad_l + (r1[1] - r1[0]) * px + gap
    W = x_r2 + (r2[1] - r2[0]) * px + 40
    states = ((0, "CameraX 0: the train starts at byte 0"),
              (640, "CameraX 640, 40 columns right: the train has moved 80 bytes right"),
              (1728, "CameraX 1728, the right end of the level: the train has moved 216 bytes right"))
    im, d = canvas(W, pad_t + len(states) * row_gap + 200)
    cols = (BLUE, GREEN, ORANGE, PURPLE)
    light = [tuple(int(c * 0.30 + 255 * 0.70) for c in col) for col in cols]
    ctext(d, (W / 2, 34), "The whole buffer is one train: 224 lines x 4 planes = 896 windows of 46 bytes, end to end",
          FB[32], INK)
    ctext(d, (W / 2, 78), "Every window moves 2 bytes per column, all together. Only the last window ever needs space "
          "beyond the end: 2 bytes per column, once.", F[26], GREY)

    def X(off):
        if r1[0] <= off <= r1[1]:
            return pad_l + (off - r1[0]) * px
        if r2[0] <= off <= r2[1]:
            return x_r2 + (off - r2[0]) * px
        return None

    def seg(a, b, y, fill, outline=GREY, label=None, f=None, col=INK):
        for lo, hi in (r1, r2):
            s0, s1 = max(a, lo), min(b, hi)
            if s0 < s1:
                x0, x1 = X(s0), X(s1)
                d.rectangle((x0, y, x1 - 1, y + row_h), fill=fill, outline=outline)
                if label and x1 - x0 > 60:
                    ctext(d, ((x0 + x1) / 2, y + row_h / 2), label, f or F[18], col)

    # byte labels
    for off, lab in ((0, "byte 0"), (LINE, "line 1"), (2 * LINE, "line 2"),
                     (r2[0], f"byte {r2[0]:,}"), (LINES * LINE, f"byte {LINES*LINE:,}: end of line 223"),
                     (BUF, f"byte {BUF:,}: end of the buffer")):
        x = X(off)
        d.line((x, pad_t - 30, x, pad_t + len(states) * row_gap - 110), fill=LIGHT, width=2)
        anchor = "rm" if off == BUF else ("lm" if off == 0 else "mm")
        ctext(d, (x + (6 if off == 0 else 0), pad_t - 44), lab, F[20], GREY, anchor)
    xg = pad_l + (r1[1] - r1[0]) * px + gap / 2
    for si in range(len(states)):
        ctext(d, (xg, pad_t + si * row_gap + row_h / 2), ". . .", FB[30], GREY)

    for si, (cx, title) in enumerate(states):
        y = pad_t + si * row_gap
        fw = first_word(cx)
        shift = 2 * (fw - 1 + 2)                     # where line 0, plane 0's window starts
        ctext(d, (pad_l, y - 16), title, FB[24], INK, "lm")
        seg(0, BUF, y, PAPER)                        # empty memory
        for line in list(range(0, 6)) + list(range(LINES - 4, LINES)):
            for p in range(4):
                a = line * LINE + p * 46 + shift
                lab = f"L{line} P{p}"
                seg(a, a + 46, y, light[p], GREY, lab, F[18], cols[p])
        if shift:
            seg(0, shift, y, (245, 245, 245), GREY, "free" if shift > 40 else None, F[20], GREY)
        end = LINES * LINE + shift
        seg(end, BUF, y, (245, 245, 245), GREY, "spare", F[20], GREY)
        if shift:
            x0, x1 = X(LINES * LINE), X(end)
            d.rectangle((x0, y + row_h + 6, x1, y + row_h + 14), fill=RED)
            ctext(d, ((x0 + x1) / 2, y + row_h + 34), f"{shift} bytes past line 223", F[20], RED)
            xa, xb = X(0), X(shift)
            d.rectangle((xa, y + row_h + 6, xb, y + row_h + 14), fill=GREY)
            ctext(d, ((xa + xb) / 2, y + row_h + 34), f"{shift} bytes left behind", F[20], GREY)

    y = pad_t + len(states) * row_gap - 60
    lines = (
        "L0 P0 is line 0's plane 0 window, and so on. The lines in between sit in the dots, in the same pattern.",
        "Camera moves right (the scenery moves left on screen): the whole train moves 2 bytes RIGHT in memory per column.",
        "Camera moves left (the scenery moves right on screen): the whole train moves 2 bytes LEFT in memory per column.",
        "Each window moves into the 2 bytes the window ahead has just left, so only the last window needs new space.",
        "At the right end of the level the train has moved 216 bytes; HS_BUF_SIZE allows 2 x 128 + 16 = 272.",
        "The display reads the middle 21 words of each window, line 0 at the top of the picture down to line 215.")
    for i, s in enumerate(lines):
        ctext(d, (pad_l, y + i * 36), s, FB[24] if i in (1, 2) else F[24], INK, "lm")
    save(im, "train.png")


# =============================================================================
# 15. Sideways against vertically: shared travel, one block, a ring
# =============================================================================
def fig_vertical():
    W, H = 2200, 1100
    im, d = canvas(W, H)
    cols = (BLUE, GREEN, ORANGE, PURPLE)
    light = [tuple(int(c * 0.30 + 255 * 0.70) for c in col) for col in cols]
    ctext(d, (W / 2, 34), "Why the advancing pointer is cheap sideways but not vertically", FB[34], INK)
    ctext(d, (W / 2, 78), "Sideways, 896 windows share the travel. Vertically, the screen is one block, and nothing ahead "
          "of it hands memory back.", F[26], GREY)
    scale = 1.0                              # pixels per line in panels B and C
    # --- A: sideways ---------------------------------------------------------
    x0, y0 = 60, 170
    ctext(d, (x0, y0), "A. Sideways: 2 bytes per column", FB[28], INK, "lm")
    cw, ch = 74, 46
    for row, shift in enumerate((0, 1)):
        y = y0 + 80 + row * 150
        ctext(d, (x0, y - 20), "before" if row == 0 else "one column right: every window 2 bytes on", F[22], GREY, "lm")
        for k in range(8):
            x = x0 + shift * 14 + k * cw
            p = k % 4
            d.rectangle((x, y, x + cw - 3, y + ch), fill=light[p], outline=GREY)
            ctext(d, (x + cw / 2, y + ch / 2), f"L{k//4} P{p}", F[18], cols[p])
        if shift:
            d.rectangle((x0, y, x0 + 13, y + ch), fill=(235, 235, 235), outline=GREY)
            xe = x0 + 14 + 8 * cw
            d.rectangle((xe - 3, y, xe + 11, y + ch), fill=RED)
            ctext(d, (x0, y + ch + 28), "red: only the last window needs 2 new bytes; grey: 2 bytes left behind", F[20], RED, "lm")
    ctext(d, (x0, y0 + 420), "Each window moves into the bytes the window", F[22], INK, "lm")
    ctext(d, (x0, y0 + 452), "ahead has just left. 128 columns: 256 bytes.", F[22], INK, "lm")
    ctext(d, (x0, y0 + 500), "Per buffer: 41,488 bytes", FB[24], GREEN, "lm")
    # --- B: vertical, advancing pointer ----------------------------------------
    bx, by = 860, 170
    bw = 260
    ctext(d, (bx, by), "B. Vertically, advancing pointer", FB[28], INK, "lm")
    top = by + 60
    level_lines = 688                        # Duck Rescue Level 6
    d.rectangle((bx, top, bx + bw, top + level_lines * scale), fill=(245, 245, 245), outline=GREY)
    for k, (cam, col) in enumerate(((0, BLUE), (300, ORANGE))):
        yy = top + cam * scale
        d.rectangle((bx + 8 + k * 16, yy, bx + bw - 8 - k * 16, yy + 216 * scale), outline=col, width=5)
    ctext(d, (bx + bw + 15, top + 100), "screen at camera line 0:", F[20], BLUE, "lm")
    ctext(d, (bx + bw + 15, top + 126), "216 lines x 160 bytes", F[20], BLUE, "lm")
    ctext(d, (bx + bw + 15, top + 390), "camera 300 lines down:", F[20], ORANGE, "lm")
    ctext(d, (bx + bw + 15, top + 416), "the block has moved", F[20], ORANGE, "lm")
    ctext(d, (bx + bw + 15, top + 442), "300 x 160 = 48,000 bytes", F[20], ORANGE, "lm")
    arrow(d, bx + bw / 2, top + 222, bx + bw / 2, top + 296, ORANGE, 4, 14)
    ctext(d, (bx + bw + 15, top + 600), "every line the camera passes", F[20], RED, "lm")
    ctext(d, (bx + bw + 15, top + 626), "needs its own 160 bytes:", F[20], RED, "lm")
    ctext(d, (bx + bw + 15, top + 652), "the whole level, 688 lines", F[20], RED, "lm")
    ctext(d, (bx, top + level_lines * scale + 30), "Per buffer: 110,080 bytes", FB[24], RED, "lm")
    # --- C: vertical ring --------------------------------------------------------
    cx = 1640
    ctext(d, (cx, by), "C. Vertically, a ring", FB[28], INK, "lm")
    rh = 256 * scale
    d.rectangle((cx, top, cx + bw, top + rh), fill=(245, 245, 245), outline=GREY)
    d.rectangle((cx, top + rh, cx + bw, top + 2 * rh), fill=(250, 250, 250), outline=GREY)
    ctext(d, (cx + bw / 2, top + 40), "ring: 256 lines", FB[22], INK)
    ctext(d, (cx + bw / 2, top + 1.5 * rh), "mirror: a copy of the ring", F[22], GREY)
    yy = top + 150 * scale
    d.rectangle((cx + 8, yy, cx + bw - 8, yy + 216 * scale), outline=ORANGE, width=5)
    ctext(d, (cx + bw / 2, yy + 140), "screen", FB[22], ORANGE)
    d.arc((cx + bw - 50, top + 6, cx + bw + 80, top + rh - 6), start=270, end=90, fill=GREEN, width=4)
    arrow(d, cx + bw + 12, top + 9, cx + bw - 2, top + 7, GREEN, 4, 12)
    ctext(d, (cx, top + 2 * rh + 34), "The line leaving the top is reused for", F[20], GREEN, "lm")
    ctext(d, (cx, top + 2 * rh + 60), "the line coming in at the bottom.", F[20], GREEN, "lm")
    ctext(d, (cx, top + 2 * rh + 86), "The mirror keeps the screen in one", F[20], GREY, "lm")
    ctext(d, (cx, top + 2 * rh + 112), "piece where it crosses the wrap.", F[20], GREY, "lm")
    ctext(d, (cx, top + level_lines * scale + 30), "Per buffer: 81,920 bytes, any height", FB[24], GREEN, "lm")
    save(im, "vertical.png")


# =============================================================================
# 13. The conveyor belt: one line of memory, four plane windows moving together
# =============================================================================
def fig_conveyor():
    cw, chh = 21, 54                    # one word cell
    n = 4 * ROW_WORDS + 4               # one line of 92 words, and the start of the next
    pad_l, pad_t = 230, 170
    row_gap = 175
    states = ((-1, "Start"), (0, "1 column right"), (1, "2 columns right"))
    im, d = canvas(pad_l + n * cw + 40, pad_t + len(states) * row_gap + 230)
    cols = (BLUE, GREEN, ORANGE, PURPLE)
    light = [tuple(int(c * 0.30 + 255 * 0.70) for c in col) for col in cols]
    ctext(d, (im.width / 2, 34), "One line of the buffer is one long shelf of 92 words. Each plane has a window of 23 on it.",
          FB[32], INK)
    ctext(d, (im.width / 2, 76), "Scrolling right moves all four windows one word right, together. Each window takes the word "
          "the window ahead of it has just let go.", F[26], GREY)
    for k in range(0, n + 1, 23):
        x = pad_l + k * cw
        d.line((x, pad_t - 40, x, pad_t + len(states) * row_gap - 70), fill=LIGHT, width=2)
        ctext(d, (x, pad_t - 52), f"byte {k*2}" if k < 92 else "next line", F[20], GREY)
    prev = None
    for si, (fw, title) in enumerate(states):
        y = pad_t + si * row_gap
        ctext(d, (pad_l - 14, y + chh / 2), title, FB[22], INK, "rm")
        owner = {}
        for p in range(-1, 5):                       # -1: the line above's plane 3; 4: the next line's plane 0
            for w in range(fw - 1, fw + 22):         # the 23 columns kept drawn
                k = p * ROW_WORDS + w + 2
                if 0 <= k < n:
                    owner.setdefault(k, (p, w))
        for k in range(n):
            x = pad_l + k * cw
            if k in owner:
                p, w = owner[k]
                d.rectangle((x, y, x + cw - 2, y + chh), fill=light[p % 4], outline=GREY)
                if p == -1:
                    d.line((x + 3, y + 3, x + cw - 5, y + chh - 3), fill=PURPLE, width=2)
                if prev is not None and (k not in prev or prev[k][0] != p):
                    d.rectangle((x, y, x + cw - 2, y + chh), outline=GREEN, width=4)
            else:
                d.rectangle((x, y, x + cw - 2, y + chh), fill=PAPER, outline=GREY)
        for p in range(5):
            k0 = p * ROW_WORDS + fw + 1        # first column of the window
            if k0 >= n:
                continue
            x0 = pad_l + k0 * cw
            x1 = pad_l + min(k0 + 23, n) * cw
            if p < 4:
                ctext(d, ((x0 + x1) / 2, y + chh / 2), f"plane {p}", FB[22], cols[p])
                xp = pad_l + (k0 + 1) * cw + cw / 2      # pointer: the first fetched word
                arrow(d, xp, y + chh + 34, xp, y + chh + 4, cols[p], 3, 9)
            else:
                ctext(d, ((x0 + x1) / 2, y + chh / 2), "next line", F[18], BLUE)
        if prev is not None:
            ctext(d, (pad_l + n * cw, y + chh + 24), "green outline: each plane's new column", F[20], GREEN, "rm")
        prev = owner
    y = pad_t + len(states) * row_gap - 40
    for i, line in enumerate((
            "Each window holds the 23 columns of its plane that are kept drawn. The arrows are the bitplane pointers.",
            "Moving right, plane 0's window reaches one word further: its new column is drawn there, just right of the last one.",
            "That word was the left end of plane 1's window a moment ago, but plane 1 has moved on as well, so it is free.",
            "Every plane does the same at once. Plane 3 moves into the space the next line's plane 0 has just left, and the",
            "line above's plane 3 (striped cells, far left) moves into this line's start in the same way.",
            "So plane 0's world column 23 and plane 1's world column 0 are the same word at two different times, never both at once.")):
        ctext(d, (pad_l, y + i * 36), line, F[24], INK, "lm")
    save(im, "conveyor.png")


if __name__ == "__main__":
    fig_conveyor()
    fig_train()
    fig_vertical()
    fig_level_overview()
    fig_screen_words()
    fig_one_word()
    fig_fetch_window()
    fig_bplcon1()
    fig_fine_delay()
    fig_coarse_step(+1)
    fig_coarse_step(-1)
    fig_scanline()
    fig_aliasing()
    fig_column_recycle()
    fig_frame_timing()
    fig_buffer_size()
