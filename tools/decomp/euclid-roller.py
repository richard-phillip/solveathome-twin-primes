#!/usr/bin/env python3
"""Build the Euclid opening-register roller in Blender 5.1+.

Canonical generator/output pair:
  - Script: tools/euclid-roller.py
  - Scene:  tools/euclid-roller.blend
  - Still:  tools/euclid-roller.png
  - Video:  tools/euclid-roller.mp4 (--video; --workbench for ~12s screen render)

Two seamless camera-tracked cycles (240 frames @ 24 fps = 10.0 s):
  - Cycle 1 (frames   1 -> 121, y = 0 -> 1): `Superposition: False` (no green copy)
  - Cycle 2 (frames 121 -> 241, y = 1 -> 2): `Superposition: True`  (duplicates green onto P & primes)
Each full `t` = 2 x (`t / 2`) SO(2) half-cycles.
"""

import argparse
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

# ---------------------------------------------------------------------------
# Parametric contract (single source of truth)
# ---------------------------------------------------------------------------

# Animation timing: LCM(24, 30) = 120 frames per full `t` revolution.
# Two full `t` cycles (False then True) = 240 frames (10.0 s @ 24 fps).
FPS = 24
CYCLE_FRAMES = math.lcm(24, 30)  # 120 frames per `t` (2 x 60-frame SO(2) half-cycles)
NUM_CYCLES = 2                   # Cycle 0: False, Cycle 1: True
TOTAL_FRAMES = CYCLE_FRAMES * NUM_CYCLES  # 240
FRAME_START = 1
FRAME_END = TOTAL_FRAMES
HALF_STEPS = CYCLE_FRAMES // 2   # 60

# Spatial contract: 1:1 world units along the t-axis (+Y).
T_STEP = 1.0
WHEEL_RADIUS = T_STEP / (2.0 * math.pi)  # ~0.159155 m (outer rolling surface)

# Discretionary register spacing along X (5 bays / 6 rims).
# Bay order: (t, primes, P, shade, sol)
REGISTER_SPACING = 0.160
BAY_RATIOS = (1.15, 1.4, 1.0, 0.85, 1.0)

# Beveled curve-path thicknesses (world units).
RIM_AXIAL_WIDTH = 0.014
RIM_RADIAL_THICK = 0.024
RIM_CHAMFER = 0.0012
AXLE_BEVEL = 0.0070
SPOKE_BEVEL = 0.0038
GUIDE_BEVEL = 0.0028
TICK_BEVEL = 0.0038
AXIS_BEVEL = 0.0042

# Open-top register sockets (Golden Ratio ranks down from 0.090 m equilateral cube).
PHI = (1.0 + math.sqrt(5.0)) * 0.5
REG_BASE_SIZE = 0.090
REG_FOOTPRINT = REG_BASE_SIZE / PHI      # ~0.05562 m (X == Y)
REG_HEIGHT = REG_FOOTPRINT / PHI         # ~0.03438 m (Z)
REG_WALL = 0.006 / PHI                   # ~0.00371 m
REG_BEVEL = 0.0014 / PHI                 # ~0.00087 m

# Register state tokens: dark rounded-rectangle puck + color-coded sphere bead.
# Palette pulled directly from tools/euclid-optimized.py in bay order (t, primes, P, shade, sol).
TOKEN_BASE_XY = 0.040
TOKEN_BASE_H = 0.018
TOKEN_BASE_BEVEL = 0.0055
TOKEN_SPHERE_R = 0.0125
TOKEN_SPHERE_OFFSET_Z = TOKEN_BASE_H + 0.0075
TOKEN_STACK_Z = REG_WALL + TOKEN_SPHERE_OFFSET_Z + TOKEN_SPHERE_R

TOKEN_COLORS_SRGB = (
    ("t",      (252, 211,  77)),  # Bay 0: AMBER
    ("primes", (226,  72, 132)),  # Bay 1: ROSE
    ("P",      ( 56, 189, 248)),  # Bay 2: SKY
    ("shade",  None),             # Bay 3: empty intermediate temp register
    ("sol",    ( 52, 211, 153)),  # Bay 4: EMERALD
)
TOKEN_DARK_BASE_SRGB = (20, 28, 44)

# Outer vertical rims to omit (indices from Bay 0 `t` = 0 .. outer `sol` = 5).
# Counting from closest to camera (`Rim_5` = 0): positions 1 and 2 are `Rim_4` and `Rim_3`
# (the two interior rims bridging P <-> shade <-> sol).
OMIT_RIMS = {3, 4}

# Single interior vertical logic wheel mounted directly on the X axle inside Bay 0 (`t`).
# Slightly smaller than outer WHEEL_RADIUS so its bottom clears both Z=0 and the register sockets,
# with forward-pointing (+Y) rotational identity, rolling forward and sliding left/right along X.
LOGIC_RADIUS = 0.122     # ~77% of WHEEL_RADIUS (bottom z = 0.0372 m > socket height 0.0344 m)
LOGIC_WIDTH = 0.012      # flat thickness along X axle
LOGIC_THICK = 0.015      # radial wall depth in YZ plane
LOGIC_CHAMFER = 0.0010
LOGIC_SLIDE_X = 0.055    # left/right travel amplitude along X inside Bay 0 (zero rim collision)

# Dedicated green `sol` eccentric transfer wheel (vertical Z spindle on `x_shade`).
SOL_WHEEL_WIDTH = 0.010
SOL_WHEEL_THICK = 0.013
SOL_WHEEL_CHAMFER = 0.0010
SOL_SWING_ANGLE = math.pi * 0.5  # exact pi/2 lateral sweep per SO(2) half-cycle
SOL_PICKUP_DROP = 0.008
SOL_WHEEL_Z_START = REG_WALL + TOKEN_SPHERE_OFFSET_Z + TOKEN_SPHERE_R + SOL_PICKUP_DROP
SOL_WHEEL_Z_APEX = (2.0 * WHEEL_RADIUS) + 0.024

RIM_CENTER_RADIUS = WHEEL_RADIUS - (RIM_RADIAL_THICK * 0.5)

# Extended repeating track so there is zero pop-in anywhere across both cycles.
T_RAIL_START = -3.0
T_RAIL_END = 10.0
T_ROW_RANGE = range(-3, 11)  # 14 identical rows (y = -3 .. 10)

# Output paths.
REPO_ROOT = Path(__file__).resolve().parent.parent
OUT_BLEND = REPO_ROOT / "tools" / "euclid-roller.blend"
OUT_PNG = REPO_ROOT / "tools" / "euclid-roller.png"
OUT_MP4 = REPO_ROOT / "tools" / "euclid-roller.mp4"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def srgb_to_linear(rgb_255: tuple[int, int, int]) -> tuple[float, float, float, float]:
    out = []
    for ch in rgb_255:
        c = ch / 255.0
        lin = c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
        out.append(lin)
    return (out[0], out[1], out[2], 1.0)


