#!/usr/bin/env python3
"""Ostinato diagram generator (canonical 1-to-1 pair).

Outputs (overwritten in place in the current working directory, or --out-dir):
  - ostinato.svg
  - ostinato.png (2320x1580 raster)

Grounded in `git show 537cf23:lean/Core/Ostinato.lean`.
Guided by `logic graph.svg`: generous spacing, fewer lines, more shapes.
"""

import argparse
import html
import math
import subprocess
from pathlib import Path

OUT_DIR = Path.cwd()
OUT_SVG = OUT_DIR / "ostinato.svg"
OUT_PNG = OUT_DIR / "ostinato.png"

PHI = (1 + math.sqrt(5)) / 2
R0 = 1.0
R1 = 1.0 / PHI          # 0.618034
R2 = 1.0 / (PHI * PHI)  # 0.381966

# Golden-Ratio-calibrated CIELAB L* fills relative to iso-lightness zones (L* = 75.6):
#   Rank 0: rgb(11,17,32)    -> L* = 5.2   (ΔL* = 70.4, 1.000x)
#   Rank 1: rgb(60,77,99)    -> L* = 32.2  (ΔL* = 43.4, 0.617x ≈ φ⁻¹)
#   Rank 1 sat: rgb(70,86,108) -> L* = 36.1 (ΔL* = 39.6, 0.562x)
#   Rank 2: rgb(102,117,137) -> L* = 48.7  (ΔL* = 26.9, 0.382x ≈ φ⁻²)
F0 = "rgb(11,17,32)"
F1 = "rgb(60,77,99)"
F1_SAT = "rgb(70,86,108)"   # Slightly quieter satellites (I02, T12)
F2 = "rgb(102,117,137)"

# Iso-lightness zone backdrops (chroma-distinct in a*, b*; uniform ΔL* ≈ -8.8 vs BG)
BG = "rgb(209,211,212)"         # L* = 84.4  a* = -0.5  b* = -0.7
BLUE_ZONE = "rgb(144,193,221)"  # L* = 75.6  a* = -9.3  b* = -19.1
SAND_ZONE = "rgb(198,185,159)"  # L* = 75.6  a* = +0.4  b* = +14.9
ROSE_ZONE = "rgb(211,178,188)"  # L* = 75.7  a* = +13.5 b* = -0.6

INK = "rgb(11,17,32)"
MUTED_INK = "rgb(51,65,85)"
AMBER = "rgb(252,211,77)"       # Principal state / loop return
SKY = "rgb(125,211,252)"        # Fold / tiling / normalization
EMERALD = "rgb(110,231,183)"    # Result state
ROSE = "rgb(253,164,175)"       # Incoming factor / Obs. 7
GOLD_R1 = "rgb(253,224,71)"     # Filter stages
SLATE_R2 = "rgb(148,163,184)"   # Rank 2 micro-borders

T_WHITE = "rgb(248,250,252)"
T_LIGHT = "rgb(226,232,240)"
T_SUB0 = "rgb(191,203,218)"
T_SUB1 = "rgb(214,224,235)"
T_SUB2 = "rgb(232,238,244)"

SW0 = 3.60
SW1 = round(SW0 * R1, 2)  # 2.22
SW2 = round(SW0 * R2, 2)  # 1.38

FT0, FB0, FS0 = 17.5, 11.2, 9.0
FT1, FB1, FS1 = round(FT0 * R1, 1), round(FB0 * R1 + 1.4, 1), round(FS0 * R1 + 1.4, 1)
FT2, FB2, FS2 = round(FT0 * R2 + 1.4, 1), round(FB0 * R2 + 2.2, 1), round(FS0 * R2 + 2.2, 1)


def rect_card(
    cx, cy, w, h, rx, sw, fill, stroke,
    title, sub1, sub2, slug, ft, fb, fs,
    title_col, sub1_col, sub2_col, opacity=1.0, stack=False, stack_count=2, stroke_opacity=1.0
):
    title = html.escape(title)
    sub1 = html.escape(sub1) if sub1 else ""
    sub2 = html.escape(sub2) if sub2 else ""
    slug = html.escape(slug)
    x = cx - w / 2
    y = cy - h / 2
    parts = [f'<g transform="translate({x:.1f},{y:.1f})" opacity="{opacity}">']
    if stack:
        for i in range(stack_count, 0, -1):
            parts.append(
                f'  <rect x="{-i*4.5}" y="{i*4.5}" width="{w:.1f}" height="{h:.1f}" rx="{rx:.1f}" '
                f'style="fill:{fill};stroke:{stroke};stroke-width:{max(1.0, sw*0.64):.2f}px;stroke-opacity:{stroke_opacity*0.72:.2f};" />'
            )
    parts.append(
        f'  <rect x="0" y="0" width="{w:.1f}" height="{h:.1f}" rx="{rx:.1f}" '
        f'style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;stroke-opacity:{stroke_opacity:.2f};" />'
    )
    if sub2:
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.30:.1f}" text-anchor="middle" '
            f'style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>'
        )
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.54:.1f}" text-anchor="middle" '
            f'style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub1_col};">{sub1}</text>'
        )
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.74:.1f}" text-anchor="middle" '
            f'style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub2_col};">{sub2}</text>'
        )
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.91:.1f}" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub2_col};fill-opacity:0.65;">{slug}</text>'
        )
    elif sub1:
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.39:.1f}" text-anchor="middle" '
            f'style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>'
        )
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.67:.1f}" text-anchor="middle" '
            f'style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub1_col};">{sub1}</text>'
        )
        parts.append(
            f'  <text x="{w/2:.1f}" y="{h*0.90:.1f}" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub2_col};fill-opacity:0.68;">{slug}</text>'
        )
    parts.append("</g>")
    return "\n  ".join(parts)


