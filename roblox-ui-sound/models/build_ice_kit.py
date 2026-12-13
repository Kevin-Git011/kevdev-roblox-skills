# Mine for Eggs - Update 2 prompt 3: Glacier mesh kit (ice crystal clusters, ice boulders, snow drifts).
# Run: blender --background --python build_ice_kit.py
# Low-poly, flat shaded, one object per Roblox MeshPart. Exports ice_kit.fbx next to this file.
import bpy, bmesh, math, random, os
from mathutils import Vector, Matrix

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ice_kit.fbx")
random.seed(7)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def link(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def prism(bm, base, axis, radius, height, sides=6, tip=0.35):
    """hexagonal crystal: prism + pointed tip, standing on `base` along `axis`"""
    axis = axis.normalized()
    ref = Vector((1, 0, 0)) if abs(axis.x) < 0.9 else Vector((0, 1, 0))
    u = axis.cross(ref).normalized()
    v = axis.cross(u).normalized()
    rot = random.random() * math.tau
    ring_b, ring_t = [], []
    body = height * (1 - tip)
    for i in range(sides):
        a = rot + i / sides * math.tau
        d = u * math.cos(a) + v * math.sin(a)
        ring_b.append(bm.verts.new(base - axis * 0.4 + d * radius * 0.9))
        ring_t.append(bm.verts.new(base + axis * body + d * radius))
    apex = bm.verts.new(base + axis * height)
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((ring_b[i], ring_b[j], ring_t[j], ring_t[i]))
        bm.faces.new((ring_t[i], ring_t[j], apex))
    bm.faces.new(list(reversed(ring_b)))


def crystal_cluster(name, n, spread, hmin, hmax):
    bm = bmesh.new()
    # tallest crystal in the middle, the rest leaning outwards
    prism(bm, Vector((0, 0, 0)), Vector((0, 0, 1)), hmax * 0.17, hmax, 6, 0.3)
    for k in range(n - 1):
        a = k / (n - 1) * math.tau + random.uniform(-0.3, 0.3)
        r = random.uniform(0.3, 1.0) * spread
        base = Vector((math.cos(a) * r, math.sin(a) * r, 0))
        lean = Vector((math.cos(a), math.sin(a), 0)) * random.uniform(0.35, 0.9)
        h = random.uniform(hmin, hmax * 0.75)
        prism(bm, base, Vector((0, 0, 1)) + lean, h * 0.18, h, 6, random.uniform(0.25, 0.4))
    return link(name, bm)


def rock(name, size, squash, jitter):
    """faceted boulder: convex hull of jittered points"""
    bm = bmesh.new()
    pts = []
    for i in range(26):
        z = random.uniform(-1, 1)
        a = random.uniform(0, math.tau)
        r = math.sqrt(1 - z * z)
        p = Vector((r * math.cos(a), r * math.sin(a), z))
        p *= 1 + random.uniform(-jitter, jitter)
        pts.append(bm.verts.new(Vector((p.x * size.x, p.y * size.y, p.z * size.z * squash))))
    bmesh.ops.convex_hull(bm, input=pts)
    # flat bottom so it sits on the ground
    for v in bm.verts:
        v.co.z = max(v.co.z, -size.z * squash * 0.35)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.01)
    return link(name, bm)


def drift(name, length, width, height):
    """low-poly snow drift: a squashed, wind-skewed dome with a flat base"""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co
        if z < 0:
            z = 0
        z *= 1 + 0.25 * math.sin(x * 2.3 + y * 1.7)
        skew = 0.35 * z  # wind piles snow up on one side
        v.co = Vector(((x + skew) * length, y * width, z * height))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.02)
    return link(name, bm)


def mountain(name, radius, height, sides, rings, seed):
    """faceted low-poly mountain (cone with jittered rings) + a separate snow-cap mesh (top part, 1% bigger)"""
    rnd = random.Random(seed)
    bm = bmesh.new()
    grid = []
    for r in range(rings + 1):
        t = r / rings
        ring = []
        for s in range(sides):
            a = s / sides * math.tau + rnd.uniform(-0.12, 0.12)
            rr = radius * (1 - t) ** 1.15 * rnd.uniform(0.82, 1.12)
            z = height * t + (rnd.uniform(-0.06, 0.06) * height if 0 < r < rings else 0)
            ring.append(bm.verts.new(Vector((math.cos(a) * rr, math.sin(a) * rr, z))))
        grid.append(ring)
    apex = bm.verts.new(Vector((rnd.uniform(-0.05, 0.05) * radius, rnd.uniform(-0.05, 0.05) * radius, height * 1.04)))
    for r in range(rings):
        for s in range(sides):
            n = (s + 1) % sides
            bm.faces.new((grid[r][s], grid[r][n], grid[r + 1][n], grid[r + 1][s]))
    for s in range(sides):
        bm.faces.new((grid[rings][s], grid[rings][(s + 1) % sides], apex))
    bm.faces.new(list(reversed(grid[0])))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])  # (jittered quads aren't planar: triangles keep facets crisp)
    rock_ob = link(name, bm)
    # snow cap: copy, keep everything above 62% height, push 1.5% outwards
    cap = bmesh.new()
    cap.from_mesh(rock_ob.data)
    cut = height * 0.62
    res = bmesh.ops.bisect_plane(cap, geom=cap.verts[:] + cap.edges[:] + cap.faces[:], plane_co=(0, 0, cut), plane_no=(0, 0, 1), clear_inner=True)
    bmesh.ops.holes_fill(cap, edges=[e for e in cap.edges if e.is_boundary])
    for v in cap.verts:
        c = Vector((0, 0, v.co.z))
        v.co = c + (v.co - c) * 1.015 + Vector((0, 0, 0.15))
    return [rock_ob, link(name + "_Snow", cap)]


