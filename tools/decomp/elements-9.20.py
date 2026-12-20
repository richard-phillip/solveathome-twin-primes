#!/usr/bin/env python3
"""Euclid, Elements 9.20 — minimal construction column + right-hand assertions.

Canonical 1-to-1 pair (written beside this script):
  - euclid-9.20.svg
  - euclid-9.20.png (rendered via `brainmap encoder-view`)

Pure #FFFFFF ground, mid-grey flow, teal IN/OUT, blue value/set chips (dark teal M),
orange verb circles (→ ℕ / set), magenta comparison circles (bool, yes/no).
No prose chrome, subtitles, legends, or footers — short section tags only.
"""

import argparse
import html
import subprocess
from pathlib import Path

OUT_DIR = Path(__file__).resolve().parent

W, H = 980, 1080

BG = "#FFFFFF"
STROKE = "#6E747B"        # mid grey connectors
STROKE_SUB = "#9AA0A6"    # subordinate rails & taps
INK = "#2B2F34"           # bare section tags
TEAL = "#3D7F91"          # IN / OUT
REG_M = "#2A697E"         # M register
CHIP = "#5BA9CC"          # value / set / natural chips
ORANGE = "#D47542"        # verb operators (→ ℕ / set)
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


def chip(cx, cy, w, h, label, fill=CHIP, size=14.5, rx=4):
    return "\n  ".join([
        f'<rect x="{cx - w/2:.1f}" y="{cy - h/2:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{fill}" />',
        text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"),
    ])


def verb(cx, cy, r, label, loop=False, size=15.0, sub=None, sub_size=10.5):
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


def cmp_node(cx, cy, r, label, size=15.0, family=FONT_MONO):
    return "\n  ".join([
        f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="{MAGENTA}" />',
        text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, family=family, baseline="middle"),
    ])


def tag(x, y, code, anchor="end"):
    return text(x, y, code, size=11.0, fill=INK, weight=700, anchor=anchor, baseline="middle")


def pill(cx, cy, w, label, stroke=STROKE, fg=INK, dashed=False):
    dash = "stroke-dasharray:3.5,2.5;" if dashed else ""
    return "\n  ".join([
        f'<rect x="{cx - w/2:.1f}" y="{cy - 12:.1f}" width="{w:.1f}" height="24" rx="12" '
        f'style="fill:#FFFFFF;stroke:{stroke};stroke-width:1.4px;{dash}" />',
        text(cx, cy + 1, label, size=11.0, fill=fg, weight=700, baseline="middle"),
    ])


def dot(cx, cy, fill=STROKE):
    return f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="3.4" fill="{fill}" />'


