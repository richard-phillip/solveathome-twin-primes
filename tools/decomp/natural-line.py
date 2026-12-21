#!/usr/bin/env python3
"""Natural line -> unbounded check -> fold 2, 2>>2, 3, 3>>2 (separated) + sol tracking.

Canonical 1-to-1 pair (written beside this script):
  - natural-line.svg
  - natural-line.png (rendered via `brainmap encoder-view`)

Pure #FFFFFF ground, mid-grey flow, teal IN/OUT, blue value/set chips (dark teal registers),
orange verb circles (→ ℕ / Ostinato / ℚ), magenta comparison circles (bool, yes/no).
Every factor and its `+2` offset are separate steps; `sol` tracks surviving open density `ℚ`,
and `0 < sol` certifies `openCount = sol · L ≥ 1`, hence infinitely many open `q` in `ℕ`.
"""

import argparse
import html
import subprocess
from pathlib import Path

OUT_DIR = Path(__file__).resolve().parent

W, H = 1080, 1280

BG = "#FFFFFF"
STROKE = "#6E747B"
STROKE_SUB = "#9AA0A6"
INK = "#2B2F34"
TEAL = "#3D7F91"
REG_DARK = "#2A697E"
CHIP = "#5BA9CC"
ORANGE = "#D47542"
ORANGE_RING = "#B95E2E"
MAGENTA = "#B8305E"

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


