#!/usr/bin/env python3
"""Exact Euler-form consecutive dot-product triangle: all naturals 2 ≤ n ≤ t ≤ 2310.

Simple Euler harmonic factor (angular displacement 0 → 2π):
  u(t, r) = e^{2πi t / r} = (cos(2πt/r), sin(2πt/r))

Dot product rule (exact integer tests, zero tolerance):
  n = 2:  u(t, 2) · (1, 0)     = cos(πt)            = (−1)^t
  n ≥ 3:  u(t, n) · u(t, n−1)  = cos(2πt / (n(n−1)))
    > 0  (align)  →  Palette::redshift(+1) @ α = 0.38 (OKLab over white)
    < 0  (differ) →  Palette::redshift(−1) @ α = 0.38 (OKLab over white)
    = 0           →  #FFFFFF (exact orthogonal)

Canvas projection: linear t on x, log(n) on y.
Curves: diagonal (identity, n = t) and chiral boundary (n(n−1) = 4t) only.
Rank-aware golden-ratio margins: normalized outer unit M_NORM * min(W, H),
subdivided by φ = (1 + √5) / 2 at each rank (M0, M1 = M0/φ, M2 = M1/φ, M3 = M2/φ).

Canonical 1-to-1 pair (written beside this script):
  - euler-phase-2310.svg
  - euler-phase-2310.png (rendered via brainmap encoder-view)
"""

import base64
import io
import math
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

OUT_DIR = Path(__file__).resolve().parent
OUT_SVG = OUT_DIR / "euler-phase-2310.svg"
OUT_PNG = OUT_DIR / "euler-phase-2310.png"

T_MIN = 2
T_MAX = 2310
SIZE = T_MAX - T_MIN + 1  # 2309

PHI = (1.0 + math.sqrt(5.0)) / 2.0
W, H = 2048, 1440

# Rank-aware margin sequence from one normalized outer unit against canvas edge.
M_NORM = 0.06  # 6% of min(W, H)
M0 = M_NORM * min(W, H)   # 86.4 px — outer canvas edge
M1 = M0 / PHI             # 53.4 px — title block to plot frame / axis title gutter
M2 = M1 / PHI             # 33.0 px — plot frame to tick labels
M3 = M2 / PHI             # 20.4 px — tick label / curve label clearance

TITLE_SIZE = 48.0         # Rank 1 title — no equations, visible in IPS4 – IPS5
SUB_SIZE = TITLE_SIZE / PHI   # ~29.7 px — de-ranked by φ⁻¹
TITLE_BLOCK_H = TITLE_SIZE + M3 + SUB_SIZE
AXIS_L = M2 + 44.0        # y ticks + y axis title inside M0 outer margin
AXIS_B = M2 + 28.0        # x ticks + x axis title inside M0 outer margin

PLOT_X0 = M0 + AXIS_L
PLOT_X1 = W - M0
PLOT_Y0 = M0 + TITLE_BLOCK_H + M1
PLOT_Y1 = H - M0 - AXIS_B
PLOT_W = int(round(PLOT_X1 - PLOT_X0))
PLOT_H = int(round(PLOT_Y1 - PLOT_Y0))

LOG_MIN = math.log(T_MIN)
LOG_MAX = math.log(T_MAX)

FONT_SANS = "'Helvetica Neue', Arial, 'Arial Unicode MS', sans-serif"
FONT_MONO = "Menlo, 'Arial Unicode MS', monospace"


ALPHA_PARITY = 0.38       # φ⁻² perceptual alpha for redshift over white


def oklab_to_srgb_u8(L: float, a: float, b: float) -> tuple[int, int, int]:
    """Convert OKLab to sRGB u8 (Björn Ottosson exact matrices)."""
    l_ = L + 0.3963377774 * a + 0.2158037573 * b
    m_ = L - 0.1055613458 * a - 0.0638541728 * b
    s_ = L - 0.0894841775 * a - 1.2914855480 * b
    l, m, s = l_ * l_ * l_, m_ * m_ * m_, s_ * s_ * s_
    lr = +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
    lg = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
    lb = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s

    def enc(c: float) -> int:
        c = max(0.0, min(1.0, c))
        v = 12.92 * c if c <= 0.0031308 else 1.055 * (c ** (1.0 / 2.4)) - 0.055
        return int(round(max(0.0, min(1.0, v)) * 255.0))

    return (enc(lr), enc(lg), enc(lb))


def redshift_alpha_oklab(sign: int, alpha: float) -> tuple[int, int, int]:
    """Blend Palette::redshift(+1/-1) over white (#FFFFFF = OKLab (1, 0, 0)) at perceptual alpha."""
    # Exact OKLab coordinates from brainmap/crates/palette/src/lib.rs.
    src = (0.642950499, 0.181367711, 0.060897701) if sign > 0 else (0.472630809, -0.063381434, -0.050406316)
    L = 1.0 * (1.0 - alpha) + src[0] * alpha
    a = src[1] * alpha
    b = src[2] * alpha
    return oklab_to_srgb_u8(L, a, b)