def make_material(
    name: str,
    rgba: tuple[float, float, float, float],
    metallic: float = 0.0,
    roughness: float = 0.45,
) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.diffuse_color = rgba
    mat.metallic = metallic
    mat.roughness = roughness
    if mat.node_tree is None:
        mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


def make_hud_fade_material(name: str, rgba: tuple[float, float, float, float]) -> tuple[bpy.types.Material, bpy.types.NodeSocket]:
    """Create a crisp unlit transparent-capable material for camera HUD text fading."""
    mat = bpy.data.materials.new(name=name)
    mat.diffuse_color = rgba
    if mat.node_tree is None:
        mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    mix = nt.nodes.new("ShaderNodeMixShader")
    trans = nt.nodes.new("ShaderNodeBsdfTransparent")
    emit = nt.nodes.new("ShaderNodeEmission")
    emit.inputs["Color"].default_value = rgba
    emit.inputs["Strength"].default_value = 1.0

    mix.inputs["Fac"].default_value = 1.0
    nt.links.new(trans.outputs["BSDF"], mix.inputs[1])
    nt.links.new(emit.outputs["Emission"], mix.inputs[2])
    nt.links.new(mix.outputs["Shader"], out.inputs["Surface"])
    return mat, mix.inputs["Fac"]


def get_or_create_collection(name: str, parent: bpy.types.Collection | None = None) -> bpy.types.Collection:
    coll = bpy.data.collections.new(name)
    if parent is None:
        bpy.context.scene.collection.children.link(coll)
    else:
        parent.children.link(coll)
    return coll


def make_poly_curve(
    name: str,
    points: list[tuple[float, float, float]],
    bevel_depth: float,
    material: bpy.types.Material,
    collection: bpy.types.Collection,
    cyclic: bool = False,
    bevel_resolution: int = 8,
    parent: bpy.types.Object | None = None,
) -> bpy.types.Object:
    curve_data = bpy.data.curves.new(name=f"{name}_Curve", type="CURVE")
    curve_data.dimensions = "3D"
    curve_data.fill_mode = "FULL"
    curve_data.bevel_depth = bevel_depth
    curve_data.bevel_resolution = bevel_resolution
    curve_data.use_fill_caps = True

    spline = curve_data.splines.new(type="POLY")
    spline.points.add(len(points) - 1)
    for idx, (x, y, z) in enumerate(points):
        spline.points[idx].co = (x, y, z, 1.0)
    spline.use_cyclic_u = cyclic
    curve_data.materials.append(material)

    obj = bpy.data.objects.new(name, curve_data)
    collection.objects.link(obj)
    if parent is not None:
        obj.parent = parent
    return obj


def make_rect_profile_curve(
    name: str,
    width: float,
    height: float,
    chamfer: float,
    collection: bpy.types.Collection,
) -> bpy.types.Object:
    hx = width * 0.5
    hy = height * 0.5
    c = min(chamfer, hx * 0.45, hy * 0.45)
    pts = [
        (hx - c, -hy, 0.0),
        (hx, -hy + c, 0.0),
        (hx, hy - c, 0.0),
        (hx - c, hy, 0.0),
        (-hx + c, hy, 0.0),
        (-hx, hy - c, 0.0),
        (-hx, -hy + c, 0.0),
        (-hx + c, -hy, 0.0),
    ]
    curve_data = bpy.data.curves.new(name=f"{name}_Curve", type="CURVE")
    curve_data.dimensions = "2D"
    spline = curve_data.splines.new(type="POLY")
    spline.points.add(len(pts) - 1)
    for idx, (x, y, z) in enumerate(pts):
        spline.points[idx].co = (x, y, z, 1.0)
    spline.use_cyclic_u = True

    obj = bpy.data.objects.new(name, curve_data)
    obj.hide_render = True
    obj.hide_viewport = True
    collection.objects.link(obj)
    return obj


def make_circle_curve_yz(
    name: str,
    x_pos: float,
    radius: float,
    bevel_profile: bpy.types.Object,
    material: bpy.types.Material,
    collection: bpy.types.Collection,
    parent: bpy.types.Object | None = None,
) -> bpy.types.Object:
    curve_data = bpy.data.curves.new(name=f"{name}_Curve", type="CURVE")
    curve_data.dimensions = "3D"
    curve_data.fill_mode = "FULL"
    curve_data.bevel_mode = "OBJECT"
    curve_data.bevel_object = bevel_profile
    curve_data.use_fill_caps = True
    curve_data.resolution_u = 24

    spline = curve_data.splines.new(type="BEZIER")
    k = (4.0 / 3.0) * math.tan(math.pi / 8.0) * radius
    spline.bezier_points.add(3)
    coords = [
        ((x_pos, radius, 0.0), (x_pos, radius, -k), (x_pos, radius, k)),
        ((x_pos, 0.0, radius), (x_pos, k, radius), (x_pos, -k, radius)),
        ((x_pos, -radius, 0.0), (x_pos, -radius, k), (x_pos, -radius, -k)),
        ((x_pos, 0.0, -radius), (x_pos, -k, -radius), (x_pos, k, -radius)),
    ]
    for bp, (co, hl, hr) in zip(spline.bezier_points, coords):
        bp.co = co
        bp.handle_left_type = "FREE"
        bp.handle_right_type = "FREE"
        bp.handle_left = hl
        bp.handle_right = hr
    spline.use_cyclic_u = True
    curve_data.materials.append(material)

    obj = bpy.data.objects.new(name, curve_data)
    collection.objects.link(obj)
    if parent is not None:
        obj.parent = parent
    return obj