def cliff(name, length, depth, height, seed):
    """faceted ice-cliff chunk for the Glacier backdrop + a snow top"""
    rnd = random.Random(seed)
    bm = bmesh.new()
    pts = []
    for i in range(46):
        x = rnd.uniform(-1, 1)
        y = rnd.uniform(-1, 1)
        top = 0.75 + 0.25 * math.sin(x * 3.1 + seed) + rnd.uniform(-0.1, 0.1)
        z = rnd.choice([0.0, rnd.uniform(0, 1) * top, top])
        pts.append(bm.verts.new(Vector((x * length / 2, y * depth / 2 * (1 - 0.5 * z), z * height))))
    bmesh.ops.convex_hull(bm, input=pts)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.05)
    ob = link(name, bm)
    cap = bmesh.new()
    cap.from_mesh(ob.data)
    bmesh.ops.bisect_plane(cap, geom=cap.verts[:] + cap.edges[:] + cap.faces[:], plane_co=(0, 0, height * 0.72), plane_no=(0, 0, 1), clear_inner=True)
    bmesh.ops.holes_fill(cap, edges=[e for e in cap.edges if e.is_boundary])
    for v in cap.verts:
        v.co = Vector((v.co.x * 1.01, v.co.y * 1.03, v.co.z + 0.2))
    return [ob, link(name + "_Snow", cap)]


objs = []
objs.append(crystal_cluster("IceCluster_A", 7, 2.2, 2.5, 7.0))
objs.append(crystal_cluster("IceCluster_B", 5, 1.6, 2.0, 5.0))
objs.append(crystal_cluster("IceCluster_C", 9, 2.8, 3.0, 9.0))
objs.append(crystal_cluster("IceSpire", 4, 1.2, 4.0, 16.0))
objs.append(rock("IceBoulder_A", Vector((3.0, 2.4, 2.2)), 0.9, 0.18))
objs.append(rock("IceBoulder_B", Vector((4.2, 2.6, 2.8)), 0.8, 0.22))
objs.append(rock("IceBoulder_C", Vector((2.2, 2.0, 3.4)), 1.0, 0.15))
objs.append(drift("SnowDrift_A", 6.0, 3.5, 1.6))
objs.append(drift("SnowDrift_B", 9.0, 4.5, 2.2))
objs.append(drift("SnowDrift_C", 4.0, 3.0, 1.2))
objs += mountain("Peak_A", 10.0, 14.0, 9, 4, 11)
objs += mountain("Peak_B", 10.0, 10.0, 8, 3, 12)
objs += mountain("Peak_C", 10.0, 18.0, 10, 5, 13)
objs += cliff("IceCliff_A", 20.0, 8.0, 12.0, 21)
objs += cliff("IceCliff_B", 16.0, 7.0, 15.0, 22)

# lay them out in a row (Roblox keeps the relative positions; the game re-positions every copy anyway)
slot = -1
for ob in objs:
    if not ob.name.endswith("_Snow"):  # snow caps share their mountain's / cliff's slot
        slot += 1
    ob.location = Vector((slot * 24.0, 0, 0))

for ob in objs:
    me = ob.data
    print(ob.name, len(me.polygons), "tris~", sum(len(p.vertices) - 2 for p in me.polygons))

bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.fbx(filepath=OUT, use_selection=True, apply_unit_scale=True, axis_forward="-Z", axis_up="Y",
                         mesh_smooth_type="FACE", object_types={"MESH"})
print("EXPORTED", OUT)

# preview render
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
scene.collection.objects.link(cam)
cam.location = (170, -330, 90)
cam.rotation_euler = (math.radians(75), 0, 0)
cam.data.lens = 35
scene.camera = cam
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.rotation_euler = (math.radians(50), math.radians(20), math.radians(30))
scene.collection.objects.link(sun)
mat = bpy.data.materials.new("Ice")
mat.diffuse_color = (0.65, 0.88, 1.0, 1)
for ob in objs:
    ob.data.materials.append(mat)
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "MATERIAL"
scene.render.resolution_x, scene.render.resolution_y = 1600, 700
scene.render.filepath = os.path.join(os.path.dirname(OUT), "ice_kit_preview.png")
bpy.ops.render.render(write_still=True)