def x_of_t(t: float | np.ndarray) -> float | np.ndarray:
    return PLOT_X0 + (t - T_MIN) / (T_MAX - T_MIN) * (PLOT_X1 - PLOT_X0)


def y_of_n(n: float | np.ndarray) -> float | np.ndarray:
    return PLOT_Y1 - (np.log(n) - LOG_MIN) / (LOG_MAX - LOG_MIN) * (PLOT_Y1 - PLOT_Y0)


def render_points_b64() -> tuple[str, int, int, int]:
    """Render exact 1-col-per-t continuous scanlines from n = 2 up to n = t.

    Simple Euler harmonic form u(t, r) = e^{2πit/r}:
      n = 2:  u(t, 2) · (1, 0)    = cos(πt)            = (−1)^t
      n ≥ 3:  u(t, n) · u(t, n−1) = cos(2πt/(n(n−1)))
    """
    t_arr = np.arange(T_MIN, T_MAX + 1, dtype=np.int64)
    arr = np.full((PLOT_H, SIZE, 3), 255, dtype=np.uint8)

    rgb_neg = np.array(redshift_alpha_oklab(-1, ALPHA_PARITY), dtype=np.uint8)
    rgb_pos = np.array(redshift_alpha_oklab(1, ALPHA_PARITY), dtype=np.uint8)
    print(f"redshift OKLab alpha={ALPHA_PARITY}: differ(-1)={tuple(int(v) for v in rgb_neg)}, align(+1)={tuple(int(v) for v in rgb_pos)}")

    # Exact integer pair counts over all 2 <= n <= t <= T_MAX
    n_pos = 0
    n_neg = 0
    n_zero = 0
    for n in range(2, T_MAX + 1):
        tl = t_arr[t_arr >= n]
        if n == 2:
            n_pos += int(np.sum((tl & 1) == 0))
            n_neg += int(np.sum((tl & 1) == 1))
        else:
            M = n * (n - 1)
            r4 = 4 * (tl % M)
            n_pos += int(np.sum((r4 < M) | (r4 > 3 * M)))
            n_neg += int(np.sum((r4 > M) & (r4 < 3 * M)))
            n_zero += int(np.sum((r4 == M) | (r4 == 3 * M)))

    # Rasterize continuous vertical scanlines (exact 1 column per integer t, log-y rows)
    row_cache: dict[int, tuple[np.ndarray, np.ndarray]] = {}
    for py in range(PLOT_H):
        y_from_bot = (PLOT_H - 1) - py
        n_cont = math.exp(LOG_MIN + y_from_bot / (PLOT_H - 1) * (LOG_MAX - LOG_MIN))
        inside = n_cont <= t_arr + 1e-12
        if not np.any(inside):
            continue
        n = max(T_MIN, min(T_MAX, int(round(n_cont))))
        if n not in row_cache:
            if n == 2:
                pos_mask = (t_arr & 1) == 0
                neg_mask = (t_arr & 1) == 1
            else:
                M = n * (n - 1)
                r4 = 4 * (t_arr % M)
                pos_mask = (r4 < M) | (r4 > 3 * M)
                neg_mask = (r4 > M) & (r4 < 3 * M)
            row_cache[n] = (pos_mask, neg_mask)
        pos_mask, neg_mask = row_cache[n]
        arr[py, inside & pos_mask] = rgb_pos
        arr[py, inside & neg_mask] = rgb_neg

    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG", optimize=True)
    return base64.b64encode(buf.getvalue()).decode("ascii"), n_pos, n_neg, n_zero