def diamond_node(cx, cy, w, h, sw, fill, stroke, title, sub1, sub2, slug, ft, fb, fs, title_col, sub_col, opacity=1.0):
    title = html.escape(title)
    sub1 = html.escape(sub1) if sub1 else ""
    sub2 = html.escape(sub2) if sub2 else ""
    slug = html.escape(slug)
    rx, ry = w / 2, h / 2
    lines = [
        f'<g transform="translate({cx:.1f},{cy:.1f})" opacity="{opacity}">',
        f'  <polygon points="0,{-ry:.1f} {rx:.1f},0 0,{ry:.1f} {-rx:.1f},0" style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;" />',
    ]
    if sub2:
        lines.append(f'  <text x="0" y="{-ry*0.24:.1f}" text-anchor="middle" style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>')
        lines.append(f'  <text x="0" y="{ry*0.09:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub1}</text>')
        lines.append(f'  <text x="0" y="{ry*0.36:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub2}</text>')
        lines.append(f'  <text x="0" y="{ry*0.72:.1f}" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub_col};fill-opacity:0.68;">{slug}</text>')
    elif sub1:
        lines.append(f'  <text x="0" y="-3.0" text-anchor="middle" style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>')
        lines.append(f'  <text x="0" y="9.0" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub1}</text>')
        lines.append(f'  <text x="0" y="{ry*0.72:.1f}" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub_col};fill-opacity:0.68;">{slug}</text>')
    else:
        lines.append(f'  <text x="0" y="1.0" text-anchor="middle" style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>')
        lines.append(f'  <text x="0" y="{ry*0.60:.1f}" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub_col};fill-opacity:0.68;">{slug}</text>')
    lines.append("</g>")
    return "\n  ".join(lines)


def circle_node(
    cx, cy, r, sw, fill, stroke,
    title, sub1, sub2, sub3, slug,
    ft, fb, fs, title_col, sub_col,
    stack=False, stack_count=2, stroke_opacity=1.0
):
    title = html.escape(title)
    sub1 = html.escape(sub1) if sub1 else ""
    sub2 = html.escape(sub2) if sub2 else ""
    sub3 = html.escape(sub3) if sub3 else ""
    slug = html.escape(slug)
    lines = [f'<g transform="translate({cx:.1f},{cy:.1f})">']
    if stack:
        for i in range(stack_count, 0, -1):
            lines.append(
                f'  <circle cx="{-i*4.5:.1f}" cy="{i*4.5:.1f}" r="{r:.1f}" '
                f'style="fill:{fill};stroke:{stroke};stroke-width:{max(1.0, sw*0.64):.2f}px;stroke-opacity:{stroke_opacity*0.72:.2f};" />'
            )
    lines.append(
        f'  <circle cx="0" cy="0" r="{r:.1f}" '
        f'style="fill:{fill};stroke:{stroke};stroke-width:{sw:.2f}px;stroke-opacity:{stroke_opacity:.2f};" />'
    )
    if sub3:
        # 4-line + slug layout (used for circular Rank 0 Beat.fold)
        lines.append(f'  <text x="0" y="{-r*0.44:.1f}" text-anchor="middle" style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>')
        lines.append(f'  <text x="0" y="{-r*0.10:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub1}</text>')
        lines.append(f'  <text x="0" y="{r*0.17:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub2}</text>')
        lines.append(f'  <text x="0" y="{r*0.42:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub3}</text>')
        lines.append(f'  <text x="0" y="{r*0.72:.1f}" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub_col};fill-opacity:0.68;">{slug}</text>')
    elif sub2:
        lines.append(f'  <text x="0" y="{-r*0.26:.1f}" text-anchor="middle" style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>')
        lines.append(f'  <text x="0" y="{r*0.04:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub1}</text>')
        lines.append(f'  <text x="0" y="{r*0.30:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub2}</text>')
        lines.append(f'  <text x="0" y="{r*0.64:.1f}" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub_col};fill-opacity:0.68;">{slug}</text>')
    elif sub1:
        lines.append(f'  <text x="0" y="{-r*0.14:.1f}" text-anchor="middle" style="font-family:\'Arial-BoldMT\',\'Arial\',sans-serif;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{title}</text>')
        lines.append(f'  <text x="0" y="{r*0.20:.1f}" text-anchor="middle" style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{sub1}</text>')
        lines.append(f'  <text x="0" y="{r*0.60:.1f}" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-size:{fs:.1f}px;fill:{sub_col};fill-opacity:0.68;">{slug}</text>')
    lines.append("</g>")
    return "\n  ".join(lines)


