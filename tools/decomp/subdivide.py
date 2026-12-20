#!/usr/bin/env python3
"""Ostinato subdivide — minimal construction column + right-hand assertions.

Canonical 1-to-1 pair (written beside this script):
  - subdivide.svg
  - subdivide.png (rendered via `brainmap encoder-view`)

Pure #FFFFFF ground, mid-grey flow, teal IN/OUT, blue value/set chips (dark teal L / acc),
orange verb circles (→ ℕ / Ostinato), magenta comparison circles (bool, yes/no).
No prose chrome, subtitles, legends, or footers — short section tags only, plus
the literal coverage/multiple equivalence inside the `3B–3C` exception block.

Grounded in `537cf23:lean/Core/Ostinato.lean` (`factor`, `Beat.fold`, `foldLeft`, `fromCycle`):
  - Precondition (`1C`): `acc` (length L) covers every prime `2 ≤ p < t` (so `p ∣ L`).
  - `in = factor(t)` (length R = t) is necessarily a single-factor ostinato
    (`complexRest` at `1..t−1`, `hit` at `t`, i.e. `hit ⇔ t ∣ b`).
  - Subdivide (`2A–2C`): `lcm(L, R) -> span`, `fold by Beat.fold` -> `fromCycle` -> `acc′ (L′)`.
    When `gcd(L, R) = 1`, `t` is prime and `L′ = L × t`.
    When `gcd(L, R) > 1`, `t` is composite and already covered (`L′ = L`).
  - Postcondition (`3A–3C`): `acc′` covers all primes `2 ≤ p ≤ t` and all their multiples.
"""

import argparse
import html
import subprocess
from pathlib import Path

OUT_DIR = Path(__file__).resolve().parent

W, H = 1040, 1080

BG = "#FFFFFF"
STROKE = "#6E747B"        # mid grey connectors
STROKE_SUB = "#9AA0A6"    # subordinate rails & taps
INK = "#2B2F34"           # bare section tags
TEAL = "#3D7F91"          # IN / OUT
REG_ACC = "#2A697E"       # accumulator register (matches M in euclid-9.20)
CHIP = "#5BA9CC"          # value / scalar / ostinato chips
ORANGE = "#D47542"        # verb operators (→ ℕ / Ostinato)
ORANGE_RING = "#B95E2E"
MAGENTA = "#B8305E"       # comparison operators (bool)

FONT_SANS = "'Helvetica Neue', Arial, 'Arial Unicode MS', sans-serif"
FONT_MONO = "Menlo, 'Arial Unicode MS', monospace"


def esc(s: str) -> str:
    return html.escape(s, quote=True)


def text(x, y, s, size=12, fill=INK, weight=600, anchor="middle", family=FONT_MONO, baseline="auto"):
    dom = f' dominant-baseline="{baseline}"' if baseline != "auto" else ""
    return (
        f'<text x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}"{dom} '
        f'style="font-family:{family};font-size:{size:.1f}px;font-weight:{weight};fill:{fill};">'
        f"{esc(s)}</text>"
    )


def path(d, stroke=STROKE, sw=1.8, marker_end=None, dashed=None):
    dash = f'stroke-dasharray:{dashed};' if dashed else ""
    me = f' marker-end="url(#{marker_end})"' if marker_end else ""
    return f'<path d="{d}" style="fill:none;stroke:{stroke};stroke-width:{sw:.2f}px;{dash}"{me} />'


def terminal(cx, cy, w, h, label):
    return "\n  ".join([
        f'<rect x="{cx - w/2:.1f}" y="{cy - h/2:.1f}" width="{w:.1f}" height="{h:.1f}" rx="3" fill="{TEAL}" />',
        text(cx, cy + 1, label, size=22, fill="#FFFFFF", weight=700, family=FONT_SANS, baseline="middle"),
    ])


