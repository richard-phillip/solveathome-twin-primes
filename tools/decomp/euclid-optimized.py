#!/usr/bin/env python3
"""Scalar-optimized Euclid leap machine — isometric 3D roller & fold view (canonical 1-to-1 pair).

Outputs (overwritten in place in the current working directory, or --out-dir):
  - euclid-optimized.svg
  - euclid-optimized.png (generated via `brainmap encoder-view` 1-to-1)

Grounded in `lean/Euclid/euclid-optimized.tempo` and the user's isometric markup:
  - Tilted solid light desaturated grey 4-pipe laminar plane (`state` -> `state'`).
  - Vertical `z > 0` lift/rotate/press axis showing:
      * `0.`  lift from `state.t` into the roller cycle
      * `1.`  vertical roller wheel over `advance` / `composite?`
      * `2(-)` `minFac (1 + 2P')` -> `q` pressed down into `state'.t`
      * `2+`  `mul (P × t)` -> `P'` pressed down into `state'.P'`
      * `3+`  `shade ((t−1)/t)` -> `sol'` pressed down into `state'.sol'`
      * `4+`  `append (primes)` -> `[ primes ]` pressed down into `state'.[ primes ]`
      * `fold` explicit fold stage pressing the updated tuple into `state'`
  - Subtle `t = 1, 2, 3` timeline axis echoing the roller stepping along `t`.
"""

import argparse
import html
import math
from pathlib import Path

OUT_DIR = Path.cwd()
OUT_SVG = OUT_DIR / "euclid-optimized.svg"

# Isometric camera matrix:
#   +u (t -> [primes]): down-right
#   +v (state -> state'): down-left
#   +z (lift off plane): straight up on screen
UX, UY = 0.72, 0.36
VX, VY = -0.66, 0.38
OX, OY = 562.0, 212.0

PLANE_W = 760.0
PLANE_H = 740.0

# Restrained Golden-Ratio palette (light desat grey plane on clean bright ground)
OUTER_BG = "rgb(245,246,248)"
SLAB_BG = "rgb(209,211,212)"    # L* = 84.4
SLAB_SIDE_L = "rgb(184,187,190)"
SLAB_SIDE_R = "rgb(168,172,176)"

F0 = "rgb(11,17,32)"            # Rank 0  L* = 5.2
F1 = "rgb(60,77,99)"            # Rank 1  L* = 32.2
F2 = "rgb(102,117,137)"         # Rank 2  L* = 48.7

INK = "rgb(11,17,32)"
AMBER = "rgb(252,211,77)"
SKY = "rgb(125,211,252)"
EMERALD = "rgb(110,231,183)"
ROSE = "rgb(253,164,175)"
GOLD_R1 = "rgb(253,224,71)"
SLATE_R2 = "rgb(148,163,184)"
ARC_PINK = "rgb(196,52,130)"
ARC_AMBER = "rgb(218,142,38)"
ARC_CYAN = "rgb(42,152,196)"

VOL_ROSE = "rgb(194,132,144)"
VOL_BLUE = "rgb(118,162,198)"

T_WHITE = "rgb(248,250,252)"
T_SUB0 = "rgb(191,203,218)"

# Column coordinates in flat plane (u)
U_ADV = 86.0
U_T = 226.0
U_P = 374.0
U_SOL = 508.0
U_PRIMES = 656.0


def P(u, v, z=0.0):
    return OX + u * UX + v * VX, OY + u * UY + v * VY - z


def iso_matrix(u0=0.0, v0=0.0, z=0.0):
    tx, ty = P(u0, v0, z)
    return f"matrix({UX:.3f},{UY:.3f},{VX:.3f},{VY:.3f},{tx:.1f},{ty:.1f})"


def poly_pts(uvz_list):
    return " ".join(f"{x:.1f},{y:.1f}" for x, y in (P(u, v, z) for u, v, z in uvz_list))


def flat_rect_d(u, v, w, h, rx=3.0):
    # Used inside iso_matrix(0,0,z)
    return f'<rect x="{u - w/2:.1f}" y="{v - h/2:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx:.1f}" '