def build_svg() -> tuple[str, int, int, int]:
    b64, n_pos, n_neg, n_zero = render_points_b64()

    # Identity curve (diagonal): n = t
    id_ts = list(range(2, 50)) + list(range(50, T_MAX + 1, 15)) + [T_MAX]
    id_pts = " ".join(f"{x_of_t(t):.1f},{y_of_n(t):.1f}" for t in id_ts)

    # Chiral boundary curve (first zero-crossing of cos(2πt/(n(n-1)))): n(n - 1) = 4t
    ch_pts = " ".join(
        f"{x_of_t(t):.1f},{y_of_n(0.5 * (1.0 + math.sqrt(1.0 + 16.0 * t))):.1f}"
        for t in id_ts
    )

    # Label anchor coordinates (with M3 clearance off each curve)
    id_lx = x_of_t(1250)
    id_ly = y_of_n(1250) - M3 * 0.75

    ch_t_lbl = 1750
    ch_n_lbl = 0.5 * (1.0 + math.sqrt(1.0 + 16.0 * ch_t_lbl))
    ch_lx = x_of_t(ch_t_lbl)
    ch_ly = y_of_n(ch_n_lbl) - M3 * 0.75

    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">',
        f'<rect width="{W}" height="{H}" fill="#FFFFFF"/>',
        # Rank 1 title — plain name, no equations, visible in IPS4 – IPS5.
        f'<text x="{PLOT_X0:.1f}" y="{M0 + TITLE_SIZE * 0.80:.1f}" font-family="{FONT_SANS}" '
        f'font-size="{TITLE_SIZE:.1f}" font-weight="700" letter-spacing="-0.4" fill="#11161C">'
        f'Chiral Boundaries</text>',
        # Rank 2 subtitle — de-ranked by φ⁻¹ in both size and ΔL* value.
        f'<text x="{PLOT_X0:.1f}" y="{M0 + TITLE_SIZE + M3 + SUB_SIZE * 0.78:.1f}" font-family="{FONT_MONO}" '
        f'font-size="{SUB_SIZE:.1f}" font-weight="400" fill="#5E656E">'
        f'u(t,n) = e^(2πit/n)  ·  u(t,n)·u(t,n−1)</text>',
        # Data image (linear t, log n; 1 exact column per integer t)
        f'<image x="{PLOT_X0:.1f}" y="{PLOT_Y0:.1f}" width="{PLOT_W}" height="{PLOT_H}" '
        f'preserveAspectRatio="none" href="data:image/png;base64,{b64}"/>',
        # Identity line (n = t) — diagonal
        f'<polyline points="{id_pts}" fill="none" stroke="#6E7781" stroke-width="1.6" stroke-opacity="0.82"/>',
        f'<text x="{id_lx:.1f}" y="{id_ly:.1f}" font-family="{FONT_MONO}" font-size="18" '
        f'font-weight="600" fill="#59636E" stroke="#FFFFFF" stroke-width="4" paint-order="stroke">identity</text>',
        # Chiral boundary line (n(n−1) = 4t)
        f'<polyline points="{ch_pts}" fill="none" stroke="#333B44" stroke-width="1.9" stroke-dasharray="8,5" stroke-opacity="0.90"/>',
        f'<text x="{ch_lx:.1f}" y="{ch_ly:.1f}" font-family="{FONT_MONO}" font-size="18" '
        f'font-weight="600" fill="#333B44" stroke="#FFFFFF" stroke-width="4" paint-order="stroke">chiral</text>',
        # Subtle axis baseline & left spine (Rank 2 weight)
        f'<line x1="{PLOT_X0:.1f}" y1="{PLOT_Y1:.1f}" x2="{PLOT_X1:.1f}" y2="{PLOT_Y1:.1f}" stroke="#6E7781" stroke-width="1.2"/>',
        f'<line x1="{PLOT_X0:.1f}" y1="{PLOT_Y0:.1f}" x2="{PLOT_X0:.1f}" y2="{PLOT_Y1:.1f}" stroke="#6E7781" stroke-width="1.2"/>',
        # Bare x ticks & axis title (M2 gap below frame)
        f'<text x="{PLOT_X0:.1f}" y="{PLOT_Y1 + M2:.1f}" text-anchor="middle" font-family="{FONT_MONO}" font-size="15" fill="#59636E">2</text>',
        f'<text x="{PLOT_X1:.1f}" y="{PLOT_Y1 + M2:.1f}" text-anchor="end" font-family="{FONT_MONO}" font-size="15" fill="#59636E">2310</text>',
        f'<text x="{(PLOT_X0 + PLOT_X1) / 2.0:.1f}" y="{PLOT_Y1 + M2 + 24.0:.1f}" text-anchor="middle" font-family="{FONT_SANS}" font-size="20" font-weight="600" fill="#1F2933">t</text>',
    ]

    # Bare log-y ticks (2, 10, 100, 1000, 2310) with M2 clearance left of spine
    for ytick in (2, 10, 100, 1000, 2310):
        yy = y_of_n(ytick)
        parts.append(
            f'<line x1="{PLOT_X0 - 6.0:.1f}" y1="{yy:.1f}" x2="{PLOT_X0:.1f}" y2="{yy:.1f}" stroke="#6E7781" stroke-width="1.1"/>'
        )
        parts.append(
            f'<text x="{PLOT_X0 - 12.0:.1f}" y="{yy + 5.0:.1f}" text-anchor="end" font-family="{FONT_MONO}" font-size="14" fill="#59636E">{ytick}</text>'
        )

    # Y-axis title (rotated cleanly inside left M0/M1 gutter)
    yt_x = M0 + 16.0
    yt_y = (PLOT_Y0 + PLOT_Y1) / 2.0
    parts.append(
        f'<text x="{yt_x:.1f}" y="{yt_y:.1f}" text-anchor="middle" font-family="{FONT_SANS}" '
        f'font-size="20" font-weight="600" fill="#1F2933" transform="rotate(-90 {yt_x:.1f} {yt_y:.1f})">log n</text>'
    )

    parts.append("</svg>")
    return "\n".join(parts), n_pos, n_neg, n_zero


def main():
    svg, n_pos, n_neg, n_zero = build_svg()
    OUT_SVG.write_text(svg, encoding="utf-8")
    total = n_pos + n_neg + n_zero
    print(f"margins: M0={M0:.1f} M1={M1:.1f} M2={M2:.1f} M3={M3:.1f}  plot={PLOT_W}x{PLOT_H}")
    print(f"wrote {OUT_SVG} ({OUT_SVG.stat().st_size} bytes), pairs={total} (align+={n_pos}, differ-={n_neg}, zero={n_zero})")
    subprocess.run(["brainmap", "encoder-view", str(OUT_SVG)], check=True)


if __name__ == "__main__":
    main()