def chip(cx, cy, w, h, label, fill=CHIP, size=14.0, rx=4, sub=None, sub_size=9.2):
    parts = [f'<rect x="{cx - w/2:.1f}" y="{cy - h/2:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{fill}" />']
    if sub:
        parts.append(text(cx, cy - 6.0, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
        parts.append(text(cx, cy + 10.0, sub, size=sub_size, fill="#E8F4F8", weight=600, baseline="middle"))
    else:
        parts.append(text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
    return "\n  ".join(parts)


def verb(cx, cy, r, label, loop=False, size=14.0, sub=None, sub_size=10.2):
    parts = []
    if loop:
        rr = r + 8.5
        parts.append(
            f'<path d="M {cx + rr * 0.78:.1f} {cy - rr * 0.62:.1f} '
            f'A {rr:.1f} {rr:.1f} 0 1 0 {cx + rr * 0.90:.1f} {cy + rr * 0.43:.1f}" '
            f'style="fill:none;stroke:{ORANGE_RING};stroke-width:2.0px;" marker-end="url(#arr-orange)" />'
        )
    parts.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="{ORANGE}" />')
    if sub:
        parts.append(text(cx, cy - 6.5, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
        parts.append(text(cx, cy + 9.5, sub, size=sub_size, fill="#FFF4EE", weight=700, baseline="middle"))
    else:
        parts.append(text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
    return "\n  ".join(parts)


def cmp_node(cx, cy, r, label, size=14.0, family=FONT_MONO, sub=None, sub_size=9.5):
    parts = [f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="{MAGENTA}" />']
    if sub:
        parts.append(text(cx, cy - 5.5, label, size=size, fill="#FFFFFF", weight=700, family=family, baseline="middle"))
        parts.append(text(cx, cy + 9.5, sub, size=sub_size, fill="#FDE8EF", weight=700, family=family, baseline="middle"))
    else:
        parts.append(text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, family=family, baseline="middle"))
    return "\n  ".join(parts)


def tag(x, y, code, anchor="end"):
    return text(x, y, code, size=11.0, fill=INK, weight=700, anchor=anchor, baseline="middle")


def pill(cx, cy, w, label, stroke=STROKE, fg=INK, dashed=False):
    dash = "stroke-dasharray:3.5,2.5;" if dashed else ""
    return "\n  ".join([
        f'<rect x="{cx - w/2:.1f}" y="{cy - 12:.1f}" width="{w:.1f}" height="24" rx="12" '
        f'style="fill:#FFFFFF;stroke:{stroke};stroke-width:1.4px;{dash}" />',
        text(cx, cy + 1, label, size=10.5, fill=fg, weight=700, baseline="middle"),
    ])


def dot(cx, cy, fill=STROKE):
    return f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="3.4" fill="{fill}" />'


def build_svg() -> str:
    CX = 250   # Core construction vertical spine
    RL = 64    # Outer left rail: acc(L) -> fold
    TX = 408   # Assertion tap trunk
    AX = 516   # Aligned assertion column center
    RR = 992   # Outer right rail: 1C invariant -> 3B-3C block

    out = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" '
        f'style="background:{BG};font-kerning:normal;">',
        "  <defs>",
        f'    <marker id="arr-grey" viewBox="0 0 10 10" refX="8.2" refY="5" markerWidth="6.0" markerHeight="6.0" orient="auto-start-reverse">'
        f'<path d="M 0 1.4 L 9 5 L 0 8.6 z" fill="{STROKE}" /></marker>',
        f'    <marker id="arr-sub" viewBox="0 0 10 10" refX="8.2" refY="5" markerWidth="5.5" markerHeight="5.5" orient="auto-start-reverse">'
        f'<path d="M 0 1.4 L 9 5 L 0 8.6 z" fill="{STROKE_SUB}" /></marker>',
        f'    <marker id="arr-mag" viewBox="0 0 10 10" refX="8.2" refY="5" markerWidth="5.6" markerHeight="5.6" orient="auto-start-reverse">'
        f'<path d="M 0 1.4 L 9 5 L 0 8.6 z" fill="{MAGENTA}" /></marker>',
        f'    <marker id="arr-orange" viewBox="0 0 10 10" refX="8.2" refY="5" markerWidth="5.4" markerHeight="5.4" orient="auto-start-reverse">'
        f'<path d="M 0 1.4 L 9 5 L 0 8.6 z" fill="{ORANGE_RING}" /></marker>',
        "  </defs>",
        f'  <rect x="0" y="0" width="{W}" height="{H}" fill="{BG}" />',
    ]

    # =========================================================================
    # CORE CONSTRUCTION SPINE (heavier corridor weight)
    # =========================================================================
    SP = 3.2
    # IN -> ASSIGNED (splits into acc(L) left & t right, both feed forward)
    out.append(path(f"M {CX} 92 L {CX} 112 L 194 112 L 194 130", sw=SP, marker_end="arr-grey"))
    out.append(path(f"M {CX} 112 L 304 112 L 304 130", sw=SP, marker_end="arr-grey"))
    # t -> 1A factor
    out.append(path(f"M 304 176 L 304 202 L {CX} 202 L {CX} 226", sw=SP, marker_end="arr-grey"))
    # 1A factor -> in(R=t)
    out.append(path(f"M {CX} 312 L {CX} 348", sw=SP, marker_end="arr-grey"))
    # in(R=t) -> 2A lcm
    out.append(path(f"M {CX} 394 L {CX} 444", sw=SP, marker_end="arr-grey"))
    # 2A lcm -> span
    out.append(path(f"M {CX} 522 L {CX} 556", sw=SP, marker_end="arr-grey"))
    # span -> 2B fold by Beat.fold
    out.append(path(f"M {CX} 596 L {CX} 632", sw=SP, marker_end="arr-grey"))
    # 2B fold -> 2C fromCycle (minimal period L')
    out.append(path(f"M {CX} 728 L {CX} 760", sw=SP, marker_end="arr-grey"))
    # 2C fromCycle -> acc'(L')
    out.append(path(f"M {CX} 834 L {CX} 878", sw=SP, marker_end="arr-grey"))
    # acc'(L') -> OUT
    out.append(path(f"M {CX} 924 L {CX} 984", sw=SP, marker_end="arr-grey"))

    # acc(L) outer left rail -> 2A lcm (L) and -> 2B fold (beats)
    out.append(path(f"M 148 153 L {RL} 153 L {RL} 680 L {CX - 49} 680", stroke=STROKE_SUB, sw=1.6, marker_end="arr-sub"))
    out.append(dot(RL, 483, fill=STROKE_SUB))
    out.append(path(f"M {RL} 483 L {CX - 39} 483", stroke=STROKE_SUB, sw=1.6, marker_end="arr-sub"))

    # in(R=t) short left spur -> 2B fold (beats)
    out.append(path(f"M {CX - 48} 371 L 122 371 L 122 664 L {CX - 47} 664", stroke=STROKE_SUB, sw=1.45, dashed="4,3", marker_end="arr-sub"))

    # =========================================================================
    # TAPS -> RIGHT-HAND ASSERTIONS COLUMN
    # =========================================================================

    # t -> 1B (≥ 2) & 1C (fold by Σ mod p, p < t)
    out.append(path(f"M 340 153 L {TX} 153", stroke=STROKE, sw=1.6))
    out.append(dot(TX, 153))
    out.append(path(f"M {TX} 153 L {AX - 27} 153", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {TX} 153 L {TX} 226 L {AX} 226 L {AX} 240", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # 1B: 2 -> ≥ 2
    out.append(path(f"M {AX} 112 L {AX} 126", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {AX + 27} 153 L 584 153", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(564, 145, "no", size=9.2, fill=MAGENTA, weight=700))
    out.append(path(f"M {AX} 180 L {AX} 198", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(AX + 8, 191, "yes", size=8.6, fill=MAGENTA, weight=700, anchor="start"))

    # acc(L) -> 1C (L mod p, p < t)
    out.append(path(f"M 240 153 L 254 153", stroke=STROKE_SUB, sw=0.0))  # no-op spacer
    out.pop()
    out.append(path(f"M 194 176 L 194 190 L 386 190 L 386 284 L {AX - 45} 284", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # 1C: fold by Σ mod p -> r -> == 0
    out.append(path(f"M {AX + 44} 284 L 588 284", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 626 284 L 656 284", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 684 234 L 684 256", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 712 284 L 748 284", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(730, 276, "no", size=9.2, fill=MAGENTA, weight=700))
    # 1C yes -> outer right rail -> 3B-3C postcondition block
    out.append(path(f"M 684 312 L 684 336 L {RR} 336 L {RR} 834 L 966 834", stroke=MAGENTA, sw=1.45, dashed="5,3.5", marker_end="arr-mag"))
    out.append(text(693, 326, "yes", size=9.2, fill=MAGENTA, weight=700, anchor="start"))

    # in(R=t) -> 1D (factor?) & 2C (gcd)
    out.append(path(f"M {CX + 48} 371 L {TX} 371", stroke=STROKE, sw=1.6))
    out.append(dot(TX, 371))
    out.append(path(f"M {TX} 371 L {AX - 29} 371", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {TX} 371 L {TX} 483 L {AX - 31} 483", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # 1D: factor? -> no: ⊥, yes: ✓
    out.append(path(f"M {AX + 29} 371 L 584 371", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(564, 363, "no", size=9.2, fill=MAGENTA, weight=700))
    out.append(path(f"M {AX} 400 L {AX} 418", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(AX + 8, 411, "yes", size=8.6, fill=MAGENTA, weight=700, anchor="start"))

    # L -> 2C (gcd)
    out.append(path(f"M 386 284 L 386 468 L {AX - 29} 468", stroke=STROKE_SUB, sw=1.4, dashed="4,3", marker_end="arr-sub"))
    out.append(dot(386, 284, fill=STROKE_SUB))

    # 2C: gcd -> g -> == 1
    out.append(path(f"M {AX + 30} 483 L 582 483", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 620 483 L 648 483", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 676 436 L 676 456", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    # == 1 yes -> prime(t), L' = L × t
    out.append(path("M 704 473 L 748 473", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(726, 465, "yes", size=8.8, fill=MAGENTA, weight=700))
    # == 1 no -> keep (L' = L)
    out.append(path("M 704 493 L 728 493 L 728 509 L 748 509", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(719, 514, "no", size=8.8, fill=MAGENTA, weight=700))

    # acc'(L') -> 3A (fold by Σ mod p, p ≤ t) & 3B-3C frame
    out.append(path(f"M {CX + 49} 901 L {TX} 901", stroke=STROKE, sw=1.6))
    out.append(dot(TX, 901))
    out.append(path(f"M {TX} 901 L {TX} 618 L {AX - 45} 618", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {TX} 901 L {TX} 834 L 468 834", stroke=STROKE_SUB, sw=1.45, dashed="4,3", marker_end="arr-sub"))

    # 3A: fold by Σ mod p -> r' -> == 0
    out.append(path(f"M {AX + 44} 618 L 588 618", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 626 618 L 656 618", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 684 568 L 684 590", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 712 618 L 748 618", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(730, 610, "no", size=9.2, fill=MAGENTA, weight=700))
    out.append(path("M 684 646 L 684 666", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(692, 658, "yes", size=8.6, fill=MAGENTA, weight=700, anchor="start"))

    # =========================================================================
    # 3B–3C EXPLICIT COVERAGE & MULTIPLES FRAME (literal math exception)
    # =========================================================================
    out.append(f'<rect x="468" y="726" width="498" height="196" rx="5" '
               f'style="fill:#FFFFFF;stroke:{MAGENTA};stroke-width:1.25px;stroke-dasharray:4.5,3.5;" />')
    out.append(f'<rect x="480" y="716" width="56" height="18" fill="{BG}" />')
    out.append(tag(508, 725, "3B–3C", anchor="middle"))

    out.append(text(488, 754, "∀ b ≥ 1:   hit(acc′, b)  ⇔  hit(acc, b) ∨ hit(in, b)", size=10.0, fill=INK, weight=700, anchor="start"))
    out.append(text(488, 777, "acc (1C):  hit(acc, b)  ⇔  ∃ p < t, prime(p) ∧ p ∣ b", size=9.4, fill=STROKE, weight=600, anchor="start"))
    out.append(text(488, 798, "in  (1A):  hit(in,  b)  ⇔  t ∣ b    (1..t−1: rest · t: hit)", size=9.4, fill=STROKE, weight=600, anchor="start"))
    out.append(path("M 488 814 L 946 814", stroke="#E0E4E8", sw=1.0))
    out.append(text(488, 836, "⇒  hit(acc′, b)  ⇔  ∃ p ≤ t, prime(p) ∧ p ∣ b", size=10.0, fill=MAGENTA, weight=700, anchor="start"))
    out.append(text(488, 859, "   gcd(L, t) = 1  ⇒  prime(t),  L′ = L × t  (+ multiples k·t)", size=9.1, fill=STROKE, weight=600, anchor="start"))
    out.append(text(488, 879, "   gcd(L, t) > 1  ⇒  ∃ p < t, p ∣ t  ⇒  acc hits k·t,  L′ = L", size=9.1, fill=STROKE, weight=600, anchor="start"))
    out.append(text(488, 902, "   beat 1:  ∀ p ≤ t, ¬(p ∣ 1)  ⇒  beatAt(acc′, 1) = rest", size=9.0, fill=STROKE_SUB, weight=600, anchor="start"))

    # =========================================================================
    # CORE CONSTRUCTION NODES (left column)
    # =========================================================================
    out.append(terminal(CX, 70, 128, 44, "IN"))

    out.append(text(136, 138, "ASSIGNED:", size=11.0, fill=INK, weight=700, anchor="end", baseline="middle"))
    out.append(chip(194, 153, 92, 46, "acc", fill=REG_ACC, size=14.5, sub="len L"))
    out.append(chip(304, 153, 72, 46, "t", fill=CHIP, size=16.5, sub="≥ 2"))

    out.append(tag(194, 269, "1A"))
    out.append(verb(CX, 269, 43, "factor", size=13.0, sub="t → R", sub_size=10.2))

    out.append(chip(CX, 371, 96, 46, "in", fill=CHIP, size=14.5, sub="len R = t"))

    out.append(tag(198, 463, "2A"))
    out.append(verb(CX, 483, 39, "lcm", size=13.5, sub="L, R", sub_size=10.0))

    out.append(chip(CX, 576, 86, 40, "span", fill=CHIP, size=14.0))

    out.append(tag(190, 646, "2B"))
    out.append(verb(CX, 680, 48, "fold by", loop=True, size=11.0, sub="Beat.fold", sub_size=10.8))

    out.append(tag(198, 797, "2C"))
    out.append(verb(CX, 797, 37, "fromCycle", size=10.2))

    out.append(chip(CX, 901, 98, 46, "acc′", fill=REG_ACC, size=15.0, sub="len L′"))

    out.append(terminal(CX, 1008, 128, 44, "OUT"))

    # =========================================================================
    # RIGHT-HAND ASSERTIONS (bare operators + tags only)
    # =========================================================================

    # 1B: t ≥ 2
    out.append(tag(476, 128, "1B"))
    out.append(chip(AX, 100, 30, 24, "2", fill=CHIP, size=12.5))
    out.append(cmp_node(AX, 153, 27, "≥ 2", size=13.5))
    out.append(pill(606, 153, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))
    out.append(pill(AX, 207, 44, "✓"))

    # 1C: acc covers all primes p < t (Σ (L mod p) == 0)
    out.append(tag(462, 246, "1C"))
    out.append(verb(AX, 284, 44, "fold by", loop=True, size=10.2, sub="Σ mod p", sub_size=10.5))
    out.append(chip(607, 284, 38, 32, "r", fill=CHIP, size=14.0))
    out.append(chip(684, 222, 30, 24, "0", fill=CHIP, size=12.5))
    out.append(cmp_node(684, 284, 28, "== 0", size=12.5))
    out.append(pill(770, 284, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))

    # 1D: incoming is a single-factor ostinato
    out.append(tag(476, 351, "1D"))
    out.append(cmp_node(AX, 371, 29, "factor?", size=10.8, family=FONT_SANS))
    out.append(pill(606, 371, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))
    out.append(pill(AX, 430, 44, "✓"))

    # 2D: gcd(L, R) == 1
    out.append(tag(472, 453, "2D"))
    out.append(verb(AX, 483, 30, "gcd", size=12.5))
    out.append(chip(601, 483, 38, 32, "g", fill=CHIP, size=14.0))
    out.append(chip(676, 424, 30, 24, "1", fill=CHIP, size=12.5))
    out.append(cmp_node(676, 483, 28, "== 1", size=12.5))
    out.append(pill(808, 473, 120, "prime(t) · L×t"))
    out.append(pill(808, 509, 120, "keep · L′ = L"))

    # 3A: acc' covers all primes p ≤ t (Σ (L' mod p) == 0)
    out.append(tag(462, 580, "3A"))
    out.append(verb(AX, 618, 44, "fold by", loop=True, size=10.2, sub="Σ mod p", sub_size=10.5))
    out.append(chip(607, 618, 38, 32, "r′", fill=CHIP, size=13.5))
    out.append(chip(684, 556, 30, 24, "0", fill=CHIP, size=12.5))
    out.append(cmp_node(684, 618, 28, "== 0", size=12.5))
    out.append(pill(770, 618, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))
    out.append(pill(684, 678, 44, "✓"))

    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(description="Generate canonical subdivide.svg + Encoder View PNG")
    parser.add_argument("--out-dir", type=Path, default=OUT_DIR, help="Output directory (defaults beside script)")
    args = parser.parse_args()

    out_dir = args.out_dir
    out_dir.mkdir(parents=True, exist_ok=True)
    svg_path = out_dir / "subdivide.svg"

    svg_path.write_text(build_svg(), encoding="utf-8")
    subprocess.run(["brainmap", "encoder-view", str(svg_path)], cwd=str(out_dir), check=True)
    print(f"wrote {svg_path}")


if __name__ == "__main__":
    main()
