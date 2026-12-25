"""Rebuild in Blender --background --factory-startup. Game axes: X out, Y up, Z along wall."""
from pathlib import Path
from math import pi, sin, cos, atan2, hypot
import bpy
import bmesh
from mathutils import Vector

source = Path(__file__).parent
scene = bpy.context.scene
print("Factory scene", list(scene.objects.keys()))
if not bpy.app.background or bpy.data.filepath or set(scene.objects.keys()) != {"Cube", "Light", "Camera"}:
    raise RuntimeError("Use an unmodified factory startup scene")
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete()
bay = bpy.data.collections.new("Quay crane | 32 m")
scene.collection.children.link(bay)


def material(name, rgb, rough, metal=0, glow=0):
    m = bpy.data.materials.new(name)
    if not m.node_tree:
        m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"].inputs
    m.diffuse_color = (*rgb, 1)
    for key, value in [("Base Color", m.diffuse_color), ("Roughness", rough),
                       ("Metallic", metal), ("Emission Color", m.diffuse_color),
                       ("Emission Strength", glow)]:
        p[key].default_value = value
    return m


paint = material("Ochre", (.86, .32, .022), .46, .22)
iron = material("Iron", (.063, .083, .11), .49, .82)
rim = material("Galvanized", (.4, .44, .47), .32, .9)
stone = material("Aggregate", (.27, .255, .235), .73)
black = material("Rubber", (.014, .02, .027), .65)
cyan = material("Frost", (.02, .75, .96), .24, 0, 3)
white = material("Stencil", (.85, .79, .61), .55)
amber = material("Sodium", (1, .41, .085), .28, 0, 4)


def xyz(x, y, z):
    return Vector((x, -z, y))


def part(name, mat, pos, size, bevel=.015, angle=0, sides=0, chip=False):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    if sides:
        bmesh.ops.create_cone(bm, cap_ends=True, segments=sides,
                              radius1=.5, radius2=.5, depth=1)
    else:
        bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        if sides:
            v.co = Vector((v.co.z, v.co.y, -v.co.x))
        v.co = Vector((v.co.x*size[0], v.co.y*size[2], v.co.z*size[1]))
        if chip and v.co.x > 0 and v.co.z > 0 and v.co.y < 0:
            v.co.x -= .09
            v.co.z -= .085
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=2, clamp_overlap=True)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = xyz(*pos)
    obj.rotation_euler.x = -angle
    mesh.materials.append(mat)
    bay.objects.link(obj)
    return obj


def bolt(x, y, z, r):
    part("Washer", iron, (x, y, z), (.35*r, 2.8*r, 2.8*r), .009, sides=16)
    part("Hex", rim, (x+.45*r, y, z), (.7*r, 2*r, 2*r), .012, sides=6)


def brace(x, y, z, dy, dz, width, finish):
    part("Brace", finish, (x, y, z), (.24, width, hypot(dy, dz)), .025, atan2(dy, dz))


def fixture(z):
    part("Gasket", black, (1.42, 1.13, z), (.17, .51, 2.74), .073)
    part("Housing", iron, (1.51, 1.13, z), (.18, .44, 2.63), .055)
    part("Lens recess", black, (1.595, 1.13, z), (.05, .29, 2.31), .021)
    part("Diffuser", cyan, (1.625, 1.13, z), (.05, .18, 2.22), .023)
    for sign in (-1, 1):
        bolt(1.61, 1.13, z+sign*1.22, .052)
    # Quarter bend into the cable clamp.
    for i in range(13):
        t = i*pi/24
        part("Flex", black, (1.475, .81+.32*cos(t), z+1.35+.32*sin(t)),
             (.125, .125, .046), .012, -t)
    part("Lead", black, (1.475, .58, z+1.67), (.11, .52, .11), .04)
    part("Saddle", rim, (1.49, .64, z+1.67), (.16, .08, .27), .014)


# Recessed corrugated cladding, service ducts and a railed maintenance ledge.
part("Backing", iron, (.17, 14, 0), (.32, 28, 31.98))
for i in range(64):
    part("Fold", iron, (.37, 14, i*.5-15.75), (.12, 27.8, .19), .035)