def chip(cx, cy, w, h, label, fill=CHIP, size=13.5, rx=4, sub=None, sub_size=9.0):
    parts = [f'<rect x="{cx - w/2:.1f}" y="{cy - h/2:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{fill}" />']
    if sub:
        parts.append(text(cx, cy - 6.0, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
        parts.append(text(cx, cy + 10.0, sub, size=sub_size, fill="#E8F4F8", weight=600, baseline="middle"))
    else:
        parts.append(text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
    return "\n  ".join(parts)


def verb(cx, cy, r, label, loop=False, size=12.5, sub=None, sub_size=9.8):
    parts = []
    if loop:
        rr = r + 8.0
        parts.append(
            f'<path d="M {cx + rr * 0.78:.1f} {cy - rr * 0.62:.1f} '
            f'A {rr:.1f} {rr:.1f} 0 1 0 {cx + rr * 0.90:.1f} {cy + rr * 0.43:.1f}" '
            f'style="fill:none;stroke:{ORANGE_RING};stroke-width:1.9px;" marker-end="url(#arr-orange)" />'
        )
    parts.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="{ORANGE}" />')
    if sub:
        parts.append(text(cx, cy - 6.0, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
        parts.append(text(cx, cy + 9.0, sub, size=sub_size, fill="#FFF4EE", weight=700, baseline="middle"))
    else:
        parts.append(text(cx, cy + 1, label, size=size, fill="#FFFFFF", weight=700, baseline="middle"))
    return "\n  ".join(parts)


def cmp_node(cx, cy, r, label, size=13.0, family=FONT_MONO):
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
        text(cx, cy + 1, label, size=9.8, fill=fg, weight=700, baseline="middle"),
    ])


def dot(cx, cy, fill=STROKE):
    return f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="3.4" fill="{fill}" />'


def build_svg() -> str:
    CX = 258   # Core construction spine
    SX = 466   # Parallel `sol` density column (right of spine)
    AX = 626   # Assertion / comparison column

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
    # CORE CONSTRUCTION SPINE (each factor & its +2 offset separated!)
    # =========================================================================
    SP = 3.2
    out.append(path(f"M {CX} 86 L {CX} 118", sw=SP, marker_end="arr-grey"))      # IN -> unit 1
    out.append(path(f"M {CX} 158 L {CX} 188", sw=SP, marker_end="arr-grey"))     # 1 -> 1A gen
    out.append(path(f"M {CX} 274 L {CX} 304", sw=SP, marker_end="arr-grey"))     # 1A -> ℕ
    out.append(path(f"M {CX} 348 L {CX} 388", sw=SP, marker_end="arr-grey"))     # ℕ -> 2A (fold 2)
    out.append(path(f"M {CX} 466 L {CX} 496", sw=SP, marker_end="arr-grey"))     # 2A -> acc₂a
    out.append(path(f"M {CX} 540 L {CX} 574", sw=SP, marker_end="arr-grey"))     # acc₂a -> 2B (fold 2>>2)
    out.append(path(f"M {CX} 652 L {CX} 682", sw=SP, marker_end="arr-grey"))     # 2B -> acc₂
    out.append(path(f"M {CX} 726 L {CX} 760", sw=SP, marker_end="arr-grey"))     # acc₂ -> 3A (fold 3)
    out.append(path(f"M {CX} 838 L {CX} 868", sw=SP, marker_end="arr-grey"))     # 3A -> acc₆a
    out.append(path(f"M {CX} 912 L {CX} 946", sw=SP, marker_end="arr-grey"))     # acc₆a -> 3B (fold 3>>2)
    out.append(path(f"M {CX} 1024 L {CX} 1054", sw=SP, marker_end="arr-grey"))   # 3B -> acc₆
    out.append(path(f"M {CX} 1098 L {CX} 1188", sw=SP, marker_end="arr-grey"))   # acc₆ -> OUT

    # Individual incoming factor chips (left side, one per step)
    out.append(path(f"M 152 427 L {CX - 40} 427", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M 152 613 L {CX - 40} 613", stroke=STROKE_SUB, sw=1.55, dashed="4,3", marker_end="arr-sub"))
    out.append(path(f"M 152 799 L {CX - 40} 799", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M 152 985 L {CX - 40} 985", stroke=STROKE_SUB, sw=1.55, dashed="4,3", marker_end="arr-sub"))

    # =========================================================================
    # PARALLEL `sol` TRACK (surviving density ℚ)
    # =========================================================================
    out.append(path(f"M {SX} 348 L {SX} 397", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 457 L {SX} 496", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 540 L {SX} 583", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 643 L {SX} 682", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 726 L {SX} 769", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 829 L {SX} 868", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 912 L {SX} 955", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))
    out.append(path(f"M {SX} 1015 L {SX} 1054", stroke=STROKE_SUB, sw=1.55, marker_end="arr-sub"))

    # Horizontal sync ticks from construction states -> sol chips
    for yy in (326, 518, 704, 890, 1076):
        out.append(path(f"M {CX + 56} {yy} L {SX - 44} {yy}", stroke="#C4C9CE", sw=1.2, dashed="3,3"))

    # =========================================================================
    # RIGHT-HAND ASSERTIONS
    # =========================================================================

    # 1B: unboundedness check tapped off ℕ
    out.append(path(f"M {SX + 44} 326 L 564 326 L 564 231 L {AX - 28} 231", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(dot(SX + 44, 326, fill=STROKE_SUB))
    out.append(path(f"M {AX + 28} 231 L 686 231", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 740 231 L 768 231", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 796 184 L 796 204", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 824 231 L 860 231", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(842, 223, "no", size=9.0, fill=MAGENTA, weight=700))
    out.append(path("M 796 259 L 796 280", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(804, 272, "yes", size=8.6, fill=MAGENTA, weight=700, anchor="start"))

    # 2C: positional assertion after fold 2 & fold 2>>2 (same mod 2)
    out.append(path(f"M {SX + 44} 704 L {AX - 29} 704", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path(f"M {AX + 28} 704 L 688 704", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 716 658 L 716 676", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))
    out.append(path("M 744 694 L 784 694", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(764, 686, "yes", size=8.6, fill=MAGENTA, weight=700))
    out.append(path("M 744 714 L 764 714 L 764 726 L 784 726", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(756, 731, "no", size=8.6, fill=MAGENTA, weight=700))

    # 3C: literal trace frame (all 4 separated steps, 1..12)
    out.append(f'<rect x="576" y="758" width="468" height="196" rx="5" '
               f'style="fill:#FFFFFF;stroke:{MAGENTA};stroke-width:1.25px;stroke-dasharray:4.5,3.5;" />')
    out.append(f'<rect x="588" y="748" width="42" height="18" fill="{BG}" />')
    out.append(tag(609, 757, "3C", anchor="middle"))

    out.append(text(594, 784, "q:          1 2 3 4 5 6 7 8 9 10 11 12 …", size=9.2, fill=INK, weight=700, anchor="start"))
    out.append(text(594, 807, "2A (2):     ○ ■ ○ ■ ○ ■ ○ ■ ○  ■  ○  ■  sol=1/2", size=8.9, fill=STROKE, weight=600, anchor="start"))
    out.append(text(594, 829, "2B (2≫2):   ○ ■ ○ ■ ○ ■ ○ ■ ○  ■  ○  ■  sol=1/2", size=8.9, fill=STROKE, weight=600, anchor="start"))
    out.append(text(594, 851, "3A (3):     ○ ■ ■ ■ ○ ■ ○ ■ ■  ■  ○  ■  sol=1/3", size=8.9, fill=STROKE, weight=600, anchor="start"))
    out.append(text(594, 873, "3B (3≫2):   ○ ■ ■ ■ ■ ■ ○ ■ ■  ■  ■  ■  sol=1/6", size=8.9, fill=MAGENTA, weight=700, anchor="start"))
    out.append(path("M 594 891 L 1026 891", stroke="#E0E4E8", sw=1.0))
    out.append(text(594, 914, "sol × L = openCount  ⇒  (1/6) × 6 = 1  ({1})", size=9.0, fill=INK, weight=600, anchor="start"))
    out.append(text(594, 935, "positional:  q % 6 = 1  ⇔  2,3 ∤ q ∧ 2,3 ∤ (q−2)", size=8.8, fill=STROKE, weight=600, anchor="start"))

    # 4A: `0 < sol` witness of infinitely many open higher-twin candidates!
    out.append(path(f"M {SX} 1098 L {SX} 1140 L {AX - 28} 1140", stroke=MAGENTA, sw=1.55, marker_end="arr-mag"))
    out.append(path(f"M {AX + 28} 1140 L 690 1140", stroke=MAGENTA, sw=1.55, marker_end="arr-mag"))
    out.append(text(668, 1132, "yes", size=8.8, fill=MAGENTA, weight=700))
    out.append(path(f"M {AX} 1168 L {AX} 1188", stroke=MAGENTA, sw=1.5, marker_end="arr-mag"))
    out.append(text(AX + 8, 1181, "no", size=8.6, fill=MAGENTA, weight=700, anchor="start"))
    out.append(path(f"M {AX} 1092 L {AX} 1112", stroke=STROKE_SUB, sw=1.5, marker_end="arr-sub"))

    out.append(text(594, 1236, "0 < sol (1/6) ∧ L = 6 > 0  ⇒  openCount ≥ 1  ⇒  ∀ k ∈ ℕ, ∃ q > k  (e.g. 6k+7)", size=8.8, fill=STROKE, weight=600, anchor="start"))

    # =========================================================================
    # CORE CONSTRUCTION NODES (left column)
    # =========================================================================
    out.append(terminal(CX, 64, 128, 44, "IN"))

    out.append(text(192, 138, "GENERATOR:", size=11.0, fill=INK, weight=700, anchor="end", baseline="middle"))
    out.append(chip(CX, 138, 108, 40, "unit 1", fill=CHIP, size=14.0))

    out.append(tag(192, 231, "1A"))
    out.append(verb(CX, 231, 43, "gen", loop=True, size=12.8, sub="n ↦ n+1", sub_size=9.5))

    out.append(chip(CX, 326, 112, 44, "ℕ", fill=REG_DARK, size=18.0, sub="len ∞"))

    out.append(chip(106, 427, 92, 38, "in₂", fill=CHIP, size=12.5, sub="factor 2"))
    out.append(tag(202, 398, "2A"))
    out.append(verb(CX, 427, 39, "fold", loop=True, size=12.5, sub="2 ∣ q", sub_size=9.6))
    out.append(chip(CX, 518, 112, 44, "acc₂a", fill=REG_DARK, size=14.0, sub="q: L=2"))

    out.append(chip(106, 613, 92, 38, "in₂ ≫ 2", fill=CHIP, size=11.0, sub="q−2 mod 2"))
    out.append(tag(202, 584, "2B"))
    out.append(verb(CX, 613, 39, "fold", loop=True, size=12.5, sub="2 ∣ q−2", sub_size=9.2))
    out.append(chip(CX, 704, 112, 44, "acc₂", fill=REG_DARK, size=14.5, sub="q: L=2"))

    out.append(chip(106, 799, 92, 38, "in₃", fill=CHIP, size=12.5, sub="factor 3"))
    out.append(tag(202, 770, "3A"))
    out.append(verb(CX, 799, 39, "fold", loop=True, size=12.5, sub="3 ∣ q", sub_size=9.6))
    out.append(chip(CX, 890, 112, 44, "acc₆a", fill=REG_DARK, size=14.0, sub="q: L=6"))

    out.append(chip(106, 985, 92, 38, "in₃ ≫ 2", fill=CHIP, size=11.0, sub="q−2 mod 3"))
    out.append(tag(202, 956, "3B"))
    out.append(verb(CX, 985, 39, "fold", loop=True, size=12.5, sub="3 ∣ q−2", sub_size=9.2))
    out.append(chip(CX, 1076, 112, 44, "acc₆", fill=REG_DARK, size=14.5, sub="q: L=6"))

    out.append(terminal(CX, 1210, 128, 44, "OUT"))

    # =========================================================================
    # PARALLEL `sol` COLUMN
    # =========================================================================
    out.append(chip(SX, 326, 88, 44, "sol₀", fill=CHIP, size=13.5, sub="1"))
    out.append(verb(SX, 427, 30, "× 1/2", size=11.0))
    out.append(chip(SX, 518, 88, 44, "sol₂a", fill=CHIP, size=12.8, sub="1/2"))
    out.append(verb(SX, 613, 30, "× 1", size=11.5))
    out.append(chip(SX, 704, 88, 44, "sol₂", fill=CHIP, size=13.2, sub="1/2"))
    out.append(verb(SX, 799, 30, "× 2/3", size=11.0))
    out.append(chip(SX, 890, 88, 44, "sol₆a", fill=CHIP, size=12.8, sub="1/3"))
    out.append(verb(SX, 985, 30, "× 1/2", size=11.0))
    out.append(chip(SX, 1076, 88, 44, "sol₆", fill=REG_DARK, size=13.2, sub="1/6"))

    # =========================================================================
    # RIGHT-HAND ASSERTIONS
    # =========================================================================

    # 1B: unbounded check
    out.append(tag(584, 204, "1B"))
    out.append(verb(AX, 231, 28, "+1", size=13.5))
    out.append(chip(713, 231, 54, 30, "n+1", fill=CHIP, size=12.0))
    out.append(chip(796, 172, 32, 24, "n", fill=CHIP, size=12.5))
    out.append(cmp_node(796, 231, 27, "> n", size=12.5))
    out.append(pill(884, 231, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))
    out.append(pill(796, 292, 118, "✓ unbounded"))

    # 2C: positional check after fold 2 & 2>>2
    out.append(tag(584, 678, "2C"))
    out.append(verb(AX, 704, 28, "mod 2", size=10.2))
    out.append(chip(716, 646, 30, 22, "1", fill=CHIP, size=12.0))
    out.append(cmp_node(716, 704, 27, "== 1", size=12.0))
    out.append(pill(854, 694, 138, "○  {1} · 1/2"))
    out.append(pill(854, 726, 138, "■  2 ∣ q (same q−2)", stroke=STROKE_SUB))

    # 4A: `0 < sol` witness of infinite twin candidates
    out.append(tag(584, 1116, "4A"))
    out.append(chip(AX, 1080, 34, 22, "0", fill=CHIP, size=12.0))
    out.append(cmp_node(AX, 1140, 28, "0 < sol", size=9.6))
    out.append(pill(816, 1140, 248, "✓  openCount = sol·L = 1 ≥ 1  ⇒  ∞"))
    out.append(pill(AX, 1200, 42, "⊥", stroke=MAGENTA, fg=MAGENTA, dashed=True))

    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(description="Generate canonical natural-line.svg + Encoder View PNG")
    parser.add_argument("--out-dir", type=Path, default=OUT_DIR, help="Output directory (defaults beside script)")
    args = parser.parse_args()

    out_dir = args.out_dir
    out_dir.mkdir(parents=True, exist_ok=True)
    svg_path = out_dir / "natural-line.svg"

    svg_path.write_text(build_svg(), encoding="utf-8")
    subprocess.run(["brainmap", "encoder-view", str(svg_path)], cwd=str(out_dir), check=True)
    print(f"wrote {svg_path}")


if __name__ == "__main__":
    main()