def chain_plate_d(length, cap_r, waist_r):
    """Machined figure-8 roller-chain side plate centered between (0, 0) and (length, 0)."""
    mid = length * 0.5
    q = length * 0.24
    return (
        f"M 0 {-cap_r:.2f} "
        f"C {q:.2f} {-cap_r:.2f}, {mid-q:.2f} {-waist_r:.2f}, {mid:.2f} {-waist_r:.2f} "
        f"C {mid+q:.2f} {-waist_r:.2f}, {length-q:.2f} {-cap_r:.2f}, {length:.2f} {-cap_r:.2f} "
        f"A {cap_r:.2f} {cap_r:.2f} 0 0 1 {length:.2f} {cap_r:.2f} "
        f"C {length-q:.2f} {cap_r:.2f}, {mid+q:.2f} {waist_r:.2f}, {mid:.2f} {waist_r:.2f} "
        f"C {mid-q:.2f} {waist_r:.2f}, {q:.2f} {cap_r:.2f}, 0 {cap_r:.2f} "
        f"A {cap_r:.2f} {cap_r:.2f} 0 0 1 0 {-cap_r:.2f} Z"
    )


class ChainPath:
    """Closed anti-clockwise tangent path wrapping front chainring (left) and rear cog (right)."""

    def __init__(self, cx1, cy1, r1, cx2, cy2, r2):
        self.cx1, self.cy1, self.r1 = cx1, cy1, r1
        self.cx2, self.cy2, self.r2 = cx2, cy2, r2
        d = cx2 - cx1
        self.alpha = math.asin((r1 - r2) / d)
        ca, sa = math.cos(self.alpha), math.sin(self.alpha)
        self.t1 = (cx1 + r1 * sa, cy1 - r1 * ca)
        self.t2 = (cx2 + r2 * sa, cy2 - r2 * ca)
        self.b1 = (cx1 + r1 * sa, cy1 + r1 * ca)
        self.b2 = (cx2 + r2 * sa, cy2 + r2 * ca)
        self.l_top = math.hypot(self.t1[0] - self.t2[0], self.t1[1] - self.t2[1])
        self.a_l_start = -math.pi / 2 + self.alpha
        self.a_l_sweep = -(math.pi + 2 * self.alpha)
        self.l_left = r1 * abs(self.a_l_sweep)
        self.l_bot = math.hypot(self.b2[0] - self.b1[0], self.b2[1] - self.b1[1])
        self.a_r_start = math.pi / 2 - self.alpha
        self.a_r_sweep = -(math.pi - 2 * self.alpha)
        self.l_right = r2 * abs(self.a_r_sweep)
        self.total = self.l_top + self.l_left + self.l_bot + self.l_right

    def sample(self, s):
        s %= self.total
        if s < self.l_top:
            u = s / self.l_top
            x = self.t2[0] + u * (self.t1[0] - self.t2[0])
            y = self.t2[1] + u * (self.t1[1] - self.t2[1])
            return x, y, math.atan2(self.t1[1] - self.t2[1], self.t1[0] - self.t2[0])
        s -= self.l_top
        if s < self.l_left:
            u = s / self.l_left
            a = self.a_l_start + u * self.a_l_sweep
            return self.cx1 + self.r1 * math.cos(a), self.cy1 + self.r1 * math.sin(a), a - math.pi / 2
        s -= self.l_left
        if s < self.l_bot:
            u = s / self.l_bot
            x = self.b1[0] + u * (self.b2[0] - self.b1[0])
            y = self.b1[1] + u * (self.b2[1] - self.b1[1])
            return x, y, math.atan2(self.b2[1] - self.b1[1], self.b2[0] - self.b1[0])
        s -= self.l_bot
        u = s / self.l_right
        a = self.a_r_start + u * self.a_r_sweep
        return self.cx2 + self.r2 * math.cos(a), self.cy2 + self.r2 * math.sin(a), a - math.pi / 2

    def render_links(self, n_links):
        """Render alternating inner/outer 3-shape metallic links along the closed chain path."""
        assert n_links % 2 == 0
        pitch = self.total / n_links
        d_in = chain_plate_d(pitch, cap_r=6.4, waist_r=4.6)
        d_out = chain_plate_d(pitch, cap_r=7.5, waist_r=5.4)
        joints = [self.sample(k * pitch) for k in range(n_links)]
        inner_parts, outer_parts, roller_parts, pin_parts = [], [], [], []
        for k in range(n_links):
            x0, y0, _ = joints[k]
            x1, y1, _ = joints[(k + 1) % n_links]
            ang_deg = math.degrees(math.atan2(y1 - y0, x1 - x0))
            seg_len = math.hypot(x1 - x0, y1 - y0)
            sx = seg_len / pitch
            tf = f"translate({x0:.2f},{y0:.2f}) rotate({ang_deg:.2f}) scale({sx:.4f},1)"
            if k % 2 == 0:
                inner_parts.append(
                    f'<path d="{d_in}" transform="{tf}" '
                    f'style="fill:url(#grad-plate-in);stroke:rgb(30,41,59);stroke-width:0.75px;stroke-opacity:0.55;" />'
                )
            else:
                outer_parts.append(
                    f'<path d="{d_out}" transform="{tf}" '
                    f'style="fill:url(#grad-plate-out);stroke:rgb(15,23,42);stroke-width:0.85px;stroke-opacity:0.65;" />'
                )
        for x, y, _ in joints:
            roller_parts.append(
                f'<circle cx="{x:.2f}" cy="{y:.2f}" r="5.0" '
                f'style="fill:url(#grad-roller);stroke:rgb(15,23,42);stroke-width:0.6px;stroke-opacity:0.50;" />'
            )
            pin_parts.append(
                f'<circle cx="{x:.2f}" cy="{y:.2f}" r="2.35" '
                f'style="fill:url(#grad-pin);stroke:rgb(15,23,42);stroke-width:0.45px;stroke-opacity:0.65;" />'
            )
        return (
            '<g id="chain-links">\n    '
            + "\n    ".join(inner_parts)
            + "\n    "
            + "\n    ".join(outer_parts)
            + "\n    "
            + "\n    ".join(roller_parts)
            + "\n    "
            + "\n    ".join(pin_parts)
            + "\n  </g>"
        )


