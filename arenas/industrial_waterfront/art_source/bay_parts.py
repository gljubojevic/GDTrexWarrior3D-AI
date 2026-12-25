"""Rebuild in Blender --background --factory-startup. Game axes: X out, Y up, Z along wall."""
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

source = Path(__file__).parent
if not bpy.app.background or bpy.data.filepath or set(bpy.context.scene.objects.keys()) != {"Cube", "Light", "Camera"}:
    raise RuntimeError("Use an unmodified factory startup scene")


def begin(name):
    global bay
    scene = bpy.context.scene
    print("Factory scene", list(scene.objects.keys()))
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    bay = bpy.data.collections.new(name)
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


def part(name, mat, pos, size, bevel=.015, angle=0, sides=0, chip=0.0):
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
    if chip:
        # Fracture the exposed top corner before rounding the remaining edges.
        # The sign selects the end of the slab. The depth is in metres.
        corner = next(v for v in bm.verts if v.co.x > 0 and v.co.z > 0 and v.co.y*chip < 0)
        origin = corner.co.copy()
        cut = bmesh.ops.bevel(bm, geom=[corner], affect='VERTICES',
                              offset=abs(chip), segments=1)
        for v in cut["verts"]:
            if v.co.y != origin.y:
                v.co.y = origin.y + 1.65*(v.co.y-origin.y)
            if v.co.x != origin.x:
                v.co.x = origin.x + .68*(v.co.x-origin.x)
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


def export(name):
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(source/f"{name}.blend"), compress=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bay.objects[0]
    bpy.ops.object.join()
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    bpy.ops.export_scene.gltf(filepath=str(source.parent/f"{name}.glb"), export_format="GLB")