for y in (2, 8, 15, 22, 27):
    part("Stringer", rim, (.49, y, 0), (.18, .22, 32))
for y in (17, 20):
    part("Crossbeam", iron, (.72, y, 0), (.7, .68, 32), .035)
    part("Crossbeam cap", paint, (1.08, y, 0), (.1, .16, 32))
for y in (6.2, 6.7):
    part("Service duct", rim, (.74, y, 0), (.43, .43, 32), .14)
    for z in range(-15, 16, 3):
        part("Band", black, (.74, y, z), (.49, .49, .12), .05)
part("Walkway", iron, (1.18, 9.2, 0), (1.86, .32, 32), .04)
for y in (9.38, 9.96, 10.55):
    part("Rail", paint, (2.05, y, 0), (.09, .09, 32), .025)
for z in range(-16, 17, 2):
    part("Post", paint, (2.05, 9.95, z), (.09, 1.27, .09), .02)

for z in (-12, 0, 12):
    part("Web", iron, (.95, 14.9, z), (1, 26.2, .36), .04)
    part("Flange", paint, (1.51, 14.5, z), (.24, 26, 1.38), .04)
    for sign in (-1, 1):
        brace(.87, 14, z+sign*2, 6, sign*3.4, .55, paint)
        brace(.87, 23, z+sign*2, 6, -sign*3.4, .55, paint)
        part("Gusset", paint, (1.23, 3, z+sign*.82), (.76, 2.45, .23), .03)
        for y in (2.4, 3.2, 4.65, 5.45, 24.7, 25.6):
            bolt(1.76, y, z+sign*.51, .155)
    for y in (2.81, 5.01, 25.15):
        part("Splice plate", paint, (1.66, y, z), (.17, 1.93, 1.65), .04)
    for sign in (-1, 1):
        for y in (2.81, 5.01):
            part("Weld", rim, (1.62, y, z+sign*.832), (.12, 1.91, .095), .038)
    for y in (3.83, 4.04, 25.98):
        part("Seat", rim, (1.25, y, z), (1.52, .16, 2.1), .032)
    part("Bearing", iron, (1.5, 27, z), (1.92, 1.05, 2.56), .08)

for z in (-6, 6):
    part("Service hatch", black, (.58, 4, z), (.26, 4.1, 8.5), .08)
    for i in range(11):
        part("Louvre", iron, (.76, 2.24+i*.32, z), (.24, .24, 8.24), .055)
    part("Header light", amber, (1, 5.93, z), (.2, .15, 7.5), .04)
    fixture(z)
    # Stencilled bay number.
    part("Number panel", black, (.75, 12.85, z), (.32, 3.9, 5.3), .05)
    for digit, offset in [("abcdef", 1.03), ("ef", -1.03)]:
        for seg, h, v in zip("abcdef", (0, .74, .74, 0, -.74, -.74), (1.4, .7, -.7, -1.4, -.7, .7)):
            if seg in digit:
                part("Stencil", white, (.93, 12.85+v, z+offset+h),
                     (.04, .27, 1.6) if not h else (.04, 1.23, .27), .012)

for i in range(16):
    z = i*2-15
    part("Kerb", stone, (.69, .88, z), (1.38, 1.76, 1.986), .044, chip=i%3 == 0)
    part("Safety stripe", paint, (1.387, .32, z), (.02, .12, 1.96), .005)
    part("Sill", stone, (1.59, .083, z), (.49, .17, 1.984), .035)
    part("Drain", black, (1.6, .17, z), (.38, .025, 1.81), .008)
    for j in range(12):
        part("Grate", iron, (1.6, .195, z-.825+j*.15), (.41, .045, .062), .01)

bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(source/"crane_bay.blend"), compress=True)
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = bay.objects[0]
bpy.ops.object.join()
bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
bpy.ops.export_scene.gltf(filepath=str(source.parent/"crane_bay.glb"), export_format="GLB")