def build_svg() -> str:
    CX = 232   # Core construction vertical spine
    RL = 74    # Left rail: {primes} -> append
    TX = 376   # Assertion tap trunk
    AX = 472   # Aligned assertion column
    RR = 928   # Right rail: 3B invariant -> X1 M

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
    out.append(path(f"M {CX} 92 L {CX} 126", sw=SP, marker_end="arr-grey"))    # IN -> {primes}
    out.append(path(f"M {CX} 168 L {CX} 195", sw=SP, marker_end="arr-grey"))   # {primes} -> 3A
    out.append(path(f"M {CX} 295 L {CX} 326", sw=SP, marker_end="arr-grey"))   # 3A -> M
    out.append(path(f"M {CX} 368 L {CX} 436", sw=SP, marker_end="arr-grey"))   # M -> 3D
    out.append(path(f"M {CX} 508 L {CX} 546", sw=SP, marker_end="arr-grey"))   # 3D -> N
    out.append(path(f"M {CX} 586 L {CX} 639", sw=SP, marker_end="arr-grey"))   # N -> 5/6
    out.append(path(f"M {CX} 723 L {CX} 766", sw=SP, marker_end="arr-grey"))   # 5/6 -> q
    out.append(path(f"M {CX} 806 L {CX} 866", sw=SP, marker_end="arr-grey"))   # q -> 7
    out.append(path(f"M {CX} 942 L {CX} 972", sw=SP, marker_end="arr-grey"))   # 7 -> {primes}'
    out.append(path(f"M {CX} 1012 L {CX} 1034", sw=SP, marker_end="arr-grey")) # {primes}' -> OUT

    # {primes} left rail -> 7 (append)
    out.append(path(f"M {CX - 68} 147 L {RL} 147 L {RL} 904 L {CX - 38} 904", stroke=STROKE_SUB, sw=1.6, marker_end="arr-sub"))

    # constant 1 -> 3D (+)
    out.append(path(f"M 152 472 L {CX - 36} 472", stroke=STROKE, sw=1.8, marker_end="arr-grey"))

    # =========================================================================
    # TAPS -> ASSERTIONS COLUMN (stepped back from spine weight)
    # =========================================================================

    # {primes} -> 3B
    out.append(path(f"M {CX + 68} 147 L {AX} 147 L {AX} 192", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # M -> 3B & 3C
    out.append(path(f"M {CX + 29} 347 L {TX} 347", stroke=STROKE, sw=1.6))
    out.append(dot(TX, 347))
    out.append(path(f"M {TX} 347 L {TX} 240 L {AX - 45} 240", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {TX} 347 L {TX} 388 L {AX - 27} 388", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # 3B: fold by Σ mod p -> r -> == 0
    out.append(path(f"M {AX + 44} 240 L 544 240", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 582 240 L 612 240", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 640 190 L 640 212", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 668 240 L 704 240", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(686, 232, "no", size=9.2, fill=MAGENTA, weight=700))
    # 3B yes -> right rail -> X1 M
    out.append(path(f"M 640 268 L 640 294 L {RR} 294 L {RR} 908 L 606 908 L 606 858", stroke=MAGENTA, sw=1.4, dashed="5,3.5", marker_end="arr-mag"))
    out.append(text(649, 283, "yes", size=9.2, fill=MAGENTA, weight=700, anchor="start"))

    # 3C: 1 -> ≥ 1
    out.append(path(f"M {AX} 340 L {AX} 360", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {AX + 27} 388 L 536 388", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(518, 380, "no", size=9.2, fill=MAGENTA, weight=700))
    out.append(path(f"M {AX} 415 L {AX} 436", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(AX + 8, 428, "yes", size=8.8, fill=MAGENTA, weight=700, anchor="start"))

    # N -> 3E & 4
    out.append(path(f"M {CX + 29} 566 L {TX} 566", stroke=STROKE, sw=1.6))
    out.append(dot(TX, 566))
    out.append(path(f"M {TX} 566 L {TX} 526 L {AX - 27} 526", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {TX} 566 L {TX} 634 L {AX - 29} 634", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # 3E: 2 -> ≥ 2
    out.append(path(f"M {AX} 480 L {AX} 499", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {AX + 27} 526 L 536 526", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(518, 518, "no", size=9.2, fill=MAGENTA, weight=700))
    out.append(path(f"M {AX} 553 L {AX} 574", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(AX + 8, 566, "yes", size=8.8, fill=MAGENTA, weight=700, anchor="start"))

    # 4: prime? -> q = N / q < N
    out.append(path(f"M {AX + 29} 624 L 536 624", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(518, 616, "yes", size=8.8, fill=MAGENTA, weight=700))
    out.append(path(f"M {AX + 29} 644 L 516 644 L 516 656 L 536 656", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(508, 661, "no", size=8.8, fill=MAGENTA, weight=700))

    # q -> X (∈) and q -> X1 N
    out.append(path(f"M {CX + 29} 786 L {AX - 27} 786", stroke=STROKE, sw=1.6, marker_end="arr-grey"))
    out.append(dot(TX, 786, fill=STROKE_SUB))
    out.append(path(f"M {TX} 786 L {TX} 702 L 606 702 L 606 750", stroke=STROKE_SUB, sw=1.4, dashed="4,3", marker_end="arr-sub"))

    # {primes} -> X (∈)
    out.append(path(f"M {AX} 742 L {AX} 759", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    # X (∈) yes -> X1–X2 frame
    out.append(path(f"M {AX + 27} 786 L 556 786", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(528, 778, "yes", size=9.2, fill=MAGENTA, weight=700))

    # X (∈) no -> ✓ -> append
    out.append(path(f"M {AX} 813 L {AX} 892", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(AX - 10, 854, "no", size=9.2, fill=MAGENTA, weight=700, anchor="end"))
    out.append(path(f"M {AX - 24} 904 L {CX + 38} 904", stroke=STROKE_SUB, sw=1.45, dashed="4,3", marker_end="arr-sub"))

    # =========================================================================
    # X1–X2 EXPLICIT CONTRADICTION FRAME (exception: literal expression inside)
    # =========================================================================
    out.append(f'<rect x="556" y="726" width="352" height="168" rx="5" '
               f'style="fill:#FFFFFF;stroke:{MAGENTA};stroke-width:1.25px;stroke-dasharray:4.5,3.5;" />')
    out.append(f'<rect x="568" y="716" width="52" height="18" fill="{BG}" />')
    out.append(tag(594, 725, "X1–X2", anchor="middle"))

    out.append(path("M 631 766 L 650 766 L 664 786", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 631 842 L 650 842 L 664 822", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 706 804 L 723 804", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 761 804 L 788 804", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(text(774.5, 795, "q ∣ 1", size=8.4, fill=INK, weight=700))
    out.append(text(774.5, 813, "⇒", size=9.0, fill=INK, weight=700))
    out.append(path("M 836 804 L 849 804", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))

    out.append(chip(606, 766, 50, 32, "N", fill=CHIP, size=14.0))
    out.append(text(606, 791, "N = q · b", size=8.2, fill=STROKE, weight=600))
    out.append(chip(606, 842, 50, 32, "M", fill=REG_M, size=14.0))
    out.append(text(606, 818, "M = q · a", size=8.2, fill=STROKE, weight=600))
    out.append(verb(682, 804, 24, "−", size=19.0))
    out.append(chip(742, 804, 38, 28, "1", fill=CHIP, size=14.5))
    out.append(text(742, 779, "q(b − a) = 1", size=8.2, fill=STROKE, weight=600))
    out.append(cmp_node(812, 804, 24, "≤ 1", size=12.0))

    out.append(f'<rect x="850" y="782" width="48" height="44" rx="4" style="fill:#FFFFFF;stroke:{MAGENTA};stroke-width:1.4px;" />')
    out.append(text(874, 796, "⊥", size=13.0, fill=MAGENTA, weight=700, baseline="middle"))
    out.append(text(874, 814, "q ≥ 2", size=8.5, fill=INK, weight=700, baseline="middle"))

    out.append(text(732, 879, "M mod q = 0  ⇒  (M + 1) mod q = 1 ≠ 0", size=8.4, fill=STROKE, weight=600))

    # =========================================================================
    # CORE CONSTRUCTION NODES
    # =========================================================================
    out.append(terminal(CX, 70, 128, 44, "IN"))

    out.append(text(148, 134, "ASSIGNED:", size=11.5, fill=INK, weight=700, anchor="end", baseline="middle"))
    out.append(chip(CX, 147, 136, 42, "{primes}", fill=CHIP, size=14.5))

    out.append(tag(158, 245, "3A"))
    out.append(verb(CX, 245, 48, "fold by", loop=True, size=11.0, sub="multiply", sub_size=12.5))

    out.append(chip(CX, 347, 58, 42, "M", fill=REG_M, size=18.0))

    out.append(tag(112, 472, "3D"))
    out.append(chip(136, 472, 32, 28, "1", fill=CHIP, size=14.0))
    out.append(verb(CX, 472, 36, "+", size=24.0))

    out.append(chip(CX, 566, 58, 40, "N", fill=CHIP, size=17.0))

    out.append(tag(174, 681, "5/6"))
    out.append(verb(CX, 681, 42, "minFac", size=12.5, sub="N → q", sub_size=10.5))

    out.append(chip(CX, 786, 58, 40, "q", fill=CHIP, size=17.5))

    out.append(tag(178, 882, "7"))
    out.append(verb(CX, 904, 38, "append", size=12.5))

    out.append(chip(CX, 992, 136, 40, "{primes}′", fill=CHIP, size=14.5))

    out.append(terminal(CX, 1056, 128, 44, "OUT"))

    # =========================================================================
    # RIGHT-HAND ASSERTIONS (bare operators + tags only)
    # =========================================================================

    # 3B
    out.append(tag(418, 210, "3B"))
    out.append(verb(AX, 240, 44, "fold by", loop=True, size=10.2, sub="Σ mod p", sub_size=11.0))
    out.append(chip(563, 240, 38, 32, "r", fill=CHIP, size=14.0))
    out.append(chip(640, 178, 30, 24, "0", fill=CHIP, size=12.5))
    out.append(cmp_node(640, 240, 28, "== 0", size=12.5))
    out.append(pill(726, 240, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))

    # 3C
    out.append(tag(436, 366, "3C"))
    out.append(chip(AX, 328, 30, 24, "1", fill=CHIP, size=12.5))
    out.append(cmp_node(AX, 388, 27, "≥ 1", size=13.5))
    out.append(pill(558, 388, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))
    out.append(pill(AX, 448, 44, "✓"))

    # 3E
    out.append(tag(436, 504, "3E"))
    out.append(chip(AX, 468, 30, 24, "2", fill=CHIP, size=12.5))
    out.append(cmp_node(AX, 526, 27, "≥ 2", size=13.5))
    out.append(pill(558, 526, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))
    out.append(pill(AX, 586, 44, "✓"))

    # 4
    out.append(tag(436, 656, "4"))
    out.append(cmp_node(AX, 634, 29, "prime?", size=11.0, family=FONT_SANS))
    out.append(pill(572, 624, 70, "q = N"))
    out.append(pill(572, 656, 70, "q < N"))

    # X
    out.append(tag(436, 810, "X"))
    out.append(chip(AX, 730, 68, 24, "{primes}", fill=CHIP, size=10.2))
    out.append(cmp_node(AX, 786, 27, "∈", size=18.0))
    out.append(pill(AX, 904, 44, "✓"))

    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(description="Generate canonical euclid-9.20.svg + Encoder View PNG")
    parser.add_argument("--out-dir", type=Path, default=OUT_DIR, help="Output directory (defaults beside script)")
    args = parser.parse_args()

    out_dir = args.out_dir
    out_dir.mkdir(parents=True, exist_ok=True)
    svg_path = out_dir / "euclid-9.20.svg"

    svg_path.write_text(build_svg(), encoding="utf-8")
    subprocess.run(["brainmap", "encoder-view", str(svg_path)], cwd=str(out_dir), check=True)
    print(f"wrote {svg_path}")


if __name__ == "__main__":
    main()