def arc_3d(u0, v0, z0, u1, v1, z1, peak_z, color, sw=2.3, marker="arr-pink", dashed=False):
    x0, y0 = P(u0, v0, z0)
    x1, y1 = P(u1, v1, z1)
    um, vm = (u0 + u1) * 0.5, (v0 + v1) * 0.5
    xm, ym = P(um, vm, peak_z)
    dash = 'stroke-dasharray:4,3;' if dashed else ''
    return (
        f'<path d="M {x0:.1f} {y0:.1f} Q {xm:.1f} {ym:.1f} {x1:.1f} {y1:.1f}" '
        f'style="fill:none;stroke:{color};stroke-width:{sw:.2f}px;{dash}" '
        f'marker-end="url(#{marker})" />'
    )


def vol_oval(u, v, z_center, rx, ry, fill, opacity=0.22):
    cx, cy = P(u, v, z_center)
    return (
        f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="{rx:.1f}" ry="{ry:.1f}" '
        f'style="fill:{fill};fill-opacity:{opacity:.2f};stroke:none;" />'
    )


def step_badge(u, v, z, label):
    cx, cy = P(u, v, z)
    return (
        f'<g transform="translate({cx:.1f},{cy:.1f})">'
        f'<rect x="-15" y="-11" width="30" height="22" rx="2" style="fill:rgb(252,252,253);stroke:{INK};stroke-width:1.4px;" />'
        f'<text x="0" y="4.2" text-anchor="middle" style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-weight:700;font-size:10.0px;fill:{INK};">{html.escape(label)}</text>'
        f'</g>'
    )


def upright_label(u, v, z, title, sub=None, title_col=T_WHITE, sub_col=T_SUB0, ft=11.0, fb=7.8):
    cx, cy = P(u, v, z)
    parts = [f'<g transform="translate({cx:.1f},{cy:.1f})">']
    if sub:
        parts.append(
            f'<text x="0" y="-1.5" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{html.escape(title)}</text>'
        )
        parts.append(
            f'<text x="0" y="9.2" text-anchor="middle" '
            f'style="font-family:\'ArialMT\',\'Arial\',sans-serif;font-size:{fb:.1f}px;fill:{sub_col};">{html.escape(sub)}</text>'
        )
    else:
        parts.append(
            f'<text x="0" y="3.5" text-anchor="middle" '
            f'style="font-family:\'Menlo-Regular\',\'Menlo\',monospace;font-weight:700;font-size:{ft:.1f}px;fill:{title_col};">{html.escape(title)}</text>'
        )
    parts.append("</g>")
    return "\n  ".join(parts)


