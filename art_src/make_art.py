#!/usr/bin/env python3
"""Generates every pixel-art image used by Just Desserts.

Usage:  python3 make_art.py <path-to-project> [<contact-sheet-dir>]

All art is drawn at its native pixel size (16x16 ingredients, 32x32 dishes and
portraits, 12x12 icons) and scaled up inside Godot with nearest-neighbour
filtering. The only exceptions are the UI frames (9-patches) and the
background tile, which are saved pre-scaled x4 because StyleBoxTexture cannot
scale its own margins.

Edit a drawing function, re-run the script, and Godot re-imports the PNGs.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

# --------------------------------------------------------------------------
# Palette: one letter per colour so sprites can be written as ASCII art.
# --------------------------------------------------------------------------
PAL = {
    ".": (0, 0, 0, 0),
    "k": "#2a1a2e", "K": "#4a3050",                      # outline plum, dark plum
    "w": "#fff8e7", "c": "#f2dfb5", "t": "#d9a66a",      # cream white, cream, tan
    "b": "#9a5b3c", "B": "#5e3428",                      # brown, dark brown
    "r": "#d8433b", "R": "#96283a",                      # red, dark red
    "o": "#f08a3c", "y": "#f7c948", "Y": "#fde89a",      # orange, yellow, pale yellow
    "g": "#6fbf4a", "G": "#3b8046",                      # green, dark green
    "s": "#b5e05c", "S": "#7a9a2e",                      # sick lime, swamp olive
    "a": "#2fa39a", "A": "#1d6b73",                      # teal, dark teal
    "u": "#4a7fd0", "U": "#a9daee",                      # blue, pale blue
    "p": "#8a5aa8", "P": "#f08fa8", "q": "#f9c6c9",      # purple, pink, pale pink
    "e": "#9a9aa5", "E": "#cfd2d8", "d": "#5c5c6b",      # grey, pale grey, dark grey
    # skin tones: (base, shade) pairs
    "1": "#f9d3ad", "2": "#e3a97d",
    "3": "#dba06d", "4": "#b9794d",
    "5": "#a8693f", "6": "#82492c",
    "7": "#6e4230", "8": "#4f2c22",
    # extra UI tints
    "m": "#e4efc9",                                      # mouldy card green
    "n": "#237c80",                                      # wallpaper highlight
    "x": (20, 10, 24, 110),                              # translucent shadow
}


def col(c):
    v = PAL[c] if isinstance(c, str) and c in PAL else c
    if isinstance(v, str):
        v = v.lstrip("#")
        return (int(v[0:2], 16), int(v[2:4], 16), int(v[4:6], 16), 255)
    return v


class Spr:
    """A tiny sprite canvas with palette-letter drawing helpers."""

    def __init__(self, w=16, h=16, ox=0, oy=0):
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)
        self.w, self.h, self.ox, self.oy = w, h, ox, oy

    def _p(self, x, y):
        return (x + self.ox, y + self.oy)

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle([self._p(x0, y0), self._p(x1, y1)], fill=col(c))

    def hl(self, x0, x1, y, c):
        self.rect(x0, y, x1, y, c)

    def vl(self, x, y0, y1, c):
        self.rect(x, y0, x, y1, c)

    def ell(self, x0, y0, x1, y1, c=None, outline=None, width=1):
        self.d.ellipse([self._p(x0, y0), self._p(x1, y1)],
                       fill=col(c) if c else None,
                       outline=col(outline) if outline else None, width=width)

    def arc(self, x0, y0, x1, y1, a0, a1, c, width=1):
        self.d.arc([self._p(x0, y0), self._p(x1, y1)], a0, a1, fill=col(c), width=width)

    def chord(self, x0, y0, x1, y1, a0, a1, c):
        self.d.chord([self._p(x0, y0), self._p(x1, y1)], a0, a1, fill=col(c))

    def line(self, pts, c, width=1):
        self.d.line([self._p(x, y) for x, y in pts], fill=col(c), width=width)

    def poly(self, pts, c):
        self.d.polygon([self._p(x, y) for x, y in pts], fill=col(c))

    def px(self, pts, c):
        v = col(c)
        for x, y in pts:
            x, y = self._p(x, y)
            if 0 <= x < self.w and 0 <= y < self.h:
                self.im.putpixel((x, y), v)

    def erase(self, pts):
        self.px(pts, ".")

    def outline(self, c="k"):
        """Adds a 1px outline around every opaque shape (4-neighbourhood)."""
        src = self.im.copy().load()
        v = col(c)
        for y in range(self.h):
            for x in range(self.w):
                if src[x, y][3] != 0:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < self.w and 0 <= ny < self.h and src[nx, ny][3] != 0:
                        self.im.putpixel((x, y), v)
                        break
        return self

    def done(self, outline="k"):
        if outline:
            self.outline(outline)
        return self.im


def ascii_img(rows, name="?"):
    w = len(rows[0])
    for i, r in enumerate(rows):
        if len(r) != w:
            raise ValueError(f"{name}: row {i} is {len(r)} wide, expected {w}: {r!r}")
    im = Image.new("RGBA", (w, len(rows)), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            im.putpixel((x, y), col(ch))
    return im


def scale(im, n):
    return im.resize((im.width * n, im.height * n), Image.NEAREST)


# --------------------------------------------------------------------------
# Ingredients (16x16)
# --------------------------------------------------------------------------
def ing_cheddar():
    s = Spr()
    s.poly([(1, 7), (10, 3), (14, 6), (14, 7)], "Y")
    s.rect(1, 7, 14, 12, "y")
    s.hl(1, 14, 12, "o")
    s.px([(3, 9), (4, 9), (3, 10), (9, 10), (10, 10), (10, 9), (12, 8), (6, 8), (7, 11)], "o")
    s.px([(6, 5), (9, 4), (11, 5)], "w")
    return s.done()


def ing_cream():
    s = Spr()
    s.rect(4, 4, 10, 13, "w")
    s.rect(3, 2, 11, 3, "w")
    s.px([(2, 2), (2, 3)], "w")
    s.rect(4, 7, 10, 8, "U")
    s.px([(5, 7), (7, 8), (9, 7)], "u")
    s.vl(10, 4, 13, "E")
    s.hl(4, 10, 13, "E")
    s.line([(11, 5), (13, 5), (13, 10), (11, 10)], "E")
    s.hl(4, 10, 2, "Y")
    return s.done()


def ing_chili():
    s = Spr()
    s.line([(11, 5), (8, 8), (5, 11), (3, 12)], "r", 3)
    s.px([(2, 13), (3, 13), (2, 12)], "R")
    s.px([(11, 4), (10, 5), (9, 6), (8, 7)], "o")
    s.px([(12, 3), (13, 2), (13, 1), (12, 4), (11, 3)], "G")
    s.px([(12, 2)], "g")
    return s.done()


def ing_hot_sauce():
    s = Spr()
    s.rect(5, 6, 10, 14, "r")
    s.rect(6, 5, 9, 5, "r")
    s.rect(7, 3, 8, 4, "r")
    s.rect(6, 1, 9, 2, "w")
    s.rect(5, 8, 10, 12, "w")
    s.px([(7, 11), (8, 11), (7, 10), (8, 10), (8, 9)], "o")
    s.px([(7, 11), (8, 11)], "y")
    s.vl(10, 6, 14, "R")
    s.px([(6, 6), (6, 7)], "o")
    return s.done()


def ing_shrimp():
    s = Spr()
    s.arc(2, 2, 12, 12, 40, 300, "P", 3)
    s.arc(2, 2, 12, 12, 60, 290, "o", 1)
    s.px([(4, 5), (3, 8), (5, 11), (8, 12)], "q")
    s.px([(10, 3), (11, 3), (11, 4), (10, 2)], "o")       # head
    s.px([(10, 3)], "k")
    s.line([(11, 2), (14, 1)], "R")
    s.line([(12, 3), (14, 4)], "R")
    s.poly([(10, 10), (13, 9), (14, 12), (12, 13)], "o")  # tail fan
    s.px([(13, 11), (12, 12)], "R")
    return s.done()


def _bacon(s):
    for x in range(1, 15):
        top = 5 + round(1.5 * math.sin(x * 0.62))
        for i, c in enumerate("rrcrcR"):
            s.px([(x, top + i)], c)
    s.px([(1, 5), (14, 6)], "R")


def ing_bacon():
    s = Spr()
    _bacon(s)
    return s.done()


def ing_onion_rings():
    s = Spr()
    s.ell(5, 1, 14, 9, None, "t", 2)
    s.arc(5, 1, 14, 9, 180, 300, "y", 1)
    s.ell(1, 6, 10, 14, None, "t", 2)
    s.arc(1, 6, 10, 14, 180, 300, "y", 1)
    s.px([(12, 8), (8, 13), (3, 12)], "b")
    return s.done()


def _jar(s, glass, lid, lid2):
    s.rect(4, 5, 11, 14, glass)
    s.rect(4, 2, 11, 4, lid)
    s.hl(4, 11, 4, lid2)
    s.px([(5, 6), (5, 7)], "w")


def ing_sprinkles():
    s = Spr()
    _jar(s, "U", "P", "R")
    dots = "r y g u p o g r y P u w r g y u".split()
    pos = [(6, 7), (8, 6), (10, 7), (9, 9), (6, 9), (8, 11), (5, 11), (7, 13),
           (9, 13), (10, 11), (6, 12), (8, 8), (10, 13), (7, 10), (5, 13), (10, 9)]
    for (x, y), c in zip(pos, dots):
        s.px([(x, y)], c)
    return s.done()


def ing_caramel():
    s = Spr()
    s.rect(4, 5, 11, 14, "o")
    s.rect(3, 2, 12, 4, "B")
    s.hl(3, 12, 2, "b")
    s.rect(4, 5, 11, 6, "y")
    s.px([(5, 7), (5, 8), (9, 7), (9, 8), (9, 9), (7, 7)], "y")
    s.rect(5, 10, 10, 12, "c")
    s.px([(6, 11), (7, 11), (8, 11), (9, 11)], "B")
    s.vl(11, 7, 14, "b")
    return s.done()


def ing_parsley():
    s = Spr()
    s.line([(8, 14), (8, 9)], "G")
    s.ell(2, 3, 8, 9, "g")
    s.ell(7, 1, 13, 7, "g")
    s.ell(5, 5, 11, 11, "g")
    s.px([(4, 4), (5, 4), (9, 2), (10, 3), (7, 7), (8, 7)], "s")
    s.px([(3, 8), (4, 8), (12, 6), (11, 7), (9, 10), (6, 10), (6, 6), (9, 5)], "G")
    return s.done()


def ing_gold_leaf():
    s = Spr()
    s.poly([(7, 2), (13, 8), (7, 14), (1, 8)], "y")
    s.poly([(7, 4), (11, 8), (7, 12), (3, 8)], "Y")
    s.px([(6, 6), (7, 6), (5, 7), (6, 7)], "w")
    s.px([(9, 10), (10, 9), (5, 10), (8, 11)], "o")
    s.px([(13, 2), (13, 1), (13, 3), (12, 2), (14, 2)], "w")
    return s.done()


def ing_truffle_oil():
    s = Spr()
    s.rect(5, 7, 10, 14, "G")
    s.rect(6, 6, 9, 6, "G")
    s.rect(7, 3, 8, 5, "G")
    s.rect(7, 1, 8, 2, "t")
    s.rect(5, 9, 10, 12, "Y")
    s.px([(7, 10), (8, 10), (7, 11), (8, 11)], "B")
    s.px([(6, 7), (6, 8)], "g")
    s.vl(10, 7, 14, "A")
    return s.done()


# ---- the dodgy shelf ------------------------------------------------------
def ing_ancient_mayo():
    s = Spr()
    _jar(s, "c", "u", "A")
    s.rect(5, 8, 10, 11, "w")
    s.px([(6, 9), (6, 10), (7, 9), (8, 10), (9, 9), (9, 10)], "u")
    s.px([(4, 5), (5, 5), (4, 6), (10, 12), (11, 12), (11, 11), (11, 13), (9, 14),
          (10, 14), (11, 14), (10, 13)], "S")
    s.px([(4, 7), (10, 13), (6, 5), (11, 10)], "s")
    return s.done()


def ing_gas_sushi():
    s = Spr()
    s.rect(2, 10, 13, 14, "w")
    s.hl(2, 13, 14, "E")
    s.px([(4, 12), (8, 11), (11, 13)], "E")
    s.rect(1, 7, 14, 10, "P")
    s.px([(1, 7), (14, 7)], ".")
    s.px([(3, 7), (4, 8), (5, 9), (7, 7), (8, 8), (9, 9), (11, 7), (12, 8), (13, 9)], "q")
    s.px([(5, 8), (6, 9), (10, 8), (2, 9)], "s")
    s.px([(11, 3), (12, 3)], "k")                        # fly
    s.px([(10, 2), (13, 2)], "U")
    s.px([(4, 4), (5, 3), (4, 2), (5, 1)], "S")          # stink
    return s.done()


def ing_floor_bacon():
    s = Spr()
    _bacon(s)
    s.ell(10, 10, 14, 14, "e")
    s.px([(11, 11), (13, 12)], "E")
    s.px([(12, 13), (11, 13)], "d")
    s.px([(3, 6), (6, 9), (9, 6), (12, 8), (2, 9)], "d")
    s.line([(4, 12), (7, 13)], "k")
    return s.done()


def ing_mystery_meat():
    s = Spr()
    s.ell(1, 4, 14, 14, "p")
    s.ell(2, 4, 10, 9, "p")
    s.px([(3, 6), (4, 5), (5, 5), (3, 7)], "q")
    s.px([(11, 12), (12, 11), (10, 13), (9, 13), (12, 10), (4, 12), (5, 13)], "K")
    q = [".ww.", "w..w", "...w", "..w.", ".w..", "....", ".w.."]
    for dy, row in enumerate(q):
        for dx, ch in enumerate(row):
            if ch == "w":
                s.px([(6 + dx, 6 + dy)], "w")
    return s.done()


def ing_sock_cheese():
    s = Spr()
    s.rect(4, 3, 8, 10, "w")
    s.rect(4, 9, 12, 13, "w")
    s.px([(12, 9)], ".")
    s.rect(10, 10, 12, 13, "r")
    s.px([(4, 13), (5, 13), (4, 12)], "r")
    s.hl(4, 8, 4, "r")
    s.hl(4, 8, 6, "u")
    s.hl(4, 8, 3, "E")
    s.rect(5, 1, 7, 2, "y")
    s.px([(6, 2), (7, 1)], "o")
    s.px([(12, 5), (13, 4), (12, 3), (13, 2)], "S")
    s.px([(1, 8), (2, 7), (1, 6)], "S")
    return s.done()


def ing_swamp_sauce():
    s = Spr()
    s.rect(5, 6, 10, 14, "S")
    s.rect(6, 5, 9, 5, "S")
    s.rect(7, 3, 8, 4, "S")
    s.rect(6, 1, 9, 2, "B")
    s.rect(5, 8, 10, 12, "w")
    s.px([(6, 9), (9, 9), (6, 11), (7, 11), (8, 11), (9, 11)], "k")
    s.px([(7, 10), (8, 10)], "E")
    s.px([(6, 6), (6, 7), (9, 13), (7, 14)], "s")
    s.vl(10, 6, 14, "G")
    s.px([(12, 4), (13, 2), (3, 3), (2, 5)], "s")
    return s.done()


def ing_oysters():
    s = Spr()
    s.ell(2, 1, 13, 10, "E")
    s.line([(5, 3), (4, 8)], "e")
    s.line([(8, 2), (8, 8)], "e")
    s.line([(11, 3), (12, 8)], "e")
    s.ell(1, 7, 14, 14, "e")
    s.ell(3, 8, 12, 13, "c")
    s.ell(5, 9, 10, 12, "s")
    s.px([(6, 10), (7, 10)], "w")
    s.px([(9, 11), (8, 12)], "S")
    s.px([(2, 11), (13, 11), (4, 13), (11, 13)], "d")
    return s.done()


def ing_old_whip():
    s = Spr()
    s.rect(4, 6, 9, 14, "r")
    s.rect(4, 8, 9, 11, "w")
    s.px([(5, 9), (6, 10), (7, 9), (8, 10)], "u")
    s.rect(5, 5, 8, 5, "E")
    s.rect(6, 3, 7, 4, "E")
    s.ell(8, 1, 13, 5, "w")
    s.px([(11, 2), (12, 3), (10, 4)], "s")
    s.px([(9, 3)], "E")
    s.px([(4, 13), (5, 14), (9, 7), (8, 13), (4, 7)], "b")
    s.vl(9, 12, 14, "R")
    return s.done()


def ing_dented_chili():
    s = Spr()
    s.rect(3, 3, 12, 14, "e")
    s.hl(3, 12, 3, "E")
    s.hl(3, 12, 14, "d")
    s.rect(3, 5, 12, 12, "r")
    s.px([(6, 10), (7, 9), (8, 8), (9, 8), (6, 9)], "y")
    s.px([(10, 7), (9, 7)], "g")
    s.erase([(12, 7), (12, 8), (12, 9), (11, 8)])
    s.px([(11, 7), (10, 8), (11, 9)], "R")
    s.px([(4, 13), (4, 14), (5, 13)], "B")
    s.vl(3, 5, 12, "o")
    return s.done()


def ing_lint_sprinkles():
    s = Spr()
    _jar(s, "U", "e", "d")
    dots = "e d E K e d E e K d e E r u d e".split()
    pos = [(6, 7), (8, 6), (10, 7), (9, 9), (6, 9), (8, 11), (5, 11), (7, 13),
           (9, 13), (10, 11), (6, 12), (8, 8), (10, 13), (7, 10), (5, 13), (10, 9)]
    for (x, y), c in zip(pos, dots):
        s.px([(x, y)], c)
    s.px([(7, 8), (8, 9), (9, 10)], "e")
    return s.done()


def ing_fridge_yogurt():
    s = Spr()
    s.poly([(3, 6), (12, 6), (11, 14), (4, 14)], "w")
    s.rect(3, 5, 12, 6, "E")
    s.rect(4, 9, 11, 11, "P")
    s.px([(5, 10), (7, 10), (9, 10)], "q")
    s.poly([(3, 5), (6, 2), (8, 3), (6, 5)], "E")
    s.px([(5, 4), (6, 3)], "w")
    s.px([(8, 4), (9, 4), (10, 4), (9, 3), (11, 5), (10, 5)], "a")
    s.px([(9, 4), (11, 4)], "s")
    s.px([(11, 13), (10, 14)], "E")
    return s.done()


def ing_buffet_leftovers():
    s = Spr()
    s.ell(3, 3, 12, 11, "t")
    s.ell(4, 4, 7, 8, "o")
    s.ell(8, 3, 12, 7, "b")
    s.px([(6, 9), (9, 9), (11, 8), (5, 9)], "g")
    s.px([(5, 5), (10, 4)], "Y")
    s.px([(7, 6), (8, 8)], "r")
    s.poly([(1, 10), (14, 10), (12, 14), (3, 14)], "E")
    s.hl(1, 14, 10, "e")
    s.px([(4, 12), (7, 13), (10, 12)], "e")
    s.px([(13, 4)], "k")
    s.px([(12, 3), (14, 3)], "U")
    return s.done()


INGREDIENTS = {
    "cheddar": ing_cheddar, "cream": ing_cream, "chili": ing_chili,
    "hot_sauce": ing_hot_sauce, "shrimp": ing_shrimp, "bacon": ing_bacon,
    "onion_rings": ing_onion_rings, "sprinkles": ing_sprinkles,
    "caramel": ing_caramel, "parsley": ing_parsley, "gold_leaf": ing_gold_leaf,
    "truffle_oil": ing_truffle_oil,
    "ancient_mayo": ing_ancient_mayo, "gas_sushi": ing_gas_sushi,
    "floor_bacon": ing_floor_bacon, "mystery_meat": ing_mystery_meat,
    "sock_cheese": ing_sock_cheese, "swamp_sauce": ing_swamp_sauce,
    "oysters": ing_oysters, "old_whip": ing_old_whip,
    "dented_chili": ing_dented_chili, "lint_sprinkles": ing_lint_sprinkles,
    "fridge_yogurt": ing_fridge_yogurt, "buffet_leftovers": ing_buffet_leftovers,
}

# Smoked salmon rounds the clean shelf out to two ingredients per tag.
def ing_salmon():
    s = Spr()
    s.poly([(1, 9), (4, 5), (11, 3), (14, 6), (13, 11), (6, 13)], "o")
    s.line([(4, 7), (7, 11)], "q")
    s.line([(7, 5), (10, 10)], "q")
    s.line([(10, 4), (13, 8)], "q")
    s.px([(2, 9), (3, 10), (5, 12)], "P")
    s.px([(12, 12), (13, 13), (11, 13)], "g")            # dill
    s.px([(12, 13)], "G")
    return s.done()


INGREDIENTS["salmon"] = ing_salmon


# --------------------------------------------------------------------------
# Dishes (32x32)
# --------------------------------------------------------------------------
def _plate(s):
    s.ell(1, 21, 30, 30, "E")
    s.ell(1, 20, 30, 28, "w")
    s.ell(5, 22, 26, 27, "E")


def dish_burger():
    s = Spr(32, 32)
    _plate(s)
    s.ell(7, 19, 24, 26, "t")
    s.rect(7, 19, 24, 22, "t")
    s.hl(8, 23, 24, "b")
    s.rect(6, 16, 25, 19, "B")
    s.hl(7, 24, 16, "b")
    s.px([(9, 18), (14, 17), (19, 18), (22, 17)], "k")
    s.rect(6, 14, 25, 15, "y")
    s.px([(8, 16), (8, 17), (15, 16), (21, 16), (21, 17), (22, 16), (9, 16)], "y")
    s.rect(5, 12, 26, 13, "g")
    for x in range(5, 27, 3):
        s.px([(x, 14), (x + 1, 14)], "g")
        s.px([(x + 2, 12)], "G")
    s.rect(7, 10, 24, 11, "r")
    s.px([(9, 10), (14, 10), (19, 10)], "o")
    s.chord(6, 1, 25, 19, 180, 360, "o")
    s.arc(7, 2, 24, 18, 200, 290, "y", 1)
    s.px([(11, 5), (15, 3), (19, 5), (13, 7), (17, 7), (21, 8), (9, 8)], "w")
    s.hl(7, 24, 9, "b")
    return s.done()


def dish_pasta():
    s = Spr(32, 32)
    _plate(s)
    s.ell(5, 11, 26, 26, "Y")
    for box, a0, a1 in (((6, 12, 18, 22), 160, 330), ((12, 13, 25, 24), 200, 20),
                        ((7, 16, 22, 26), 10, 170), ((9, 12, 23, 20), 30, 150),
                        ((14, 17, 25, 25), 60, 200), ((6, 17, 14, 25), 300, 120)):
        s.arc(*box, a0, a1, "y", 1)
    s.px([(8, 20), (12, 23), (20, 22), (23, 18), (10, 15)], "o")
    s.ell(10, 9, 22, 17, "r")
    s.px([(12, 11), (13, 10), (18, 15), (20, 13)], "o")
    s.px([(11, 16), (21, 16), (16, 17), (9, 14)], "r")
    s.ell(11, 7, 16, 12, "B")
    s.ell(16, 9, 21, 14, "B")
    s.px([(12, 8), (13, 8), (17, 10), (18, 10)], "b")
    s.px([(16, 6), (17, 5), (18, 5), (17, 6), (18, 6), (19, 6)], "g")
    s.px([(18, 6)], "G")
    return s.done()


def dish_taco():
    s = Spr(32, 32)
    _plate(s)
    s.chord(2, 3, 29, 45, 180, 360, "g")                 # lettuce ruffle
    for x, y in ((4, 17), (6, 12), (10, 7), (15, 4), (21, 6), (25, 11), (27, 16)):
        s.px([(x, y), (x + 1, y)], "s")
    for x, y in ((7, 9), (12, 5), (18, 4), (23, 8), (26, 13), (4, 14)):
        s.px([(x, y)], "G")
    s.rect(8, 9, 10, 11, "r")                            # tomato
    s.rect(17, 5, 19, 7, "r")
    s.rect(24, 12, 26, 14, "r")
    s.rect(12, 6, 14, 7, "y")                            # cheese
    s.rect(21, 8, 23, 9, "y")
    s.rect(5, 14, 6, 16, "y")
    s.chord(4, 8, 27, 42, 180, 360, "y")                 # shell
    s.arc(5, 9, 26, 41, 200, 340, "Y", 1)
    s.px([(9, 16), (13, 13), (18, 15), (22, 18), (14, 20), (24, 22), (8, 22),
          (17, 22), (11, 19), (20, 12)], "o")
    s.hl(4, 27, 25, "o")
    s.hl(5, 26, 24, "t")
    return s.done()


def dish_chowder():
    s = Spr(32, 32)
    s.ell(3, 23, 28, 30, "E")
    s.ell(3, 22, 28, 28, "w")
    s.chord(4, 5, 27, 28, 0, 180, "a")
    s.rect(4, 16, 27, 17, "a")
    s.arc(5, 8, 26, 27, 30, 150, "A", 1)
    s.hl(8, 23, 22, "U")
    s.ell(4, 12, 27, 20, "A")
    s.ell(5, 13, 26, 19, "c")
    s.arc(8, 14, 20, 18, 180, 20, "w", 1)
    s.px([(10, 16), (11, 16), (20, 15), (21, 15), (21, 16)], "P")
    s.px([(14, 15), (17, 17), (23, 16), (8, 16)], "g")
    s.px([(15, 17), (12, 14)], "y")
    for x in (10, 16, 22):
        s.px([(x, 9), (x + 1, 8), (x, 7), (x - 1, 6), (x, 5), (x + 1, 4), (x, 3)], "w")
    return s.done()


def dish_sundae():
    s = Spr(32, 32)
    s.poly([(8, 15), (23, 15), (19, 26), (12, 26)], "U")
    s.poly([(10, 17), (21, 17), (19, 22), (12, 22)], "q")
    s.poly([(12, 22), (19, 22), (18, 25), (13, 25)], "B")
    s.vl(10, 16, 19, "w")
    s.rect(15, 26, 16, 28, "U")
    s.rect(11, 29, 20, 30, "U")
    s.hl(12, 19, 29, "w")
    s.line([(22, 3), (25, 13)], "t", 3)
    s.px([(22, 4), (23, 7), (24, 10)], "b")
    s.ell(7, 8, 16, 16, "P")
    s.ell(15, 8, 24, 16, "c")
    s.px([(9, 10), (10, 9), (17, 10), (18, 9)], "w")
    s.px([(13, 14), (14, 13), (21, 14)], "R")
    s.ell(11, 3, 20, 10, "w")
    s.px([(13, 9), (17, 10), (12, 7), (19, 7)], "E")
    s.px([(12, 6), (13, 7), (14, 9), (18, 8), (19, 9), (16, 10), (11, 9), (20, 10)], "B")
    s.ell(14, 1, 17, 4, "r")
    s.px([(15, 2)], "q")
    s.px([(17, 1), (18, 1)], "G")
    for x, y, c in ((9, 13, "y"), (12, 11, "u"), (18, 12, "g"), (21, 11, "r"), (16, 14, "y")):
        s.px([(x, y)], c)
    return s.done()


DISHES = {
    "burger": dish_burger, "pasta": dish_pasta, "taco": dish_taco,
    "chowder": dish_chowder, "sundae": dish_sundae,
}


# --------------------------------------------------------------------------
# Portraits (32x32, the chef is 32x40 so the hat fits)
# --------------------------------------------------------------------------
L_EYE, R_EYE = 12, 18          # left pixel column of each 2px-wide eye


def _hair_back(s, style, hc, hc2):
    if style == "long":
        s.rect(7, 6, 24, 26, hc)
        s.rect(6, 9, 25, 24, hc)
    elif style == "bob":
        s.rect(7, 5, 24, 19, hc)
        s.rect(6, 8, 25, 17, hc)
    elif style == "pony":
        s.ell(22, 3, 28, 9, hc)
        s.rect(25, 8, 27, 17, hc)
        s.px([(26, 18), (26, 19)], hc)
        s.px([(24, 6), (25, 6)], hc2)
    elif style in ("curly", "perm"):
        s.ell(5, 3, 26, 18, hc)


def _hair_front(s, style, hc, hc2, hat, hat2):
    if style in ("short", "spiky", "bun", "pony"):
        s.rect(9, 4, 22, 7, hc)
        s.rect(10, 3, 21, 3, hc)
        s.rect(9, 8, 9, 10, hc)
        s.rect(22, 8, 22, 10, hc)
        s.px([(10, 8), (11, 8), (14, 8), (15, 8), (20, 8), (21, 8)], hc)
        s.hl(12, 17, 4, hc2)
        if style == "spiky":
            s.px([(10, 2), (12, 1), (12, 2), (13, 2), (15, 2), (16, 1), (16, 2),
                  (18, 2), (19, 1), (19, 2), (21, 2), (9, 3), (22, 3)], hc)
        if style == "bun":
            s.ell(12, 0, 19, 4, hc)
            s.px([(14, 1), (15, 1)], hc2)
    elif style == "slick":
        s.rect(9, 4, 22, 6, hc)
        s.rect(10, 3, 21, 3, hc)
        s.rect(9, 7, 9, 9, hc)
        s.rect(22, 7, 22, 9, hc)
        s.px([(10, 7), (21, 7), (20, 7), (19, 7)], hc)
        s.hl(11, 18, 4, hc2)
        s.hl(13, 20, 5, hc2)
    elif style in ("long", "bob"):
        s.rect(9, 3, 22, 7, hc)
        s.rect(10, 2, 21, 2, hc)
        s.rect(9, 8, 10, 10, hc)
        s.rect(21, 8, 22, 10, hc)
        s.px([(11, 8), (12, 8), (20, 8), (19, 8)], hc)
        s.line([(15, 3), (13, 7)], hc2)
        if style == "bob":
            s.hl(10, 21, 8, hc)
            s.px([(11, 9), (14, 9), (17, 9), (20, 9)], hc)
    elif style == "bald":
        s.rect(8, 9, 9, 12, hc)
        s.rect(22, 9, 23, 12, hc)
        s.px([(13, 6), (14, 6), (13, 7)], "w")
    elif style in ("curly", "perm"):
        for cx in (8, 11, 14, 17, 20, 23):
            s.ell(cx - 3, 1, cx + 2, 7, hc)
        s.ell(5, 6, 10, 12, hc)
        s.ell(21, 6, 26, 12, hc)
        s.px([(8, 3), (12, 2), (16, 2), (20, 3), (23, 5), (7, 8), (24, 8),
              (10, 5), (14, 5), (18, 5), (22, 7)], hc2)
    elif style == "cap":
        s.rect(9, 3, 22, 7, hat)
        s.rect(10, 2, 21, 2, hat)
        s.rect(5, 8, 18, 9, hat2)
        s.hl(5, 18, 8, hat)
        s.px([(15, 4), (16, 4), (15, 5), (16, 5)], "w")
        s.rect(21, 8, 22, 10, hc)
        s.rect(19, 8, 20, 8, hc)
    elif style == "fedora":
        s.rect(10, 0, 21, 6, hat)
        s.px([(10, 0), (21, 0)], ".")
        s.hl(12, 19, 1, hat2)
        s.rect(10, 5, 21, 6, "k")
        s.rect(5, 7, 26, 8, hat)
        s.hl(5, 26, 8, hat2)
        s.rect(9, 9, 9, 11, hc)
        s.rect(22, 9, 22, 11, hc)
    elif style == "toque":
        s.ell(6, -8, 14, 0, "w")
        s.ell(11, -9, 20, 0, "w")
        s.ell(17, -8, 25, 0, "w")
        s.rect(9, -3, 22, 6, "w")
        s.rect(9, 4, 22, 6, "w")
        s.hl(9, 22, 3, "E")
        s.px([(12, -1), (12, 0), (12, 1), (16, -2), (16, -1), (16, 0), (20, -1), (20, 0), (20, 1)], "E")
        s.px([(9, -5), (13, -7), (19, -6)], "E")
        s.rect(9, 7, 9, 9, hc)
        s.rect(22, 7, 22, 9, hc)


def _body(s, spec, sk, sh):
    shirt, shirt2 = spec["shirt"]
    collar = spec.get("collar", "tee")
    s.poly([(3, 31), (5, 26), (10, 23), (21, 23), (26, 26), (28, 31)], shirt)
    s.px([(4, 30), (4, 31), (5, 31), (27, 30), (27, 31), (26, 31)], shirt2)
    s.line([(8, 27), (8, 31)], shirt2)
    s.line([(23, 27), (23, 31)], shirt2)
    s.rect(13, 19, 18, 23, sh)
    if collar == "tee":
        s.hl(12, 19, 23, sh)
        s.hl(13, 18, 24, sk)
    elif collar == "vneck":
        s.poly([(12, 23), (19, 23), (16, 28), (15, 28)], sk)
        s.line([(12, 23), (15, 28)], shirt2)
        s.line([(19, 23), (16, 28)], shirt2)
    elif collar == "polo":
        s.poly([(11, 23), (15, 23), (13, 27)], "w")
        s.poly([(16, 23), (20, 23), (18, 27)], "w")
        s.rect(15, 24, 16, 26, sk)
        s.px([(15, 28), (15, 30)], shirt2)
    elif collar == "suit":
        s.poly([(13, 23), (18, 23), (16, 31), (15, 31)], "w")
        s.line([(12, 23), (15, 31)], shirt2)
        s.line([(19, 23), (16, 31)], shirt2)
    elif collar == "hoodie":
        s.arc(10, 21, 21, 29, 0, 180, shirt2, 2)
        s.vl(14, 27, 30, "w")
        s.vl(17, 27, 30, "w")
    elif collar == "trench":
        s.poly([(9, 22), (14, 24), (12, 29), (8, 26)], shirt2)
        s.poly([(22, 22), (17, 24), (19, 29), (23, 26)], shirt2)
        s.rect(14, 24, 17, 31, "K")
        s.px([(11, 30), (20, 30)], "B")
    elif collar == "cardigan":
        s.poly([(13, 23), (18, 23), (17, 31), (14, 31)], "w")
        s.line([(13, 23), (14, 31)], shirt2)
        s.line([(18, 23), (17, 31)], shirt2)
        s.px([(15, 26), (15, 29)], shirt2)
    elif collar == "chef":
        s.hl(12, 19, 23, "E")
        s.line([(15, 24), (15, 31)], "E")
        s.px([(12, 26), (12, 29), (18, 26), (18, 29)], "d")
        s.poly([(12, 23), (19, 23), (16, 25), (15, 25)], "r")


def _face(s, spec, expr, sk, sh):
    kind = spec.get("kind", "rude")
    acc = spec.get("acc", [])
    hc = spec["hair_col"][0]
    brow = "k" if hc in ("k", "K", "w", "E", "y", "Y") else hc
    lx, rx = L_EYE, R_EYE

    def pupils(y=12, tall=2, glint=True):
        for x in (lx, rx):
            s.rect(x, y, x, y + tall - 1, "w")
            s.rect(x + 1, y, x + 1, y + tall - 1, "k")

    s.px([(15, 15), (16, 15), (16, 14)], sh)                     # nose
    if "tired" in acc and expr in ("idle", "angry"):
        s.px([(lx, 14), (lx + 1, 14), (rx, 14), (rx + 1, 14)], sh)

    if expr == "idle":
        pupils()
        if kind == "nice":
            s.px([(11, 10), (12, 9), (13, 9), (14, 10)], brow)
            s.px([(17, 10), (18, 9), (19, 9), (20, 10)], brow)
            s.px([(12, 17), (13, 18), (14, 18), (15, 18), (16, 18), (17, 18), (18, 18), (19, 17)], "k")
            s.px([(10, 16), (21, 16)], "P")
        elif spec.get("brow") == "smug":
            s.px([(11, 9), (12, 9), (13, 9), (14, 9)], brow)
            s.px([(17, 11), (18, 10), (19, 10), (20, 10)], brow)
            s.hl(lx, lx + 1, 12, sh)                             # half-lidded
            s.hl(rx, rx + 1, 12, sh)
            s.px([(13, 18), (14, 18), (15, 18), (16, 18), (17, 18), (18, 17), (19, 16)], "k")
        else:
            s.px([(11, 9), (12, 10), (13, 10), (14, 11)], brow)
            s.px([(20, 9), (19, 10), (18, 10), (17, 11)], brow)
            s.px([(13, 19), (14, 18), (15, 18), (16, 18), (17, 18), (18, 19)], "k")
    elif expr == "yum":
        s.px([(11, 13), (12, 12), (13, 12), (14, 13)], "k")
        s.px([(17, 13), (18, 12), (19, 12), (20, 13)], "k")
        s.rect(13, 17, 18, 19, "R")
        s.px([(13, 17), (18, 17)], sk)
        s.rect(14, 19, 17, 20, "P")
        s.px([(10, 16), (11, 16), (20, 16), (21, 16)], "P")
    elif expr == "sick":
        s.px([(11, 11), (12, 12), (13, 12), (11, 13)], "k")
        s.px([(20, 11), (19, 12), (18, 12), (20, 13)], "k")
        s.px([(11, 9), (12, 9), (13, 10), (20, 9), (19, 9), (18, 10)], "G")
        s.px([(12, 18), (13, 17), (14, 18), (15, 17), (16, 18), (17, 17), (18, 18), (19, 17)], "k")
        s.px([(10, 16), (10, 17), (21, 16), (21, 17)], "G")
        s.px([(24, 6), (24, 7), (25, 7), (24, 8), (7, 10), (7, 11), (6, 11)], "U")
        s.px([(16, 19), (16, 20)], "S")
    elif expr == "angry":
        s.px([(11, 9), (12, 10), (13, 11), (14, 11)], "k")
        s.px([(20, 9), (19, 10), (18, 11), (17, 11)], "k")
        pupils(13, 1, False)
        s.px([(13, 19), (14, 18), (15, 18), (16, 18), (17, 18), (18, 19)], "k")
        s.px([(10, 15), (21, 15), (10, 16), (21, 16)], "r")
        s.px([(24, 3), (26, 3), (25, 4), (24, 5), (26, 5)], "r")
    elif expr == "evil":
        s.px([(11, 9), (12, 10), (13, 11), (14, 11)], "k")
        s.px([(20, 9), (19, 10), (18, 11), (17, 11)], "k")
        pupils(13, 1, False)
        s.rect(12, 18, 19, 19, "w")
        s.px([(11, 17), (20, 17), (12, 20), (13, 20), (14, 20), (15, 20), (16, 20),
              (17, 20), (18, 20), (19, 20), (11, 18), (20, 18), (11, 19), (20, 19)], "k")
        s.px([(14, 18), (14, 19), (17, 18), (17, 19)], "E")

    # --- accessories ---------------------------------------------------
    if "glasses" in acc:
        for x in (10, 17):
            s.hl(x, x + 4, 11, "k")
            s.hl(x, x + 4, 14, "k")
            s.vl(x, 11, 14, "k")
            s.vl(x + 4, 11, 14, "k")
        s.px([(15, 12), (16, 12), (9, 12), (22, 12)], "k")
    if "shades" in acc:
        s.rect(10, 11, 14, 13, "k")
        s.rect(17, 11, 21, 13, "k")
        s.hl(9, 22, 11, "k")
        s.px([(11, 12), (18, 12)], "u")
        s.px([(11, 14), (12, 14), (13, 14), (18, 14), (19, 14), (20, 14)], "k")
    if "monocle" in acc:
        s.ell(16, 10, 21, 15, None, "y", 1)
        s.line([(21, 15), (22, 22)], "y")
    if "mustache" in acc:
        m = spec.get("stache_col", "B")
        s.hl(12, 19, 16, m)
        s.hl(13, 18, 15, m)
        s.px([(11, 17), (20, 17), (12, 17), (19, 17)], m)
    if "curly_stache" in acc:
        s.hl(12, 19, 16, "k")
        s.px([(11, 16), (10, 15), (10, 14), (20, 16), (21, 15), (21, 14)], "k")
    if "fake_stache" in acc:
        s.rect(11, 16, 20, 17, "k")
        s.px([(10, 17), (21, 17), (10, 18), (21, 18)], "k")
        s.px([(15, 15), (16, 15)], "r")                          # the elastic gives it away
    if "beard" in acc:
        b = spec["hair_col"][0]
        s.rect(10, 19, 21, 21, b)
        s.rect(9, 15, 10, 19, b)
        s.rect(21, 15, 22, 19, b)
        s.px([(11, 18), (12, 19), (20, 18), (19, 19), (11, 17), (20, 17)], b)
        s.hl(12, 19, 20, b)
    if "stubble" in acc:
        s.px([(11, 19), (13, 20), (15, 20), (17, 20), (19, 20), (20, 19), (12, 20), (10, 18), (21, 18)], sh)
    if "earrings" in acc:
        s.px([(8, 16), (8, 17), (23, 16), (23, 17)], "y")
    if "pearls" in acc:
        s.px([(12, 24), (14, 25), (16, 25), (18, 25), (20, 24)], "w")
    if "earbud" in acc:
        s.px([(8, 13), (8, 14), (8, 15), (8, 16)], "w")
    if "whistle" in acc:
        s.line([(12, 23), (15, 28)], "k")
        s.line([(19, 23), (16, 28)], "k")
        s.rect(15, 28, 17, 29, "y")
    if "bowtie" in acc:
        s.px([(13, 23), (13, 24), (13, 25), (14, 24), (18, 23), (18, 24), (18, 25), (17, 24)], "r")
        s.px([(15, 24), (16, 24)], "R")
    if "chain" in acc:
        s.px([(12, 24), (13, 25), (14, 26), (17, 26), (18, 25), (19, 24)], "y")
        s.rect(15, 26, 16, 27, "y")
    if "stethoscope" in acc:
        s.line([(12, 23), (13, 28)], "d")
        s.line([(19, 23), (18, 28)], "d")
        s.px([(18, 29), (19, 29), (18, 30)], "E")
    if "phone" in acc:
        s.rect(24, 17, 28, 25, "k")
        s.rect(25, 18, 27, 23, "U")
        s.px([(25, 19), (26, 21)], "w")
        s.rect(23, 24, 27, 27, sk)
        s.px([(23, 23), (24, 26), (26, 26)], sh)
    if "clipboard" in acc:
        s.rect(2, 20, 9, 29, "b")
        s.rect(3, 22, 8, 28, "w")
        s.rect(4, 19, 7, 20, "e")
        s.px([(4, 23), (5, 23), (6, 23), (4, 25), (5, 25), (6, 25), (7, 25), (4, 27), (5, 27)], "d")


def portrait(spec, expr):
    oy = 9 if spec.get("hair") == "toque" else 0
    s = Spr(32, 32 + oy, 0, oy)
    sk, sh = spec["skin"]
    if expr == "sick":
        sk, sh = "s", "g"
    hc, hc2 = spec["hair_col"]
    hat, hat2 = spec.get("hat_col", ("r", "R"))
    _hair_back(s, spec["hair"], hc, hc2)
    _body(s, spec, sk, sh)
    s.rect(9, 7, 22, 18, sk)                                     # head
    s.rect(10, 6, 21, 20, sk)
    s.rect(11, 5, 20, 21, sk)
    s.rect(8, 12, 8, 15, sk)                                     # ears
    s.rect(23, 12, 23, 15, sk)
    s.px([(8, 15), (23, 15)], sh)
    s.hl(11, 20, 21, sh)
    s.px([(10, 20), (21, 20)], sh)
    _hair_front(s, spec["hair"], hc, hc2, hat, hat2)
    _face(s, spec, expr, sk, sh)
    return s.done()


BROWN, BLACK, BLONDE, GREY, WHITE = ("B", "b"), ("k", "K"), ("y", "Y"), ("e", "E"), ("E", "w")

CUSTOMERS = {
    "chad": dict(skin="12", hair="spiky", hair_col=BLONDE, shirt="aA", collar="hoodie",
                 acc=["shades", "chain"], brow="smug"),
    "whitlock": dict(skin="12", hair="bob", hair_col=("Y", "y"), shirt="Pr", collar="cardigan",
                     acc=["pearls", "earrings"]),
    "pemberton": dict(skin="12", hair="bald", hair_col=GREY, shirt="Kk", collar="suit",
                      acc=["monocle", "mustache", "bowtie"], stache_col="e", brow="smug"),
    "dex": dict(skin="34", hair="cap", hair_col=BLACK, hat_col=("r", "R"), shirt="ob", collar="tee",
                acc=["earbud", "phone"]),
    "tiffany": dict(skin="34", hair="long", hair_col=("P", "q"), shirt="pK", collar="vneck",
                    acc=["earrings", "phone"], brow="smug"),
    "rick": dict(skin="12", hair="cap", hair_col=BROWN, hat_col=("u", "A"), shirt="rR", collar="polo",
                 acc=["whistle", "mustache"], stache_col="B"),
    "bart": dict(skin="56", hair="slick", hair_col=BLACK, shirt="gG", collar="polo",
                 acc=[], brow="smug"),
    "gwen": dict(skin="56", hair="bun", hair_col=BROWN, shirt="aA", collar="vneck",
                 acc=["glasses", "earrings"]),
    "trent": dict(skin="12", hair="short", hair_col=BROWN, shirt="ed", collar="polo",
                  acc=["beard", "glasses"], brow="smug"),
    "vandersloot": dict(skin="78", hair="bun", hair_col=WHITE, shirt="Rk", collar="suit",
                        acc=["glasses", "pearls"]),
    "prescott": dict(skin="12", hair="slick", hair_col=("Y", "w"), shirt="Uu", collar="polo",
                     acc=[], brow="smug"),
    "gary": dict(skin="34", hair="bald", hair_col=BROWN, shirt="Yt", collar="tee",
                 acc=["mustache", "chain", "stubble"], stache_col="B"),
    "opal": dict(skin="12", hair="perm", hair_col=WHITE, shirt="Pr", collar="cardigan",
                 acc=["glasses", "pearls"], kind="nice"),
    "miguel": dict(skin="56", hair="cap", hair_col=BLACK, hat_col=("g", "G"), shirt="gG", collar="polo",
                   acc=[], kind="nice"),
    "sam": dict(skin="34", hair="short", hair_col=BLACK, shirt="Uu", collar="tee",
                acc=["tired", "stubble"], kind="nice"),
    "priya": dict(skin="56", hair="pony", hair_col=BLACK, shirt="aA", collar="vneck",
                  acc=["stethoscope", "earrings"], kind="nice"),
    "walt": dict(skin="78", hair="short", hair_col=GREY, shirt="uA", collar="polo",
                 acc=["mustache"], stache_col="E", kind="nice"),
    "norm": dict(skin="12", hair="fedora", hair_col=BROWN, hat_col=("b", "B"), shirt="tb", collar="trench",
                 acc=["fake_stache", "clipboard"]),
    "dot": dict(skin="34", hair="fedora", hair_col=("o", "r"), hat_col=("e", "d"), shirt="tb", collar="trench",
                acc=["shades", "clipboard"]),
}
CHEF = dict(skin="34", hair="toque", hair_col=BLACK, shirt="wE", collar="chef",
            acc=["curly_stache"], kind="rude")


# --------------------------------------------------------------------------
# Icons (12x12, hand-placed)
# --------------------------------------------------------------------------
ICONS = {
    "stat_taste": [
        "............",
        "...kkkkkk...",
        "..kyyyyyyk..",
        ".kyYyyyyyyk.",
        ".kykyyyykyk.",
        ".kykyyyykyk.",
        ".kyyyyyyyyk.",
        ".kykkkkkkyk.",
        ".kyyRPPRyyk.",
        "..kyyPPyyk..",
        "...kkkkkk...",
        "............",
    ],
    "stat_looks": [
        ".....kk.....",
        "....kyyk....",
        "....kyyk....",
        "...kyYYyk...",
        ".kkyYwwYykk.",
        "kyyYwwwwYyyk",
        "kyyYwwwwYyyk",
        ".kkyYwwYykk.",
        "...kyYYyk...",
        "....kyyk....",
        "....kyyk....",
        ".....kk.....",
    ],
    "stat_queasy": [
        "............",
        "...kkkkkk...",
        "..kssssssk.U",
        ".ksssssssskU",
        ".kskkssskksk",
        ".kssksskssk.",
        ".kssssssssk.",
        ".ksksksksgk.",
        ".kskskskssk.",
        "..kggggggk..",
        "...kkkkkk...",
        "............",
    ],
    "stat_sus": [
        "...kkkk.....",
        "..kUUUUk....",
        ".kUwwUUUk...",
        ".kUwUUUUk...",
        ".kUUUUUUk...",
        ".kUUUUUUk...",
        "..kUUUUkk...",
        "...kkkkbbk..",
        ".......kbbk.",
        "........kbbk",
        ".........kk.",
        "............",
    ],
    "tag_dairy": [
        "............",
        "....kkkk....",
        "....kuuk....",
        "....kwwk....",
        "...kwwwwk...",
        "..kwwwwwwk..",
        "..kwuuuuEk..",
        "..kwuwwuEk..",
        "..kwuuuuEk..",
        "..kwwwwwEk..",
        "..kkkkkkkk..",
        "............",
    ],
    "tag_spicy": [
        ".....k......",
        "....krk.....",
        "....krrk....",
        "...krrrk.k..",
        "..krrorrkrk.",
        "..kroooorrk.",
        ".kroyyoorrk.",
        ".kroyyyoork.",
        ".kroyYyoork.",
        "..kroyyork..",
        "...kkkkkk...",
        "............",
    ],
    "tag_seafood": [
        "............",
        "............",
        "...kkkk...k.",
        "..kuuuuk.kuk",
        ".kuwkuuukuuk",
        ".kuuuuuuuuuk",
        ".kuuuUUUkuuk",
        "..kUUUUk.kuk",
        "...kkkk...k.",
        "............",
        "............",
        "............",
    ],
    "tag_greasy": [
        ".....kk.....",
        "....kyyk....",
        "....kyyk....",
        "...kyYyyk...",
        "..kyYyyyyk..",
        "..kyYyyyyk..",
        ".kyYyyyyyok.",
        ".kyyyyyyook.",
        ".kyyyyyoook.",
        "..kyyoooak..",
        "...kkkkkk...",
        "............",
    ],
    "tag_sugary": [
        "............",
        "............",
        ".k..kkkk..k.",
        "kPk.kqPPk.kP",
        "kPPkPqqPPkPP",
        "kPPkPPqqPkPP",
        "kPPkPPPqPkPP",
        "kPk.kPPPk.kP",
        ".k..kkkk..k.",
        "............",
        "............",
        "............",
    ],
    "star_full": [
        ".....kk.....",
        "....kyyk....",
        "....kYyk....",
        "kkkkyYyykkkk",
        "kyyYYyyyyyyk",
        ".kyYyyyyyok.",
        "..kyyyyyok..",
        "..kyyyyyok..",
        ".kyyyooyyok.",
        ".kyyokkoyok.",
        "kyookk.kkook",
        "kkkk.....kkk",
    ],
    "star_empty": [
        ".....kk.....",
        "....kKKk....",
        "....kKKk....",
        "kkkkKKKKkkkk",
        "kKKKKKKKKKKk",
        ".kKKKKKKKKk.",
        "..kKKKKKKk..",
        "..kKKKKKKk..",
        ".kKKKKKKKKk.",
        ".kKKKkkKKKk.",
        "kKKkk..kkKKk",
        "kkkk....kkkk",
    ],
    "check": [
        "............",
        "..........kk",
        ".........kgk",
        "........kgGk",
        ".kk....kgGk.",
        "kgsk..kgGk..",
        "kggskkgGk...",
        ".kggsgGk....",
        "..kgggk.....",
        "...kGk......",
        "....k.......",
        "............",
    ],
    "cross": [
        "............",
        ".kk......kk.",
        "kqrk....krRk",
        "krrrk..krRk.",
        ".krrrkkrRk..",
        "..krrrrRk...",
        "...krrRk....",
        "..krrrrRk...",
        ".krrRkkrRk..",
        "krrRk..krRk.",
        "krRk....kRRk",
        ".kk......kk.",
    ],
    "arrow": [
        "............",
        ".....kk.....",
        ".....kwk....",
        ".kkkkkwwk...",
        ".kwwwwwwwk..",
        ".kwwwwwwwwk.",
        ".kwwwwwwwwk.",
        ".kwwwwwwwk..",
        ".kkkkkwwk...",
        ".....kwk....",
        ".....kk.....",
        "............",
    ],
    "chef_hat": [
        "............",
        "...kk.kk.kk.",
        "..kwwkwwkwwk",
        ".kwwwwwwwwwk",
        ".kwwwwwwwwwk",
        ".kwwwwwwwwEk",
        "..kwwwwwwEk.",
        "..kwEwEwEEk.",
        "..kwEwEwEEk.",
        "..kEEEEEEEk.",
        "..kkkkkkkkk.",
        "............",
    ],
    "badge": [
        "............",
        ".kkkkkkkkkk.",
        ".kyyyyyyyyk.",
        ".kyYYyyyyok.",
        ".kyYkkkkyok.",
        ".kyykyykyok.",
        ".kyykkkkyok.",
        "..kyyyyyok..",
        "..kyyyyook..",
        "...kyyook...",
        "....kook....",
        ".....kk.....",
    ],
    "stink": [
        "............",
        "..S.....S...",
        ".S.....S....",
        ".S..S..S....",
        "..S.S...S...",
        "...S.S...S..",
        "...S.S...S..",
        "..S...S.S...",
        "..S...S.S...",
        "...S.S...S..",
        "....S.......",
        "............",
    ],
}


# --------------------------------------------------------------------------
# UI frames (drawn at 12px, saved x4 as 9-patches)
# --------------------------------------------------------------------------
def frame(fill, hi, lo, outline="k", shadow=True, w=12, radius=1):
    """A rounded frame: 1px outline, top/left highlight, bottom/right shade."""
    h = 12
    rows = [["." for _ in range(w)] for _ in range(h + (2 if shadow else 0))]
    for y in range(h):
        for x in range(w):
            edge = x in (0, w - 1) or y in (0, h - 1)
            corner = (x in (0, w - 1)) and (y in (0, h - 1))
            if radius and corner:
                continue
            if edge:
                rows[y][x] = outline
            elif y == 1 or x == 1:
                rows[y][x] = hi
            elif y == h - 2 or x == w - 2:
                rows[y][x] = lo
            else:
                rows[y][x] = fill
    if radius:
        for x, y in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
            rows[y][x] = outline
    if shadow:
        for x in range(1, w - 1):
            rows[h][x] = "x"
            rows[h + 1][x] = "x"
        rows[h + 1][1] = "."
        rows[h + 1][w - 2] = "."
    return ascii_img(["".join(r) for r in rows])


def button(face, hi, lo, depth, pressed=False):
    """Chunky button: 12x14 with a two-pixel 'lip' that vanishes when pressed."""
    w, h = 12, 14
    rows = [["." for _ in range(w)] for _ in range(h)]
    top = 2 if pressed else 0
    body_h = 11
    for y in range(top, top + body_h):
        for x in range(w):
            ly = y - top
            edge = x in (0, w - 1) or ly in (0, body_h - 1)
            corner = (x in (0, w - 1)) and (ly in (0, body_h - 1))
            if corner:
                continue
            if edge:
                rows[y][x] = "k"
            elif ly == 1:
                rows[y][x] = lo if pressed else hi
            elif ly == body_h - 2:
                rows[y][x] = face if pressed else lo
            else:
                rows[y][x] = face
    if not pressed:
        for y in (11, 12):
            for x in range(w):
                rows[y][x] = "k" if x in (0, w - 1) else depth
        for x in range(1, w - 1):
            rows[13][x] = "k"
        rows[10] = ["k"] + rows[10][1:-1] + ["k"]
    return ascii_img(["".join(r) for r in rows])


def bubble_tail():
    return ascii_img([
        "......kk",
        "....kkwk",
        "..kkwwwk",
        "kkwwwwwk",
        "..kkwwwk",
        "....kkwk",
        "......kk",
    ])


def wallpaper():
    """Teal diner wallpaper: a quiet diamond lattice."""
    n = 16
    im = Image.new("RGBA", (n, n), col("A"))
    for y in range(n):
        for x in range(n):
            if (x + y) % 8 == 0 or (x - y) % 8 == 0:
                im.putpixel((x, y), col("n"))
    for x, y in ((4, 0), (12, 0), (0, 4), (8, 4), (4, 8), (12, 8), (0, 12), (8, 12)):
        im.putpixel((x, y), col("a"))
    return im


def floor_tile():
    """Checkerboard diner floor."""
    n = 16
    im = Image.new("RGBA", (n, n), col("w"))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 7, 7], fill=col("K"))
    d.rectangle([8, 8, 15, 15], fill=col("K"))
    for x, y in ((1, 1), (9, 9)):
        im.putpixel((x, y), col("p"))
    for x, y in ((14, 6), (6, 14)):
        im.putpixel((x, y), col("c"))
    return im


# --------------------------------------------------------------------------
# Output
# --------------------------------------------------------------------------
def sheet(images, path, scale_by=6, cols=8, bg="#3a3a48"):
    if not images:
        return
    cw = max(i.width for _, i in images) * scale_by + 12
    ch = max(i.height for _, i in images) * scale_by + 12
    rows = (len(images) + cols - 1) // cols
    out = Image.new("RGBA", (cw * cols, ch * rows), col(bg))
    for n, (_, im) in enumerate(images):
        big = scale(im, scale_by)
        out.alpha_composite(big, ((n % cols) * cw + 6, (n // cols) * ch + 6))
    out.save(path)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    root = sys.argv[1]
    sheets = sys.argv[2] if len(sys.argv) > 2 else None
    a = lambda *p: os.path.join(root, "assets", *p)
    for sub in ("ingredients", "dishes", "customers", "ui"):
        os.makedirs(a(sub), exist_ok=True)

    made = {"ingredients": [], "dishes": [], "customers": [], "icons": [], "ui": []}

    for name, fn in INGREDIENTS.items():
        im = fn()
        im.save(a("ingredients", name + ".png"))
        made["ingredients"].append((name, im))

    for name, fn in DISHES.items():
        im = fn()
        im.save(a("dishes", name + ".png"))
        made["dishes"].append((name, im))

    for name, spec in CUSTOMERS.items():
        for expr in ("idle", "yum", "sick", "angry"):
            im = portrait(spec, expr)
            im.save(a("customers", f"{name}_{expr}.png"))
            made["customers"].append((f"{name}_{expr}", im))
    for expr in ("idle", "evil", "yum"):
        im = portrait(CHEF, expr)
        im.save(a("ui", f"chef_{expr}.png"))
        made["customers"].append((f"chef_{expr}", im))

    for name, rows in ICONS.items():
        im = ascii_img(rows, name)
        im.save(a("ui", name + ".png"))
        made["icons"].append((name, im))

    frames = {
        "panel_paper": frame("c", "w", "t"),
        "panel_white": frame("w", "w", "E"),
        "panel_dark": frame("K", "p", "k"),
        "panel_hud": frame("k", "K", "k", shadow=False, radius=0),
        "card_normal": frame("w", "w", "E", shadow=False),
        "card_hover": frame("Y", "w", "y", shadow=False),
        "card_dodgy": frame("m", "w", "s", shadow=False),
        "card_dodgy_hover": frame("s", "m", "g", shadow=False),
        "card_selected": frame("Y", "w", "y", outline="a", shadow=False),
        "card_disabled": frame("E", "E", "e", outline="d", shadow=False),
        "slot": frame("K", "k", "p", shadow=False),
        "bubble": frame("w", "w", "w"),
        "focus": frame(".", ".", ".", outline="w", shadow=False),
    }
    for colour, (face, hi, lo, depth) in {
        "yellow": ("y", "Y", "o", "b"),
        "green": ("g", "s", "G", "A"),
        "teal": ("a", "U", "A", "K"),
        "red": ("r", "P", "R", "B"),
    }.items():
        frames[f"btn_{colour}"] = button(face, hi, lo, depth)
        frames[f"btn_{colour}_hover"] = button(hi, "w", face, depth)
        frames[f"btn_{colour}_pressed"] = button(lo, hi, lo, depth, pressed=True)
    frames["btn_disabled"] = button("e", "E", "d", "d")
    for name, im in frames.items():
        scale(im, 4).save(a("ui", name + ".png"))
        made["ui"].append((name, im))

    tail = bubble_tail()
    tail.save(a("ui", "bubble_tail.png"))
    scale(wallpaper(), 4).save(a("ui", "wallpaper.png"))
    scale(floor_tile(), 4).save(a("ui", "floor.png"))
    made["ui"] += [("bubble_tail", tail), ("wallpaper", wallpaper()), ("floor", floor_tile())]

    # App icon: the burger, big.
    icon = Image.new("RGBA", (40, 40), col("a"))
    icon.alpha_composite(dish_burger(), (4, 4))
    scale(icon, 8).save(os.path.join(root, "icon.png"))

    if sheets:
        os.makedirs(sheets, exist_ok=True)
        sheet(made["ingredients"], os.path.join(sheets, "ingredients.png"), 8, 7)
        sheet(made["dishes"], os.path.join(sheets, "dishes.png"), 8, 5)
        sheet(made["customers"], os.path.join(sheets, "customers.png"), 4, 8)
        sheet(made["icons"], os.path.join(sheets, "icons.png"), 8, 9)
        sheet(made["ui"], os.path.join(sheets, "ui.png"), 6, 9)
    total = sum(len(v) for v in made.values())
    print(f"wrote {total} images into {os.path.join(root, 'assets')}")


if __name__ == "__main__":
    main()
