#!/usr/bin/env python3
"""Subdivide closeup diagram generator (canonical 1-to-1 pair).

Outputs (overwritten in place in the current working directory, or --out-dir):
  - subdivide.svg
  - subdivide.png (2200x1620 raster)

Primarily vertical chain under the sequential precondition (`537cf23:lean/Core/Ostinato.lean`):
  - `accumulated` has folded every prime p ≤ p_max (minimal period L = ∏_{p ≤ p_max} p)
  - `inbound = factor R` (single period R > 1, pure = true)
  - p_max < R ≤ p_next (next prime after p_max)
Edge logic:
  - coprime?(L, R) = false (gcd(L, R) > 1): inbound shares a common factor with L,
    so every prime factor of R is already ≤ p_max and covered by `accumulated`;
    `keep` passes `accumulated` (unchanged beats & period L) straight through to bottom-right `accumulated`.
    (Note: Lean's `foldLeft` still updates `largestFoldedRank := max prev R`.)
  - coprime?(L, R) = true (gcd(L, R) = 1): `lcm` yields `span = L × R`,
    `fold` runs pairwise `Beat.fold` looping over `i % L, i % R`, producing the new bottom-right `accumulated`.
"""

import argparse
import html
import math
import subprocess
from pathlib import Path

OUT_DIR = Path.cwd()
OUT_SVG = OUT_DIR / "subdivide.svg"
OUT_PNG = OUT_DIR / "subdivide.png"

PHI = (1 + math.sqrt(5)) / 2
R1 = 1.0 / PHI          # 0.618034
R2 = 1.0 / (PHI * PHI)  # 0.381966

# Golden-Ratio-calibrated CIELAB L* fills relative to iso-lightness zones (L* = 75.6):
#   Rank 0: rgb(11,17,32)    -> L* = 5.2   (ΔL* = 70.4, 1.000x)
#   Rank 1: rgb(60,77,99)    -> L* = 32.2  (ΔL* = 43.4, 0.617x ≈ φ⁻¹)
#   Rank 2: rgb(102,117,137) -> L* = 48.7  (ΔL* = 26.9, 0.382x ≈ φ⁻²)
F0 = "rgb(11,17,32)"
F1 = "rgb(60,77,99)"
F2 = "rgb(102,117,137)"

# Iso-lightness full-bleed backdrop planes (no rounded rectangles)
SAND_ZONE = "rgb(198,185,159)"  # L* = 75.6  a* = +0.4  b* = +14.9
BLUE_ZONE = "rgb(144,193,221)"  # L* = 75.6  a* = -9.3  b* = -19.1
ROSE_ZONE = "rgb(211,178,188)"  # L* = 75.7  a* = +13.5 b* = -0.6

INK = "rgb(11,17,32)"
BUS_INK = "rgb(51,65,85)"
AMBER = "rgb(252,211,77)"
SKY = "rgb(125,211,252)"
EMERALD = "rgb(110,231,183)"
ROSE = "rgb(253,164,175)"
GOLD_R1 = "rgb(253,224,71)"
SLATE_R2 = "rgb(148,163,184)"

T_WHITE = "rgb(248,250,252)"
T_SUB0 = "rgb(191,203,218)"

SW0 = 3.40
SW1 = round(SW0 * R1, 2)  # 2.10
SW2 = round(SW0 * R2, 2)  # 1.30


def register_box(cx, cy, w, h, sw, fill, stroke, title, sub=None, title_col=T_WHITE, sub_col=T_SUB0, ft=14.8, fb=10.0, rx=3.0):
    """Square blueprint register node."""
    x, y = cx - w / 2, cy - h / 2
    title = html.escape(title)
    parts = [
        f'<g transform="translate({x:.1f},{y:.1f})">',
        f'  <rect x="0" y="0" width="{w:.1f}" height="{h:.1f}" rx="{rx:.1f}" style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;" />',
    ]
    if sub:
        sub = html.escape(sub)
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.44:.1f}" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>'
        )
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.76:.1f}" text-anchor="middle" '
            f'style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub}</text>'
        )
    else:
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.54:.1f}" text-anchor="middle" dominant-baseline="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>'
        )
    parts.append("</g>")
    return "\n  ".join(parts)