def tangent_hull_path(cx1, cy1, R, cx2, cy2, r):
    """Exact SVG path wrapping two circles (big left chainring, small right cog)."""
    dx = cx2 - cx1
    sin_t = (R - r) / dx
    cos_t = math.sqrt(max(0.0, 1.0 - sin_t * sin_t))
    t1x, t1y = cx1 + R * sin_t, cy1 - R * cos_t
    t2x, t2y = cx2 + r * sin_t, cy2 - r * cos_t
    b1x, b1y = cx1 + R * sin_t, cy1 + R * cos_t
    b2x, b2y = cx2 + r * sin_t, cy2 + r * cos_t
    return (
        f"M {t1x:.1f} {t1y:.1f} "
        f"A {R:.1f} {R:.1f} 0 1 0 {b1x:.1f} {b1y:.1f} "
        f"L {b2x:.1f} {b2y:.1f} "
        f"A {r:.1f} {r:.1f} 0 1 0 {t2x:.1f} {t2y:.1f} Z"
    )


def gear_path(cx, cy, r_root, r_tip, teeth):
    """Clean trapezoidal gear-tooth silhouette (subtle background watermark)."""
    pts = []
    step = 2.0 * math.pi / teeth
    for k in range(teeth):
        a0 = k * step
        for frac, rad in ((0.00, r_root), (0.20, r_root), (0.34, r_tip), (0.66, r_tip), (0.80, r_root)):
            a = a0 + frac * step
            pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    d = [f"M {pts[0][0]:.1f} {pts[0][1]:.1f}"] + [f"L {x:.1f} {y:.1f}" for x, y in pts[1:]]
    d.append("Z")
    return " ".join(d)


