"""Shared look for every Chillara asset: materials, light, camera, rendering."""
import math
import os
import bpy
from mathutils import Vector, Matrix

TAU = math.tau
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FONT = os.path.join(ROOT, "assets", "fonts", "BalooChettan2.ttf")


def lin(hexcol):
    h = hexcol.lstrip("#")
    out = []
    for i in (0, 2, 4):
        c = int(h[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return (*out, 1.0)


# ---------------------------------------------------------------- scene

FRAME, FRAME_Z = 3.7, 1.26   # scene units a character frame covers, and its centre height


def reset(res=384, ortho=FRAME, look=(0, 0, FRAME_Z), elev=11):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "BLENDER_EEVEE_NEXT"
    s.eevee.taa_render_samples = 24
    s.eevee.use_raytracing = False
    s.eevee.use_shadows = True
    s.eevee.use_fast_gi = True
    s.eevee.shadow_ray_count = 2
    s.render.film_transparent = True
    s.render.resolution_x = s.render.resolution_y = res
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA"
    s.render.image_settings.compression = 20
    s.view_settings.view_transform = "Standard"
    s.view_settings.exposure = 0.14

    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = lin("#FFF3E2")
    bg.inputs[1].default_value = 0.52

    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    s.collection.objects.link(cam)
    s.camera = cam
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ortho
    e = math.radians(elev)
    t = Vector(look)
    cam.location = t + Vector((0, -12 * math.cos(e), 12 * math.sin(e)))
    aim(cam, t)

    # Light always comes from the top left.
    area("key", (-4.2, -5.0, 6.2), 3.2, 620, "#FFF1DC", t)
    area("fill", (5.5, -5.0, 2.0), 5.0, 120, "#DCEBFF", t)
    area("rim", (3.0, 5.0, 5.0), 2.5, 380, "#FFE3C0", t)
    return s


def aim(o, target):
    o.rotation_euler = (Vector(target) - o.location).to_track_quat("-Z", "Y").to_euler()


def area(name, loc, size, power, col, target):
    d = bpy.data.lights.new(name, "AREA")
    d.shape = "DISK"
    d.size = size
    d.energy = power
    d.color = lin(col)[:3]
    o = bpy.data.objects.new(name, d)
    bpy.context.scene.collection.objects.link(o)
    o.location = loc
    aim(o, target)
    return o


# ---------------------------------------------------------------- materials

_mats = {}


def clay(name, col, rough=0.42, metal=0.0, coat=0.25, sss=0.12, bump=0.05,
         emit=0.0, alpha=1.0):
    """Soft clay: slight subsurface, thin coat, tiny thumb-print bump."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    c = lin(col)
    b.inputs["Base Color"].default_value = c
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Coat Roughness"].default_value = 0.25
    if sss:
        b.inputs["Subsurface Weight"].default_value = sss
        b.inputs["Subsurface Radius"].default_value = (0.3, 0.14, 0.07)
        b.inputs["Subsurface Scale"].default_value = 0.4
    if emit:
        b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = emit
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha
        m.surface_render_method = "BLENDED"
    if bump:
        co = nt.nodes.new("ShaderNodeTexCoord")
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = 3.5
        n.inputs["Detail"].default_value = 2
        bp = nt.nodes.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = bump * 4
        bp.inputs["Distance"].default_value = 0.05
        nt.links.new(co.outputs["Object"], n.inputs["Vector"])
        nt.links.new(n.outputs["Fac"], bp.inputs["Height"])
        nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    return m


# ---------------------------------------------------------------- shapes

def link(o, parent=None, mat=None, loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    if o.name not in bpy.context.scene.collection.objects:
        bpy.context.scene.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = rot
    o.scale = scale
    if parent:
        o.parent = parent
    if mat and o.data is not None:
        o.data.materials.append(mat)
    return o


def empty(name, parent=None, loc=(0, 0, 0)):
    return link(bpy.data.objects.new(name, None), parent, None, loc)


def mesh_obj(name, verts, faces, smooth=True):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    if smooth:
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    return bpy.data.objects.new(name, me)


def ball(name, r, parent=None, mat=None, loc=(0, 0, 0), scale=(1, 1, 1),
         rot=(0, 0, 0), seg=40, shape=None):
    """UV sphere. shape(x, y, z) -> (x, y, z) sculpts the unit sphere."""
    rings = seg // 2
    v, f = [(0, 0, 1)], []
    for i in range(1, rings):
        p = math.pi * i / rings
        for j in range(seg):
            a = TAU * j / seg
            v.append((math.sin(p) * math.cos(a), math.sin(p) * math.sin(a), math.cos(p)))
    v.append((0, 0, -1))
    last = len(v) - 1
    for j in range(seg):
        k = (j + 1) % seg
        f.append((0, 1 + j, 1 + k))
        b = 1 + (rings - 2) * seg
        f.append((last, b + k, b + j))
        for i in range(rings - 2):
            q = 1 + i * seg
            f.append((q + j, q + seg + j, q + seg + k, q + k))
    if shape:
        v = [shape(*p) for p in v]
    v = [(x * r, y * r, z * r) for x, y, z in v]
    return link(mesh_obj(name, v, f), parent, mat, loc, rot, scale)


def lathe(name, profile, parent=None, mat=None, loc=(0, 0, 0), rot=(0, 0, 0),
          seg=72, sub=2, scale=(1, 1, 1)):
    """Revolve (radius, z) points around Z. Ends with radius 0 close the shape."""
    v, f, rows = [], [], []
    for r, z in profile:
        if r < 1e-6:
            rows.append([len(v)] * seg)
            v.append((0, 0, z))
        else:
            rows.append(list(range(len(v), len(v) + seg)))
            v += [(r * math.cos(TAU * j / seg), r * math.sin(TAU * j / seg), z) for j in range(seg)]
    for a, b in zip(rows, rows[1:]):
        for j in range(seg):
            k = (j + 1) % seg
            q = [a[j], a[k], b[k], b[j]]
            u = list(dict.fromkeys(q))
            if len(u) > 2:
                f.append(tuple(u))
    o = link(mesh_obj(name, v, f), parent, mat, loc, rot, scale)
    if sub:
        m = o.modifiers.new("s", "SUBSURF")
        m.levels = m.render_levels = sub
    return o


def tube(name, pts, radii, parent=None, mat=None, loc=(0, 0, 0), rot=(0, 0, 0),
         scale=(1, 1, 1)):
    """Smooth tube through points; radii taper it. Used for tails, smiles, lids."""
    c = bpy.data.curves.new(name, "CURVE")
    c.dimensions = "3D"
    c.bevel_depth = 1.0
    c.bevel_resolution = 8
    c.resolution_u = 12
    c.use_fill_caps = True
    sp = c.splines.new("NURBS")
    sp.points.add(len(pts) - 1)
    for p, co, r in zip(sp.points, pts, radii):
        p.co = (*co, 1)
        p.radius = r
    sp.use_endpoint_u = True
    sp.order_u = 4 if len(pts) > 3 else 3
    return link(bpy.data.objects.new(name, c), parent, mat, loc, rot, scale)


def solid(name, outline, depth, parent=None, mat=None, bevel=0.03, loc=(0, 0, 0),
          rot=(0, 0, 0), scale=(1, 1, 1)):
    """Flat (x, z) outline with thickness along Y and rounded edges, facing the camera."""
    c = bpy.data.curves.new(name + "_c", "CURVE")
    c.dimensions = "2D"
    c.fill_mode = "BOTH"
    c.extrude = depth / 2
    c.bevel_depth = bevel
    c.bevel_resolution = 5
    sp = c.splines.new("POLY")
    sp.points.add(len(outline) - 1)
    for p, (x, y) in zip(sp.points, outline):
        p.co = (x, y, 0, 1)
    sp.use_cyclic_u = True
    return _upright(name, c, parent, mat, loc, rot, scale)


def text(name, body, size, depth, parent=None, mat=None, loc=(0, 0, 0), rot=(0, 0, 0)):
    c = bpy.data.curves.new(name + "_c", "FONT")
    c.body = body
    c.font = bpy.data.fonts.load(FONT, check_existing=True)
    c.size = size
    c.extrude = depth / 2
    c.bevel_depth = depth * 0.3
    c.bevel_resolution = 3
    c.offset = size * 0.02
    c.align_x = "CENTER"
    c.align_y = "CENTER"
    return _upright(name, c, parent, mat, loc, rot)


def _upright(name, curve, parent, mat, loc, rot, scale=(1, 1, 1)):
    tmp = bpy.data.objects.new(name + "_t", curve)
    bpy.context.scene.collection.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp)
    me.transform(Matrix.Rotation(math.pi / 2, 4, "X"))
    o = bpy.data.objects.new(name, me)
    link(o, parent, mat, loc, rot, scale)
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    m = o.modifiers.new("e", "EDGE_SPLIT")
    m.split_angle = math.radians(40)
    return o


# ---------------------------------------------------------------- face

class Face:
    """Big glossy eyes with lids, happy arcs, blush and a mouth."""

    toe = 0.0   # how far each eye turns outward to follow a round body

    def __init__(self, parent, skin, r=0.2, gap=0.33, z=0.0, y=0.0, mouth_z=-0.27,
                 mouth_y=None, bulge=False, cheeks=True, cheek_gap=None, cheek="#FF8C7A",
                 mouth_w=0.13):
        self.root = empty("face", parent, (0, y, z))
        ink = clay("eye", "#2A1B18", rough=0.08, coat=1.0, sss=0, bump=0)
        white = clay("glint", "#FFFFFF", rough=0.3, sss=0, bump=0, emit=1.2)
        line = clay("line", "#4A2A20", rough=0.5, sss=0, bump=0)
        self.eyes, self.lids, self.arcs, self.sleep = [], [], [], []
        flat = 0.9 if bulge else 0.55
        for s in (-1, 1):
            e = empty("eye", self.root, (s * gap, 0, 0))
            ball("iris", r, e, ink, scale=(0.9, flat, 1.08), seg=32)
            d = r * flat
            ball("g1", r * 0.30, e, white, (-r * 0.28, -d * 0.86, r * 0.42), (1, 0.4, 1), seg=16)
            ball("g2", r * 0.14, e, white, (r * 0.30, -d * 0.88, -r * 0.30), (1, 0.4, 1), seg=12)
            self.eyes.append(e)
            fy = -r * flat - 0.012
            pts = [(-r * .95, fy, -r * .25), (-r * .6, fy, r * .55), (r * .6, fy, r * .55), (r * .95, fy, -r * .25)]
            self.arcs.append(tube("arc", pts, [r * .15] * 4, self.root, line, (s * gap, 0, 0)))
            pts = [(-r * .95, fy, r * .2), (-r * .6, fy, -r * .45), (r * .6, fy, -r * .45), (r * .95, fy, r * .2)]
            self.sleep.append(tube("slp", pts, [r * .15] * 4, self.root, line, (s * gap, 0, 0)))
        if cheeks:
            blush = clay("blush", cheek, rough=0.7, sss=0.2, bump=0)
            cg = cheek_gap or gap + r * 0.95
            self.cheeks = [ball("ck", r * 0.42, self.root, blush,
                                (s * cg, 0.05, -r * 1.3), (1.15, 0.35, 0.75), seg=20) for s in (-1, 1)]
        my = mouth_y if mouth_y is not None else -0.06
        w = mouth_w
        self.smile = tube("smile", [(-w, my, 0.04), (-w * .6, my - .01, -0.05), (w * .6, my - .01, -0.05), (w, my, 0.04)],
                          [0.026] * 4, self.root, line, (0, 0, mouth_z))
        self.mouth = empty("mouth", self.root, (0, my + 0.03, mouth_z - 0.02))
        dark = clay("mouthin", "#6E1F22", rough=0.6, sss=0, bump=0)
        tongue = clay("tongue", "#FF7D7D", rough=0.4, bump=0)
        ball("hole", 0.15, self.mouth, dark, scale=(1, 0.4, 1), seg=24)
        ball("tng", 0.10, self.mouth, tongue, (0, -0.03, -0.075), (1, 0.4, 0.6), seg=20)
        self.set()

    def set(self, eyes="open", blink=0.0, mouth=0.0, wide=1.0, look=(0, 0)):
        """eyes: open, happy or sleep. blink and mouth run 0..1."""
        for i in range(2):
            o = eyes == "open"
            show(self.eyes[i], o)
            show(self.arcs[i], eyes == "happy")
            show(self.sleep[i], eyes == "sleep")
            if o:
                self.eyes[i].scale = (wide * (1 + .1 * blink), 1, max(0.07, wide * (1 - blink)))
                self.eyes[i].rotation_euler = (look[1] * .25, 0, look[0] * .3 + self.toe * (-1, 1)[i])
        show(self.smile, mouth < 0.08)
        show(self.mouth, mouth >= 0.08)
        self.mouth.scale = (0.75 + 0.45 * mouth, 1, max(0.05, 1.05 * mouth))


def show(o, on):
    o.hide_render = not on
    for c in o.children_recursive:
        c.hide_render = not on


# ---------------------------------------------------------------- motion maths

def ease(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def ramp(t, a, b):
    return ease((t - a) / (b - a))


def bump01(t, a, b):
    """0 -> 1 -> 0 between a and b."""
    if t <= a or t >= b:
        return 0.0
    return math.sin(math.pi * (t - a) / (b - a)) ** 1.0


def wob(t, start, freq=3.0, decay=5.0):
    """Decaying spring wobble; faded so frame loops close cleanly."""
    if t < start:
        return 0.0
    u = t - start
    return math.sin(TAU * freq * u) * math.exp(-decay * u) * (1 - ramp(t, .85, 1.0))


def squash(o, k, base=(1, 1, 1)):
    """k > 0 squashes, k < 0 stretches; volume is kept."""
    z = 1 - k
    x = 1 / math.sqrt(max(0.2, z))
    o.scale = (base[0] * x, base[1] * x, base[2] * z)


def render(path):
    s = bpy.context.scene
    s.render.filepath = path
    bpy.ops.render.render(write_still=True)