def socket_square(cx, cy, size, sw, fill, stroke, label, col=T_WHITE, ft=14.5):
    """Flush square blueprint socket attached to a register."""
    x, y = cx - size / 2, cy - size / 2
    label = html.escape(label)
    return "\n  ".join([
        f'<g transform="translate({x:.1f},{y:.1f})">',
        f'  <rect x="0" y="0" width="{size:.1f}" height="{size:.1f}" rx="2.0" style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;" />',
        f'  <text x="{size/2:.1f}" y="{size/2+5.0:.1f}" text-anchor="middle" '
        f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-weight:700;font-size:{ft:.1f}px;fill:{col};">{label}</text>',
        "</g>",
    ])


def verb_circle(cx, cy, r, sw, fill, stroke, token, col=T_WHITE, ft=13.8, sub=None, fb=9.0, loop_ring=False):
    """Circular single-token verb node."""
    token = html.escape(token)
    parts = [f'<g transform="translate({cx:.1f},{cy:.1f})">']
    if loop_ring:
        rr = r + 10.0
        parts.append(
            f'  <path d="M {rr*0.82:.1f} {-rr*0.57:.1f} A {rr:.1f} {rr:.1f} 0 1 0 {rr*0.92:.1f} {rr*0.39:.1f}" '
            f'style="fill:none;stroke:{INK};stroke-width:2.0px;stroke-opacity:0.72;" marker-end="url(#arr-ink)" />'
        )
    parts.append(f'  <circle cx="0" cy="0" r="{r:.1f}" style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;" />')
    if sub:
        sub = html.escape(sub)
        parts.append(
            f'  <text x="0" y="-2.5" text-anchor="middle" '
            f'style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{col};">{token}</text>'
        )
        parts.append(
            f'  <text x="0" y="14.5" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fb:.1f}px;fill:{T_SUB0};">{sub}</text>'
        )
    else:
        parts.append(
            f'  <text x="0" y="4.6" text-anchor="middle" '
            f'style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{col};">{token}</text>'
        )
    parts.append("</g>")
    return "\n  ".join(parts)


def evaluator_diamond(cx, cy, w, h, sw, fill, stroke, token, col=T_WHITE, ft=13.8, sub=None):
    """Diamond evaluator decision node with magnifying glass icon."""
    rx, ry = w / 2, h / 2
    token = html.escape(token)
    parts = [
        f'<g transform="translate({cx:.1f},{cy:.1f})">',
        f'  <polygon points="0,{-ry:.1f} {rx:.1f},0 0,{ry:.1f} {-rx:.1f},0" style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;" />',
        f'  <g transform="translate(-1,-24)">',
        f'    <circle cx="0" cy="0" r="8.4" style="fill:none;stroke:{col};stroke-width:2.2px;" />',
        f'    <path d="M -3.9 -2.8 A 4.9 4.9 0 0 1 2.2 -3.6" style="fill:none;stroke:{T_WHITE};stroke-width:1.2px;stroke-opacity:0.75;" />',
        f'    <line x1="6.1" y1="6.1" x2="11.8" y2="11.8" style="stroke:{col};stroke-width:2.5px;stroke-linecap:round;" />',
        f'  </g>',
        f'  <text x="0" y="8.5" text-anchor="middle" '
        f'style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{col};">{token}</text>',
    ]
    if sub:
        sub = html.escape(sub)
        parts.append(
            f'  <text x="0" y="25.5" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:9.2px;fill:{T_SUB0};">{sub}</text>'
        )
    parts.append("</g>")
    return "\n  ".join(parts)