def build(out_dir: Path = OUT_DIR) -> None:
    out_svg = out_dir / "euclid-optimized.svg"

    # Tilted slab thickness (subtle 3D edge)
    th = 12.0
    top_face = poly_pts([(0, 0, 0), (PLANE_W, 0, 0), (PLANE_W, PLANE_H, 0), (0, PLANE_H, 0)])
    edge_left = poly_pts([(0, PLANE_H, 0), (PLANE_W, PLANE_H, 0), (PLANE_W, PLANE_H, -th), (0, PLANE_H, -th)])
    edge_right = poly_pts([(PLANE_W, 0, 0), (PLANE_W, PLANE_H, 0), (PLANE_W, PLANE_H, -th), (PLANE_W, 0, -th)])

    # Vertical roller wheel standing above the `1.` (composite?/advance) station
    rw_x, rw_y = P(178, 224, 108)
    # Axle vertical pin dropping from the roller wheel straight down to plane
    rw_base_x, rw_base_y = P(178, 224, 0)

    # Secondary `fold` roller positioned in clear open air above the right laminar pipes
    fw_x, fw_y = P(660, 480, 152)
    fw_base_x, fw_base_y = P(660, 480, 0)

    # Subtle vertical translucent press/lift cylinders matching the user's sketch
    volumetrics = "\n  ".join([
        # Input socket lift columns (rose)
        vol_oval(U_T, 122, 40, 26, 56, VOL_ROSE, 0.24),
        vol_oval(U_P, 122, 40, 26, 56, VOL_ROSE, 0.22),
        vol_oval(U_SOL, 122, 40, 26, 56, VOL_ROSE, 0.22),
        vol_oval(U_PRIMES, 122, 40, 30, 58, VOL_ROSE, 0.22),
        # Pipe mid-section drop zones (blue)
        vol_oval(U_P, 260, 12, 22, 48, VOL_BLUE, 0.16),
        vol_oval(U_SOL, 260, 12, 22, 48, VOL_BLUE, 0.16),
        vol_oval(U_PRIMES, 260, 12, 22, 48, VOL_BLUE, 0.16),
        # Verb lift zones (rose)
        vol_oval(U_T, 496, 36, 34, 62, VOL_BLUE, 0.20),
        vol_oval(U_P, 386, 32, 28, 52, VOL_ROSE, 0.22),
        vol_oval(U_SOL, 386, 32, 28, 52, VOL_ROSE, 0.22),
        vol_oval(U_PRIMES, 386, 32, 30, 54, VOL_ROSE, 0.22),
        # Output press columns into state' (rose)
        vol_oval(U_T, 636, 34, 24, 52, VOL_ROSE, 0.24),
        vol_oval(U_P, 636, 34, 24, 52, VOL_ROSE, 0.22),
        vol_oval(U_SOL, 636, 34, 24, 52, VOL_ROSE, 0.22),
        vol_oval(U_PRIMES, 636, 34, 28, 54, VOL_ROSE, 0.22),
    ])

    # Flat projected graph elements sitting on z = 0 plane
    plane_graph = f"""
  <g transform="{iso_matrix(0, 0, 0)}">
    <!-- 4 dead-vertical laminar pipes (zero bends on the plane) -->
    <line x1="{U_T}" y1="146" x2="{U_T}" y2="196" style="stroke:{INK};stroke-width:2.8px;" />
    <line x1="{U_T}" y1="538" x2="{U_T}" y2="618" style="stroke:{INK};stroke-width:2.8px;" />
    <line x1="{U_P}" y1="146" x2="{U_P}" y2="346" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="{U_P}" y1="426" x2="{U_P}" y2="618" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="{U_SOL}" y1="146" x2="{U_SOL}" y2="346" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="{U_SOL}" y1="426" x2="{U_SOL}" y2="618" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="{U_PRIMES}" y1="146" x2="{U_PRIMES}" y2="346" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="{U_PRIMES}" y1="426" x2="{U_PRIMES}" y2="618" style="stroke:{INK};stroke-width:2.5px;" />

    <!-- yes / no control branches -->
    <line x1="176" y1="302" x2="{U_ADV + 12}" y2="458" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="{U_ADV}" y1="534" x2="{U_T - 20}" y2="626" style="stroke:{INK};stroke-width:2.5px;" />
    <line x1="274" y1="302" x2="{U_T + 8}" y2="452" style="stroke:{INK};stroke-width:2.4px;" />
    <line x1="292" y1="298" x2="{U_P - 20}" y2="352" style="stroke:{INK};stroke-width:2.2px;" />
    <line x1="298" y1="294" x2="{U_SOL - 22}" y2="352" style="stroke:{INK};stroke-width:2.2px;" />
    <line x1="300" y1="290" x2="{U_PRIMES - 28}" y2="354" style="stroke:{INK};stroke-width:2.2px;" />
    <!-- Quiet P' -> minFac tap -->
    <line x1="{U_P - 26}" y1="458" x2="{U_T + 38}" y2="486" style="stroke:rgb(51,65,85);stroke-width:1.6px;stroke-dasharray:4,4;stroke-opacity:0.70;" />

    <!-- Top state slab + 4 flush sockets -->
    {flat_rect_d(442, 64, 520, 56, 3.0)} style="fill:{F0};stroke:{AMBER};stroke-width:3.4px;" />
    {flat_rect_d(U_T, 122, 52, 44, 2.0)} style="fill:{F1};stroke:{AMBER};stroke-width:2.8px;" />
    {flat_rect_d(U_P, 122, 52, 44, 2.0)} style="fill:{F1};stroke:{AMBER};stroke-width:2.8px;" />
    {flat_rect_d(U_SOL, 122, 52, 44, 2.0)} style="fill:{F1};stroke:{AMBER};stroke-width:2.8px;" />
    {flat_rect_d(U_PRIMES, 122, 114, 44, 2.0)} style="fill:{F1};stroke:{AMBER};stroke-width:2.8px;" />

    <!-- composite? diamond + yes/no sockets -->
    <polygon points="{U_T},192 {U_T+84},248 {U_T},304 {U_T-84},248" style="fill:{F1};stroke:{GOLD_R1};stroke-width:2.4px;" />
    {flat_rect_d(176, 290, 38, 28, 2.0)} style="fill:{F1};stroke:{AMBER};stroke-width:2.0px;" />
    {flat_rect_d(276, 290, 38, 28, 2.0)} style="fill:{F1};stroke:{AMBER};stroke-width:2.0px;" />

    <!-- advance & minFac -->
    <circle cx="{U_ADV}" cy="496" r="40" style="fill:{F1};stroke:{AMBER};stroke-width:2.4px;" />
    <circle cx="{U_T}" cy="496" r="46" style="fill:{F0};stroke:{SKY};stroke-width:3.2px;" />
    <path d="M {U_T+35} 462 A 54 54 0 1 0 {U_T+40} 534" style="fill:none;stroke:{INK};stroke-width:2.0px;stroke-opacity:0.70;" />

    <!-- mul, shade, append -->
    <circle cx="{U_P}" cy="386" r="39" style="fill:{F1};stroke:{ROSE};stroke-width:2.4px;" />
    <circle cx="{U_SOL}" cy="386" r="39" style="fill:{F1};stroke:{ROSE};stroke-width:2.4px;" />
    <circle cx="{U_PRIMES}" cy="386" r="39" style="fill:{F1};stroke:{ROSE};stroke-width:2.4px;" />

    <!-- Intermediate P', q, t' registers -->
    {flat_rect_d(U_P, 456, 60, 34, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.6px;" />
    {flat_rect_d(U_T, 566, 48, 34, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.6px;" />
    {flat_rect_d(U_ADV, 558, 48, 34, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.6px;" />

    <!-- Bottom state' mirrored slab + 4 output sockets -->
    {flat_rect_d(U_T, 636, 52, 40, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.8px;" />
    {flat_rect_d(U_P, 636, 60, 40, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.8px;" />
    {flat_rect_d(U_SOL, 636, 60, 40, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.8px;" />
    {flat_rect_d(U_PRIMES, 636, 114, 40, 2.0)} style="fill:{F2};stroke:{SLATE_R2};stroke-width:1.8px;" />
    {flat_rect_d(442, 692, 520, 56, 3.0)} style="fill:{F0};stroke:{EMERALD};stroke-width:3.4px;" />
  </g>"""

    # Upright billboard labels (crisp readability over the isometric plane)
    labels = "\n  ".join([
        upright_label(442, 64, 0, "state", "euclid-state", AMBER, T_SUB0, ft=14.2, fb=8.4),
        upright_label(U_T, 122, 0, "t", None, AMBER, ft=12.6),
        upright_label(U_P, 122, 0, "P", None, AMBER, ft=12.6),
        upright_label(U_SOL, 122, 0, "sol", None, AMBER, ft=10.8),
        upright_label(U_PRIMES, 122, 0, "[ primes ]", None, AMBER, ft=10.0),

        upright_label(U_T, 248, 0, "composite?", "gcd>1 ∨ minFac<t", GOLD_R1, T_SUB0, ft=9.2, fb=6.4),
        upright_label(176, 290, 0, "yes", None, AMBER, ft=9.4),
        upright_label(276, 290, 0, "no", None, AMBER, ft=9.4),

        upright_label(U_ADV, 496, 0, "advance", "t + 1", AMBER, T_SUB0, ft=9.6, fb=7.2),
        upright_label(U_T, 496, 0, "minFac", "1 + 2P'", T_WHITE, T_SUB0, ft=10.4, fb=7.4),
        upright_label(U_P, 386, 0, "mul", "P × t", T_WHITE, T_SUB0, ft=10.8, fb=7.4),
        upright_label(U_SOL, 386, 0, "shade", "(t−1)/t", T_WHITE, T_SUB0, ft=9.8, fb=7.2),
        upright_label(U_PRIMES, 386, 0, "append", "primes", ROSE, T_SUB0, ft=9.8, fb=7.2),

        upright_label(U_P, 456, 0, "P'", None, T_WHITE, ft=10.6),
        upright_label(U_T, 566, 0, "q", None, T_WHITE, ft=10.8),
        upright_label(U_ADV, 558, 0, "t'", None, T_WHITE, ft=10.6),

        upright_label(U_T, 636, 0, "t", None, T_WHITE, ft=11.0),
        upright_label(U_P, 636, 0, "P'", None, T_WHITE, ft=10.8),
        upright_label(U_SOL, 636, 0, "sol'", None, T_WHITE, ft=10.0),
        upright_label(U_PRIMES, 636, 0, "[ primes ]", None, T_WHITE, ft=9.4),
        upright_label(442, 692, 0, "state'", "euclid-state", EMERALD, T_SUB0, ft=14.2, fb=8.4),
    ])

    # 3D parabolic lift-and-press arcs rising cleanly in +z over the plane
    arcs = "\n  ".join([
        # 0. lift t off state into roller wheel 1.
        arc_3d(U_T, 122, 10, 178, 224, 108, peak_z=148, color=ARC_PINK, sw=2.1, marker="arr-pink"),
        # 1. roller wheel presses down into advance / composite?
        arc_3d(178, 224, 108, U_T, 248, 12, peak_z=156, color=ARC_AMBER, sw=2.0, marker="arr-amber", dashed=True),
        arc_3d(178, 224, 108, U_ADV, 496, 12, peak_z=142, color=ARC_CYAN, sw=2.0, marker="arr-cyan"),
        # 2(-) minFac -> q pressed down into state'.t (via fold band)
        arc_3d(U_T, 496, 12, U_T, 636, 12, peak_z=162, color=ARC_PINK, sw=2.4, marker="arr-pink"),
        # 2+ mul -> P' pressed down into state'.P'
        arc_3d(U_P, 386, 12, U_P, 636, 12, peak_z=136, color=ARC_PINK, sw=2.2, marker="arr-pink"),
        # 3+ shade -> sol' pressed down into state'.sol'
        arc_3d(U_SOL, 386, 12, U_SOL, 636, 12, peak_z=134, color=ARC_PINK, sw=2.2, marker="arr-pink"),
        # 4+ append -> [ primes ] pressed down into state'.[ primes ]
        arc_3d(U_PRIMES, 386, 12, U_PRIMES, 636, 12, peak_z=132, color=ARC_PINK, sw=2.2, marker="arr-pink"),
    ])

    badges = "\n  ".join([
        step_badge(208, 148, 126, "0."),
        step_badge(178, 224, 196, "1."),
        step_badge(226, 566, 122, "2(-)"),
        step_badge(374, 511, 88, "2+"),
        step_badge(508, 560, 48, "3+"),
        step_badge(656, 548, 56, "4+"),
    ])

    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