def make_open_tray(
    name: str,
    center_x: float,
    center_y: float,
    width_x: float,
    depth_y: float,
    height_z: float,
    wall: float,
    material: bpy.types.Material,
    collection: bpy.types.Collection,
    bevel_width: float = 0.0012,
) -> bpy.types.Object:
    hx = width_x * 0.5
    hy = depth_y * 0.5
    ix = hx - wall
    iy = hy - wall

    bm = bmesh.new()
    b0 = bm.verts.new((-hx, -hy, 0.0))
    b1 = bm.verts.new((hx, -hy, 0.0))
    b2 = bm.verts.new((hx, hy, 0.0))
    b3 = bm.verts.new((-hx, hy, 0.0))
    t0 = bm.verts.new((-hx, -hy, height_z))
    t1 = bm.verts.new((hx, -hy, height_z))
    t2 = bm.verts.new((hx, hy, height_z))
    t3 = bm.verts.new((-hx, hy, height_z))
    ti0 = bm.verts.new((-ix, -iy, height_z))
    ti1 = bm.verts.new((ix, -iy, height_z))
    ti2 = bm.verts.new((ix, iy, height_z))
    ti3 = bm.verts.new((-ix, iy, height_z))
    f0 = bm.verts.new((-ix, -iy, wall))
    f1 = bm.verts.new((ix, -iy, wall))
    f2 = bm.verts.new((ix, iy, wall))
    f3 = bm.verts.new((-ix, iy, wall))

    bm.faces.new((b3, b2, b1, b0))
    bm.faces.new((b0, b1, t1, t0))
    bm.faces.new((b1, b2, t2, t1))
    bm.faces.new((b2, b3, t3, t2))
    bm.faces.new((b3, b0, t0, t3))
    bm.faces.new((t0, t1, ti1, ti0))
    bm.faces.new((t1, t2, ti2, ti1))
    bm.faces.new((t2, t3, ti3, ti2))
    bm.faces.new((t3, t0, ti0, ti3))
    bm.faces.new((ti0, ti1, f1, f0))
    bm.faces.new((ti1, ti2, f2, f1))
    bm.faces.new((ti2, ti3, f3, f2))
    bm.faces.new((ti3, ti0, f0, f3))
    bm.faces.new((f0, f1, f2, f3))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    mesh = bpy.data.meshes.new(f"{name}_Mesh")
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(material)

    obj = bpy.data.objects.new(name, mesh)
    obj.location = (center_x, center_y, 0.0)
    collection.objects.link(obj)

    bv = obj.modifiers.new(name="EdgeBevel", type="BEVEL")
    bv.width = bevel_width
    bv.segments = 2
    bv.limit_method = "ANGLE"
    bv.angle_limit = math.radians(30.0)
    return obj


def make_token(
    name: str,
    center_x: float,
    base_y: float,
    floor_z: float,
    base_material: bpy.types.Material,
    sphere_material: bpy.types.Material,
    collection: bpy.types.Collection,
) -> bpy.types.Object:
    root = bpy.data.objects.new(name, None)
    root.empty_display_type = "PLAIN_AXES"
    root.empty_display_size = 0.02
    root.location = (center_x, base_y, floor_z)
    collection.objects.link(root)

    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= TOKEN_BASE_XY
        v.co.y *= TOKEN_BASE_XY
        v.co.z = (v.co.z + 0.5) * TOKEN_BASE_H
    puck_mesh = bpy.data.meshes.new(f"{name}_Base_Mesh")
    bm.to_mesh(puck_mesh)
    bm.free()
    puck_mesh.materials.append(base_material)

    puck = bpy.data.objects.new(f"{name}_Base", puck_mesh)
    puck.parent = root
    collection.objects.link(puck)

    bv = puck.modifiers.new(name="RoundBevel", type="BEVEL")
    bv.width = TOKEN_BASE_BEVEL
    bv.segments = 4
    bv.limit_method = "NONE"

    bm_s = bmesh.new()
    bmesh.ops.create_uvsphere(bm_s, u_segments=32, v_segments=16, radius=TOKEN_SPHERE_R)
    for f in bm_s.faces:
        f.smooth = True
    sph_mesh = bpy.data.meshes.new(f"{name}_Sphere_Mesh")
    bm_s.to_mesh(sph_mesh)
    bm_s.free()
    sph_mesh.materials.append(sphere_material)

    sph = bpy.data.objects.new(f"{name}_Sphere", sph_mesh)
    sph.location = (0.0, 0.0, TOKEN_SPHERE_OFFSET_Z)
    sph.parent = root
    collection.objects.link(sph)
    return root


def make_hud_text(
    name: str,
    body: str,
    local_pos: tuple[float, float, float],
    size: float,
    material: bpy.types.Material,
    camera: bpy.types.Object,
    collection: bpy.types.Collection,
) -> bpy.types.Object:
    font_data = bpy.data.curves.new(name=f"{name}_Font", type="FONT")
    font_data.body = body
    font_data.size = size
    font_data.align_x = "LEFT"
    font_data.align_y = "TOP"
    font_data.materials.append(material)

    # Prefer clean macOS sans-serif if present
    for fp in (
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/SFNS.ttf",
        "/Library/Fonts/Arial.ttf",
    ):
        if Path(fp).exists():
            try:
                font_data.font = bpy.data.fonts.load(fp, check_existing=True)
                break
            except Exception:
                pass

    obj = bpy.data.objects.new(name, font_data)
    obj.parent = camera
    obj.location = local_pos
    obj.visible_shadow = False
    collection.objects.link(obj)
    return obj


def set_linear_interpolation(obj: bpy.types.Object) -> None:
    ad = obj.animation_data
    if not ad or not ad.action:
        return
    action = ad.action
    fcurves = getattr(action, "fcurves", None)
    if fcurves is not None:
        for fc in fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "LINEAR"
        return
    for layer in getattr(action, "layers", ()):
        for strip in getattr(layer, "strips", ()):
            for cbag in getattr(strip, "channelbags", ()):
                for fc in getattr(cbag, "fcurves", ()):
                    for kp in fc.keyframe_points:
                        kp.interpolation = "LINEAR"


def set_node_keyframe_linear(mat: bpy.types.Material, socket: bpy.types.NodeSocket, keyframes: list[tuple[int, float]]) -> None:
    for frame, val in keyframes:
        socket.default_value = val
        socket.keyframe_insert(data_path="default_value", frame=frame)
    nt = mat.node_tree
    if not nt or not nt.animation_data or not nt.animation_data.action:
        return
    action = nt.animation_data.action
    for fc in getattr(action, "fcurves", ()):
        for kp in fc.keyframe_points:
            kp.interpolation = "LINEAR"
    for layer in getattr(action, "layers", ()):
        for strip in getattr(layer, "strips", ()):
            for cbag in getattr(strip, "channelbags", ()):
                for fc in getattr(cbag, "fcurves", ()):
                    for kp in fc.keyframe_points:
                        kp.interpolation = "LINEAR"


def compute_bay_positions(spacing: float, ratios: tuple[float, ...]) -> tuple[list[float], list[float]]:
    widths = [spacing * r for r in ratios]
    total_w = sum(widths)
    x0 = -total_w * 0.5
    rims = [x0]
    centers = []
    acc = x0
    for w in widths:
        centers.append(acc + w * 0.5)
        acc += w
        rims.append(acc)
    return rims, centers


def aim_object_at(obj: bpy.types.Object, target: Vector) -> None:
    direction = target - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


# ---------------------------------------------------------------------------
# Scene builder
# ---------------------------------------------------------------------------