def build(out_dir: Path = OUT_DIR) -> None:
    out_svg = out_dir / "ostinato.svg"
    out_png = out_dir / "ostinato.png"

    # ==================== DRIVETRAIN & PARAMETRIC CHAIN PATH ====================
    # Symmetrically centered on 1160px canvas (L margin = R margin = 112px).
    HUB_L_X, HUB_L_Y, HULL_R = 386.0, 360.0, 276.0   # left x=110, y=[84, 636]
    HUB_R_X, HUB_R_Y, HULL_r = 850.0, 360.0, 200.0   # right x=1050, y=[160, 560]
    HULL_D = tangent_hull_path(HUB_L_X, HUB_L_Y, HULL_R, HUB_R_X, HUB_R_Y, HULL_r)
    CHAIN_RING_D = gear_path(HUB_L_X, HUB_L_Y, 186.0, 198.0, 30)   # 30 teeth echoes T5 = 2·3·5
    REAR_COG_D = gear_path(HUB_R_X, HUB_R_Y, 120.0, 130.0, 18)     # smaller rear cassette

    chain = ChainPath(HUB_L_X, HUB_L_Y, 192.0, HUB_R_X, HUB_R_Y, 126.0)
    CHAIN_LINKS_SVG = chain.render_links(n_links=72)
    link_pitch = chain.total / 72.0

    # Nodes populated directly along exact arc-length stations of the anti-clockwise chain path
    def pt(frac):
        x, y, _ = chain.sample(frac * chain.total)
        return x, y

    p_o01 = pt(0.042)
    p_d03 = pt(0.145)
    p_c06 = pt(0.220)
    p_unit = pt(0.295)
    p_s07 = pt(0.375)
    p_z08 = pt(0.452)
    p_f09 = pt(0.542)
    p_n11 = pt(0.675)
    p_onext = pt(0.778)
    p_loop = pt(0.908)

    # Subtle 5-arm spider spokes radiating from behind circular I02 & 6 spokes on rear cog
    spider_lines = []
    for k in range(5):
        a = math.radians(-90 + k * 72)
        x0, y0 = HUB_L_X + 70 * math.cos(a), HUB_L_Y + 70 * math.sin(a)
        x1, y1 = HUB_L_X + 168 * math.cos(a), HUB_L_Y + 168 * math.sin(a)
        spider_lines.append(f'<line x1="{x0:.1f}" y1="{y0:.1f}" x2="{x1:.1f}" y2="{y1:.1f}" style="stroke:{INK};stroke-width:6.0px;stroke-opacity:0.075;" />')
    cog_spokes = []
    for k in range(6):
        a = math.radians(k * 60)
        x0, y0 = HUB_R_X + 16 * math.cos(a), HUB_R_Y + 16 * math.sin(a)
        x1, y1 = HUB_R_X + 108 * math.cos(a), HUB_R_Y + 108 * math.sin(a)
        cog_spokes.append(f'<line x1="{x0:.1f}" y1="{y0:.1f}" x2="{x1:.1f}" y2="{y1:.1f}" style="stroke:{INK};stroke-width:3.5px;stroke-opacity:0.075;" />')

    # Directional chevron markers placed strictly on the chain between consecutive stations
    def chain_dir_arrow(frac):
        x, y, ang = chain.sample(frac * chain.total)
        deg = math.degrees(ang)
        return (
            f'<polygon points="6.5,0 -4.5,-5.0 -2.2,0 -4.5,5.0" '
            f'transform="translate({x:.1f},{y:.1f}) rotate({deg:.1f})" '
            f'style="fill:{INK};fill-opacity:0.86;stroke:{BG};stroke-width:0.8px;stroke-opacity:0.55;" />'
        )

    dir_arrows = "\n    ".join(chain_dir_arrow(f) for f in (0.105, 0.184, 0.258, 0.338, 0.414, 0.494, 0.614, 0.722, 0.855, 0.962))

    # ==================== RANK 0: Primary anchors (no "RANK 0" suffix) ====================
    # Nouns remain rounded cards; Beat.fold verb is circular with survivor on its own line.
    O01 = rect_card(
        p_o01[0], p_o01[1], 204, 84, 20, SW0, F0, AMBER,
        "object : Ostinato", "beats : List Beat (l > 0)", "period = l · gapCount", "O01",
        FT0, FB0, FS0, AMBER, T_WHITE, T_SUB0
    )
    F09 = circle_node(
        p_f09[0], p_f09[1], 68, SW0, F0, SKY,
        "Beat.fold", "object[i%l] ⊕ unit[i%r]", "shadow: ⋃ hit", "survivor: ⋂ rest", "F09",
        FT0 * 0.96, FB0 * 0.90, FS0, T_WHITE, T_WHITE, stack=True, stack_count=2
    )
    ONEXT = rect_card(
        p_onext[0], p_onext[1], 204, 84, 20, SW0, F0, EMERALD,
        "result : Ostinato", "obs6 (d∣L): L−1 rest, L hit", "rank = max(prev, in.period)", "O_NEXT",
        FT0, FB0, FS0, EMERALD, T_WHITE, T_SUB0
    )

    # ==================== RANK 1: Circular verbs + noun UNIT + guard diamond ====================
    STEP = circle_node(
        p_loop[0], p_loop[1], 48, SW1, F1, AMBER,
        "next", "foldLeft", "2 → ∞", None, "LOOP",
        FT1 * 1.02, FB1 * 0.94, FS1 * 0.92, AMBER, T_WHITE
    )
    D03 = circle_node(
        p_d03[0], p_d03[1], 43, SW1, F1, GOLD_R1,
        "Factor d", "l%d=0 ∧ r%d=0", "2 ≤ d < r", None, "D03",
        FT1 * 0.96, FB1 * 0.88, FS1 * 0.90, GOLD_R1, T_LIGHT
    )
    C06 = diamond_node(
        p_c06[0], p_c06[1], 138, 82, SW1, F1, GOLD_R1,
        "covers?", "part ∧ cof ∧", "(pure ∨ in)", "C06",
        FT1 * 0.96, FB1 * 0.90, FS1 * 0.88, GOLD_R1, T_LIGHT
    )
    UNIT = rect_card(
        p_unit[0], p_unit[1], 122, 54, 14, SW1, F1, GOLD_R1,
        "unit : Ostinato", "factor d ∨ incoming", None, "UNIT · r=unit.p",
        FT1, FB1, FS1, GOLD_R1, T_LIGHT, T_SUB1
    )
    S07 = circle_node(
        p_s07[0], p_s07[1], 44, SW1, F1, SKY,
        "Span", "lcm(l, r)", "subs = span/l", None, "S07",
        FT1 * 0.98, FB1 * 0.88, FS1 * 0.92, T_WHITE, T_LIGHT
    )
    Z08 = circle_node(
        p_z08[0], p_z08[1], 44, SW1, F1, GOLD_R1,
        "Enum", "0 .. i ..", "span − 1", None, "Z08",
        FT1 * 0.98, FB1 * 0.90, FS1 * 0.92, GOLD_R1, T_LIGHT
    )
    N11 = circle_node(
        p_n11[0], p_n11[1], 45, SW1, F1, SKY,
        "fromCycle", "min p ∣ span", "take p", None, "N11",
        FT1 * 0.92, FB1 * 0.88, FS1 * 0.92, T_WHITE, T_LIGHT
    )

    # Satellites: circular incoming over front axle hub; Obs. 7 corollary below
    I02 = circle_node(
        HUB_L_X, HUB_L_Y, 56, 1.85, F1_SAT, ROSE,
        "incoming", "r = period", "pure: factor(r)", None, "I02",
        FT1 * 1.00, FB1 * 0.88, FS1 * 0.96, ROSE, T_WHITE, stroke_opacity=0.88
    )
    T12 = rect_card(
        704, 712, 192, 50, 12, 1.80, F1_SAT, ROSE,
        "Transmittance ρ(ps)", "∏(1−1/p) = open/L > 0", None, "T12 · cov < 1",
        FT1 * 0.98, FB1 * 0.95, FS1 * 0.95, T_WHITE, T_LIGHT, T_SUB1, stroke_opacity=0.86
    )

    # ==================== RANK 2: Micro-details tucked beside owning shapes ====================
    P05 = rect_card(
        502, 276, 152, 42, 10, SW2, F2, SLATE_R2,
        "least d · q = r/d", "part=factor d · cof=factor q", None, "B04 · P05 · 1<d,q",
        FT2 * 0.90, FB2 * 0.86, FS2 * 0.82, T_WHITE, T_SUB2, T_SUB2, opacity=0.95
    )
    T10 = rect_card(
        526, 444, 126, 44, 10, SW2, F2, SLATE_R2,
        "FoldStats", "subs · created · filled", None, "T10 · netGaps : ℤ",
        FT2 * 0.98, FB2 * 0.84, FS2 * 0.84, T_WHITE, T_SUB2, T_SUB2, opacity=0.95
    )
    W13 = rect_card(
        472, 712, 180, 46, 10, SW2, F2, SLATE_R2,
        "Antipodal L±1", "primes ps, L≥3: minFac ∉ ps", None, "W13 · obs7_next_prime",
        FT2 * 0.95, FB2 * 0.86, FS2 * 0.84, T_WHITE, T_SUB2, T_SUB2, opacity=0.95
    )

    # Magnified individual chain link inset (3 shapes + gradients: plate, roller, pin)
    LINK_VIEW_PLATE_D = chain_plate_d(86.0, cap_r=20.0, waist_r=14.4)

    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