<svg width="100%" height="100%" viewBox="0 0 1160 860" version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xml:space="preserve" style="fill-rule:evenodd;clip-rule:evenodd;stroke-linecap:round;stroke-linejoin:round;stroke-miterlimit:1.5;">
  <defs>
    <marker id="arr-pink" viewBox="0 0 10 10" refX="7.5" refY="5" markerWidth="6.0" markerHeight="6.0" orient="auto">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{ARC_PINK}" />
    </marker>
    <marker id="arr-amber" viewBox="0 0 10 10" refX="7.5" refY="5" markerWidth="5.6" markerHeight="5.6" orient="auto">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{ARC_AMBER}" />
    </marker>
    <marker id="arr-cyan" viewBox="0 0 10 10" refX="7.5" refY="5" markerWidth="5.6" markerHeight="5.6" orient="auto">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{ARC_CYAN}" />
    </marker>
    <marker id="arr-ink" viewBox="0 0 10 10" refX="7.5" refY="5" markerWidth="5.4" markerHeight="5.4" orient="auto">
      <path d="M 0 1.5 L 9 5 L 0 8.5 z" fill="{INK}" />
    </marker>
  </defs>

  <!-- Clean light outer ground -->
  <rect x="0" y="0" width="1160" height="860" style="fill:{OUTER_BG};" />

  <!-- Minimal top-right title (clear of slab, rollers, and t-axis) -->
  <text x="1124" y="54" text-anchor="end" style="font-family:'PublicSans-Regular','Arial',sans-serif;font-weight:700;font-size:18.5px;fill:{INK};">euclid-optimized</text>

  <!-- Minimal top-left `t = 1, 2, 3` timeline indicator (echoing roller stepping in t) -->
  <g transform="translate(86,52)">
    <line x1="0" y1="74" x2="0" y2="0" style="stroke:{INK};stroke-width:1.8px;" />
    <line x1="0" y1="74" x2="210" y2="74" style="stroke:{INK};stroke-width:1.8px;" marker-end="url(#arr-ink)" />
    <circle cx="48" cy="52" r="20" style="fill:none;stroke:{INK};stroke-width:2.0px;" />
    <line x1="48" y1="68" x2="48" y2="80" style="stroke:{INK};stroke-width:1.6px;" />
    <line x1="108" y1="68" x2="108" y2="80" style="stroke:{INK};stroke-width:1.6px;" />
    <line x1="168" y1="68" x2="168" y2="80" style="stroke:{INK};stroke-width:1.6px;" />
    <text x="-8" y="96" text-anchor="end" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:12.0px;fill:{INK};">t =</text>
    <text x="48" y="96" text-anchor="middle" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:12.0px;fill:{INK};">1</text>
    <text x="108" y="96" text-anchor="middle" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:12.0px;fill:{INK};">2</text>
    <text x="168" y="96" text-anchor="middle" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:12.0px;fill:{INK};">3</text>
  </g>

  <!-- Tilted solid light desaturated grey 4-pipe slab (with subtle thickness) -->
  <polygon points="{edge_left}" style="fill:{SLAB_SIDE_L};" />
  <polygon points="{edge_right}" style="fill:{SLAB_SIDE_R};" />
  <polygon points="{top_face}" style="fill:{SLAB_BG};stroke:rgb(148,154,160);stroke-width:0.8px;" />

  <!-- Flat projected graph on z = 0 -->
  {plane_graph}

  <!-- Subtle translucent vertical lift/press columns -->
  {volumetrics}

  <!-- Upright legible labels over the isometric plane -->
  {labels}

  <!-- Vertical roller stem & cam wheel (`1.`) lifting t above the plane -->
  <line x1="{rw_base_x:.1f}" y1="{rw_base_y:.1f}" x2="{rw_x:.1f}" y2="{rw_y:.1f}" style="stroke:{INK};stroke-width:1.8px;stroke-dasharray:3,3;stroke-opacity:0.55;" />
  <line x1="{rw_x:.1f}" y1="{rw_y:.1f}" x2="{rw_x:.1f}" y2="{rw_y-68:.1f}" style="stroke:{INK};stroke-width:2.0px;" marker-end="url(#arr-ink)" />
  <g transform="translate({rw_x:.1f},{rw_y:.1f})">
    <circle cx="0" cy="0" r="22" style="fill:rgb(232,235,238);fill-opacity:0.78;stroke:{INK};stroke-width:2.4px;" />
    <circle cx="0" cy="0" r="11" style="fill:none;stroke:{INK};stroke-width:1.6px;" />
    <circle cx="0" cy="0" r="3.5" style="fill:{INK};" />
    <!-- Rotational spin hint -->
    <path d="M -28 -10 A 30 30 0 0 1 28 -10" style="fill:none;stroke:{ARC_CYAN};stroke-width:1.8px;" marker-end="url(#arr-cyan)" />
  </g>

  <!-- Secondary `fold` roller wheel pressing updated values into state' -->
  <line x1="{fw_base_x:.1f}" y1="{fw_base_y:.1f}" x2="{fw_x:.1f}" y2="{fw_y:.1f}" style="stroke:{INK};stroke-width:1.6px;stroke-dasharray:3,3;stroke-opacity:0.55;" />
  <g transform="translate({fw_x:.1f},{fw_y:.1f})">
    <circle cx="0" cy="0" r="28" style="fill:{F0};fill-opacity:0.92;stroke:{SKY};stroke-width:2.8px;" />
    <path d="M -35 -10 A 37 37 0 0 1 35 -10" style="fill:none;stroke:{SKY};stroke-width:1.8px;" marker-end="url(#arr-cyan)" />
    <text x="0" y="4.2" text-anchor="middle" style="font-family:'Arial-BoldMT','Arial',sans-serif;font-weight:700;font-size:11.6px;fill:{T_WHITE};">fold</text>
  </g>

  <!-- 3D parabolic lift-and-press trajectories -->
  {arcs}

  <!-- Station badges (0., 1., 2(-), 2+, 3+, 4+) -->
  {badges}

  <!-- Verbatim Golden Ratio legend -->
  <text x="1136" y="844" text-anchor="end" style="font-family:'Menlo-Regular','Menlo',monospace;font-size:8.4px;fill:rgb(51,65,85);">Golden Ratio Scale: Rank 0 (φ⁰ = 1.) · Rank 1 (φ⁻¹ = 0.62) · Rank 2 (φ⁻² = 0.38)</text>
</svg>
"""
    out_dir.mkdir(parents=True, exist_ok=True)
    out_svg.write_text(svg, encoding="utf-8")
    print(f"Wrote {out_svg} ({out_svg.stat().st_size} bytes)")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Generate euclid-optimized.svg in the working directory.")
    p.add_argument("--out-dir", type=Path, default=Path.cwd(), help="Output directory (default: current working directory)")
    build(p.parse_args().out_dir)