def build(out_dir: Path = OUT_DIR) -> None:
    out_svg = out_dir / "subdivide.svg"
    out_png = out_dir / "subdivide.png"

    # ==================== START REGISTERS (L & R SOCKETS AT BOTTOM) ====================
    ACC_START = register_box(
        290, 96, 188, 68, SW0, F0, AMBER,
        "accumulated", "Ostinato", AMBER, T_SUB0, ft=14.8, fb=10.2
    )
    SOCK_L = socket_square(290, 153, 46, SW0, F1, AMBER, "L", AMBER, ft=15.5)

    IN_START = register_box(
        760, 96, 184, 68, SW0, F0, ROSE,
        "inbound", "factor R", ROSE, T_SUB0, ft=14.8, fb=10.2
    )
    SOCK_R = socket_square(760, 153, 46, SW0, F1, ROSE, "R", ROSE, ft=15.5)

    # ==================== EVALUATOR DIAMOND ====================
    V_COPRIME = evaluator_diamond(525, 226, 174, 114, SW1, F1, GOLD_R1, "coprime?", GOLD_R1, ft=13.8, sub="gcd = 1")

    # ==================== LEFT BRANCH: false -> keep accumulated ====================
    V_KEEP = verb_circle(290, 496, 42, SW1, F1, AMBER, "keep", AMBER, ft=14.0)

    # ==================== RIGHT VERTICAL SPINE: true -> lcm -> span -> fold -> accumulated ====================
    V_LCM = verb_circle(760, 392, 40, SW1, F1, SKY, "lcm", T_WHITE, ft=14.0)
    REG_SPAN = register_box(760, 496, 96, 44, SW2, F2, SLATE_R2, "span", "L × R", T_WHITE, T_SUB0, ft=12.6, fb=8.6, rx=2.5)
    V_FOLD = verb_circle(
        760, 608, 48, SW0, F0, SKY,
        "fold", T_WHITE, ft=15.0, sub="i % L, i % R", fb=8.8, loop_ring=True
    )
    ACC_NEW = register_box(
        760, 732, 192, 68, SW0, F0, EMERALD,
        "accumulated", "Ostinato", EMERALD, T_SUB0, ft=14.8, fb=10.2
    )

    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