def build_scene(render_video: bool = False, use_workbench: bool = False) -> None:
    clear_scene()
    scene = bpy.context.scene

    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    scene.frame_start = FRAME_START
    scene.frame_end = FRAME_END
    scene.frame_set(FRAME_START)

    world = bpy.data.worlds.new("World")
    scene.world = world
    world.color = (0.91, 0.92, 0.94)
    if world.node_tree is None:
        world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg is not None:
        bg.inputs["Color"].default_value = (0.91, 0.92, 0.94, 1.0)
        bg.inputs["Strength"].default_value = 0.72

    # Materials
    mat_rim = make_material("Rim_Ink", (0.04, 0.06, 0.11, 1.0), metallic=0.65, roughness=0.32)
    mat_axle = make_material("Axle_Steel", (0.28, 0.34, 0.42, 1.0), metallic=0.80, roughness=0.28)
    mat_spoke = make_material("Spoke_Slate", (0.36, 0.42, 0.50, 1.0), metallic=0.55, roughness=0.38)
    mat_index = make_material("Index_Amber", (0.86, 0.56, 0.15, 1.0), metallic=0.35, roughness=0.35)
    mat_inner_ring = make_material("Inner_Ring_Steel", (0.40, 0.46, 0.55, 1.0), metallic=0.72, roughness=0.30)
    mat_inner_idx = make_material("Inner_Index_Cyan", srgb_to_linear((56, 189, 248)), metallic=0.35, roughness=0.30)
    mat_sol_arc = make_material("Sol_Path_Emerald", srgb_to_linear((52, 211, 153)), metallic=0.20, roughness=0.38)
    mat_sup_arc = make_material("Superpos_Violet", srgb_to_linear((167, 139, 250)), metallic=0.18, roughness=0.30)
    mat_neg_arc = make_material("Negative_Coral", srgb_to_linear((248, 113, 113)), metallic=0.18, roughness=0.30)
    mat_t_arc = make_material("T_Cycloid_Amber", srgb_to_linear((252, 211, 77)), metallic=0.20, roughness=0.40)
    mat_axis = make_material("Axis_Ink", (0.14, 0.18, 0.25, 1.0), metallic=0.2, roughness=0.55)
    mat_guide = make_material("Lane_Guide", (0.58, 0.62, 0.68, 1.0), metallic=0.0, roughness=0.65)
    mat_tray = make_material("Tray_Uniform", (0.29, 0.35, 0.43, 1.0), metallic=0.20, roughness=0.50)
    mat_tray_temp = make_material("Tray_Shade_Temp", (0.42, 0.46, 0.54, 1.0), metallic=0.15, roughness=0.55)
    mat_token_base = make_material("Token_Base_Dark", srgb_to_linear(TOKEN_DARK_BASE_SRGB), metallic=0.28, roughness=0.34)
    mat_ground = make_material("Datum_Floor", (0.81, 0.82, 0.84, 1.0), metallic=0.0, roughness=0.92)

    coll_datum = get_or_create_collection("Datum_Frame")
    coll_registers = get_or_create_collection("Register_Trays")
    coll_tokens = get_or_create_collection("Register_Tokens")
    coll_guides = get_or_create_collection("Logic_Guides")
    coll_roller = get_or_create_collection("Opening_Register")
    coll_studio = get_or_create_collection("Studio")

    rim_xs, bay_xs = compute_bay_positions(REGISTER_SPACING, BAY_RATIOS)
    total_w = rim_xs[-1] - rim_xs[0]
    axle_pad = 0.085
    axis_x = rim_xs[0] - 0.14

    # 1. Extended ground datum plane (eliminates horizon pop-in across 2 cycles)
    ground_len = (T_RAIL_END - T_RAIL_START) + 6.0
    ground_mid_y = 0.5 * (T_RAIL_START + T_RAIL_END)
    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(0.0, ground_mid_y, -0.001))
    ground = bpy.context.active_object
    ground.name = "Ground_Datum_Plane"
    ground.scale = (total_w + 2.40, ground_len, 1.0)
    ground.data.materials.append(mat_ground)
    for c in list(ground.users_collection):
        c.objects.unlink(ground)
    coll_datum.objects.link(ground)

    # 2. Extended T-axis rail with full `t` and half-step `t/2` (SO(2)) ticks
    make_poly_curve("T_Axis_Rail", [(axis_x, T_RAIL_START, 0.0), (axis_x, T_RAIL_END, 0.0)], AXIS_BEVEL, mat_axis, coll_datum)
    for r_y in T_ROW_RANGE:
        y = float(r_y) * T_STEP
        make_poly_curve(f"T_Tick_{r_y}", [(axis_x - 0.048, y, 0.0), (axis_x + 0.048, y, 0.0)], TICK_BEVEL, mat_axis, coll_datum)
        half_y = y + 0.5 * T_STEP
        if half_y <= T_RAIL_END:
            make_poly_curve(f"T_HalfTick_{r_y}", [(axis_x - 0.024, half_y, 0.0), (axis_x + 0.024, half_y, 0.0)], GUIDE_BEVEL, mat_guide, coll_datum)

    # 3. Five extended laminar pipe guides
    for i, bx in enumerate(bay_xs):
        make_poly_curve(f"Bay_Guide_{i}", [(bx, T_RAIL_START, 0.0), (bx, T_RAIL_END, 0.0)], GUIDE_BEVEL, mat_guide, coll_datum)

    # 4. Uniform repeating register bars & open-top sockets (zero pop-in / seamless loop)
    bar_pad = 0.04
    inner_xy = REG_FOOTPRINT - 2.0 * REG_WALL
    inner_z = REG_HEIGHT - REG_WALL
    for r_y in T_ROW_RANGE:
        reg_y = float(r_y) * T_STEP
        make_poly_curve(
            f"Register_Bar_{r_y}",
            [(rim_xs[0] - bar_pad, reg_y, 0.0), (rim_xs[-1] + bar_pad, reg_y, 0.0)],
            GUIDE_BEVEL,
            mat_guide,
            coll_datum,
        )
        for bay_idx, bx in enumerate(bay_xs):
            bay_clear = (rim_xs[bay_idx + 1] - rim_xs[bay_idx]) - RIM_AXIAL_WIDTH
            side_gap = (bay_clear - REG_FOOTPRINT) * 0.5
            assert side_gap > 0.02, f"bay {bay_idx} too tight: gap={side_gap}"
            t_mat = mat_tray_temp if bay_idx == 3 else mat_tray
            make_open_tray(
                f"Register_{r_y}_Bay_{bay_idx}",
                bx,
                reg_y,
                REG_FOOTPRINT,
                REG_FOOTPRINT,
                REG_HEIGHT,
                REG_WALL,
                t_mat,
                coll_registers,
                bevel_width=REG_BEVEL,
            )

    x_t, x_primes, x_P, x_shade, x_sol = bay_xs
    logic_center_r = LOGIC_RADIUS - (LOGIC_THICK * 0.5)
    sol_wheel_r = x_sol - x_shade
    sol_wheel_center_r = sol_wheel_r - (SOL_WHEEL_THICK * 0.5)
    drop_z = TOKEN_SPHERE_OFFSET_Z + TOKEN_SPHERE_R + SOL_PICKUP_DROP

    def sol_transfer_pos(y_base: float, phase: float) -> tuple[float, float, float]:
        """Exact position directly beneath Sol_Transfer_Wheel pickup tip."""
        theta = SOL_SWING_ANGLE * phase
        wheel_z = SOL_WHEEL_Z_START + (SOL_WHEEL_Z_APEX - SOL_WHEEL_Z_START) * math.sin(math.pi * 0.5 * phase)
        return (
            x_shade + sol_wheel_r * math.cos(theta),
            y_base + sol_wheel_r * math.sin(theta),
            wheel_z - drop_z,
        )

    def branch_pos(y_start: float, apex: tuple[float, float, float], s2: float, target_x: float, target_z: float) -> tuple[float, float, float]:
        ease = 0.5 * (1.0 - math.cos(math.pi * s2))
        tx = apex[0] + (target_x - apex[0]) * ease
        ty = apex[1] + ((y_start + T_STEP) - apex[1]) * s2
        tz = target_z + (apex[2] - target_z) * math.cos(math.pi * 0.5 * s2)
        return (tx, ty, tz)

    def set_visibility(obj: bpy.types.Object, frame: int, visible: bool) -> None:
        obj.scale = (1.0, 1.0, 1.0) if visible else (0.001, 0.001, 0.001)
        obj.hide_render = not visible
        obj.keyframe_insert(data_path="scale", frame=frame)
        obj.keyframe_insert(data_path="hide_render", frame=frame)

    # 4c. Standard tokens (`t`, `primes`, `P`) roll cycloid over BOTH cycles (y = 0 -> 1 -> 2)
    mat_sol_sphere = None
    tok_refs = {}
    for bay_idx, (bx, (tok_label, tok_srgb)) in enumerate(zip(bay_xs, TOKEN_COLORS_SRGB)):
        if tok_srgb is None:
            continue
        mat_tok = make_material(f"Token_Sphere_{tok_label}", srgb_to_linear(tok_srgb), metallic=0.15, roughness=0.26)
        if tok_label == "sol":
            mat_sol_sphere = mat_tok
            continue

        tok = make_token(f"Token_{bay_idx}_{tok_label}", bx, 0.0, REG_WALL, mat_token_base, mat_tok, coll_tokens)
        tok_refs[tok_label] = tok
        for step in range(0, TOTAL_FRAMES + 1, 2):
            frame = FRAME_START + step
            cyc_idx = min(step // CYCLE_FRAMES, NUM_CYCLES - 1)
            local_step = step - cyc_idx * CYCLE_FRAMES
            alpha = 2.0 * math.pi * (local_step / CYCLE_FRAMES)
            ty = cyc_idx * T_STEP + WHEEL_RADIUS * (alpha - math.sin(alpha))
            tz = REG_WALL + WHEEL_RADIUS * (1.0 - math.cos(alpha))
            tok.location = (bx, ty, tz)
            tok.keyframe_insert(data_path="location", frame=frame)
        set_linear_interpolation(tok)
        tok.location = (bx, 0.0, REG_WALL)

    # Primary green `sol` token rides Sol_Transfer_Wheel across Cycle 1 (False: returns to sol, NO copy)
    # and Cycle 2 first half (True: hits apex at frame 181, splits into superposition + copies onto P & primes).
    tok_sol = make_token("Token_4_sol", x_sol, 0.0, REG_WALL, mat_token_base, mat_sol_sphere, coll_tokens)
    for step in range(0, TOTAL_FRAMES + 1, 2):
        frame = FRAME_START + step
        if step <= CYCLE_FRAMES:
            # Cycle 1 (`Superposition: False`): 0 -> +pi/2 -> 0, NO duplicate
            y_base = (step / CYCLE_FRAMES) * T_STEP
            phase = (step / HALF_STEPS) if step <= HALF_STEPS else (1.0 - (step - HALF_STEPS) / HALF_STEPS)
            tok_sol.location = sol_transfer_pos(y_base, phase)
            tok_sol.keyframe_insert(data_path="location", frame=frame)
            set_visibility(tok_sol, frame, True)
        elif step <= CYCLE_FRAMES + HALF_STEPS:
            # Cycle 2 first half (`Superposition: True`): rise 0 -> +pi/2 to apex
            local_s = step - CYCLE_FRAMES
            y_base = (step / CYCLE_FRAMES) * T_STEP
            phase = local_s / HALF_STEPS
            tok_sol.location = sol_transfer_pos(y_base, phase)
            tok_sol.keyframe_insert(data_path="location", frame=frame)
            set_visibility(tok_sol, frame, True)
        else:
            # After split at frame 181, carrier hides while split tokens descend
            apex_true = sol_transfer_pos(1.5 * T_STEP, 1.0)
            tok_sol.location = apex_true
            tok_sol.keyframe_insert(data_path="location", frame=frame)
            set_visibility(tok_sol, frame, False)
    set_linear_interpolation(tok_sol)
    tok_sol.location = (x_sol, 0.0, REG_WALL)
    tok_sol.scale = (1.0, 1.0, 1.0)
    tok_sol.hide_render = False

    # Cycle 2 split tokens (born at frame 181 = `CYCLE_FRAMES + HALF_STEPS`, `Superposition: True`)
    apex_true = sol_transfer_pos(1.5 * T_STEP, 1.0)
    split_step = CYCLE_FRAMES + HALF_STEPS  # 180 -> frame 181

    def make_cycle2_branch(name: str, mat_s: bpy.types.Material, target_x: float, target_z: float) -> bpy.types.Object:
        tb = make_token(name, apex_true[0], apex_true[1], apex_true[2], mat_token_base, mat_s, coll_tokens)
        for step in range(0, TOTAL_FRAMES + 1, 2):
            frame = FRAME_START + step
            if step < split_step:
                tb.location = apex_true
                tb.keyframe_insert(data_path="location", frame=frame)
                set_visibility(tb, frame, False)
            else:
                s2 = (step - split_step) / HALF_STEPS
                tb.location = branch_pos(T_STEP, apex_true, s2, target_x, target_z)
                tb.keyframe_insert(data_path="location", frame=frame)
                set_visibility(tb, frame, True)
        set_linear_interpolation(tb)
        tb.location = apex_true
        tb.scale = (0.001, 0.001, 0.001)
        tb.hide_render = True
        return tb

    # ONLY created on `Superposition: True` cycle (Cycle 2):
    make_cycle2_branch("Token_sol_true_superpos", mat_sup_arc, x_shade, REG_WALL)
    make_cycle2_branch("Token_sol_true_pos_P", mat_sol_sphere, x_P, TOKEN_STACK_Z)
    make_cycle2_branch("Token_sol_true_pos_primes", mat_sol_sphere, x_primes, TOKEN_STACK_Z)

    # Schematic guide curves on Cycle 1 (False: single loop out & back) and Cycle 2 (True: split + duplicate)
    for cyc_i in range(NUM_CYCLES):
        y0 = cyc_i * T_STEP
        t_pts = [
            (
                x_t,
                y0 + WHEEL_RADIUS * (2.0 * math.pi * (k / 40.0) - math.sin(2.0 * math.pi * (k / 40.0))),
                REG_WALL + WHEEL_RADIUS * (1.0 - math.cos(2.0 * math.pi * (k / 40.0))),
            )
            for k in range(41)
        ]
        make_poly_curve(f"T_Cycloid_Path_{cyc_i}", t_pts, 0.0015, mat_t_arc, coll_guides)

        in_pts = [sol_transfer_pos(y0 + 0.5 * T_STEP * (k / 24.0), k / 24.0) for k in range(25)]
        make_poly_curve(f"Sol_In_{cyc_i}", in_pts, 0.0017, mat_sol_arc, coll_guides)

    # Cycle 1 (`False`): single coral-red return arc back to `sol` (zero green copies!)
    false_ret_pts = [sol_transfer_pos(0.5 * T_STEP + 0.5 * T_STEP * (k / 24.0), 1.0 - k / 24.0) for k in range(25)]
    make_poly_curve("Sol_False_Return", false_ret_pts, 0.0017, mat_neg_arc, coll_guides)

    # Cycle 2 (`True`): split ring + violet superposition + 2 emerald duplicate arcs
    make_poly_curve("Sol_True_Superpos", [branch_pos(T_STEP, apex_true, k / 20.0, x_shade, REG_WALL) for k in range(21)], 0.0017, mat_sup_arc, coll_guides)
    make_poly_curve("Sol_True_Copy_P", [branch_pos(T_STEP, apex_true, k / 20.0, x_P, TOKEN_STACK_Z) for k in range(21)], 0.0017, mat_sol_arc, coll_guides)
    make_poly_curve("Sol_True_Copy_Primes", [branch_pos(T_STEP, apex_true, k / 20.0, x_primes, TOKEN_STACK_Z) for k in range(21)], 0.0017, mat_sol_arc, coll_guides)

    sup_prof = make_rect_profile_curve("Superpos_Gate_Profile", 0.003, 0.004, 0.0005, coll_guides)
    sup_ring_true = make_circle_curve_yz("Superposition_Split_Ring_True", 0.0, 0.028, sup_prof, mat_sup_arc, coll_guides)
    sup_ring_true.location = apex_true
    sup_ring_true.rotation_euler = (0.0, math.pi * 0.5, 0.0)

    # Dedicated Sol_Transfer_Wheel (repeats 0 -> +pi/2 -> 0 across every cycle)
    sol_carrier = bpy.data.objects.new("Sol_Transfer_Carrier", None)
    sol_carrier.empty_display_type = "PLAIN_AXES"
    sol_carrier.empty_display_size = 0.035
    sol_carrier.location = (x_shade, 0.0, SOL_WHEEL_Z_START)
    coll_roller.objects.link(sol_carrier)

    sol_spindle_root = bpy.data.objects.new("Sol_Transfer_Spindle_Root", None)
    sol_spindle_root.empty_display_type = "PLAIN_AXES"
    sol_spindle_root.empty_display_size = 0.02
    sol_spindle_root.location = (x_shade, 0.0, WHEEL_RADIUS)
    coll_roller.objects.link(sol_spindle_root)
    make_poly_curve(
        "Sol_Transfer_Spindle",
        [(0.0, 0.0, -WHEEL_RADIUS + SOL_WHEEL_Z_START), (0.0, 0.0, SOL_WHEEL_Z_APEX - WHEEL_RADIUS + 0.025)],
        0.0042,
        mat_sol_arc,
        coll_roller,
        parent=sol_spindle_root,
    )
    sol_spindle_root.location = (x_shade, 0.0, WHEEL_RADIUS)
    sol_spindle_root.keyframe_insert(data_path="location", index=1, frame=FRAME_START)
    sol_spindle_root.location = (x_shade, NUM_CYCLES * T_STEP, WHEEL_RADIUS)
    sol_spindle_root.keyframe_insert(data_path="location", index=1, frame=FRAME_START + TOTAL_FRAMES)
    set_linear_interpolation(sol_spindle_root)
    sol_spindle_root.location = (x_shade, 0.0, WHEEL_RADIUS)

    sol_wheel_prof = make_rect_profile_curve("Sol_Transfer_Profile", SOL_WHEEL_WIDTH, SOL_WHEEL_THICK, SOL_WHEEL_CHAMFER, coll_roller)
    sol_wheel_pivot = bpy.data.objects.new("Sol_Transfer_Pivot", None)
    sol_wheel_pivot.empty_display_type = "PLAIN_AXES"
    sol_wheel_pivot.empty_display_size = 0.025
    sol_wheel_pivot.rotation_mode = "XYZ"
    coll_roller.objects.link(sol_wheel_pivot)
    sol_wheel_pivot.parent = sol_carrier

    sol_wheel_rim = make_circle_curve_yz("Sol_Transfer_Wheel", 0.0, sol_wheel_center_r, sol_wheel_prof, mat_inner_ring, coll_roller, parent=sol_wheel_pivot)
    sol_wheel_rim.rotation_euler = (0.0, math.pi * 0.5, 0.0)
    es_sol = sol_wheel_rim.modifiers.new(name="CrispFaces", type="EDGE_SPLIT")
    es_sol.split_angle = math.radians(35.0)

    sol_tip_empty = None
    for s_idx in range(3):
        ang = s_idx * (2.0 * math.pi / 3.0)
        sx = math.cos(ang) * sol_wheel_r
        sy = math.sin(ang) * sol_wheel_r
        is_pickup = s_idx == 0
        make_poly_curve(
            f"Sol_Transfer_Spoke_{s_idx}",
            [(0.0, 0.0, 0.0), (sx, sy, 0.0)],
            0.0028 * (1.4 if is_pickup else 1.0),
            mat_sol_arc if is_pickup else mat_inner_ring,
            coll_roller,
            parent=sol_wheel_pivot,
        )
        if is_pickup:
            sol_tip_empty = bpy.data.objects.new("Sol_Transfer_Pickup_Tip", None)
            sol_tip_empty.empty_display_type = "SPHERE"
            sol_tip_empty.empty_display_size = 0.008
            sol_tip_empty.location = (sx, sy, 0.0)
            coll_roller.objects.link(sol_tip_empty)
            sol_tip_empty.parent = sol_wheel_pivot

    for step in range(0, TOTAL_FRAMES + 1, 2):
        frame = FRAME_START + step
        local_step = step % CYCLE_FRAMES if step < TOTAL_FRAMES else 0
        phase = (local_step / HALF_STEPS) if local_step <= HALF_STEPS else (1.0 - (local_step - HALF_STEPS) / HALF_STEPS)
        sy = (step / CYCLE_FRAMES) * T_STEP
        sz = SOL_WHEEL_Z_START + (SOL_WHEEL_Z_APEX - SOL_WHEEL_Z_START) * math.sin(math.pi * 0.5 * phase)
        sol_carrier.location = (x_shade, sy, sz)
        sol_carrier.keyframe_insert(data_path="location", frame=frame)
        sol_wheel_pivot.rotation_euler = (0.0, 0.0, SOL_SWING_ANGLE * phase)
        sol_wheel_pivot.keyframe_insert(data_path="rotation_euler", index=2, frame=frame)
    set_linear_interpolation(sol_carrier)
    set_linear_interpolation(sol_wheel_pivot)
    sol_carrier.location = (x_shade, 0.0, SOL_WHEEL_Z_START)
    sol_wheel_pivot.rotation_euler = (0.0, 0.0, 0.0)

    # 5. Outer roller (4 remaining rims; Rim_3 and Rim_4 omitted) + vertical Bay 0 Logic_Wheel
    roller_root = bpy.data.objects.new("Opening_Register_Roller", None)
    roller_root.empty_display_type = "ARROWS"
    roller_root.empty_display_size = 0.08
    roller_root.location = (0.0, 0.0, WHEEL_RADIUS)
    coll_roller.objects.link(roller_root)

    # Ground- & socket-awareness checks for the vertical coaxial logic wheel
    logic_bottom_z = WHEEL_RADIUS - LOGIC_RADIUS
    assert logic_bottom_z > REG_HEIGHT, f"logic wheel grazes socket: {logic_bottom_z:.4f} <= {REG_HEIGHT:.4f}"
    bay0_left_inner = rim_xs[0] + RIM_AXIAL_WIDTH * 0.5
    bay0_right_inner = rim_xs[1] - RIM_AXIAL_WIDTH * 0.5
    assert (x_t - LOGIC_SLIDE_X - LOGIC_WIDTH * 0.5) > bay0_left_inner + 0.005, "logic wheel hits Rim_0"
    assert (x_t + LOGIC_SLIDE_X + LOGIC_WIDTH * 0.5) < bay0_right_inner - 0.005, "logic wheel hits Rim_1"
    print(
        f"LOGIC_WHEEL vertical x={x_t:.4f}+/-{LOGIC_SLIDE_X:.3f} r={LOGIC_RADIUS:.4f} "
        f"bottom_z={logic_bottom_z:.4f} socket_top={REG_HEIGHT:.4f} omitted_rims={sorted(OMIT_RIMS)}"
    )

    logic_pivot = bpy.data.objects.new("Logic_Wheel_Pivot", None)
    logic_pivot.empty_display_type = "PLAIN_AXES"
    logic_pivot.empty_display_size = 0.025
    logic_pivot.location = (x_t, 0.0, 0.0)
    logic_pivot.rotation_mode = "XYZ"
    coll_roller.objects.link(logic_pivot)
    logic_pivot.parent = roller_root

    # Vertical wheel in the YZ plane (same plane as outer rims, mounted on axle)
    logic_profile = make_rect_profile_curve("Logic_Wheel_Profile", LOGIC_WIDTH, LOGIC_THICK, LOGIC_CHAMFER, coll_roller)
    logic_rim = make_circle_curve_yz("Logic_Wheel", 0.0, logic_center_r, logic_profile, mat_inner_ring, coll_roller, parent=logic_pivot)
    es_logic = logic_rim.modifiers.new(name="CrispFaces", type="EDGE_SPLIT")
    es_logic.split_angle = math.radians(35.0)

    # 3 spokes in YZ plane (120 deg apart); primary cyan spoke points straight FORWARD (+Y, ang=0)
    for s_idx in range(3):
        ang = s_idx * (2.0 * math.pi / 3.0)
        make_poly_curve(
            f"Logic_Wheel_Spoke_{s_idx}",
            [(0.0, 0.0, 0.0), (0.0, math.cos(ang) * logic_center_r, math.sin(ang) * logic_center_r)],
            0.0030 * (1.4 if s_idx == 0 else 1.0),
            mat_inner_idx if s_idx == 0 else mat_inner_ring,
            coll_roller,
            parent=logic_pivot,
        )

    # Slide left & right along X inside Bay 0 over each cycle while rolling forward with roller_root
    end_frame = FRAME_START + TOTAL_FRAMES
    for step in range(0, TOTAL_FRAMES + 1, 2):
        frame = FRAME_START + step
        u_cyc = (step % CYCLE_FRAMES) / CYCLE_FRAMES if step < TOTAL_FRAMES else 0.0
        logic_pivot.location.x = x_t + LOGIC_SLIDE_X * math.sin(2.0 * math.pi * u_cyc)
        logic_pivot.keyframe_insert(data_path="location", index=0, frame=frame)
    set_linear_interpolation(logic_pivot)
    logic_pivot.location = (x_t, 0.0, 0.0)

    make_poly_curve("Roller_Axle", [(rim_xs[0] - axle_pad, 0.0, 0.0), (rim_xs[-1] + axle_pad, 0.0, 0.0)], AXLE_BEVEL, mat_axle, coll_roller, parent=roller_root)
    rim_profile = make_rect_profile_curve("Rim_Profile", RIM_AXIAL_WIDTH, RIM_RADIAL_THICK, RIM_CHAMFER, coll_roller)
    first_rim = None
    for i, rx in enumerate(rim_xs):
        if i in OMIT_RIMS:
            continue
        rim_obj = make_circle_curve_yz(f"Roller_Rim_{i}", rx, RIM_CENTER_RADIUS, rim_profile, mat_rim, coll_roller, parent=roller_root)
        es = rim_obj.modifiers.new(name="CrispFaces", type="EDGE_SPLIT")
        es.split_angle = math.radians(35.0)
        if first_rim is None:
            first_rim = rim_obj
        for s_idx in range(6):
            ang = -math.pi * 0.5 + s_idx * (math.pi / 3.0)
            make_poly_curve(
                f"Roller_Rim_{i}_Spoke_{s_idx}",
                [(rx, 0.0, 0.0), (rx, math.cos(ang) * RIM_CENTER_RADIUS, math.sin(ang) * RIM_CENTER_RADIUS)],
                SPOKE_BEVEL * (1.35 if s_idx == 0 else 1.0),
                mat_index if s_idx == 0 else mat_spoke,
                coll_roller,
                parent=roller_root,
            )

    # Outer roller rolls 2 full revolutions across 240 frames
    roller_root.rotation_mode = "XYZ"
    roller_root.location = (0.0, 0.0, WHEEL_RADIUS)
    roller_root.rotation_euler = (0.0, 0.0, 0.0)
    roller_root.keyframe_insert(data_path="location", index=1, frame=FRAME_START)
    roller_root.keyframe_insert(data_path="rotation_euler", index=0, frame=FRAME_START)
    roller_root.location = (0.0, NUM_CYCLES * T_STEP, WHEEL_RADIUS)
    roller_root.rotation_euler = (-2.0 * math.pi * NUM_CYCLES, 0.0, 0.0)
    roller_root.keyframe_insert(data_path="location", index=1, frame=end_frame)
    roller_root.keyframe_insert(data_path="rotation_euler", index=0, frame=end_frame)
    set_linear_interpolation(roller_root)

    # Verify kinematics & pickup tip lock across both cycles
    expected_drop = Vector((0.0, 0.0, -drop_z))
    for check_frame in (1, 31, 61, 91, 121, 151, 181):
        scene.frame_set(check_frame)
        bpy.context.view_layer.update()
        tip_w = sol_tip_empty.matrix_world.translation
        sol_w = tok_sol.matrix_world.translation
        err = (sol_w - tip_w - expected_drop).length
        assert err < 1e-3, f"frame {check_frame}: sol pickup drift={err:.5f}"

    scene.frame_set(FRAME_START)

    # 7. Tracking Camera, Lights, and single fading HUD label (`branch`)
    cam_data = bpy.data.cameras.new("Camera")
    cam_data.lens = 48.0
    cam_data.clip_start = 0.01
    cam_data.clip_end = 100.0
    cam_obj = bpy.data.objects.new("Camera", cam_data)
    cam_obj.location = (1.72, -1.50, 1.24)
    aim_object_at(cam_obj, Vector((-0.02, 0.45, 0.14)))
    coll_studio.objects.link(cam_obj)
    scene.camera = cam_obj

    key_data = bpy.data.lights.new("Key_Sun", type="SUN")
    key_data.energy = 3.2
    key_data.angle = math.radians(4.0)
    key_obj = bpy.data.objects.new("Key_Sun", key_data)
    key_obj.location = (2.2, -1.6, 2.8)
    aim_object_at(key_obj, Vector((0.0, 0.5, 0.15)))
    coll_studio.objects.link(key_obj)

    fill_data = bpy.data.lights.new("Fill_Area", type="AREA")
    fill_data.energy = 16.0
    fill_data.size = 2.6
    fill_obj = bpy.data.objects.new("Fill_Area", fill_data)
    fill_obj.location = (-2.0, -1.2, 1.6)
    aim_object_at(fill_obj, Vector((0.0, 0.4, 0.15)))
    coll_studio.objects.link(fill_obj)

    for rig_obj in (cam_obj, key_obj, fill_obj):
        y0 = rig_obj.location.y
        rig_obj.keyframe_insert(data_path="location", index=1, frame=FRAME_START)
        rig_obj.location.y = y0 + NUM_CYCLES * T_STEP
        rig_obj.keyframe_insert(data_path="location", index=1, frame=end_frame)
        set_linear_interpolation(rig_obj)
        rig_obj.location.y = y0

    # Single camera-locked HUD label: title 'branch', fading between 'Superposition: False' & 'True'
    mat_hud_title, _ = make_hud_fade_material("HUD_Branch_Title", srgb_to_linear((60, 77, 99)))
    mat_hud_false, fac_false = make_hud_fade_material("HUD_Branch_False", srgb_to_linear((11, 17, 32)))
    mat_hud_true, fac_true = make_hud_fade_material("HUD_Branch_True", srgb_to_linear((11, 17, 32)))

    make_hud_text("HUD_Title", "branch", (-0.340, 0.205, -1.0), 0.022, mat_hud_title, cam_obj, coll_studio)
    make_hud_text("HUD_False", "Superposition: False", (-0.340, 0.175, -1.0), 0.030, mat_hud_false, cam_obj, coll_studio)
    make_hud_text("HUD_True", "Superposition: True", (-0.340, 0.175, -1.0), 0.030, mat_hud_true, cam_obj, coll_studio)

    # Seamless cross-fade keyframes across the 240-frame loop
    set_node_keyframe_linear(mat_hud_false, fac_false, [(1, 1.0), (112, 1.0), (124, 0.0), (229, 0.0), (241, 1.0)])
    set_node_keyframe_linear(mat_hud_true, fac_true, [(1, 0.0), (112, 0.0), (124, 1.0), (229, 1.0), (241, 0.0)])

    # Render setup: Cycles still preview + fast 4-sample EEVEE video (or --workbench)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 32
    scene.cycles.use_denoising = False
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 800
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = str(OUT_PNG)

    OUT_BLEND.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT_BLEND))
    bpy.ops.render.render(write_still=True)

    if render_video:
        if use_workbench:
            scene.render.engine = "BLENDER_WORKBENCH"
            scene.display.shading.light = "STUDIO"
            scene.display.shading.color_type = "MATERIAL"
            scene.display.shading.show_shadows = True
            scene.display.shading.show_cavity = True
            scene.display.render_aa = "FXAA"
        else:
            scene.render.engine = "BLENDER_EEVEE"
            ee = scene.eevee
            if hasattr(ee, "taa_render_samples"):
                ee.taa_render_samples = 4
            if hasattr(ee, "use_raytracing"):
                ee.use_raytracing = False
            if hasattr(ee, "use_shadows"):
                ee.use_shadows = True
            if hasattr(ee, "shadow_ray_count"):
                ee.shadow_ray_count = 1
            if hasattr(ee, "shadow_step_count"):
                ee.shadow_step_count = 2
        scene.frame_start = FRAME_START
        scene.frame_end = FRAME_END
        scene.render.fps = FPS
        scene.render.image_settings.media_type = "VIDEO"
        scene.render.image_settings.file_format = "FFMPEG"
        scene.render.ffmpeg.format = "MPEG4"
        scene.render.ffmpeg.codec = "H264"
        scene.render.ffmpeg.constant_rate_factor = "HIGH"
        scene.render.ffmpeg.ffmpeg_preset = "GOOD"
        scene.render.ffmpeg.gopsize = 24
        scene.render.filepath = str(OUT_MP4)
        bpy.ops.render.render(animation=True)
        print(f"RENDERED VIDEO {OUT_MP4} ({OUT_MP4.stat().st_size} bytes)")

    print(
        f"BUILT {OUT_BLEND} | RENDERED {OUT_PNG} | "
        f"CYCLES={NUM_CYCLES} FRAMES={TOTAL_FRAMES} TRACK=({T_RAIL_START}..{T_RAIL_END}) "
        f"TOTAL_W={total_w:.4f}"
    )


if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description="Build Euclid opening-register roller in Blender.")
    parser.add_argument("--video", action="store_true", help="Also render 240-frame loop to tools/euclid-roller.mp4 (fast EEVEE)")
    parser.add_argument("--workbench", action="store_true", help="Use BLENDER_WORKBENCH screen-render engine for --video")
    args = parser.parse_args(argv)
    build_scene(render_video=args.video, use_workbench=args.workbench)
