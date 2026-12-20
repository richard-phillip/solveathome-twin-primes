#!/usr/bin/env python3
"""Render the canonical Encoder View (landscape 3x3 and/or portrait) for any SVG or raster figure.

Swap only the input file path to inspect a new front end. Panel slots, titles, dimensional readouts,
scale ramp, and energy formula are locked below so Encoder Views compare identically across figures.
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

# Locked Encoder View panel titles (left-aligned) & footer formula
ENCODER_TITLES = {
    "composite": "Multi-Scale Composite",
    "chroma": "V4 / VO · CIELAB (a*, b*)",
    "outer": "IPS4 – IPS5",
    "mid": "V7 / IPS0 – IPS2",
    "inner": "V1 – V4",
    "footer": "energy = DoG·3.0 + |∇g_in|·(0.75·max(1, 0.85·σ_in))",
}


def load_fonts() -> tuple[ImageFont.ImageFont | ImageFont.FreeTypeFont, ImageFont.ImageFont | ImageFont.FreeTypeFont]:
    """Load Unicode-capable title and spec/footer fonts across macOS/Linux/Windows."""
    title_candidates = [
        ("/System/Library/Fonts/Supplemental/Arial Unicode.ttf", 0),
        ("/Library/Fonts/Arial Unicode.ttf", 0),
        ("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 0),
        ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf", 0),
        ("C:/Windows/Fonts/arialbd.ttf", 0),
    ]
    spec_candidates = [
        ("/System/Library/Fonts/Supplemental/Arial Unicode.ttf", 0),
        ("/Library/Fonts/Arial Unicode.ttf", 0),
        ("/System/Library/Fonts/Menlo.ttc", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 0),
        ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 0),
        ("C:/Windows/Fonts/seguisym.ttf", 0),
    ]

    def pick(candidates: list[tuple[str, int]], size: int):
        for path, idx in candidates:
            if Path(path).exists():
                try:
                    return ImageFont.truetype(path, size, index=idx)
                except OSError:
                    continue
        return ImageFont.load_default()

    return pick(title_candidates, 15), pick(spec_candidates, 12)


def load_source_rgb(input_path: Path, target_major: int, bg: str) -> Image.Image:
    if input_path.suffix.lower() == ".svg":
        rsvg = shutil.which("rsvg-convert")
        if not rsvg:
            raise RuntimeError("rsvg-convert is required on PATH to rasterize .svg inputs.")
        with tempfile.TemporaryDirectory() as tmpdir:
            tmp_png = Path(tmpdir) / "raster.png"
            # Probe natural dimensions at scale=1 first or pass major width directly
            subprocess.run(
                [rsvg, "-w", str(target_major), "-b", bg, str(input_path), "-o", str(tmp_png)],
                check=True,
            )
            im = Image.open(tmp_png).convert("RGB")
            im.load()
            return im

    im = Image.open(input_path).convert("RGB")
    w, h = im.size
    if max(w, h) != target_major:
        scale = target_major / max(w, h)
        im = im.resize((max(1, round(w * scale)), max(1, round(h * scale))), Image.Resampling.LANCZOS)
    return im


def srgb_to_cielab(arr_u8: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    arr = arr_u8.astype(np.float32) / 255.0
    lin = np.where(arr <= 0.04045, arr / 12.92, ((arr + 0.055) / 1.055) ** 2.4)
    r, g, b = lin[..., 0], lin[..., 1], lin[..., 2]

    x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047
    y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b) / 1.00000
    z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883

    delta = 6.0 / 29.0
    f = lambda t: np.where(t > delta ** 3, np.cbrt(np.maximum(t, 0.0)), t / (3 * delta * delta) + 4.0 / 29.0)
    fx, fy, fz = f(x), f(y), f(z)

    l_star = 116.0 * fy - 16.0
    a_star = 500.0 * (fx - fy)
    b_star = 200.0 * (fy - fz)
    return l_star, a_star, b_star


def lab_to_lin_srgb(l_val: np.ndarray, a_val: np.ndarray, b_val: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    fy = (l_val + 16.0) / 116.0
    fx = a_val / 500.0 + fy
    fz = fy - b_val / 200.0
    delta = 6.0 / 29.0
    inv = lambda t: np.where(t > delta, t ** 3, 3 * delta * delta * (t - 4.0 / 29.0))
    xr = 0.95047 * inv(fx)
    yr = 1.00000 * inv(fy)
    zr = 1.08883 * inv(fz)
    rl = 3.2404542 * xr - 1.5371385 * yr - 0.4985314 * zr
    gl = -0.9692660 * xr + 1.8760108 * yr + 0.0415560 * zr
    bl = 0.0556434 * xr - 0.2040259 * yr + 1.0572252 * zr
    return rl, gl, bl


def build_iso_chroma_panel(a_star: np.ndarray, b_star: np.ndarray, iso_l: float) -> tuple[Image.Image, float, float]:
    l_const = np.full_like(a_star, iso_l)
    lo = np.zeros_like(a_star)
    hi = np.ones_like(a_star)
    for _ in range(14):
        mid = 0.5 * (lo + hi)
        rl, gl, bl = lab_to_lin_srgb(l_const, mid * a_star, mid * b_star)
        ok = (rl >= 0.0) & (rl <= 1.0) & (gl >= 0.0) & (gl <= 1.0) & (bl >= 0.0) & (bl <= 1.0)
        lo = np.where(ok, mid, lo)
        hi = np.where(ok, hi, mid)

    rl, gl, bl = lab_to_lin_srgb(l_const, lo * a_star, lo * b_star)
    to_srgb = lambda c: np.where(c <= 0.0031308, 12.92 * c, 1.055 * (np.maximum(c, 0.0) ** (1.0 / 2.4)) - 0.055)
    rgb = np.stack(
        [
            np.clip(to_srgb(rl) * 255.0, 0, 255).astype(np.uint8),
            np.clip(to_srgb(gl) * 255.0, 0, 255).astype(np.uint8),
            np.clip(to_srgb(bl) * 255.0, 0, 255).astype(np.uint8),
        ],
        axis=-1,
    )
    return Image.fromarray(rgb), float(np.min(lo)), float(np.mean(lo > 0.99) * 100.0)


def probe_svg_viewbox_width(input_path: Path) -> float | None:
    if input_path.suffix.lower() != ".svg":
        return None
    txt = input_path.read_text(encoding="utf-8", errors="ignore")[:4000]
    m = re.search(r'viewBox\s*=\s*["\']\s*[-\d.]+\s+[-\d.]+\s+([\d.]+)\s+[\d.]+\s*["\']', txt)
    return float(m.group(1)) if m else None


def dog_scale_plate(
    l_pil: Image.Image,
    sigma_outer: float,
    base_rgb: tuple[int, int, int],
    peak_rgb: tuple[int, int, int],
) -> tuple[Image.Image, np.ndarray, float]:
    sigma_inner = sigma_outer * 0.5
    g_out = np.asarray(l_pil.filter(ImageFilter.GaussianBlur(radius=sigma_outer)), dtype=np.float32) / 255.0
    g_in = np.asarray(l_pil.filter(ImageFilter.GaussianBlur(radius=sigma_inner)), dtype=np.float32) / 255.0
    dog = np.abs(g_in - g_out)
    gy, gx = np.gradient(g_in)
    g_mul = max(1.0, sigma_inner * 0.85)
    grad = np.hypot(gx, gy) * g_mul
    energy = dog * 3.0 + grad * 0.75
    hi_p = max(1e-5, float(np.percentile(energy, 99.4)))
    norm_m = np.clip(energy / hi_p, 0.0, 1.0)
    rgb = np.stack(
        [np.clip(b + norm_m * (p - b), 0, 255).astype(np.uint8) for b, p in zip(base_rgb, peak_rgb)],
        axis=-1,
    )
    return Image.fromarray(rgb), norm_m, g_mul


def fit_aspect(im: Image.Image, box_w: int, box_h: int, pad_rgb: tuple[int, int, int] = (18, 22, 27)) -> Image.Image:
    src_w, src_h = im.size
    scale = min(box_w / src_w, box_h / src_h)
    nw, nh = max(1, round(src_w * scale)), max(1, round(src_h * scale))
    resized = im.resize((nw, nh), Image.Resampling.LANCZOS)
    if nw == box_w and nh == box_h:
        return resized
    canvas = Image.new("RGB", (box_w, box_h), pad_rgb)
    canvas.paste(resized, ((box_w - nw) // 2, (box_h - nh) // 2))
    return canvas


def _place(
    sheet: Image.Image,
    draw: ImageDraw.ImageDraw,
    f_title: ImageFont.ImageFont | ImageFont.FreeTypeFont,
    f_spec: ImageFont.ImageFont | ImageFont.FreeTypeFont,
    label: str,
    im: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    head: int,
    title_col: tuple[int, int, int],
    right_label: str | None = None,
) -> None:
    draw.text((x + 4, y + 5), label, font=f_title, fill=title_col)
    if right_label:
        draw.text((x + w - 4, y + 7), right_label, font=f_spec, fill=(148, 163, 184), anchor="ra")
    sheet.paste(fit_aspect(im, w, h), (x, y + head))
    draw.rectangle([x - 1, y + head - 1, x + w, y + head + h], outline=(71, 85, 105), width=1)


def _dog_dim_label(sig_out: float, g_mul: float, src_w: int, vb_w: float | None) -> str:
    sig_in = sig_out * 0.5
    vb_part = f" ({sig_out * vb_w / src_w:.0f}→{sig_in * vb_w / src_w:.0f} vb)" if vb_w else ""
    return f"DoG σ {sig_out:g}→{sig_in:g} px{vb_part} · |∇|·{g_mul:.1f}"


def render_landscape(
    src_rgb: Image.Image,
    plate_comp: Image.Image,
    plate_ab: Image.Image,
    plate_outer: Image.Image,
    plate_mid: Image.Image,
    plate_inner: Image.Image,
    name: str,
    src_w: int,
    src_h: int,
    vb_w: float | None,
    sig_outer: float,
    sig_mid: float,
    sig_inner: float,
    gm_outer: float,
    gm_mid: float,
    gm_inner: float,
    iso_l: float,
    min_s: float,
    pct_exact: float,
    out_path: Path,
) -> None:
    f_title, f_spec = load_fonts()
    ar = src_w / src_h
    cw = 640
    ch = max(280, min(860, round(cw / ar)))
    head, gap, pad, footer_h = 28, 20, 24, 26

    sheet_w = pad + 3 * cw + 2 * gap + pad
    sheet_h = pad + 3 * (head + ch) + 2 * gap + footer_h + pad
    sheet = Image.new("RGB", (sheet_w, sheet_h), (24, 28, 34))
    draw = ImageDraw.Draw(sheet)

    col_x = [pad + i * (cw + gap) for i in range(3)]
    row_y = [pad + i * (head + ch + gap) for i in range(3)]

    hero_w = 2 * cw + gap
    hero_h = 2 * ch + head + gap
    _place(sheet, draw, f_title, f_spec, f"{name} in", src_rgb, col_x[0], row_y[0], hero_w, hero_h, head, (248, 250, 252), f"{src_w} × {src_h} px · sRGB D65")
    _place(sheet, draw, f_title, f_spec, ENCODER_TITLES["composite"], plate_comp, col_x[0], row_y[2], cw, ch, head, (226, 232, 240), f"R={sig_outer:g}→{sig_outer*0.5:g} · G={sig_mid:g}→{sig_mid*0.5:g} · B={sig_inner:g}→{sig_inner*0.5:g}")
    _place(sheet, draw, f_title, f_spec, ENCODER_TITLES["chroma"], plate_ab, col_x[1], row_y[2], cw, ch, head, (226, 224, 218), f"iso-L*={iso_l:g} · min_s={min_s:.3f} · {pct_exact:.1f}%")
    _place(sheet, draw, f_title, f_spec, ENCODER_TITLES["outer"], plate_outer, col_x[2], row_y[0], cw, ch, head, (236, 194, 158), _dog_dim_label(sig_outer, gm_outer, src_w, vb_w))
    _place(sheet, draw, f_title, f_spec, ENCODER_TITLES["mid"], plate_mid, col_x[2], row_y[1], cw, ch, head, (226, 224, 218), _dog_dim_label(sig_mid, gm_mid, src_w, vb_w))
    _place(sheet, draw, f_title, f_spec, ENCODER_TITLES["inner"], plate_inner, col_x[2], row_y[2], cw, ch, head, (184, 214, 244), _dog_dim_label(sig_inner, gm_inner, src_w, vb_w))

    footer_y = row_y[2] + head + ch + 10
    draw.text((col_x[0] + 4, footer_y), ENCODER_TITLES["footer"], font=f_spec, fill=(148, 163, 184))

    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path)
    print(f"Wrote {out_path} ({sheet_w}x{sheet_h}) | chroma min_s={min_s:.3f} exact={pct_exact:.1f}%")


def render_portrait(
    src_rgb: Image.Image,
    plate_inner: Image.Image,
    plate_mid: Image.Image,
    plate_outer: Image.Image,
    name: str,
    src_w: int,
    src_h: int,
    vb_w: float | None,
    sig_inner: float,
    sig_mid: float,
    sig_outer: float,
    gm_inner: float,
    gm_mid: float,
    gm_outer: float,
    out_path: Path,
) -> None:
    f_title, f_spec = load_fonts()
    ar = src_w / src_h
    cw = 500
    ch = max(220, min(680, round(cw / ar)))
    head, gap, pad, footer_h = 28, 20, 24, 26
    hero_w = 3 * cw + 2 * gap
    hero_h = max(320, min(1200, round(hero_w / ar)))

    sheet_w = pad + hero_w + pad
    sheet_h = pad + (head + hero_h) + gap + (head + ch) + footer_h + pad
    sheet = Image.new("RGB", (sheet_w, sheet_h), (24, 28, 34))
    draw = ImageDraw.Draw(sheet)

    _place(sheet, draw, f_title, f_spec, f"{name} in", src_rgb, pad, pad, hero_w, hero_h, head, (248, 250, 252), f"{src_w} × {src_h} px · sRGB D65")

    y_row = pad + head + hero_h + gap
    row = [
        (ENCODER_TITLES["inner"], plate_inner, (184, 214, 244), _dog_dim_label(sig_inner, gm_inner, src_w, vb_w)),
        (ENCODER_TITLES["mid"], plate_mid, (226, 224, 218), _dog_dim_label(sig_mid, gm_mid, src_w, vb_w)),
        (ENCODER_TITLES["outer"], plate_outer, (236, 194, 158), _dog_dim_label(sig_outer, gm_outer, src_w, vb_w)),
    ]
    for i, (label, im, col, rlabel) in enumerate(row):
        _place(sheet, draw, f_title, f_spec, label, im, pad + i * (cw + gap), y_row, cw, ch, head, col, rlabel)

    footer_y = y_row + head + ch + 10
    draw.text((pad + 4, footer_y), ENCODER_TITLES["footer"], font=f_spec, fill=(148, 163, 184))

    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path)
    print(f"Wrote {out_path} ({sheet_w}x{sheet_h})")


def main() -> None:
    parser = argparse.ArgumentParser(description="Render the canonical Encoder View (swap only the input file path; overwrites in place).")
    parser.add_argument("input", type=Path, help="Input .svg or raster image path")
    parser.add_argument("output", nargs="?", type=Path, default=None, help="Output PNG path (defaults 1-to-1 for .svg -> .png)")
    parser.add_argument("--mode", choices=("portrait", "landscape"), default="portrait", help="Sheet layout mode (default: portrait; always writes one file, no suffix)")
    parser.add_argument("--bg", default="#d1d3d4", help="Background hex for SVG rasterization (default: #d1d3d4)")
    parser.add_argument("--raster-major", type=int, default=2048, help="Major pixel dimension for convolution base")
    parser.add_argument("--scales", default="64,32,16", help="Outer,Mid,Inner Gaussian radii (comma-separated)")
    parser.add_argument("--iso-l", type=float, default=68.0, help="Constant L* lightness for (a*, b*) chroma panel")
    args = parser.parse_args()

    if args.output is not None:
        out_path = args.output
    elif args.input.suffix.lower() == ".svg":
        out_path = args.input.with_suffix(".png")
    else:
        parser.error("Provide an explicit [output] PNG path when input is already a raster image.")

    sig_outer, sig_mid, sig_inner = [float(s.strip()) for s in args.scales.split(",")]
    vb_w = probe_svg_viewbox_width(args.input)
    src_rgb = load_source_rgb(args.input, args.raster_major, args.bg)
    src_w, src_h = src_rgb.size
    l_star, a_star, b_star = srgb_to_cielab(np.asarray(src_rgb))

    l_u8 = np.clip((l_star / 100.0) * 255.0, 0, 255).astype(np.uint8)
    l_pil = Image.fromarray(l_u8, mode="L")

    # Restrained cool blue-daylight -> neutral -> warm tungsten ramp
    plate_inner, e_inner, gm_inner = dog_scale_plate(l_pil, sig_inner, (14, 18, 26), (184, 214, 244))
    plate_mid, e_mid, gm_mid = dog_scale_plate(l_pil, sig_mid, (17, 18, 20), (226, 224, 218))
    plate_outer, e_outer, gm_outer = dog_scale_plate(l_pil, sig_outer, (22, 17, 15), (236, 194, 158))

    if args.mode == "landscape":
        plate_ab, min_s, pct_exact = build_iso_chroma_panel(a_star, b_star, args.iso_l)
        plate_comp = Image.fromarray(np.stack([
            np.clip(10 + e_outer * 245, 0, 255).astype(np.uint8),
            np.clip(12 + e_mid * 243, 0, 255).astype(np.uint8),
            np.clip(18 + e_inner * 237, 0, 255).astype(np.uint8),
        ], axis=-1))
        render_landscape(
            src_rgb, plate_comp, plate_ab, plate_outer, plate_mid, plate_inner,
            args.input.name, src_w, src_h, vb_w, sig_outer, sig_mid, sig_inner,
            gm_outer, gm_mid, gm_inner, args.iso_l, min_s, pct_exact, out_path,
        )
    else:
        render_portrait(
            src_rgb, plate_inner, plate_mid, plate_outer,
            args.input.name, src_w, src_h, vb_w, sig_inner, sig_mid, sig_outer,
            gm_inner, gm_mid, gm_outer, out_path,
        )


if __name__ == "__main__":
    main()