<svg width="100%" height="100%" viewBox="0 0 1100 810" version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xml:space="preserve" style="fill-rule:evenodd;clip-rule:evenodd;stroke-linecap:round;stroke-linejoin:round;stroke-miterlimit:1.5;">
  <defs>
    <marker id="arr-ink" viewBox="0 0 10 10" refX="8.0" refY="5" markerWidth="6.0" markerHeight="6.0" orient="auto-start-reverse">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{INK}" />
    </marker>
    <marker id="arr-bus" viewBox="0 0 10 10" refX="7.5" refY="5" markerWidth="4.8" markerHeight="4.8" orient="auto-start-reverse">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{BUS_INK}" />
    </marker>
  </defs>

  <!-- Full-bleed edge-to-edge iso-lightness backdrop planes (no rounded rectangles) -->
  <rect x="0" y="0" width="1100" height="810" style="fill:{SAND_ZONE};" />
  <rect x="590" y="318" width="510" height="492" style="fill:{BLUE_ZONE};" />
  <rect x="590" y="0" width="510" height="318" style="fill:{ROSE_ZONE};" />

  <!-- Minimal title -->
  <text x="36" y="42" text-anchor="start" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-size:17.5px;font-weight:700;fill:{INK};">subdivide</text>

  <!-- Direct data buses (unobstructed straight lines) -->
  <!-- accumulated -> keep (vertical left spine) -->
  <line x1="230" y1="130" x2="274" y2="452" style="stroke:{BUS_INK};stroke-width:1.4px;stroke-dasharray:3,4;stroke-opacity:0.60;" marker-end="url(#arr-bus)" />
  <!-- accumulated -> fold (diagonal through open center) -->
  <line x1="354" y1="130" x2="714" y2="578" style="stroke:{BUS_INK};stroke-width:1.3px;stroke-dasharray:3,4;stroke-opacity:0.50;" marker-end="url(#arr-bus)" />
  <!-- inbound -> fold (clear right margin) -->
  <line x1="848" y1="130" x2="812" y2="574" style="stroke:{BUS_INK};stroke-width:1.3px;stroke-dasharray:3,4;stroke-opacity:0.55;" marker-end="url(#arr-bus)" />
  <!-- L -> lcm & R -> lcm -->
  <line x1="313" y1="176" x2="718" y2="376" style="stroke:{BUS_INK};stroke-width:1.2px;stroke-dasharray:3,4;stroke-opacity:0.46;" marker-end="url(#arr-bus)" />
  <line x1="760" y1="176" x2="760" y2="346" style="stroke:{BUS_INK};stroke-width:1.2px;stroke-dasharray:3,4;stroke-opacity:0.48;" marker-end="url(#arr-bus)" />

  <!-- Direct straight socket wires -> coprime? -->
  <line x1="313" y1="158" x2="458" y2="200" style="stroke:{INK};stroke-width:2.8px;" marker-end="url(#arr-ink)" />
  <line x1="737" y1="158" x2="592" y2="200" style="stroke:{INK};stroke-width:2.8px;" marker-end="url(#arr-ink)" />

  <!-- Direct coprime? -> false -> keep -> bottom-right accumulated -->
  <line x1="478" y1="254" x2="322" y2="462" style="stroke:{INK};stroke-width:3.2px;" marker-end="url(#arr-ink)" />
  <text x="386" y="346" text-anchor="end" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:9.0px;fill:{INK};">false</text>

  <line x1="326" y1="518" x2="660" y2="720" style="stroke:{INK};stroke-width:3.2px;" marker-end="url(#arr-ink)" />

  <!-- Direct coprime? -> true -> vertical chain (lcm -> span -> fold -> accumulated) -->
  <line x1="576" y1="258" x2="726" y2="366" style="stroke:{INK};stroke-width:3.2px;" marker-end="url(#arr-ink)" />
  <text x="668" y="302" text-anchor="start" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:9.0px;fill:{INK};">true</text>

  <line x1="760" y1="432" x2="760" y2="468" style="stroke:{INK};stroke-width:3.0px;" marker-end="url(#arr-ink)" />
  <line x1="760" y1="518" x2="760" y2="554" style="stroke:{INK};stroke-width:3.0px;" marker-end="url(#arr-ink)" />
  <line x1="760" y1="656" x2="760" y2="692" style="stroke:{INK};stroke-width:3.4px;" marker-end="url(#arr-ink)" />

  <!-- Verbatim Golden Ratio legend -->
  <text x="1076" y="794" text-anchor="end" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:8.4px;fill:rgb(51,65,85);">Golden Ratio Scale: Rank 0 (φ⁰ = 1.) · Rank 1 (φ⁻¹ = 0.62) · Rank 2 (φ⁻² = 0.38)</text>

  <!-- ================= NODES ================= -->
  {ACC_START}
  {SOCK_L}
  {IN_START}
  {SOCK_R}
  {V_COPRIME}
  {V_KEEP}
  {V_LCM}
  {REG_SPAN}
  {V_FOLD}
  {ACC_NEW}
</svg>
"""
    out_dir.mkdir(parents=True, exist_ok=True)
    out_svg.write_text(svg, encoding="utf-8")
    subprocess.check_call(
        ["rsvg-convert", "-w", "2200", "-h", "1620", str(out_svg), "-o", str(out_png)]
    )
    print(f"Wrote {out_svg} ({out_svg.stat().st_size} bytes)")
    print(f"Wrote {out_png} ({out_png.stat().st_size} bytes)")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Generate subdivide.svg and subdivide.png in the working directory.")
    p.add_argument("--out-dir", type=Path, default=Path.cwd(), help="Output directory (default: current working directory)")
    build(p.parse_args().out_dir)