<svg width="100%" height="100%" viewBox="0 0 1160 790" version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xml:space="preserve" style="fill-rule:evenodd;clip-rule:evenodd;stroke-linecap:round;stroke-linejoin:round;stroke-miterlimit:1.5;">
  <defs>
    <marker id="arr-ink" viewBox="0 0 10 10" refX="8.0" refY="5" markerWidth="6.0" markerHeight="6.0" orient="auto-start-reverse">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{INK}" />
    </marker>
    <marker id="arr-muted" viewBox="0 0 10 10" refX="8.0" refY="5" markerWidth="5.4" markerHeight="5.4" orient="auto-start-reverse">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{MUTED_INK}" />
    </marker>
    <marker id="arr-hub" viewBox="0 0 10 10" refX="7.5" refY="5" markerWidth="5.2" markerHeight="5.2" orient="auto-start-reverse">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{INK}" fill-opacity="0.32" />
    </marker>

    <!-- Anisotropic & reflective metallic gradients (3-shape semi-photorealistic link) -->
    <linearGradient id="grad-plate-out" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="rgb(104,116,130)" />
      <stop offset="28%" stop-color="rgb(180,190,200)" />
      <stop offset="52%" stop-color="rgb(116,128,142)" />
      <stop offset="84%" stop-color="rgb(78,90,104)" />
      <stop offset="100%" stop-color="rgb(98,110,124)" />
    </linearGradient>
    <linearGradient id="grad-plate-in" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="rgb(70,80,94)" />
      <stop offset="32%" stop-color="rgb(122,134,146)" />
      <stop offset="68%" stop-color="rgb(68,78,92)" />
      <stop offset="100%" stop-color="rgb(52,62,76)" />
    </linearGradient>
    <radialGradient id="grad-roller" cx="35%" cy="30%" r="68%" fx="33%" fy="28%">
      <stop offset="0%" stop-color="rgb(232,238,244)" />
      <stop offset="38%" stop-color="rgb(144,156,168)" />
      <stop offset="76%" stop-color="rgb(72,82,96)" />
      <stop offset="100%" stop-color="rgb(38,46,58)" />
    </radialGradient>
    <radialGradient id="grad-pin" cx="38%" cy="32%" r="62%" fx="36%" fy="30%">
      <stop offset="0%" stop-color="rgb(196,204,214)" />
      <stop offset="46%" stop-color="rgb(84,94,108)" />
      <stop offset="100%" stop-color="rgb(26,34,46)" />
    </radialGradient>
  </defs>

  <!-- Opaque neutral backdrop (L* = 84.4, matches logic graph.svg) -->
  <rect x="0" y="0" width="1160" height="790" style="fill:{BG};" />

  <!-- ================= ISO-LIGHTNESS DRIVETRAIN & ZONE SHAPES ================= -->
  <!-- Tapered chain-case hull: big front chainring (left) + smaller rear cog (right) -->
  <path d="{HULL_D}" style="fill:{BLUE_ZONE};stroke:rgb(71,85,105);stroke-width:1.1px;stroke-opacity:0.22;" />

  <!-- Upper-chain filter pocket (decomposeRightPair, iso-L* = 75.6) -->
  <rect x="362" y="122" width="286" height="186" rx="44" style="fill:{SAND_ZONE};stroke:rgb(71,85,105);stroke-width:1.0px;stroke-opacity:0.20;" />

  <!-- Subtle gears & spokes beneath the metallic roller chain -->
  <g>
    <path d="{CHAIN_RING_D}" style="fill:none;stroke:{INK};stroke-width:1.4px;stroke-opacity:0.13;" />
    <circle cx="{HUB_L_X:.1f}" cy="{HUB_L_Y:.1f}" r="168" style="fill:none;stroke:{INK};stroke-width:1.8px;stroke-opacity:0.09;" />
    {''.join(spider_lines)}
    <!-- Iso-lightness rose halo underneath circular incoming node (I02 over front axle) -->
    <circle cx="{HUB_L_X:.1f}" cy="{HUB_L_Y:.1f}" r="68" style="fill:{ROSE_ZONE};stroke:rgb(71,85,105);stroke-width:1.0px;stroke-opacity:0.22;" />
    <path d="M {HUB_L_X+68:.1f} {HUB_L_Y-42:.1f} A 80 80 0 0 0 {HUB_L_X-78:.1f} {HUB_L_Y-18:.1f}" style="fill:none;stroke:{INK};stroke-width:1.6px;stroke-opacity:0.24;" marker-end="url(#arr-hub)" />
    <path d="{REAR_COG_D}" style="fill:none;stroke:{INK};stroke-width:1.4px;stroke-opacity:0.13;" />
    <circle cx="{HUB_R_X:.1f}" cy="{HUB_R_Y:.1f}" r="108" style="fill:none;stroke:{INK};stroke-width:1.5px;stroke-opacity:0.09;" />
    {''.join(cog_spokes)}
    <circle cx="{HUB_R_X:.1f}" cy="{HUB_R_Y:.1f}" r="16" style="fill:{BLUE_ZONE};stroke:{INK};stroke-width:1.8px;stroke-opacity:0.18;" />
    <circle cx="{HUB_R_X:.1f}" cy="{HUB_R_Y:.1f}" r="5.5" style="fill:{INK};fill-opacity:0.20;" />
  </g>

  <!-- Subdivided 72-link metallic roller chain (3 shapes + gradients per link) -->
  {CHAIN_LINKS_SVG}

  <!-- Anti-clockwise directional chevrons on the chain between stations -->
  <g id="chain-direction">
    {dir_arrows}
  </g>

  <!-- Subordinate bottom corollary chamber (Obs. 7, iso-L* = 75.7) -->
  <rect x="360" y="662" width="464" height="88" rx="34" style="fill:{ROSE_ZONE};stroke:rgb(71,85,105);stroke-width:1.0px;stroke-opacity:0.20;" />

  <!-- Magnified Link View inset (quiet bottom-left reference showing the 3 link shapes) -->
  <g transform="translate(52,664)">
    <rect x="0" y="0" width="234" height="86" rx="22" style="fill:rgb(198,202,206);stroke:rgb(71,85,105);stroke-width:1.0px;stroke-opacity:0.24;" />
    <text x="117" y="18" text-anchor="middle" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-size:9.8px;font-weight:700;fill:rgb(30,41,59);">Link View · 72 links (pitch {link_pitch:.1f} px)</text>
    <g transform="translate(74,47)">
      <path d="{LINK_VIEW_PLATE_D}" style="fill:url(#grad-plate-out);stroke:rgb(15,23,42);stroke-width:1.0px;stroke-opacity:0.65;" />
      <circle cx="0" cy="0" r="13.5" style="fill:url(#grad-roller);stroke:rgb(15,23,42);stroke-width:0.8px;stroke-opacity:0.52;" />
      <circle cx="0" cy="0" r="6.3" style="fill:url(#grad-pin);stroke:rgb(15,23,42);stroke-width:0.6px;stroke-opacity:0.68;" />
      <circle cx="86" cy="0" r="13.5" style="fill:url(#grad-roller);stroke:rgb(15,23,42);stroke-width:0.8px;stroke-opacity:0.52;" />
      <circle cx="86" cy="0" r="6.3" style="fill:url(#grad-pin);stroke:rgb(15,23,42);stroke-width:0.6px;stroke-opacity:0.68;" />
    </g>
    <text x="44" y="77" text-anchor="middle" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:7.6px;fill:rgb(51,65,85);">pin</text>
    <text x="117" y="77" text-anchor="middle" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:7.6px;fill:rgb(51,65,85);">plate (aniso)</text>
    <text x="190" y="77" text-anchor="middle" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:7.6px;fill:rgb(51,65,85);">roller (spec)</text>
    <line x1="56" y1="73" x2="72" y2="52" style="stroke:rgb(71,85,105);stroke-width:0.7px;stroke-opacity:0.55;" />
    <line x1="117" y1="68" x2="117" y2="61" style="stroke:rgb(71,85,105);stroke-width:0.7px;stroke-opacity:0.55;" />
    <line x1="178" y1="73" x2="167" y2="59" style="stroke:rgb(71,85,105);stroke-width:0.7px;stroke-opacity:0.55;" />
  </g>

  <!-- Zone Titles (physically proximate to owning shapes) -->
  <text x="794" y="160" text-anchor="middle" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-size:14.0px;font-weight:700;fill:{INK};">Principal Loop · Ostinato.foldLeft</text>
  <text x="580" y="144" text-anchor="middle" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-size:11.0px;font-weight:700;fill:rgb(30,41,59);">decomposeRightPair</text>
  <text x="592" y="679" text-anchor="middle" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-size:10.4px;font-weight:700;fill:rgb(30,41,59);">Obs. 7 — Non-Exhaustion (∀p ∈ ps, p ≥ 2)</text>

  <!-- Quiet central courtyard label between front axle hub and rear cog -->
  <text x="648" y="352" text-anchor="middle" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-size:11.8px;font-weight:700;fill:{INK};fill-opacity:0.42;">foldLeft : Ostinato → Ostinato → Ostinato × FoldStats</text>
  <text x="648" y="374" text-anchor="middle" style="font-family:'ArialMT','Arial',sans-serif;font-size:10.2px;fill:{INK};fill-opacity:0.36;">anti-clockwise · span = lcm(l, r) · r = unit.period</text>

  <!-- ================= SHORT INTERIOR & TELEMETRY CONNECTORS ================= -->
  <!-- Subtle labels flanking the chain segments -->
  <text x="668" y="196" text-anchor="middle" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:8.4px;fill:{INK};">period l</text>
  <text x="366" y="148" text-anchor="middle" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:8.2px;fill:{INK};">split</text>
  <text x="248" y="502" text-anchor="end" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:9.0px;fill:{INK};">i</text>
  <text x="484" y="516" text-anchor="middle" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:8.4px;fill:{INK};">rawBeats</text>

  <!-- Interior hub feeds from circular I02 directly to UNIT & D03 -->
  <path d="M 358 311 L 315 224" style="fill:none;stroke:{INK};stroke-width:2.3px;" marker-end="url(#arr-ink)" />
  <text x="322" y="276" text-anchor="end" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:8.2px;fill:{INK};">continue</text>
  <text x="342" y="264" text-anchor="start" style="font-family:'ArialMT','Arial',sans-serif;font-size:7.6px;fill:rgb(30,41,59);">none</text>

  <path d="M 434 334 C 520 326, 616 314, 614 244" style="fill:none;stroke:{MUTED_INK};stroke-width:1.6px;stroke-dasharray:3,4;" marker-end="url(#arr-muted)" />
  <text x="588" y="324" text-anchor="start" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:8.2px;fill:rgb(30,41,59);">period r</text>

  <!-- Clean tap from D03 into P05 -->
  <path d="M 562 238 L 544 253" style="fill:none;stroke:{MUTED_INK};stroke-width:1.3px;stroke-dasharray:2,3;" marker-end="url(#arr-muted)" />

  <!-- Quiet telemetry taps (FoldStats + Obs. 7) -->
  <path d="M 406 516 L 474 468" style="fill:none;stroke:{MUTED_INK};stroke-width:1.3px;stroke-dasharray:2,3;" marker-end="url(#arr-muted)" />

  <path d="M 840 543 L 840 712 L 806 712" style="fill:none;stroke:{MUTED_INK};stroke-width:1.8px;stroke-dasharray:3,4;" marker-end="url(#arr-ink)" />
  <text x="852" y="642" text-anchor="start" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-size:8.6px;fill:rgb(30,41,59);">open &amp; L</text>
  <path d="M 608 712 L 567 712" style="fill:none;stroke:{MUTED_INK};stroke-width:1.4px;stroke-dasharray:2,3.5;" marker-end="url(#arr-muted)" />

  <!-- Exact redline Golden Ratio legend -->
  <text x="1128" y="772" text-anchor="end" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:8.8px;fill:rgb(51,65,85);">Golden Ratio Scale: Rank 0 (φ⁰ = 1.) · Rank 1 (φ⁻¹ = 0.62) · Rank 2 (φ⁻² = 0.38)</text>

  <!-- ================= NODES BY RANK ================= -->
  {O01}
  {F09}
  {ONEXT}
  {STEP}
  {D03}
  {C06}
  {UNIT}
  {S07}
  {Z08}
  {N11}
  {I02}
  {T12}
  {P05}
  {T10}
  {W13}
</svg>
"""
    out_dir.mkdir(parents=True, exist_ok=True)
    out_svg.write_text(svg, encoding="utf-8")
    subprocess.check_call(
        ["rsvg-convert", "-w", "2320", "-h", "1580", str(out_svg), "-o", str(out_png)]
    )
    print(f"Wrote {out_svg} ({out_svg.stat().st_size} bytes)")
    print(f"Wrote {out_png} ({out_png.stat().st_size} bytes)")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Generate ostinato.svg and ostinato.png in the working directory.")
    p.add_argument("--out-dir", type=Path, default=Path.cwd(), help="Output directory (default: current working directory)")
    build(p.parse_args().out_dir)
